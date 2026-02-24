module SpecHelpers
  def generate_jwt_token(user_id)
    payload = { sub: user_id, exp: 24.hours.from_now.to_i }
    secret = ENV['DEVISE_JWT_SECRET_KEY']
    JWT.encode(payload, secret, 'HS256')
  end
end
