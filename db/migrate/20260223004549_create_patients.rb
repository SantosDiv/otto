class CreatePatients < ActiveRecord::Migration[8.1]
  def change
    create_table :patients do |t|
      t.references :psychologist, null: false, foreign_key: true
      t.string :name
      t.string :email
      t.string :phone
      t.integer :session_price_cents
      t.text :notes

      t.timestamps
    end
  end
end
