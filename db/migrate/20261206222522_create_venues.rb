class CreateVenues < ActiveRecord::Migration[8.1]
  def change
    create_table :venues do |t|
      t.string :name
      t.string :address
      t.string :category
      t.float :latitude
      t.float :longitude

      t.timestamps
    end
  end
end
