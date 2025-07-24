class Role < ApplicationRecord
  ROLE_TYPES = %w[platform_admin organization_admin team_member].freeze
  
  belongs_to :organization, optional: true
  has_many :user_roles, dependent: :destroy
  has_many :users, through: :user_roles
  
  validates :name, presence: true, length: { minimum: 2, maximum: 50 }
  validates :role_type, presence: true, inclusion: { in: ROLE_TYPES }
  validates :name, uniqueness: { scope: :organization_id }
  
  scope :platform_roles, -> { where(role_type: 'platform_admin') }
  scope :organization_roles, -> { where(role_type: 'organization_admin') }
  scope :team_member_roles, -> { where(role_type: 'team_member') }
  scope :default_roles, -> { where(is_default: true) }
  
  def to_s
    name
  end
  
  def platform_admin?
    role_type == 'platform_admin'
  end
  
  def organization_admin?
    role_type == 'organization_admin'
  end
  
  def team_member?
    role_type == 'team_member'
  end
  
  def has_permission?(permission)
    permissions.include?(permission.to_s)
  end
  
  def add_permission(permission)
    self.permissions = (permissions + [permission.to_s]).uniq
  end
  
  def remove_permission(permission)
    self.permissions = permissions - [permission.to_s]
  end
end
