# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is an **ERP Template** built with Rails 8 designed for multi-tenant applications with role-based access control. It serves as a foundation for industry-specific ERP systems.

## Development Commands

### Database Operations
```bash
rails db:reset          # Drop, create, migrate, and seed
rails db:seed           # Create sample users and roles
rails db:migrate        # Run pending migrations
```

### Development Server
```bash
bin/dev                 # Start Rails server with CSS watching
rails server            # Start Rails server only
```

### Testing
```bash
bundle exec rspec               # Run all RSpec tests
bundle exec rspec spec/models/  # Run model tests only
bundle exec rspec spec/models/user_spec.rb  # Run single test file
```

### Code Quality
```bash
bundle exec rubocop             # Run Ruby linting
bundle exec brakeman            # Security vulnerability scan
```

## Architecture Overview

### Multi-Tenancy Structure
- **Organizations**: Top-level tenant entities with domains/subdomains
- **Users**: Belong to organizations, can have multiple roles
- **Roles**: Scoped to organizations or global (platform admin)

### Role-Based Access Control (RBAC)

**Strategy Pattern Implementation:**
- `RoleStrategyFactory` determines which strategy to use for a user
- `RoleStrategies::PlatformAdminStrategy` - Super admin access across all organizations  
- `RoleStrategies::OrganizationAdminStrategy` - Admin access within specific organization
- Each strategy defines permissions and access rules

**Key Components:**
- `Current` model tracks active user session and organization context
- `Current.role_strategy` provides permission checking for current user
- `Pundit` policies enforce authorization at controller level

### Controller Architecture

**Namespace Separation:**
- `PlatformAdmins::*` - Global platform administration (blue theme)
- `OrganizationAdmins::*` - Organization-specific administration (green theme)

**Base Controllers:**
- `PlatformAdmins::BaseController` ensures platform admin access
- `OrganizationAdmins::BaseController` sets organization context and ensures org admin access

### Authentication Flow
1. `SessionsController` handles login/logout using Rails 8 authentication
2. `Authentication` concern manages session lifecycle
3. `after_authentication_url` redirects users based on role hierarchy
4. Platform admins → `/platform_admins/`, Organization admins → `/organization_admins/`

### Key Models Relationships
```ruby
Organization
├── has_many :users
├── has_many :roles
└── has_many :user_roles

User  
├── belongs_to :organization (optional)
├── has_many :user_roles
└── has_many :roles, through: :user_roles

Role
├── belongs_to :organization (optional for platform roles)  
├── has_many :user_roles
└── stores permissions as JSON

UserRole (join table)
├── belongs_to :user
├── belongs_to :role  
└── belongs_to :organization (optional for platform roles)
```

### Rails 8 Features Used
- **Solid Adapters**: `solid_cache`, `solid_queue`, `solid_cable` for Redis-free deployment
- **Modern Authentication**: Built-in authentication with `Current` attributes
- **Rate Limiting**: Native rate limiting on login attempts

## Sample Data

After `rails db:seed`:
- **Platform Admin**: admin@platform.com (password: password)
- **Organization Admin**: admin@example.com (password: password)  
- **Organization User**: user@example.com (password: password)
- **Sample Organization**: "Sample Organization" with domain "example.com"

## Permission System

**Adding New Permissions:**
1. Add to strategy class `PERMISSIONS` constant
2. Update `can_access?` method in strategy
3. Create/update Pundit policies as needed

**Adding New Role Types:**
1. Create new strategy class in `app/services/role_strategies/`
2. Register in `RoleStrategyFactory::STRATEGIES`
3. Create corresponding controller namespace and base controller

## Database Configuration

Uses PostgreSQL with multi-database setup for production:
- `primary` - Main application data
- `cache` - Solid Cache storage  
- `queue` - Solid Queue storage
- `cable` - Solid Cable storage