class AddGoogleCalendarFieldsToPsychologists < ActiveRecord::Migration[8.1]
  def change
    add_column :psychologists, :google_calendar_connected, :boolean, default: false, null: false
    add_column :psychologists, :google_calendar_access_token, :text
    add_column :psychologists, :google_calendar_refresh_token, :text
    add_column :psychologists, :google_calendar_token_expires_at, :datetime
    add_column :psychologists, :google_calendar_id, :string
  end
end
