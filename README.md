# App List API

A Rails API that vends a list of apps in JSON format, designed to be consumed by browser-based and iOS clients. Built as part of a take-home engineering exercise.

## Endpoints

| Method | Path | Description |
|--------|------|-------------|
| `GET` | `/apps` | List all apps |
| `GET` | `/apps?q=search` | Search apps by name or tagline |
| `GET` | `/apps/:id` | Fetch a single app |
| `GET` | `/up` | Health check |

### Example Responses

**`GET /apps`**
```json
[
  {
    "id": 1,
    "name": "Picnic Basket",
    "tagline": "The best way to fill up your picnic basket!",
    "image_url": "https://picsum.photos/seed/picnic-basket/200"
  }
]
```

**`GET /apps/999` (not found)**
```json
{ "error": "App not found" }
```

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

The test suite covers request specs for all endpoints (including search and error cases) and model specs for validations and the search scope.

## Project Structure

```
app/
  controllers/
    application_controller.rb   # Global error handling
    apps_controller.rb          # GET /apps, GET /apps/:id
  models/
    app.rb                      # Validations, search scope
  serializers/
    app_serializer.rb           # Explicit API response contract (Blueprinter)
db/
  migrate/                      # Schema migrations
  seeds.rb                      # Sample app data
spec/
  models/app_spec.rb            # Model and search specs
  requests/apps_spec.rb         # API endpoint specs
  factories/apps.rb             # FactoryBot factory
```

## Key Dependencies

| Gem | Purpose |
|-----|---------|
| `blueprinter` | Serializer — explicit API response contract |
| `rack-cors` | CORS support for browser and iOS clients |
| `rspec-rails` | Test framework |
| `factory_bot_rails` | Test data factories |
| `shoulda-matchers` | Concise validation matchers |

## Notes

See [NOTES.md](../NOTES.md) for a full account of architectural decisions, trade-offs, and what would be added with more time.
