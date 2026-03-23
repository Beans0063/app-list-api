# App List API — Project Notes

## Approach

This project implements **Option 2: Server API** from the take-home spec. The API serves a list of apps in JSON format, designed to be consumed by browser-based and iOS clients.

### Process

Development was done as a pair programming exercise with Claude Code. The workflow had two distinct phases:

**Phase 1 — Initial implementation.** After discussing architectural options and making key decisions together (Rails vs. Sinatra, serializer strategy, scope), I let the AI generate a full initial implementation: model, controller, routes, serializer, tests, and seeds. This was committed as a checkpoint so that every subsequent change is visible in the git history.

**Phase 2 — Human review and iteration.** I walked through every file and every line of the generated code, asking the AI to explain its decisions — how Rails routing globs work, why `App.all` is safe with pagination, how `sanitize_sql_like` defends against wildcard injection, what triggers a lazy Relation to execute, etc. This process led to concrete changes: adding API versioning, implementing pagination, separating error messages for catch-all vs. record-not-found routes, adding input validation guards against array parameter injection and search query length abuse, and expanding the test suite from 16 to 30 examples.

No AI-generated code was left unreviewed. Every line was read, questioned, and understood before it stayed in the codebase. Where the AI's choices didn't match my intent or understanding, I made corrections. This is pair programming — the AI is a fast typist with broad knowledge, but the engineering judgment and final decisions are mine.

Key decisions made upfront:
- Chose Ruby on Rails over Sinatra (see Trade-offs below)
- Chose a serializer gem over `render json:` for an explicit API contract
- Scoped to core requirements with polish, rather than adding unrequested extras

Time was spent in roughly this order:
1. Reviewing the spec and discussing architectural options
2. Environment setup (rbenv + Ruby 3.3.6 via Homebrew on Apple Silicon)
3. Rails project scaffolding (API mode)
4. Data model and migration
5. Controller, routing, and error handling
6. Serializer and search
7. Tests (RSpec)
8. Human review, iteration, and hardening
9. Final polish and documentation

---

## Tools

- **Language:** Ruby 3.3.6 (via rbenv)
- **Framework:** Ruby on Rails 8.1 (API mode)
- **Database:** SQLite (development) — see Trade-offs for production notes
- **Serializer:** Blueprinter — lightweight serializer gem for explicit API response shaping
- **Testing:** RSpec + FactoryBot + Shoulda Matchers (32 examples, 0 failures)
- **AI Pair Programming:** Claude Code (Anthropic) — used throughout for architectural discussion, trade-off analysis, and implementation. All decisions were reviewed and understood, not blindly accepted. Claude Code is explicitly listed as an allowed tool in the take-home spec.

---

## Trade-offs & Decisions

### Rails API mode vs. Sinatra

Sinatra would produce a smaller, more explicit codebase for three endpoints. The argument for it: every line of code is visible with no framework magic, which is easy to walk through in a review.

We chose **Rails API mode** because:
- The role requires building production services at scale — Rails is a realistic choice, Sinatra is not
- ActiveRecord migrations cleanly demonstrate database modeling (one of the explicit considerations)
- Rails API mode is lean: `rails new --api` strips views, assets, and most middleware
- A Sr. engineer building an app-store-style API that serves tens of thousands of employees would reach for Rails

### Serializer (Blueprinter) vs. `render json:`

`render json: @app` is the simplest path, but it leaks the entire model to the client. Adding a database column would automatically change the API response — a brittle contract for browser and iOS clients.

We chose **Blueprinter** because:
- It creates an explicit, versioned contract between the data model and API output
- It's idiomatic for production Rails APIs serving external clients
- Customizing fields per context (list vs. detail) is straightforward

### SQLite vs. PostgreSQL

SQLite is used for local development — zero setup, easy to run out of the box, which satisfies the "easy to onboard" consideration.

In production, this would be **PostgreSQL**, which enables:
- Full-text search via `pg_search` (vs. simple LIKE queries used here)
- Connection pooling and concurrent writes at scale
- Proper indexing strategies for large app catalogs

### Search Implementation

Search uses a case-insensitive `LIKE` query across `name` and `tagline`. This is intentionally simple and appropriate for the dataset size in this exercise.

With more time and a PostgreSQL backend, the natural next step is `pg_search` with trigram indexing (`pg_trgm`), which handles typos and partial matches efficiently at scale.

### Image Handling

Images are stored as URLs in the database and returned as-is in the API response. The client treats `image_url` as an opaque string — the server controls what it points to.

In production, this pattern maps cleanly to a CDN-backed asset store:
- Images uploaded to S3 or equivalent object storage
- CDN sits in front (e.g. CloudFront)
- API returns the CDN URL
- No changes needed to the API contract or client code

For this exercise, URLs point to `picsum.photos` as placeholder images. This is noted explicitly so reviewers understand it's a deliberate stand-in, not an architectural decision.

### API Versioning

Routes are namespaced under `/v1/` from the start. This is a small upfront cost that prevents a painful migration later — adding a breaking change to the API means introducing `/v2/` without disrupting existing clients.

### CORS

CORS middleware (`rack-cors`) was initially included but ultimately removed. The spec says the API serves "browser-based and iOS clients." iOS clients don't use browsers, so CORS is irrelevant to them. Browser clients only need CORS if they're on a *different origin* than the API — if the frontend is served from the same domain or sits behind the same reverse proxy, same-origin requests work without any CORS configuration.

Rather than ship a `origins "*"` config that's overly permissive, or guess at origin domains we don't know yet, we chose to remove the dependency entirely. This is one less gem, one less config file, and one less thing to misconfigure in production. If a cross-origin client need arises later, adding `rack-cors` with explicit allowed origins is a straightforward change.

### Pagination

The list endpoint returns a paginated envelope with a `meta` object:
```json
{
  "apps": [...],
  "meta": { "page": 1, "per_page": 20, "total": 42 }
}
```

Implemented by hand rather than pulling in a gem (`kaminari`, `pagy`) — the logic is three lines of `offset`/`limit`/`clamp` and doesn't warrant a dependency. The `meta` object gives clients everything they need to render pagination controls. Input is clamped: `per_page` is bounded to 1–100, `page` floors at 1.

Offset pagination was chosen over cursor-based pagination because the API supports arbitrary page access (clients can jump to page 5), which cursor-based approaches don't allow. For a browsable catalog with page controls, this is the right fit. At extreme scale with deep paging, cursor-based pagination (`WHERE id > last_id`) would be more efficient — but that's a different UX model suited to infinite-scroll interfaces.

### Performance and Caching

For a small app catalog, SQLite serves reads in sub-millisecond time — there is no performance problem to solve at this scale. An in-memory data store (replacing the database) would eliminate the SQL round-trip but would also sacrifice persistence, migrations, and the ability to demonstrate database modeling, which the spec explicitly asks about.

In-application caching (e.g., `Rails.cache.fetch`) was also considered and rejected: the data is small, reads are fast, and there are no write endpoints to trigger invalidation. Adding a cache layer here would introduce invalidation complexity for zero measurable gain.

At production scale with high read throughput, the goal is to keep most requests off the Rails server entirely. For a read-heavy app catalog that changes infrequently, a staleness window on GET responses is acceptable — clients seeing a slightly stale app list for 60 seconds is a fine tradeoff for dramatically reduced server load.

The primary mechanism for this is a **reverse proxy** (e.g., Nginx, Varnish) in front of the app servers. The proxy caches responses for all clients: the first request hits Rails, subsequent requests are served directly by the proxy until the cache expires. At high throughput, this alone keeps the vast majority of requests from reaching Rails.

On top of that:
- **HTTP cache headers** (`Cache-Control`, `ETag`) on the Rails responses tell the proxy (and clients) how long to cache and when to revalidate
- **CDN edge caching** can be layered on for geographic distribution and latency reduction, but the reverse proxy is where the server load reduction primarily happens

This keeps the application itself stateless and horizontally scalable — Rails just serves correct responses with appropriate cache headers and doesn't manage any caching logic internally.

### Error Handling and Input Validation

A focus of this implementation is defending against unexpected user and system behavior, returning graceful, structured errors whenever possible rather than letting requests fall through to a generic 500.

Errors are returned as structured JSON with a consistent shape:
```json
{ "error": "App not found" }
```
This is suitable for both browser and iOS clients, which can reliably parse and display the message. Catch-all routes return a generic `"Not found"` to distinguish from model-specific errors.

Specific defenses include:
- **Parameter type validation** — query params like `?q[]=foo` (array injection) are rejected with a 400 rather than causing an internal error
- **Search input sanitization** — SQL LIKE wildcards (`%`, `_`) are escaped via `sanitize_sql_like`, and query length is capped to prevent abuse
- **Pagination bounds** — `per_page` is clamped to 1–100 and `page` floors at 1, so malformed input produces reasonable defaults rather than errors
- **Catch-all rescue** — any unhandled exception still returns a clean JSON 500, never a stack trace

### Logging

Log messages use a consistent `key=value` format (e.g., `event=search query="picnic" results=3 page=1`) designed to be parseable by log aggregators like Splunk or Datadog without requiring a structured logging gem. The `event` key on every log line makes it straightforward to build dashboards, alerts, and searches:

- **`event=search`** (INFO) — logged on every search with the query and result count. Enables dashboards showing popular searches, zero-result queries (indicating missing content), and search volume over time.
- **`event=invalid_param`** (WARN) — logged when a request is rejected with a 400, including the reason and client IP. A spike here indicates a buggy client or someone probing the API.
- **`event=record_not_found`** (WARN) — logged when a specific app ID doesn't exist. A spike could mean a client has stale data or a broken link.
- **`event=internal_server_error`** (ERROR) — logged with exception class, message, and backtrace. Any occurrence should trigger an alert.

Every log line includes a `request_id` field. Rails' `ActionDispatch::RequestId` middleware generates a unique ID per request and returns it in the `X-Request-Id` response header. When a client reports an issue, support asks for the request ID and can grep logs to find the exact request — no timestamps or guesswork needed.

The intent is that each event type maps directly to an operational concern: search quality, client health, data integrity, and system stability. In production, these would feed into alerting rules (e.g., alert if `event=internal_server_error` count > 0 in any 5-minute window) and dashboards (e.g., top search queries, 400/404/500 rates over time).

### Health Check

The `/up` endpoint verifies database connectivity, not just that the Rails process is alive. It calls `ActiveRecord::Base.connection.active?` and returns `{ "status": "ok" }` on success or `{ "status": "error" }` with a 503 on failure. This is what a load balancer or orchestrator (e.g., Kubernetes liveness probe) should point at — a process that's running but can't reach its database shouldn't receive traffic.

### Code Quality

Brakeman (security scanning) and RuboCop (style linting) both pass with zero warnings. These tools are included in the Gemfile and run in CI via the GitHub Actions workflow. Keeping them clean from the start is cheaper than remediating a backlog of warnings later.

### What I Would Add With More Time

- **Full-text search** — PostgreSQL `pg_search` with trigram indexes
- **Log injection defense** — sanitize user input interpolated into structured log lines to prevent forged `key=value` entries from polluting dashboards or triggering false alerts
- **Rate limiting** — `rack-attack` middleware to throttle abusive clients and protect against API abuse
- **Content-type negotiation** — enforce `Accept: application/json` and return 406 for unsupported media types
- **Cursor-based pagination** — for infinite-scroll clients where arbitrary page access isn't needed (see Pagination section above for tradeoff discussion)
- **Image upload endpoint** — `POST /apps/:id/image` storing to S3, returning CDN URL
- **Docker / containerization** — for reproducible deployment
- **OpenAPI / Swagger spec** — machine-readable API contract for client teams
