require "rails_helper"

RSpec.describe Event, type: :model do
  it "requires title" do
    event = build(:event, title: "")
    expect(event).not_to be_valid
    expect(event.errors[:title]).to be_present
  end

  it "requires billetto_id" do
    event = build(:event, billetto_id: "")
    expect(event).not_to be_valid
  end

  it "rejects implausible start times" do
    event = build(:event, starts_at: Time.zone.parse("1960-01-01"))
    expect(event).not_to be_valid
    expect(event.errors[:starts_at]).to be_present
  end
end
