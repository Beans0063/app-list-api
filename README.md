# App List API

A Rails API that vends a list of apps in JSON format, designed to be consumed by browser-based and iOS clients. Built as part of a take-home engineering exercise.

## Endpoints

All endpoints are namespaced under `/v1/`.

| Method | Path | Description |
|--------|------|-------------|
| `GET` | `/v1/apps` | List all apps (paginated) |
| `GET` | `/v1/apps?q=search` | Search apps by name or tagline |
| `GET` | `/v1/apps?page=2&per_page=10` | Paginate results |
| `GET` | `/v1/apps/:id` | Fetch a single app |
| `GET` | `/up` | Health check (verifies DB connectivity) |

### Example Responses

**`GET /v1/apps`**
```json
{
  "apps": [
    {
      "id": 1,
      "name": "Picnic Basket",
      "tagline": "The best way to fill up your picnic basket!",
      "image_url": "https://picsum.photos/seed/picnic-basket/200"
    }
  ],
  "meta": {
    "page": 1,
    "per_page": 20,
    "total": 8
  }
}
```

**`GET /v1/apps/1`**
```json
{
  "id": 1,
  "name": "Picnic Basket",
  "tagline": "The best way to fill up your picnic basket!",
  "image_url": "https://picsum.photos/seed/picnic-basket/200"
}
```

**`GET /v1/apps/999` (not found)**
```json
{ "error": "App not found" }
```

### Pagination

The list endpoint returns paginated results by default:

- `page` — page number (default: 1, minimum: 1)
- `per_page` — results per page (default: 20, maximum: 100)

The `meta` object in the response includes `page`, `per_page`, and `total` so clients can render pagination controls.

## Requirements

- Ruby 3.3.6
- Bundler

## Getting Started

```bash
# Install dependencies
bundle install

# Set up the database
bin/rails db:create db:migrate db:seed

# Start the server
bin/rails server
```

The API will be available at `http://localhost:3000`.

## Running Tests

```bash
bundle exec rspec
```

32 examples covering request specs for all endpoints (pagination, search, input validation, error handling, health check) and model specs for validations and the search scope. Brakeman and RuboCop pass with zero warnings.

## Project Structure

```
app/
  controllers/
    application_controller.rb      # Global error handling, catch-all 404
    health_controller.rb           # GET /up — DB connectivity check
    v1/
      apps_controller.rb           # GET /v1/apps, GET /v1/apps/:id
  models/
    app.rb                         # Validations, search scope
  serializers/
    app_serializer.rb              # Explicit API response contract (Blueprinter)
db/
  migrate/                         # Schema migrations
  seeds.rb                         # Sample app data
spec/
  models/app_spec.rb               # Model and search specs
  requests/apps_spec.rb            # API endpoint specs
  requests/health_spec.rb          # Health check specs
  factories/apps.rb                # FactoryBot factory
```

## Key Dependencies

| Gem | Purpose |
|-----|---------|
| `blueprinter` | Serializer — explicit API response contract |
| `rspec-rails` | Test framework |
| `factory_bot_rails` | Test data factories |
| `shoulda-matchers` | Concise validation matchers |

## Notes

See [NOTES.md](../NOTES.md) for a full account of architectural decisions, trade-offs, and what would be added with more time.
