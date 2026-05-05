class MigrateLocationStaffScannerToStaff < ActiveRecord::Migration[8.1]
  def up
    execute <<-SQL.squish
      UPDATE location_staffs SET role = 'staff' WHERE role = 'scanner'
    SQL
  end

  def down
    # Cannot restore which rows were scanner vs staff
  end
end
