# Be sure to restart your server when you modify this file.

# Avoid CORS issues when API is called from the frontend app.
# Handle Cross-Origin Resource Sharing (CORS) in order to accept cross-origin Ajax requests.

# Read more: https://github.com/cyu/rack-cors

Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    # In development/test, allow all origins for easier testing
    # In production, this should be restricted to specific domains
    if Rails.env.development? || Rails.env.test?
      origins "*"
    else
      # Production: restrict to specific origins
      # Configure via environment variable or set specific domains
      origins ENV.fetch("CORS_ALLOWED_ORIGINS", "https://indiegamestore.com").split(",")
    end

    resource "/api/*",
      headers: :any,
      methods: [ :get, :post, :put, :patch, :delete, :options, :head ],
      credentials: Rails.env.production?, # Only enable credentials in production (with specific origins)
      max_age: 86400, # Cache preflight requests for 24 hours
      expose: [ "Authorization", "X-Request-Id" ]
  end
end
