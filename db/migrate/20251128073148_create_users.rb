class CreateUsers < ActiveRecord::Migration[8.0]
  def change
    create_table :users do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.string :password_digest, null: false
      t.integer :role, null: false, default: 0
      t.datetime :deleted_at

      t.timestamps
    end

    # Unique index on email for active users only (allows email reuse after soft delete)
    add_index :users, :email, unique: true, where: "deleted_at IS NULL", name: "index_users_on_email_active"
    # Index on deleted_at for soft delete queries
    add_index :users, :deleted_at
  end
end
