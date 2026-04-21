class CreateEvents < ActiveRecord::Migration[7.2]
  def change
    create_table :events do |t|
      t.string :billetto_id, null: false
      t.string :title, null: false
      t.datetime :starts_at
      t.text :image_url
      t.text :description
      t.integer :upvotes_count, null: false, default: 0
      t.integer :downvotes_count, null: false, default: 0

      t.timestamps
    end

    add_index :events, :billetto_id, unique: true
  end
end
