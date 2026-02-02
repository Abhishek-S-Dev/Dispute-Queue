class AddRoleAndTimeZoneToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :role, :integer, default: 2, null: false
    add_column :users, :time_zone, :string, default: "UTC", null: false
  end
end
