class AddLgpdFieldsToPatients < ActiveRecord::Migration[8.1]
  def change
    add_column :patients, :consent_given, :boolean, default: false, null: false
    add_column :patients, :consent_given_at, :datetime
    add_column :patients, :consent_revoked_at, :datetime
    add_column :patients, :data_erased_at, :datetime
    add_index :patients, :data_erased_at
  end
end
