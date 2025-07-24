class Location < ApplicationRecord
  belongs_to :organization
  has_many :user_locations, dependent: :destroy
  has_many :users, through: :user_locations
  
  enum :status, { active: 0, inactive: 1, temporarily_closed: 2 }
  
  validates :name, presence: true, length: { minimum: 2, maximum: 100 }
  validates :city, presence: true
  validates :country, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :phone, presence: true
  
  scope :active, -> { where(status: :active) }
  scope :for_organization, ->(org) { where(organization: org) }
  
  def to_s
    name
  end
  
  def full_address
    [address, city, state, postal_code, country].compact.join(', ')
  end
  
  def team_members
    users.joins(:user_locations).where(user_locations: { role: 'team_member' })
  end
  
  def location_admins
    users.joins(:user_locations).where(user_locations: { role: 'location_admin' })
  end
end
