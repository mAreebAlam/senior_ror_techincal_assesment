# frozen_string_literal: true

module Api
  module V1
    class UsersController < BaseController
      before_action :set_user, only: [:show, :update, :destroy]

      def index
        authorize User
        users = policy_scope(User).page(params[:page]).per(params[:per_page] || 20)
        
        render json: {
          data: UserSerializer.new(users).serializable_hash,
          meta: {
            page: params[:page] || 1,
            per_page: params[:per_page] || 20,
            total: users.total_count
          }
        }
      end

      def show
        authorize @user
        render json: {
          data: UserSerializer.new(@user).serializable_hash
        }
      end

      def update
        authorize @user
        
        if @user.update(user_params)
          render json: {
            data: UserSerializer.new(@user).serializable_hash
          }
        else
          render json: {
            error: {
              code: 'VALIDATION_ERROR',
              message: 'User update failed',
              details: @user.errors.full_messages
            }
          }, status: :unprocessable_entity
        end
      end

      def destroy
        authorize @user
        @user.destroy
        
        render json: {
          data: {
            message: 'User deleted successfully'
          }
        }, status: :ok
      end

      private

      def set_user
        @user = User.find(params[:id])
      end

      def user_params
        params.permit(:email, :first_name, :last_name, :role)
      end
    end
  end
end

