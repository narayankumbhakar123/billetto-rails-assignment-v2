Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  root "events#index"

  # Exact routes for helpers; wildcards cover Clerk path routing (e.g. /sign-in/sso-callback after OAuth).
  get "sign-in", to: "authentication#sign_in", as: :sign_in
  get "sign-in/*rest", to: "authentication#sign_in"
  get "sign-up", to: "authentication#sign_up", as: :sign_up
  get "sign-up/*rest", to: "authentication#sign_up"

  post "events/:event_id/vote", to: "votes#create", as: :vote_event

  if Rails.env.test?
    post "/test/clerk_session", to: "clerk_test_sessions#create"
    get "/test/clerk_sign_in/:user_id", to: "clerk_test_sessions#sign_in", as: :test_clerk_sign_in
    delete "/test/clerk_session", to: "clerk_test_sessions#destroy"
  end
end
