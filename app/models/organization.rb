class Organization < ApplicationRecord
  enum :status, { active: 0, inactive: 1, suspended: 2 }
  
  has_many :users, dependent: :destroy
  has_many :roles, dependent: :destroy
  has_many :user_roles, dependent: :destroy
  has_many :locations, dependent: :destroy
  
  validates :name, presence: true, length: { minimum: 2, maximum: 100 }
  validates :domain, presence: true, uniqueness: true, format: { 
    with: /\A[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?(\.[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?)*\z/,
    message: "must be a valid domain"
  }
  validates :subdomain, uniqueness: true, allow_blank: true, format: {
    with: /\A[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?\z/,
    message: "must be a valid subdomain"
  }
  validates :time_zone, inclusion: { in: ActiveSupport::TimeZone.all.map(&:name) }
  
  scope :active, -> { where(status: :active) }
  
  def to_s
    name
  end
  
  def platform_admin_roles
    roles.where(role_type: 'platform_admin')
  end
  
  def organization_admin_roles
    roles.where(role_type: 'organization_admin')
  end
  
  def organization_admins
    users.joins(:user_roles, :roles)
         .where(roles: { role_type: 'organization_admin' })
         .distinct
  end
  
  def team_members
    users.joins(:user_roles, :roles)
         .where(roles: { role_type: 'team_member' })
         .distinct
  end
end
