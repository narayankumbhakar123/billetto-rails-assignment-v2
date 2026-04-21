module BillettoEventStore
  class << self
    attr_accessor :client
  end
end

Rails.application.config.to_prepare do
  BillettoEventStore.client ||=
    if Rails.env.test?
      RailsEventStore::Client.new(
        message_broker: RubyEventStore::Broker.new(
          subscriptions: RubyEventStore::Subscriptions.new,
          dispatcher: RubyEventStore::Dispatcher.new
        )
      )
    else
      RailsEventStore::Client.new
    end

  store = BillettoEventStore.client
  next if store.instance_variable_get(:@vote_projection_registered)

  store.subscribe(VoteTotalsHandler.new, to: [Voting::EventUpvoted, Voting::EventDownvoted])
  store.instance_variable_set(:@vote_projection_registered, true)
end
