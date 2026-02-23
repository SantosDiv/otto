class AddPerformanceIndexesToPatients < ActiveRecord::Migration[8.1]
  def change
    add_index :patients, [ :psychologist_id, :created_at ]
  end
end
