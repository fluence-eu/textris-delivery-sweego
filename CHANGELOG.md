## [Unreleased]

## [0.2.0] - 2026-12-10

### Changed

- Raise `Textris::Delivery::Sweego::Error`, which exposes Sweego's `status` and `reason` (its `detail`), when Sweego refuses a request, instead of `Net::HTTPClientException` or `Net::HTTPFatalError` with the status alone
- Instrument `deliver.textris_sweego` only for a message Sweego accepted: a refused one no longer publishes an event without message ids

## [0.1.0] - 2026-12-08

- Initial release of textris-delivery-sweego
- Sweego SMS API integration via Net::HTTP
- Transactional SMS without shortened links, under the region read from the recipient's number
- Instrument `deliver.textris_sweego` with the delivered message and the Sweego message ids
- Configuration via an initializer or the `SWEEGO_API_KEY` environment variable
