class Users::SessionsController < Devise::SessionsController
  def create
    super
  rescue => e
    Rails.logger.error("Unexpected login error: #{e}")
    render json: { error: 'Something went wrong' }, status: :internal_server_error
  end

  respond_to :json

  private



  def respond_with(resource, _opts = {})
    if resource.persisted?
      render json: { message: "Login successful", user: resource }, status: :ok
    else
      render json: { message: "Invalid login credentials" }, status: :unauthorized
    end
  end

  def respond_to_on_destroy(resource = nil)
    if request.headers['Authorization'].present?
      successful_logout
    else
      failed_logout
    end
  end

  def successful_logout
   render json: { message: "You've logged out" }, status: :ok
  end

  def failed_logout
   render json: { message: "Email or password is incorrect" }, status: :ok
  end
end