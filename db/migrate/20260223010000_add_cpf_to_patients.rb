class AddCpfToPatients < ActiveRecord::Migration[8.1]
  def change
    add_column :patients, :cpf, :string
  end
end
