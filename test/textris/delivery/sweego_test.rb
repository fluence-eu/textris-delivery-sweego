# frozen_string_literal: true

require 'test_helper'

class SweegoTest < Minitest::Test
  def setup
    Textris::Delivery::Sweego.api_key = 'sweego-key'
    @message = Textris::Message.new(content: 'Code 123456', from: 'Fluence', to: '+33612345678')
    @requests = []
  end

  def test_deliver_posts_a_transactional_sms_to_the_region_of_the_number
    sweego_answers(answer('200', swg_uids: { '+33612345678' => 'swg-uid-1' })) { deliver('33612345678') }

    uri, body, headers = @requests.sole
    assert_equal URI('https://api.sweego.io/send'), uri
    assert_equal 'sweego-key', headers['Api-Key']
    assert_equal(
      {
        'channel' => 'sms',
        'provider' => 'sweego',
        'campaign-type' => 'transac',
        'sender-id' => 'Fluence',
        'recipients' => [{ 'num' => '+33612345678', 'region' => 'FR' }],
        'message-txt' => 'Code 123456',
        'shorten-urls' => false
      },
      JSON.parse(body)
    )
  end

  def test_deliver_tells_the_region_of_a_number_sharing_its_country_code
    sweego_answers(answer('200', swg_uids: { '+14165552671' => 'swg-uid-1' })) { deliver('14165552671') }

    assert_equal [{ 'num' => '+14165552671', 'region' => 'CA' }], JSON.parse(@requests.sole[1])['recipients']
  end

  def test_deliver_reports_the_message_ids_with_the_message
    events = []
    callback = ->(*, payload) { events << payload }

    sweego_answers(answer('200', swg_uids: { '+33612345678' => 'swg-uid-1' })) do
      ActiveSupport::Notifications.subscribed(callback, 'deliver.textris_sweego') { deliver('33612345678') }
    end

    assert_same @message, events.sole[:message]
    assert_equal ['swg-uid-1'], events.sole[:ids]
  end

  def test_deliver_raises_the_refusal_of_sweego
    events = []
    callback = ->(*, payload) { events << payload }

    error = sweego_answers(answer('422', detail: 'Unable to get client sms credit')) do
      ActiveSupport::Notifications.subscribed(callback, 'deliver.textris_sweego') do
        assert_raises(Textris::Delivery::Sweego::Error) { deliver('33612345678') }
      end
    end

    assert_equal [422, 'Unable to get client sms credit'], [error.status, error.reason]
    assert_equal 'Sweego answered 422: Unable to get client sms credit', error.message
    assert_empty events
  end

  private

  def deliver(to) = Textris::Delivery::Sweego.new(@message).deliver(to)

  def answer(code, body)
    Net::HTTPResponse::CODE_TO_OBJ[code].new('1.1', code, '').tap do |response|
      response.instance_variable_set(:@body, body.to_json)
      response.instance_variable_set(:@read, true)
    end
  end

  def sweego_answers(response, &)
    requests = @requests
    Net::HTTP.stub(:post, ->(*request) { requests << request and response }, &)
  end
end
