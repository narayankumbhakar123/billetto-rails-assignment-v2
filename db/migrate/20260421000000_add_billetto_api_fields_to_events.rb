# frozen_string_literal: true

class AddBillettoApiFieldsToEvents < ActiveRecord::Migration[7.2]
  def change
    change_table :events, bulk: true do |t|
      t.string :billetto_object
      t.string :currency
      t.string :state
      t.boolean :is_public
      t.boolean :online_event
      t.string :kind
      t.bigint :total_capacity
      t.jsonb :billetto_parent
      t.text :public_url
      t.datetime :ends_at
      t.datetime :published_at
      t.boolean :pending_cancellation
      t.jsonb :availability
      t.jsonb :plan
      t.jsonb :venue
      t.string :organization_id
      t.string :location_id
      t.datetime :billetto_created_at
      t.datetime :billetto_updated_at
    end

    add_index :events, :state
    add_index :events, :organization_id
  end
end
