require "base64"

module ClerkHelper
  # True when we can load @clerk/clerk-js from the Frontend API (skip in test to avoid external requests).
  def clerk_embedded_ui_enabled?
    !Rails.env.test? && clerk_publishable_key.present? && clerk_frontend_api_origin.present?
  end

  def clerk_publishable_key
    ENV["CLERK_PUBLISHABLE_KEY"].presence
  end

  # https://{{frontend_api}}/npm/@clerk/clerk-js@6/dist/clerk.browser.js
  def clerk_frontend_api_origin
    return ENV["CLERK_FRONTEND_API_ORIGIN"].presence if ENV["CLERK_FRONTEND_API_ORIGIN"].present?

    pk = clerk_publishable_key
    return if pk.blank?

    segments = pk.split("_", 3)
    return if segments.length < 3

    host =
      Base64.decode64(segments[2])
        .encode("UTF-8", invalid: :replace, undef: :replace)
        .delete_suffix("$")
        .strip

    return if host.blank?

    "https://#{host}"
  end
end
