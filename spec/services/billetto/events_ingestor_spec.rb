require "rails_helper"

RSpec.describe Billetto::EventsIngestor do
  let(:payload) do
    {
      "object" => "list",
      "data" => [
        {
          "id" => "1906912",
          "object" => "event",
          "name" => "voting",
          "currency" => "GBP",
          "state" => "published",
          "public" => true,
          "online_event" => false,
          "kind" => "regular",
          "image_url" => "https://billetto.imgix.net/example",
          "total_capacity" => nil,
          "parent" => nil,
          "public_url" => "https://billetto.co.uk/e/voting-tickets-1906912",
          "starts_at" => nil,
          "ends_at" => nil,
          "published_at" => "2026-04-20T23:27:43.000Z",
          "created_at" => "2026-04-20T23:25:30.000Z",
          "updated_at" => "2026-04-20T23:27:43.000Z",
          "pending_cancellation" => false,
          "availability" => { "available" => 2, "status" => "high" },
          "plan" => nil,
          "venue" => nil,
          "organization" => "58",
          "location" => "1751336"
        }
      ]
    }
  end

  it "upserts extended Billetto fields" do
    client = instance_double(Billetto::PublicEventsClient, fetch_public_events: payload)
    ingestor = described_class.new(client: client)

    expect { ingestor.call }.to change(Event, :count).by(1)

    event = Event.find_by!(billetto_id: "1906912")
    expect(event.title).to eq("voting")
    expect(event.billetto_object).to eq("event")
    expect(event.currency).to eq("GBP")
    expect(event.state).to eq("published")
    expect(event.is_public).to be true
    expect(event.online_event).to be false
    expect(event.kind).to eq("regular")
    expect(event.public_url).to include("billetto.co.uk")
    expect(event.availability).to eq("available" => 2, "status" => "high")
    expect(event.organization_id).to eq("58")
    expect(event.location_id).to eq("1751336")
    expect(event.pending_cancellation).to be false
    expect(event.billetto_created_at).to be_present
    expect(event.billetto_updated_at).to be_present
  end
end
