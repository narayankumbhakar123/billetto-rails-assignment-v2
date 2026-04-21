# frozen_string_literal: true

# Run: bin/rails db:migrate db:seed
# Requires PostgreSQL (see config/database.yml). On Windows, set host/username/password
# if your server does not use peer auth (e.g. DATABASE_URL or database.yml).

SEED_EVENTS = [
  {
    billetto_id: "seed-1",
    title: "Sample jazz night (seed)",
    starts_at: 2.weeks.from_now,
    ends_at: 2.weeks.from_now + 3.hours,
    image_url: "https://images.unsplash.com/photo-1511192336575-5a79af67a629?w=800&q=80",
    description: "Example event used when the API is not configured locally.",
    state: "published",
    is_public: true,
    online_event: false
  },
  {
    billetto_id: "seed-2",
    title: "Community workshop (seed)",
    starts_at: 1.month.from_now,
    ends_at: 1.month.from_now + 4.hours,
    image_url: "https://images.unsplash.com/photo-1524178232363-1fb2b075b655?w=800&q=80",
    description: "Second seeded record so the listing page is not empty during review.",
    state: "published",
    is_public: true,
    online_event: true
  }
].freeze

ActiveRecord::Base.transaction do
  SEED_EVENTS.each do |attrs|
    billetto_id = attrs.fetch(:billetto_id)
    Event.find_or_create_by!(billetto_id:) do |event|
      attrs.except(:billetto_id).each { |k, v| event.public_send(:"#{k}=", v) }
    end
  end
end

puts "Seeded #{SEED_EVENTS.size} events (#{SEED_EVENTS.map { |a| a[:billetto_id] }.join(', ')})."
