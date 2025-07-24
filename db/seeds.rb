# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "🌱 Starting ERP Template seeding..."

# Create platform admin roles
puts "Creating platform admin role..."
platform_admin_role = Role.find_or_create_by!(
  name: 'Super Admin',
  role_type: 'platform_admin',
  organization: nil,
  is_default: true
) do |role|
  role.description = 'Full platform administration access'
  role.permissions = RoleStrategies::PlatformAdminStrategy::PERMISSIONS
end

# Create sample organizations
puts "Creating organizations..."
organizations = [
  {
    name: 'Tech Solutions Inc',
    domain: 'techsolutions.com',
    subdomain: 'techsolutions',
    description: 'Leading technology solutions provider',
    industry: 'Technology',
    city: 'San Francisco',
    country: 'USA'
  },
  {
    name: 'Healthcare Partners',
    domain: 'healthpartners.com',
    subdomain: 'healthcare',
    description: 'Comprehensive healthcare services',
    industry: 'Healthcare',
    city: 'New York',
    country: 'USA'
  }
]

created_orgs = []
organizations.each do |org_data|
  org = Organization.find_or_create_by!(domain: org_data[:domain]) do |organization|
    organization.name = org_data[:name]
    organization.subdomain = org_data[:subdomain]
    organization.description = org_data[:description]
    organization.industry = org_data[:industry]
    organization.status = :active
    # organization.time_zone = 'Eastern Time (US & Canada)'
  end
  created_orgs << org
  puts "  ✓ Created organization: #{org.name}"
end

# Create platform admin user
puts "Creating platform admin user..."
platform_admin = User.find_or_create_by!(email_address: 'admin@platform.com') do |user|
  user.first_name = 'Platform'
  user.last_name = 'Admin'
  user.password = 'password'
  user.password_confirmation = 'password'
end

platform_admin.assign_role(platform_admin_role) unless platform_admin.has_role?('Super Admin')

# For each organization, create roles, locations, and users
created_orgs.each_with_index do |org, org_index|
  puts "Setting up #{org.name}..."
  
  # Create roles for this organization
  org_admin_role = Role.find_or_create_by!(
    name: 'Organization Admin',
    role_type: 'organization_admin',
    organization: org,
    is_default: true
  ) do |role|
    role.description = 'Full organization administration access'
    role.permissions = RoleStrategies::OrganizationAdminStrategy::PERMISSIONS
  end

  team_member_role = Role.find_or_create_by!(
    name: 'Team Member',
    role_type: 'team_member',
    organization: org,
    is_default: true
  ) do |role|
    role.description = 'Standard team member access'
    role.permissions = RoleStrategies::TeamMemberStrategy::PERMISSIONS
  end

  # Create 2 locations for this organization
  locations_data = [
    {
      name: "#{org.name} - Main Office",
      address: "123 Main Street",
      city: org_index == 0 ? "San Francisco" : "New York",
      state: org_index == 0 ? "CA" : "NY",
      country: "USA",
      postal_code: org_index == 0 ? "94102" : "10001",
      phone: org_index == 0 ? "+1 (415) 555-0100" : "+1 (212) 555-0100",
      email: "main@#{org.domain}"
    },
    {
      name: "#{org.name} - Branch Office",
      address: "456 Branch Avenue",
      city: org_index == 0 ? "Los Angeles" : "Boston",
      state: org_index == 0 ? "CA" : "MA",
      country: "USA",
      postal_code: org_index == 0 ? "90210" : "02101",
      phone: org_index == 0 ? "+1 (310) 555-0200" : "+1 (617) 555-0200",
      email: "branch@#{org.domain}"
    }
  ]

  created_locations = []
  locations_data.each do |location_data|
    location = Location.find_or_create_by!(
      name: location_data[:name],
      organization: org
    ) do |loc|
      loc.address = location_data[:address]
      loc.city = location_data[:city]
      loc.state = location_data[:state]
      loc.country = location_data[:country]
      loc.postal_code = location_data[:postal_code]
      loc.phone = location_data[:phone]
      loc.email = location_data[:email]
      loc.status = :active
    end
    created_locations << location
    puts "    ✓ Created location: #{location.name}"
  end

  # Create organization admin (only 1 per organization)
  org_admin = User.find_or_create_by!(email_address: "admin@#{org.domain}") do |user|
    user.first_name = 'Admin'
    user.last_name = org.name.split.first
    user.password = 'password'
    user.password_confirmation = 'password'
    user.organization = org
  end

  org_admin.assign_role(org_admin_role, org) unless org_admin.has_role?('Organization Admin', org)
  # Assign org admin to first location as location_admin
  org_admin.assign_to_location(created_locations.first, 'location_admin') unless org_admin.assigned_to_location?(created_locations.first)

  # Create team members (2 per location = 4 total per organization)
  created_locations.each_with_index do |location, loc_index|
    2.times do |user_index|
      user_number = (loc_index * 2) + user_index + 1
      email = "user#{user_number}@#{org.domain}"
      
      team_member = User.find_or_create_by!(email_address: email) do |user|
        user.first_name = "Team Member"
        user.last_name = "#{user_number}"
        user.password = 'password'
        user.password_confirmation = 'password'
        user.organization = org
      end

      team_member.assign_role(team_member_role, org) unless team_member.has_role?('Team Member', org)
      team_member.assign_to_location(location, 'team_member') unless team_member.assigned_to_location?(location)
    end
    puts "    ✓ Created 2 team members for #{location.name}"
  end

  puts "  ✓ Organization setup complete for #{org.name}"
  puts "    - 1 Organization Admin: admin@#{org.domain}"
  puts "    - 4 Team Members across 2 locations"
  puts ""
end

puts "✅ ERP Template seeding completed!"
puts ""
puts "🔐 Login Credentials:"
puts "   Platform Admin: admin@platform.com (password: password)"
created_orgs.each do |org|
  puts "   #{org.name} Admin: admin@#{org.domain} (password: password)"
  4.times do |i|
    puts "   #{org.name} Team Member #{i+1}: user#{i+1}@#{org.domain} (password: password)"
  end
end
puts ""
puts "📊 Summary:"
puts "   - #{Organization.count} organizations"
puts "   - #{Location.count} locations"
puts "   - #{User.count} users"
puts "   - #{Role.count} roles"
puts "   - #{UserLocation.count} user-location assignments"