# frozen_string_literal: true

require 'textris/delivery/base'

module Textris
  module Delivery
    class Sweego < Base
      # Configuration module for the Sweego API credentials.
      #
      # @example Configuration via environment variable
      #   # SWEEGO_API_KEY=your_api_key
      #
      # @example Configuration via block
      #   Textris::Delivery::Sweego.configure do |config|
      #     config.api_key = 'your_api_key'
      #   end
      module Configuration
        # Configures the module with a block.
        #
        # @yield [self] The Configuration module for setting parameters
        # @return [void]
        def configure
          yield self
        end

        # Returns the Sweego API key.
        #
        # @return [String] The API key from config or ENV['SWEEGO_API_KEY']
        def api_key
          @api_key || ENV['SWEEGO_API_KEY']
        end

        # Sets the Sweego API key.
        #
        # @param value [String] The API key
        # @return [String] The assigned value
        def api_key=(value)
          @api_key = value
        end
      end
    end
  end
end
