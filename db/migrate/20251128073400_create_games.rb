class CreateGames < ActiveRecord::Migration[8.0]
  def change
    create_table :games do |t|
      t.string :title, null: false
      t.text :description
      t.integer :price_cents, null: false, default: 0
      t.string :currency, null: false, default: 'USD'
      t.string :download_url, null: false
      t.boolean :published, null: false, default: true
      t.references :developer, null: false, foreign_key: { to_table: :users }, index: true
      t.references :genre, null: false, foreign_key: true, index: true

      t.timestamps
    end

    # Index on published for filtering published games
    add_index :games, :published
  end
end
