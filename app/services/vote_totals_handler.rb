class VoteTotalsHandler
  def call(event)
    data = event.data.symbolize_keys
    record = Event.lock.find(data.fetch(:event_id))

    case event.event_type
    when "Voting::EventUpvoted"
      record.increment!(:upvotes_count)
    when "Voting::EventDownvoted"
      record.increment!(:downvotes_count)
    else
      raise ArgumentError, "Unsupported event type: #{event.event_type}"
    end
  end
end
