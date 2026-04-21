class EventsController < ApplicationController
  def index
    @events = Event.order(starts_at: :asc, title: :asc)
  end
end
