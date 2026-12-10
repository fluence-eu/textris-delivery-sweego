# Textris Delivery Sweego

A [Textris](https://github.com/visualitypl/textris) delivery adapter for sending SMS messages via the [Sweego API](https://learn.sweego.io/docs/sending/how_to_send_sms_by_api).

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'textris-delivery-sweego', source: 'https://rubygems.pkg.github.com/fluence-eu'
```

Then execute:

```bash
bundle install
```

## Configuration

### Sweego API Key

Create an API key in your Sweego account (see [API keys](https://learn.sweego.io/docs/auth/api_keys)).

#### Option 1: Environment Variable (Recommended)

```bash
export SWEEGO_API_KEY=your_api_key
```

#### Option 2: Ruby Initializer

```ruby
# config/initializers/textris_sweego.rb
Textris::Delivery::Sweego.configure do |config|
  config.api_key = 'your_api_key'
end
```

### Textris Configuration

Configure Textris to use the Sweego delivery adapter:

```ruby
# config/environments/production.rb
config.textris_delivery_method = :sweego
```

## Usage

Once configured, use Textris as usual:

```ruby
class NotificationTexter < Textris::Base
  default from: 'YourCompany'

  def welcome(user)
    @user = user
    text to: @user.phone
  end
end

# Send SMS
NotificationTexter.welcome(user).deliver_now
```

Each message leaves as a transactional SMS (`campaign-type: transac`), with its links left as written (`shorten-urls: false`). The sender is the message's `from`, which must be a SenderID registered in your Sweego account. The recipient's region is read from the number itself, so `+1 416…` goes to `CA` and `+262 692…` to `RE`.

A refused message raises `Textris::Delivery::Sweego::Error`. Its `status` is the HTTP status Sweego answered and its `reason` the `detail` Sweego gave, such as `422` and `Unable to get client sms credit`.

### Sweego message ids

`deliver_now` returns the message, not the Sweego response. Each message Sweego accepts instruments `deliver.textris_sweego` with the `:message` and the Sweego message `:ids` (the `swg_uids` of the response), the ones Sweego's SMS webhooks send back as `swg_uid`:

```ruby
message = NotificationTexter.welcome(user)
ids = nil
callback = ->(*, payload) { ids = payload[:ids] if payload[:message].equal?(message) }
ActiveSupport::Notifications.subscribed(callback, 'deliver.textris_sweego') { message.deliver_now }
```

The subscription lasts for the block but is process-wide: compare the message to ignore concurrent deliveries.

## Requirements

- Ruby >= 3.3.0
- Textris gem
- Phonelib ~> 0.11

## Development

After checking out the repo, run `bin/setup` to install dependencies. You can also run `bin/console` for an interactive prompt.

To install this gem onto your local machine, run `bundle exec rake install`.

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/fluence-eu/textris-delivery-sweego.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
