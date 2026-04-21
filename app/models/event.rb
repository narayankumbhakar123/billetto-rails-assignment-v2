class Event < ApplicationRecord
  validates :billetto_id, presence: true, uniqueness: true
  validates :title, presence: true
  validates :starts_at, comparison: { greater_than: Time.zone.parse("1970-01-01") }, allow_nil: true

  def net_score
    upvotes_count - downvotes_count
  end
end
