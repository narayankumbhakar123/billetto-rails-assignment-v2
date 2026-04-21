module Voting
  class EventUpvoted < RubyEventStore::Event
  end

  class EventDownvoted < RubyEventStore::Event
  end
end
