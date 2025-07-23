# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# Create platform admin roles
platform_admin_role = Role.find_or_create_by!(
  name: 'Super Admin',
  role_type: 'platform_admin',
  organization: nil,
  is_default: true
) do |role|
  role.description = 'Full platform administration access'
  role.permissions = RoleStrategies::PlatformAdminStrategy::PERMISSIONS
end

# Create a sample organization
sample_org = Organization.find_or_create_by!(domain: 'example.com') do |org|
  org.name = 'Sample Organization'
  org.subdomain = 'sample'
  org.description = 'A sample organization for testing'
  org.industry = 'Technology'
  org.status = :active
end

# Create organization admin role for sample org
org_admin_role = Role.find_or_create_by!(
  name: 'Organization Admin',
  role_type: 'organization_admin',
  organization: sample_org,
  is_default: true
) do |role|
  role.description = 'Full organization administration access'
  role.permissions = RoleStrategies::OrganizationAdminStrategy::PERMISSIONS
end

# Create organization user role for sample org
org_user_role = Role.find_or_create_by!(
  name: 'Organization User',
  role_type: 'organization_admin',
  organization: sample_org,
  is_default: false
) do |role|
  role.description = 'Basic organization user access'
  role.permissions = ['access_organization_admin', 'view_organization_analytics']
end

# Create sample users
platform_admin = User.find_or_create_by!(email_address: 'admin@platform.com') do |user|
  user.first_name = 'Platform'
  user.last_name = 'Admin'
  user.password = 'password'
  user.password_confirmation = 'password'
end

org_admin = User.find_or_create_by!(email_address: 'admin@example.com') do |user|
  user.first_name = 'Organization'
  user.last_name = 'Admin'
  user.password = 'password'
  user.password_confirmation = 'password'
  user.organization = sample_org
end

org_user = User.find_or_create_by!(email_address: 'user@example.com') do |user|
  user.first_name = 'Regular'
  user.last_name = 'User'
  user.password = 'password'
  user.password_confirmation = 'password'
  user.organization = sample_org
end

# Keep existing user
user_1 = User.find_or_create_by!(email_address: "user1@example.com") do |user|
  user.password = "password"
  user.first_name = "User"
  user.last_name = "One"
end

# Assign roles
platform_admin.assign_role(platform_admin_role) unless platform_admin.has_role?('Super Admin')
org_admin.assign_role(org_admin_role, sample_org) unless org_admin.has_role?('Organization Admin', sample_org)
org_user.assign_role(org_user_role, sample_org) unless org_user.has_role?('Organization User', sample_org)

puts "✅ Seeded ERP Template with:"
puts "   - 1 Platform Admin: admin@platform.com (password: password)"
puts "   - 1 Sample Organization: #{sample_org.name}"
puts "   - 1 Organization Admin: admin@example.com (password: password)"
puts "   - 1 Organization User: user@example.com (password: password)"
puts "   - #{Role.count} roles created"
puts ""
puts "🔐 Use the credentials above to test different access levels"