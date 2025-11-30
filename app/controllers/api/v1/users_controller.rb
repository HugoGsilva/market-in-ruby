# Users controller for registration and admin management
# GET /api/v1/users - List all users (admin only)
# GET /api/v1/users/:id - Show user details (admin only)
# POST /api/v1/users - Create user (registration - public)
# PATCH /api/v1/users/:id - Update user (admin or self)
# DELETE /api/v1/users/:id - Soft delete user (admin or self)
module Api
  module V1
    class UsersController < BaseController
      # Registration does not require authentication
      skip_before_action :authenticate_user!, only: [ :create ], raise: false
      before_action :authenticate_user!, only: [ :index, :show, :update, :destroy ]
      before_action :set_user, only: [ :show, :update, :destroy ]

      # GET /api/v1/users
      # Lists all users (admin only)
      def index
        authorize User
        users = policy_scope(User)
        render json: UserBlueprint.render(users), status: :ok
      end

      # GET /api/v1/users/:id
      # Shows a specific user (admin only)
      def show
        authorize @user
        render json: UserBlueprint.render(@user), status: :ok
      end

      # POST /api/v1/users
      # Creates a new user (registration)
      # Request body: { user: { name: "...", email: "...", password: "...", role: "gamer" } }
      # Response: { token: "jwt_token", user: { id: 1, ... } }
      def create
        user = User.new(user_params)
        
        # Securely handle role assignment
        # Only allow 'gamer' or 'developer' for public registration
        requested_role = params.dig(:user, :role)
        if ['gamer', 'developer'].include?(requested_role)
          user.role = requested_role
        else
          user.role = 'gamer' # Default to gamer if invalid or missing
        end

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

      # PATCH /api/v1/users/:id
      # Updates a user (admin can update anyone, users can update themselves)
      def update
        authorize @user

        # If changing password, verify current password (for non-admin updating self)
        if params[:user][:password].present? && !current_user.admin?
          unless @user.authenticate(params[:user][:current_password])
            return render_error(422, "Unprocessable Entity", "Senha atual incorreta")
          end
        end

        if @user.update(user_update_params)
          render json: UserBlueprint.render(@user), status: :ok
        else
          render_error(422, "Unprocessable Entity", "Validation failed", @user.errors.full_messages)
        end
      end

      # DELETE /api/v1/users/:id
      # Soft deletes a user (self or admin only)
      def destroy
        authorize @user

        result = UserDeletionService.new(@user).call

        if result.success?
          render json: { message: "User deleted successfully" }, status: :ok
        else
          render_error(422, "Unprocessable Entity", result.error_message)
        end
      end

      private

      def set_user
        @user = User.find(params[:id])
      end

      def user_params
        params.require(:user).permit(:name, :email, :password, :password_confirmation)
      end

      def user_update_params
        # Admin can update role, regular users cannot
        if current_user.admin?
          params.require(:user).permit(:name, :email, :password, :password_confirmation, :role)
        else
          params.require(:user).permit(:name, :email, :password, :password_confirmation)
        end
      end
    end
  end
end
