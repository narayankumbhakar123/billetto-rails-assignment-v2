require "rails_helper"

RSpec.describe "Authentication", type: :request do
  describe "GET /sign-in" do
    it "returns success" do
      get sign_in_path
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /sign-in/sso-callback" do
    it "redirects to canonical /sign-in (hash routing; avoid nested path explosion)" do
      get "/sign-in/sso-callback"
      expect(response).to redirect_to("/sign-in")
    end
  end

  describe "nested /sign-in paths" do
    it "redirects to /sign-in preserving query string" do
      get "/sign-in/sso-callback/tasks/foo", params: { "a" => "1" }
      expect(response).to redirect_to("/sign-in?a=1")
    end
  end

  describe "GET /sign-up" do
    it "returns success" do
      get sign_up_path
      expect(response).to have_http_status(:success)
    end
  end
end
