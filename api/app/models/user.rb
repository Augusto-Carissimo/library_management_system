class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :validatable,
         :jwt_authenticatable, jwt_revocation_strategy: JwtDenylist

  enum role: { member: 0, librarian: 1 }

  validates :role, presence: true

  before_create :set_default_role

  private

  def set_default_role
    self.role ||= :member
  end
end
