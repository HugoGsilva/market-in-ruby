# Rack::Attack configuration for rate limiting
# Protects against brute force attacks and abuse

class Rack::Attack
  ### Configure Cache ###
  # Use Rails cache for storing rate limit data
  # In production, this should be Redis or Memcached
  Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new

  ### Throttle Rules ###

  # Throttle login attempts by IP address
  # Limit: 5 requests per 15 minutes
  # This prevents brute force password attacks
  throttle("logins/ip", limit: 5, period: 15.minutes) do |req|
    if req.path == "/api/v1/auth/login" && req.post?
      req.ip
    end
  end

  # Throttle login attempts by email (if provided in params)
  # Limit: 5 requests per 15 minutes per email
  # This prevents credential stuffing attacks
  throttle("logins/email", limit: 5, period: 15.minutes) do |req|
    if req.path == "/api/v1/auth/login" && req.post?
      # Extract email from request body
      begin
        body = JSON.parse(req.body.read)
        req.body.rewind
        body["email"]&.downcase&.strip
      rescue JSON::ParserError
        nil
      end
    end
  end

  # Throttle user registration by IP
  # Limit: 3 registrations per hour
  # Prevents mass account creation
  throttle("registrations/ip", limit: 3, period: 1.hour) do |req|
    if req.path == "/api/v1/users" && req.post?
      req.ip
    end
  end

  # General API rate limit by IP
  # Limit: 300 requests per 5 minutes
  # Prevents API abuse
  throttle("api/ip", limit: 300, period: 5.minutes) do |req|
    if req.path.start_with?("/api/")
      req.ip
    end
  end

  ### Custom Throttle Response ###

  # Return JSON error response for rate limited requests
  self.throttled_responder = lambda do |request|
    match_data = request.env["rack.attack.match_data"]
    now = match_data[:epoch_time]
    retry_after = match_data[:period] - (now % match_data[:period])

    [
      429, # Too Many Requests
      {
        "Content-Type" => "application/json",
        "Retry-After" => retry_after.to_s
      },
      [ {
        status: 429,
        error: "Too Many Requests",
        message: "Rate limit exceeded. Please retry after #{retry_after} seconds.",
        retry_after: retry_after
      }.to_json ]
    ]
  end

  ### Blocklist ###

  # Block requests from banned IPs (can be populated from database or config)
  # blocklist("block bad IPs") do |req|
  #   BadIp.exists?(ip: req.ip)
  # end

  ### Safelist ###

  # Allow requests from localhost in development
  safelist("allow from localhost") do |req|
    req.ip == "127.0.0.1" || req.ip == "::1"
  end
end

# Enable Rack::Attack
Rails.application.config.middleware.use Rack::Attack unless Rails.env.test?
