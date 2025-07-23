class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  belongs_to :organization, optional: true
  has_many :user_roles, dependent: :destroy
  has_many :roles, through: :user_roles

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :email_address, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, presence: true, length: { minimum: 6 }
  validates :first_name, presence: true
  validates :last_name, presence: true

  scope :platform_admins, -> { joins(:roles).where(roles: { role_type: 'platform_admin' }) }
  scope :organization_admins, -> { joins(:roles).where(roles: { role_type: 'organization_admin' }) }

  def full_name
    "#{first_name} #{last_name}"
  end
  
  def platform_admin?
    roles.any?(&:platform_admin?)
  end
  
  def organization_admin?
    roles.any?(&:organization_admin?)
  end
  
  def has_role?(role_name, organization = nil)
    if organization
      roles.where(name: role_name, organization: organization).exists?
    else
      roles.where(name: role_name).exists?
    end
  end
  
  def has_permission?(permission, organization = nil)
    relevant_roles = organization ? roles.where(organization: organization) : roles
    relevant_roles.any? { |role| role.has_permission?(permission) }
  end
  
  def assign_role(role, organization = nil)
    return false if has_role?(role.name, organization)
    
    user_roles.create(
      role: role,
      organization: organization || role.organization
    )
  end
  
  def remove_role(role, organization = nil)
    user_roles.joins(:role)
              .where(roles: { name: role.name })
              .where(organization: organization || role.organization)
              .destroy_all
  end
end
