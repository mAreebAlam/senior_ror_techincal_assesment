# frozen_string_literal: true

module Api
  module V1
    class AuthController < BaseController
      skip_before_action :authenticate_user!, only: [:login, :signup, :password_reset]

      def login
        user = User.find_by(email: params[:email])
        
        if user&.valid_password?(params[:password])
          render json: {
            data: {
              user: UserSerializer.new(user).serializable_hash,
              token: user.authentication_token
            }
          }, status: :ok
        else
          render json: {
            error: {
              code: 'INVALID_CREDENTIALS',
              message: 'Invalid email or password',
              details: {}
            }
          }, status: :unauthorized
        end
      end

      def logout
        # In a token-based system, logout is typically handled client-side
        # But we can regenerate the token for security
        current_user.generate_authentication_token
        current_user.save
        
        render json: {
          data: {
            message: 'Logged out successfully'
          }
        }, status: :ok
      end

      def signup
        user = User.new(signup_params)
        user.role ||= :member

        if user.save
          render json: {
            data: {
              user: UserSerializer.new(user).serializable_hash,
              token: user.authentication_token
            }
          }, status: :created
        else
          render json: {
            error: {
              code: 'VALIDATION_ERROR',
              message: 'User creation failed',
              details: user.errors.full_messages
            }
          }, status: :unprocessable_entity
        end
      end

      def password_reset
        user = User.find_by(email: params[:email])
        
        if user
          user.send_reset_password_instructions
          render json: {
            data: {
              message: 'Password reset instructions sent to your email'
            }
          }, status: :ok
        else
          # Don't reveal if email exists for security
          render json: {
            data: {
              message: 'If the email exists, password reset instructions have been sent'
            }
          }, status: :ok
        end
      end

      private

      def signup_params
        params.permit(:email, :password, :first_name, :last_name, :role)
      end
    end
  end
end

