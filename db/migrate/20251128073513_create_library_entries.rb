class CreateLibraryEntries < ActiveRecord::Migration[8.0]
  def change
    create_table :library_entries do |t|
      t.references :user, null: false, foreign_key: true, index: true
      t.references :game, null: false, foreign_key: true, index: true
      t.datetime :purchased_at, null: false
      t.integer :price_paid_cents, null: false
      t.string :currency_paid, null: false

      # Only created_at, no updated_at (immutable records)
      t.datetime :created_at, null: false
    end

    # Unique composite index on [user_id, game_id] to prevent duplicate purchases
    add_index :library_entries, [ :user_id, :game_id ], unique: true, name: "index_library_entries_on_user_and_game"
  end
end
