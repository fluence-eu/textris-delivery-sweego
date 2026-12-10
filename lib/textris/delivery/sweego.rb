# frozen_string_literal: true

require 'textris/delivery/base'
require_relative 'sweego/configuration'

module Textris
  module Delivery
    # Delivery class for sending SMS via the Sweego API.
    #
    # Each message leaves as a transactional SMS, without shortened links, and
    # under the region of its recipient's number.
    #
    # @example Configuration via initializer
    #   # config/initializers/textris_sweego.rb
    #   Textris::Delivery::Sweego.configure do |config|
    #     config.api_key = 'your_api_key'
    #   end
    #
    # @see https://learn.sweego.io/docs/sending/how_to_send_sms_by_api Sweego SMS API Documentation
    class Sweego < Base
      extend Configuration

      require 'active_support/notifications'
      require 'json'
      require 'net/http'
      require 'phonelib'

      # @return [URI::HTTPS] Sweego's send endpoint
      SEND_URI = URI('https://api.sweego.io/send')

      # Raised when Sweego refuses a request, with its status and message.
      class Error < StandardError
        # @return [Integer] The HTTP status Sweego answered
        attr_reader :status

        # @return [String] The detail Sweego gave for its refusal
        attr_reader :reason

        # @param status [Integer] The HTTP status Sweego answered
        # @param reason [String] The detail Sweego gave for its refusal
        def initialize(status, reason)
          @status = status
          @reason = reason
          super("Sweego answered #{status}: #{reason}")
        end
      end

      # Delivers an SMS message to the specified phone number.
      #
      # Instruments +deliver.textris_sweego+ with the delivered +:message+ and the
      # Sweego message +:ids+, since Textris::Message#deliver discards this return value.
      # A refused message raises and instruments nothing.
      #
      # @param to_phone [String] The recipient's phone number
      # @return [Hash] The parsed JSON response from the Sweego API
      # @raise [Error] When Sweego refuses the message
      def deliver(to_phone)
        send_sms(Textris::PhoneFormatter.format(to_phone)).tap do |response|
          ActiveSupport::Notifications.instrument('deliver.textris_sweego', message:, ids: response['swg_uids'].values)
        end
      end

      private

      # Posts the message to Sweego.
      #
      # @param number [String] The recipient's number in international format
      # @return [Hash] The parsed JSON response
      # @raise [Error] When Sweego answers with an error status
      def send_sms(number)
        headers = { 'Content-Type' => 'application/json', 'Api-Key' => self.class.api_key }
        parse(Net::HTTP.post(SEND_URI, body(number).to_json, headers))
      end

      # Parses a Sweego response. Net::HTTPResponse#value raises with the status
      # alone: Sweego's +detail+ is what says why it refused the message.
      #
      # @param response [Net::HTTPResponse] The Sweego response
      # @return [Hash] The parsed JSON body
      # @raise [Error] When Sweego answers with an error status
      def parse(response)
        body = JSON.parse(response.body)
        return body if response.is_a?(Net::HTTPSuccess)

        raise Error.new(response.code.to_i, body['detail'])
      end

      # Builds the request body. Shortened links would rewrite a message Textris hands over as is.
      #
      # @param number [String] The recipient's number in international format
      # @return [Hash] The body of the send request
      def body(number)
        {
          channel: 'sms',
          provider: 'sweego',
          'campaign-type': 'transac',
          'sender-id': Textris::PhoneFormatter.format(message.from),
          recipients: [{ num: number, region: Phonelib.parse(number).country }],
          'message-txt': message.content,
          'shorten-urls': false
        }
      end
    end
  end
end
