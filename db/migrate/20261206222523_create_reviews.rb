class CreateReviews < ActiveRecord::Migration[8.1]
  def change
    create_table :reviews do |t|
      t.text :body
      t.integer :rating
      t.integer :user_id
      t.integer :venue_id

      t.timestamps
    end
  end
end
