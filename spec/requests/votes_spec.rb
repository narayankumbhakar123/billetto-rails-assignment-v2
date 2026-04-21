require "rails_helper"

RSpec.describe "Votes", type: :request do
  let(:event) { create(:event) }

  it "redirects guests who try to vote" do
    post vote_event_path(event_id: event.id, direction: "up")
    expect(response).to redirect_to(root_path)
    follow_redirect!
    expect(response.body).to include("Sign in to vote on events")
  end

  it "allows signed-in users to vote" do
    post "/test/clerk_session", params: { user_id: "user_test_1" }

    expect do
      post vote_event_path(event_id: event.id, direction: "up")
    end.to change { event.reload.upvotes_count }.by(1)

    expect(response).to redirect_to(root_path)
  end
end
