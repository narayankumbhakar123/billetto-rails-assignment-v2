namespace :billetto do
  desc "Fetch public events from the Billetto API and upsert into the events table"
  task ingest: :environment do
    count = Billetto::EventsIngestor.new.call({ "limit" => ENV.fetch("BILLETTO_INGEST_LIMIT", "50") })
    puts "Ingested #{count} event row(s)."
  end
end
