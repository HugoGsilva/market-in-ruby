class CreateReviews < ActiveRecord::Migration[8.0]
  def change
    create_table :reviews do |t|
      t.integer :rating, null: false
      t.text :content, null: false
      t.references :user, null: false, foreign_key: true, index: true
      t.references :game, null: false, foreign_key: true, index: true

      t.timestamps
    end

    # Unique composite index on [user_id, game_id] to prevent duplicate reviews
    add_index :reviews, [ :user_id, :game_id ], unique: true, name: "index_reviews_on_user_and_game"
  end
end
