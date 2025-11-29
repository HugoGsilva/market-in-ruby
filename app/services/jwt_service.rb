class JwtService
  SECRET_KEY = ENV.fetch("JWT_SECRET_KEY", "development_secret_key_change_in_production")
  ALGORITHM = "HS256"
  EXPIRATION = 24.hours

  class AuthenticationError < StandardError; end

  def self.encode(user_id, role)
    payload = {
      user_id: user_id,
      role: role,
      exp: EXPIRATION.from_now.to_i
    }
    JWT.encode(payload, SECRET_KEY, ALGORITHM)
  end

  def self.decode(token)
    decoded = JWT.decode(token, SECRET_KEY, true, algorithm: ALGORITHM)
    decoded.first.symbolize_keys
  rescue JWT::ExpiredSignature
    raise AuthenticationError, "Token has expired"
  rescue JWT::VerificationError
    raise AuthenticationError, "Invalid token signature"
  rescue JWT::DecodeError => e
    raise AuthenticationError, "Invalid token: #{e.message}"
  end
end
