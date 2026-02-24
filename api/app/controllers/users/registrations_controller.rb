class Users::RegistrationsController < Devise::RegistrationsController
  include RackSessionFix
  before_action :configure_permitted_parameters, if: :devise_controller?

  respond_to :json

  private

  def respond_with(resource, _opts={})
    successful_registration && return if resource.persisted?
    failed_registration
  end

  def successful_registration
    render json: { message: "You've registered successfully", user: resource }, status: :ok
  end

  def failed_registration
    Rails.logger.error "User resource state: #{resource.inspect}"
    Rails.logger.error "Validation errors: #{resource.errors.full_messages}"
    render json: {
      message: "Registration failed",
      errors: resource.errors.full_messages
    }, status: :unprocessable_entity
  end

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(
      :sign_up, keys: [
        :email,
        :password,
        :password_confirmation,
      ])
  end

  def sign_up_params
    permitted = devise_parameter_sanitizer.sanitize(:sign_up)
    Rails.logger.info "Permitted parameters: #{permitted.except(:password, :password_confirmation).inspect}"
    permitted
  end
end