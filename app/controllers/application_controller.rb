class ApplicationController < ActionController::API
  include Pundit::Authorization

  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?

  rescue_from Pundit::NotAuthorizedError, with: :handle_unauthorized
  rescue_from ActiveRecord::RecordNotFound, with: :handle_not_found
  rescue_from ActiveRecord::RecordInvalid, with: :handle_validation_error

  # Custom authentication for API using token
  def authenticate_user!
    token = request.headers['Authorization']&.split(' ')&.last
    @current_user = User.find_by(authentication_token: token) if token

    unless @current_user
      render json: {
        error: {
          code: 'UNAUTHORIZED',
          message: 'Authentication required',
          details: {}
        }
      }, status: :unauthorized
    end
  end

  def current_user
    @current_user
  end

  private

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:email, :password, :first_name, :last_name, :role])
    devise_parameter_sanitizer.permit(:account_update, keys: [:email, :first_name, :last_name, :role])
  end

  def handle_unauthorized(exception)
    render json: {
      error: {
        code: 'FORBIDDEN',
        message: 'You are not authorized to perform this action',
        details: {}
      }
    }, status: :forbidden
  end

  def handle_not_found(exception)
    render json: {
      error: {
        code: 'NOT_FOUND',
        message: 'Resource not found',
        details: {}
      }
    }, status: :not_found
  end

  def handle_validation_error(exception)
    render json: {
      error: {
        code: 'VALIDATION_ERROR',
        message: 'Validation failed',
        details: exception.record.errors.full_messages
      }
    }, status: :unprocessable_entity
  end
end

