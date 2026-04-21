require "rails_helper"

RSpec.describe "Voting flow", type: :system do
  it "lets a test-signed-in user vote from the browser" do
    Event.delete_all
    event = create(:event, title: "Browser event")

    visit test_clerk_sign_in_path(user_id: "user_browser_1")

    visit root_path
    expect(page).to have_content("Browser event")

    expect do
      within(".event-card", text: "Browser event") do
        click_button "👍 Up"
      end
      event.reload
    end.to change(event, :upvotes_count).by(1)

    expect(page).to have_content("Vote recorded.")
  end

  it "shows sign-in hint for guests" do
    create(:event, title: "Guest list")
    visit root_path
    expect(page).to have_content("Sign in to vote.")
  end
end
