# Property test configuration and helpers
# Optimizes property-based tests for faster execution

module PropertyTestHelpers
  # Default number of property test iterations
  # Lower for faster CI, can be increased for thorough testing
  PROPERTY_TEST_ITERATIONS = ENV.fetch('PROPERTY_ITERATIONS', 25).to_i

  # Quick iteration count for simple properties
  QUICK_ITERATIONS = ENV.fetch('QUICK_ITERATIONS', 10).to_i
end

RSpec.configure do |config|
  config.include PropertyTestHelpers

  # Disable ActiveRecord logging during tests for performance
  config.before(:suite) do
    ActiveRecord::Base.logger = nil if ENV['DISABLE_AR_LOGGING']
  end

  # Disable Bullet for property tests (too much overhead)
  config.around(:each) do |example|
    if defined?(Bullet) && example.metadata[:type] == :model
      Bullet.enable = false
      example.run
      Bullet.enable = true
    else
      example.run
    end
  end
end
