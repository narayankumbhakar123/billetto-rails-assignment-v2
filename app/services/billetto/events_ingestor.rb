module Billetto
  class EventsIngestor
    def initialize(client: PublicEventsClient.new)
      @client = client
    end

    def call(query = {})
      payload = @client.fetch_public_events(query)
      items = extract_event_hashes(payload)
      ingested = 0

      items.each do |raw|
        attrs = normalize_event(raw)
        next if attrs[:billetto_id].blank? || attrs[:title].blank?

        ::Event.find_or_initialize_by(billetto_id: attrs[:billetto_id]).tap do |record|
          record.assign_attributes(attrs)
          record.save!
          ingested += 1
        end
      end

      ingested
    end

    private

    attr_reader :client

    def extract_event_hashes(payload)
      case payload
      when Array
        payload
      when Hash
        payload["events"] ||
          payload["data"] ||
          payload["collection"] ||
          payload["items"] ||
          payload["results"] ||
          payload.values.find { |v| v.is_a?(Array) } ||
          []
      else
        []
      end
    end

    def normalize_event(raw)
      raw = raw.stringify_keys
      {
        billetto_id: raw["id"] || raw["uuid"] || raw["event_id"],
        title: raw["name"] || raw["title"],
        starts_at: parse_time(raw["start_date"] || raw["starts_at"] || raw["start_at"]),
        image_url: extract_image_url(raw),
        description: (raw["description"] || raw["summary"] || raw["short_description"]).to_s.presence,
        billetto_object: raw["object"].presence,
        currency: raw["currency"].presence,
        state: raw["state"].presence,
        is_public: parse_boolean(raw["public"]),
        online_event: parse_boolean(raw["online_event"]),
        kind: raw["kind"].presence,
        total_capacity: parse_integer(raw["total_capacity"]),
        billetto_parent: embedded_ref(raw["parent"]),
        public_url: raw["public_url"].presence,
        ends_at: parse_time(raw["ends_at"]),
        published_at: parse_time(raw["published_at"]),
        pending_cancellation: parse_boolean(raw["pending_cancellation"]),
        availability: json_or_nil(raw["availability"]),
        plan: json_or_nil(raw["plan"]),
        venue: json_or_nil(raw["venue"]),
        organization_id: raw["organization"].presence&.to_s,
        location_id: raw["location"].presence&.to_s,
        billetto_created_at: parse_time(raw["created_at"]),
        billetto_updated_at: parse_time(raw["updated_at"])
      }
    end

    def parse_boolean(value)
      return if value.nil?

      ActiveModel::Type::Boolean.new.cast(value)
    end

    def parse_integer(value)
      return if value.nil?

      Integer(value)
    rescue ArgumentError, TypeError
      nil
    end

    def json_or_nil(value)
      return if value.nil?
      return value if value.is_a?(Hash)

      nil
    end

    # API may return null, a nested object, or a string/number reference.
    def embedded_ref(value)
      return if value.nil?
      return value if value.is_a?(Hash)

      { "ref" => value.to_s }
    end

    def extract_image_url(raw)
      img = raw["image"] || raw["cover_image"] || raw["picture"]
      case img
      when String
        img
      when Hash
        img["url"] || img["large"] || img["medium"] || img["original"]
      else
        raw["image_url"] || raw["cover_image_url"]
      end
    end

    def parse_time(value)
      return if value.blank?

      Time.zone.parse(value.to_s)
    rescue ArgumentError
      nil
    end
  end
end
