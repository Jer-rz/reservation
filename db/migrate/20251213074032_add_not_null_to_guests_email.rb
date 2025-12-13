class AddNotNullToGuestsEmail < ActiveRecord::Migration[8.0]
  def change
    change_column_null :guests, :email, false
    add_index :guests, :email, unique: true
  end
end
