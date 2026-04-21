require "rails_helper"

RSpec.describe Billetto::PublicEventsClient do
  it "maps HTTP failures to RequestFailed" do
    stub_request(:get, %r{\Ahttps://billetto\.dk/api/v3/organiser/events}).to_return(status: 503, body: "nope")

    client = described_class.new(
      access_key_id: "kid_test",
      secret_access_key: "secret_test"
    )

    expect { client.fetch_public_events(limit: 1) }.to raise_error(Billetto::PublicEventsClient::RequestFailed)
  end

  it "parses JSON arrays" do
    body = {
      "events" => [
        {
          "id" => "evt-1",
          "name" => "Concert",
          "start_date" => 1.week.from_now.iso8601,
          "description" => "Hello"
        }
      ]
    }.to_json

    stub_request(:get, %r{\Ahttps://billetto\.dk/api/v3/organiser/events})
      .to_return(status: 200, body: body, headers: { "Content-Type" => "application/json" })

    client = described_class.new(
      access_key_id: "kid_test",
      secret_access_key: "secret_test"
    )

    expect(client.fetch_public_events(limit: 1)).to eq(JSON.parse(body))
  end
end
