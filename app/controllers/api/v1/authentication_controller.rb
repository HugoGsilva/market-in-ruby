# Authentication controller for login
# POST /api/v1/auth/login
module Api
  module V1
    class AuthenticationController < BaseController
      # Login does not require authentication
      skip_before_action :authenticate_user!, only: [ :login ], raise: false

      # POST /api/v1/auth/login
      # Authenticates user with email/password and returns JWT token
      # Request body: { auth: { email: "user@example.com", password: "password123" } }
      # Response: { token: "jwt_token", user: { id: 1, email: "...", role: "..." } }
      def login
        user = User.find_by(email: login_params[:email])

        if user&.authenticate(login_params[:password])
          token = JwtService.encode(user.id, user.role)
          render json: {
            token: token,
            user: UserBlueprint.render_as_hash(user, view: :minimal)
          }, status: :ok
        else
          render_error(401, "Unauthorized", "Invalid email or password")
        end
      end

      private

      def login_params
        params.require(:auth).permit(:email, :password)
      end
    end
  end
end
