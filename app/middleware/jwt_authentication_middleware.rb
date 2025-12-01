class JwtAuthenticationMiddleware
  def initialize(app)
    @app = app
  end

  def call(env)
    request = ActionDispatch::Request.new(env)

    if requires_authentication?(request)
      token = extract_token(request)
      return unauthorized_response unless token

      begin
        payload = JwtService.decode(token)
        user = User.unscoped.find_by(id: payload[:user_id])

        # Verify user exists and is not discarded
        return unauthorized_response if user.nil? || user.discarded?

        # Set current_user in request environment
        env["current_user"] = user
      rescue JwtService::AuthenticationError => e
        return unauthorized_response(e.message)
      rescue => e
        return unauthorized_response
      end
    end

    @app.call(env)
  end

  private

  def extract_token(request)
    auth_header = request.headers["Authorization"]
    return nil unless auth_header

    # Expected format: "Bearer <token>"
    parts = auth_header.split(" ")
    return nil unless parts.length == 2 && parts[0] == "Bearer"

    parts[1]
  end

  def unauthorized_response(message = "Unauthorized")
    [
      401,
      { "Content-Type" => "application/json" },
      [ { status: 401, message: message }.to_json ]
    ]
  end

  def requires_authentication?(request)
    # Public routes that don't require authentication
    path = request.path
    method = request.request_method

    # Swagger/API documentation routes are public
    return false if path.start_with?("/api-docs")

    # POST /api/v1/users (user registration) is public
    return false if path == "/api/v1/users" && method == "POST"

    # POST /api/v1/auth/login is public
    return false if path == "/api/v1/auth/login" && method == "POST"

    # GET /api/v1/games and /api/v1/games/:id are public
    return false if path.match?(%r{^/api/v1/games(/\d+)?$}) && method == "GET"

    # GET /api/v1/genres and /api/v1/genres/:id are public
    return false if path.match?(%r{^/api/v1/genres(/\d+)?$}) && method == "GET"

    # GET /api/v1/games/:id/reviews are public
    return false if path.match?(%r{^/api/v1/games/\d+/reviews$}) && method == "GET"

    # Rails internal routes (Mailers, Active Storage, etc) should be public in development
    return false if path.start_with?("/rails/")

    # Favicon and other static assets
    return false if path == "/favicon.ico"

    # All other routes require authentication
    true
  end
end
