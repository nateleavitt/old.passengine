class AddPublicCodeToPasses < ActiveRecord::Migration[8.1]
  def change
    add_column :passes, :public_code, :string
    add_index :passes, :public_code, unique: true
  end
end
