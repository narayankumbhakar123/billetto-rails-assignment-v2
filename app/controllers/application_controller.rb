class ApplicationController < ActionController::Base
  include Clerk::Authenticatable

  unless Rails.env.test?
    allow_browser versions: :modern
  end

  protected

  def clerk
    if Rails.env.test? && session[:test_clerk_user_id].present?
      Clerk::Proxy.new(session_claims: { "sub" => session[:test_clerk_user_id] })
    else
      super
    end
  end
end
