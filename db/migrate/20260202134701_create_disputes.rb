# db/migrate/xxxx_create_disputes.rb
class CreateDisputes < ActiveRecord::Migration[8.0]
  def change
    create_table :disputes do |t|
      t.references :charge, null: false, foreign_key: true
      t.string :external_id, null: false
      t.integer :status, null: false
      t.datetime :opened_at
      t.datetime :closed_at
      t.integer :amount_cents, null: false
      t.string :currency, null: false
      t.jsonb :external_payload, null: false, default: {}

      t.timestamps
    end

    add_index :disputes, :external_id, unique: true
  end
end