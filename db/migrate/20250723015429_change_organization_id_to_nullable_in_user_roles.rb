class ChangeOrganizationIdToNullableInUserRoles < ActiveRecord::Migration[8.0]
  def change
    change_column_null :user_roles, :organization_id, true
  end
end