class AuthenticationController < ApplicationController
  layout "authentication"

  # Path-based Clerk routing must not be mixed with Rails `sign-in/*` wildcards: the mounted path
  # grew on every step (/sign-in/.../tasks/choose-organization/...). Collapse to /sign-in or /sign-up.
  before_action :collapse_clerk_nested_paths, only: [:sign_in, :sign_up]

  # Clerk Rack middleware consumes `__clerk_handshake` but the browser URL can keep the query on a
  # 200 response; strip with a real redirect after the middleware has run.
  before_action :redirect_after_clerk_handshake, only: [:sign_in, :sign_up]

  def sign_in
  end

  def sign_up
  end

  private

  def collapse_clerk_nested_paths
    return unless request.get?

    canonical =
      if request.path.start_with?("/sign-in/")
        sign_in_path
      elsif request.path.start_with?("/sign-up/")
        sign_up_path
      end
    return if canonical.nil?

    redirect_to auth_url_with_query(canonical), status: :see_other
  end

  def auth_url_with_query(path)
    request.query_string.present? ? "#{path}?#{request.query_string}" : path
  end

  def redirect_after_clerk_handshake
    return unless request.get?
    return if params[:__clerk_handshake].blank?

    redirect_to request.path, status: :see_other
  end
end
