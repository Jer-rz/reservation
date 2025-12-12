class CreateGuestPhoneNumbers < ActiveRecord::Migration[8.0]
  def change
    create_table :guest_phone_numbers do |t|
      t.references :guest, null: false, foreign_key: true
      t.string :number

      t.timestamps
    end
  end
end
