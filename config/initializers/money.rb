# frozen_string_literal: true

# Configure Money gem to use explicit locale
# This prevents the deprecation warning about default localization behavior
MoneyRails.configure do |config|
  # Set the default currency
  config.default_currency = :usd

  # Explicitly set locale to prevent deprecation warning
  # The gem will use I18n.locale by default in the next major version
  config.locale_backend = :i18n

  # Formatting rules for API responses
  config.no_cents_if_whole = false  # Always show cents (e.g., $10.00 not $10)
  config.symbol = true               # Include currency symbol in formatting

  # Allow per-model currency (already using this in Game and LibraryEntry)
  config.register_currency = {
    priority: 1,
    iso_code: "USD",
    name: "United States Dollar",
    symbol: "$",
    subunit: "Cent",
    subunit_to_unit: 100
  }
end
