class UserLocation < ApplicationRecord
  belongs_to :user
  belongs_to :location
  
  LOCATION_ROLES = %w[team_member location_admin].freeze
  
  validates :user_id, uniqueness: { scope: :location_id }
  validates :role, presence: true, inclusion: { in: LOCATION_ROLES }
  validates :assigned_at, presence: true
  
  before_validation :set_assigned_at, on: :create
  
  scope :team_members, -> { where(role: 'team_member') }
  scope :location_admins, -> { where(role: 'location_admin') }
  
  def team_member?
    role == 'team_member'
  end
  
  def location_admin?
    role == 'location_admin'
  end
  
  private
  
  def set_assigned_at
    self.assigned_at ||= Time.current
  end
end
