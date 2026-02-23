class CreateTherapySessions < ActiveRecord::Migration[8.1]
  def change
    create_table :therapy_sessions do |t|
      t.references :psychologist, null: false, foreign_key: true
      t.references :patient, null: false, foreign_key: true
      t.datetime :starts_at, null: false
      t.datetime :ends_at, null: false
      t.text :notes
      t.string :google_event_id
      t.datetime :google_synced_at
      t.datetime :cancelled_at

      t.timestamps
    end

    add_index :therapy_sessions, [ :psychologist_id, :starts_at ]
    add_index :therapy_sessions, [ :psychologist_id, :google_event_id ], unique: true
  end
end
