class VotesController < ApplicationController
  before_action :require_clerk_user!

  def create
    event = Event.find(params[:event_id])
    Voting::RecordVote.new.call(
      event: event,
      direction: params[:direction],
      clerk_user_id: clerk.user_id
    )
    redirect_to root_path, notice: "Vote recorded."
  rescue ArgumentError => e
    redirect_to root_path, alert: e.message
  end

  private

  def require_clerk_user!
    return if clerk.user?

    redirect_to root_path, alert: "Sign in to vote on events."
  end
end
