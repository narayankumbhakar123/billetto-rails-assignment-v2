module Billetto
  class PublicEventsClient
    class Error < StandardError; end
    class RequestFailed < Error; end
    class InvalidPayload < Error; end

    DEFAULT_BASE_URL = "https://billetto.dk/api/v3"
    # Billetto expects a single "Api-Keypair" header (id:secret). Path varies by product; organiser keys
    # typically use /organiser/events (see API console examples).
    DEFAULT_EVENTS_PATH = "organiser/events"

    def initialize(
      base_url: ENV.fetch("BILLETTO_API_BASE_URL", DEFAULT_BASE_URL),
      access_key_id: ENV["BILLETTO_ACCESS_KEY_ID"],
      secret_access_key: ENV["BILLETTO_SECRET_ACCESS_KEY"],
      events_path: ENV.fetch("BILLETTO_PUBLIC_EVENTS_PATH", DEFAULT_EVENTS_PATH),
      extra_headers: parse_extra_headers
    )
      @base_url = base_url.to_s.chomp("/")
      @access_key_id = access_key_id
      @secret_access_key = secret_access_key
      @events_path = events_path.to_s.sub(%r{\A/}, "")
      @extra_headers = extra_headers
    end

    def fetch_public_events(params = {})
      raise Error, "BILLETTO_ACCESS_KEY_ID is required" if @access_key_id.blank?
      raise Error, "BILLETTO_SECRET_ACCESS_KEY is required" if @secret_access_key.blank?

      response =
        connection.get(@events_path) do |req|
          req.params.merge!(params.stringify_keys)
          req.headers["Accept"] = "application/json"
          req.headers.merge!(auth_headers)
        end

      unless response.success?
        raise RequestFailed,
              "Billetto request failed (#{response.status}): #{response.body.to_s.truncate(500)}"
      end

      parse_json(response.body)
    end

    private

    def auth_headers
      # https://api.billetto.com — use header "Api-Keypair" with value "AccessKeyId:SecretAccessKey"
      pair = "#{@access_key_id}:#{@secret_access_key}"
      { "Api-Keypair" => pair }.merge(@extra_headers).compact_blank
    end

    def parse_extra_headers
      raw = ENV["BILLETTO_EXTRA_HEADERS_JSON"]
      return {} if raw.blank?

      JSON.parse(raw)
    rescue JSON::ParserError => e
      raise Error, "BILLETTO_EXTRA_HEADERS_JSON must be valid JSON: #{e.message}"
    end

    def connection
      @connection ||=
        Faraday.new(url: @base_url) do |f|
          f.request :url_encoded
          f.adapter Faraday.default_adapter
        end
    end

    def parse_json(body)
      JSON.parse(body)
    rescue JSON::ParserError => e
      raise InvalidPayload, "Response was not valid JSON: #{e.message}"
    end
  end
end
