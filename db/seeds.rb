Event.find_or_create_by!(billetto_id: "seed-1") do |e|
  e.title = "Sample jazz night (seed)"
  e.starts_at = 2.weeks.from_now
  e.image_url = "https://images.unsplash.com/photo-1511192336575-5a79af67a629?w=800&q=80"
  e.description = "Example event used when the API is not configured locally."
end

Event.find_or_create_by!(billetto_id: "seed-2") do |e|
  e.title = "Community workshop (seed)"
  e.starts_at = 1.month.from_now
  e.image_url = "https://images.unsplash.com/photo-1524178232363-1fb2b075b655?w=800&q=80"
  e.description = "Second seeded record so the listing page is not empty during review."
end
