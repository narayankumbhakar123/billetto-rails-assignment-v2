module Voting
  class RecordVote
    def initialize(event_store: nil)
      @event_store = event_store || BillettoEventStore.client
    end

    def call(event:, direction:, clerk_user_id:)
      dir = direction.to_s
      raise ArgumentError, "direction must be up or down" unless %w[up down].include?(dir)

      payload = {
        event_id: event.id,
        billetto_event_id: event.billetto_id,
        clerk_user_id: clerk_user_id,
        occurred_at: Time.zone.now.iso8601
      }

      domain_event =
        if dir == "up"
          Voting::EventUpvoted.new(data: payload)
        else
          Voting::EventDownvoted.new(data: payload)
        end

      @event_store.publish(domain_event)
    end

    private

    attr_reader :event_store
  end
end
