# Require and add JWT authentication middleware
require Rails.root.join("app", "middleware", "jwt_authentication_middleware")
Rails.application.config.middleware.use JwtAuthenticationMiddleware
