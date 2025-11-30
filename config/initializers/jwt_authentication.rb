# Require and add JWT authentication middleware
require Rails.root.join("app", "middleware", "jwt_authentication_middleware")

# Delete any existing Rack::Attack (inserted by Railtie)
Rails.application.config.middleware.delete(Rack::Attack) rescue nil

# Delete Bullet rack middleware (it interferes with API body parsing)
Rails.application.config.middleware.delete(Bullet::Rack) rescue nil

# Insert our middlewares in the correct order
Rails.application.config.middleware.insert_after Rack::ETag, JwtAuthenticationMiddleware
Rails.application.config.middleware.insert_after JwtAuthenticationMiddleware, Rack::Attack
