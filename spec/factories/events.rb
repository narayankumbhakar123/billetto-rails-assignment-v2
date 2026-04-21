FactoryBot.define do
  factory :event do
    sequence(:billetto_id) { |n| "billetto-event-#{n}" }
    sequence(:title) { |n| "Sample event #{n}" }
    starts_at { 1.week.from_now }
    image_url { "https://example.org/image.jpg" }
    description { "A short description for the event card." }
    upvotes_count { 0 }
    downvotes_count { 0 }
  end
end
