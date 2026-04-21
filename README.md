# Billetto Rails assignment

Rails 7.2 app for the [Billetto Ruby on Rails engineer take-home](https://gist.githubusercontent.com/BhavikBarai/5dab7f03cb1c8d1a8645a47d0fc72198/raw/billetto_rails_test.md): ingest public events from the Billetto API, list them, and let **signed-in users** vote using **Rails Event Store**.

The internal **Developer’s Guide** PDF you shared describes Billetto’s broader DDD style (command bus, process managers, read models). This submission focuses on the take-home requirements; it uses a thin controller that delegates voting to a service and persists votes as domain events, which aligns with that direction without pulling in a full command-bus stack.

## Setup

Requirements: Ruby 3.2+, PostgreSQL.

```bash
cd billetto_rails_assignment
bundle install
cp .env.example .env   # then add Clerk / Billetto keys (development loads .env via dotenv-rails)
bin/rails db:prepare
bin/rails db:seed      # optional sample rows when API keys are not set yet
bin/rails server
```

Open http://localhost:3000

## Environment variables

| Variable | Purpose |
|----------|---------|
| `BILLETTO_API_BASE_URL` | Defaults to `https://billetto.dk/api/v3`. |
| `BILLETTO_ACCESS_KEY_ID` / `BILLETTO_SECRET_ACCESS_KEY` | Organiser API key pair; the client sends them as a single `Api-Keypair: id:secret` header (per Billetto’s API examples). Quote the secret in `.env` if it contains `#` or spaces. |
| `BILLETTO_PUBLIC_EVENTS_PATH` | Defaults to `organiser/events` (matches the console snippet for `GET /api/v3/organiser/events`). Set to `public/events` if you use the public list endpoint instead. |
| `BILLETTO_EXTRA_HEADERS_JSON` | Optional JSON object merged into request headers (e.g. to override or add headers). |
| `CLERK_SECRET_KEY` / `CLERK_PUBLISHABLE_KEY` | From the [Clerk dashboard](https://dashboard.clerk.com). |
| `CLERK_FRONTEND_API_ORIGIN` | Optional override (e.g. `https://loving-parakeet-64.clerk.accounts.dev`) if the publishable key does not embed your Frontend API host. |
| `CLERK_SIGN_IN_URL` / `CLERK_SIGN_UP_URL` / `CLERK_SIGN_OUT_URL` | Hosted Clerk Account Portal URLs: used as **fallback** when embedded UI is unavailable (no publishable key) and for **Sign out** when embedded UI is off. |

## Ingest events from Billetto

With keys in the environment:

```bash
bin/rails billetto:ingest
# optional: BILLETTO_INGEST_LIMIT=100 bin/rails billetto:ingest
```

This calls `Billetto::PublicEventsClient`, normalizes payloads in `Billetto::EventsIngestor`, and upserts `Event` rows (unique on `billetto_id`). Ingestion maps Billetto fields into the local schema: core listing fields (`title`, `starts_at`, `image_url`, `description`) plus API metadata such as `state`, `kind`, `currency`, `is_public`, `online_event`, `public_url`, `ends_at`, `published_at`, `pending_cancellation`, `total_capacity`, JSON blobs `availability`, `plan`, `venue`, `billetto_parent`, string refs `organization_id`, `location_id`, and Billetto timestamps `billetto_created_at` / `billetto_updated_at`.

## Rails Event Store

- **Client**: `BillettoEventStore.client` (see `config/initializers/rails_event_store.rb`).
- **Vote events**: `Voting::EventUpvoted` and `Voting::EventDownvoted` (see `app/models/voting.rb`) store `event_id`, `billetto_event_id`, `clerk_user_id`, and `occurred_at`.
- **Projection**: `VoteTotalsHandler` subscribes to those events and updates `events.upvotes_count` / `downvotes_count` (read model on the same table for a simple listing page).
- **Tests** use a synchronous dispatcher so handlers run immediately; production uses the default Rails Event Store async pipeline after commit.

More background: [Rails Event Store](https://railseventstore.org/).

## Clerk authentication

The app includes `Clerk::Authenticatable`. **Embedded Clerk UI** (Sign in / Sign up / User button) loads from your Clerk Frontend API when `CLERK_PUBLISHABLE_KEY` is set. The embedded components use **hash routing** so Clerk keeps OAuth and session steps in the URL **fragment**; the Rails app only serves **`/sign-in`** and **`/sign-up`** (wildcard routes still match so any legacy `/sign-in/...` URL is **303-redirected** back to `/sign-in` to avoid path growth). In the [Clerk dashboard](https://dashboard.clerk.com), set component / home URLs to `http://localhost:3000/sign-in` and `http://localhost:3000/sign-up`, and add **Allowed origins** and **Redirect URLs** for local development.

If you prefer only hosted Clerk pages, leave the publishable key unset and rely on `CLERK_SIGN_IN_URL` / `CLERK_SIGN_UP_URL` (and optionally `CLERK_SIGN_OUT_URL`) on the auth screens and in the header. Voting is blocked for guests (`VotesController`).

Embedded auth pages use `data-turbo="false"` so Turbo Drive does not fight Clerk’s client-side router. After OAuth, Clerk may return with `__clerk_handshake` in the query string; the Rack middleware sets cookies but **browsers ignore `Location` on a 200**, so `AuthenticationController` issues a **303 redirect to strip `__clerk_handshake`**. If you still see `sign_in_force_redirect_url` in the query string, clear the site’s cache or remove Clerk **environment** redirect overrides in the dashboard so they are not appended to return URLs. Prompts such as **Set up your Organization** are Clerk **session tasks**; adjust **Organizations** in the [Clerk dashboard](https://dashboard.clerk.com) if you do not need that step locally.

For **automated tests**, dummy `sk_test_` / `pk_test_` keys are set in `config/environments/test.rb`, embedded UI is **disabled** (no external scripts), and a test-only route simulates a Clerk session without calling Clerk’s servers.

## Tests

```bash
bundle exec rspec
```

Includes model specs, request specs (guest vs signed-in), a service spec for the Billetto client (WebMock), event-store behaviour, and system specs (Capybara + rack_test).

## Assumptions

- Billetto’s JSON shape can vary; the ingestor accepts several common keys for id, title, start time, image, and description.
- Authentication uses the `Api-Keypair` header; if your console shows a different scheme, use `BILLETTO_EXTRA_HEADERS_JSON` or adjust `Billetto::PublicEventsClient#auth_headers`.
- Vote totals are maintained synchronously in tests and asynchronously in production via Rails Event Store’s default dispatcher.
