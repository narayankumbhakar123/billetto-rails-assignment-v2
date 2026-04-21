require "rails_helper"

RSpec.describe Voting::RecordVote do
  let(:event) { create(:event) }

  it "publishes EventUpvoted with clerk user id" do
    published = []
    store =
      RailsEventStore::Client.new(
        message_broker: RubyEventStore::Broker.new(
          subscriptions: RubyEventStore::Subscriptions.new,
          dispatcher: RubyEventStore::Dispatcher.new
        )
      )
    store.subscribe(->(e) { published << e }, to: [Voting::EventUpvoted])

    described_class.new(event_store: store).call(
      event: event,
      direction: "up",
      clerk_user_id: "user_abc"
    )

    expect(published.size).to eq(1)
    expect(published.first.data.symbolize_keys).to include(
      event_id: event.id,
      clerk_user_id: "user_abc"
    )
  end

  it "updates aggregate vote counts via the projection handler" do
    expect do
      described_class.new.call(event: event, direction: "down", clerk_user_id: "user_xyz")
    end.to change { event.reload.downvotes_count }.by(1)
  end
end
