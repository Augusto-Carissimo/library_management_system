class AddTotalCopiesToBooks < ActiveRecord::Migration[7.0]
  def change
    add_column :books, :total_copies, :integer, null: false, default: 0
  end
end
