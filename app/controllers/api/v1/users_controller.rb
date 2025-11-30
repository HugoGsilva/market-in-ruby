# Users controller for registration and deletion
# POST /api/v1/users - Create user (registration)
# DELETE /api/v1/users/:id - Soft delete user
module Api
  module V1
    class UsersController < BaseController
      # Registration does not require authentication
      skip_before_action :authenticate_user!, only: [ :create ], raise: false
      before_action :authenticate_user!, only: [ :destroy ]

      # POST /api/v1/users
      # Creates a new user (registration)
      # Request body: { user: { name: "...", email: "...", password: "...", role: "gamer" } }
      # Response: { token: "jwt_token", user: { id: 1, ... } }
      def create
        user = User.new(user_params)

        if user.save
          token = JwtService.encode(user.id, user.role)
          render json: {
            token: token,
            user: UserBlueprint.render_as_hash(user, view: :minimal)
          }, status: :created
        else
          render_error(422, "Unprocessable Entity", "Validation failed", user.errors.full_messages)
        end
      end

      # DELETE /api/v1/users/:id
      # Soft deletes a user (self or admin only)
      def destroy
        user = User.find(params[:id])
        authorize user

        result = UserDeletionService.new(user).call

        if result.success?
          render json: { message: "User deleted successfully" }, status: :ok
        else
          render_error(422, "Unprocessable Entity", result.error_message)
        end
      end

      private

      def user_params
        params.require(:user).permit(:name, :email, :password, :password_confirmation, :role)
      end
    end
  end
end
