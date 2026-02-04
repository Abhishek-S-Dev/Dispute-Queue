# Dispute Queue

Rails app for managing payment disputes: receive webhook events, queue them via Sidekiq, and review disputes with evidence and reports.

## Requirements

* **Ruby** 3.4.0 (see `.ruby-version`)
* **PostgreSQL**
* **Bundler**

## Setup

```bash
bundle install
bin/setup
```

Or manually:

```bash
bundle install
bin/rails db:prepare
bin/rails users:seed    # optional: seed users
bin/rails charges:seed  # optional: seed charges for webhook testing
```

If PostgreSQL needs a password, set `DATABASE_URL`:

```bash
export DATABASE_URL="postgresql://user:password@localhost/dispute_queue_development"
```

## Running locally

1. **Rails server** (from project root):

   ```bash
   ./scripts/run_dev.sh
   ```

   Or: `bin/rails db:prepare && bin/rails server -b 0.0.0.0 -p 3000`

2. **Sidekiq** (in another terminal) for webhook processing:

   ```bash
   bundle exec sidekiq
   ```

App: http://localhost:3000

## Testing webhooks

With Rails and Sidekiq running, and after running `rails charges:seed` and `rails users:seed`:

```bash
./scripts/post_dispute_webhook.sh
```

Uses `BASE_URL=http://localhost:3000` by default. Override with:

```bash
BASE_URL=http://your-host:3000 ./scripts/post_dispute_webhook.sh
```

## Main routes

| Path | Description |
|------|-------------|
| `/` | Dispute list (root) |
| `/disputes/:id` | Dispute detail, evidence, transitions |
| `POST /webhooks/disputes` | Incoming dispute webhook (e.g. `dispute.opened`, `dispute.updated`, `dispute.closed`) |
| `/reports/daily_dispute_volume` | Daily dispute volume report |
| `/reports/time_to_decision` | Time-to-decision report |

## Tests

```bash
bundle exec rails test
```

## Deployment

The app is set up for [Kamal](https://kamal-deploy.org) (see `config/deploy.yml` and `.kamal/`). Background jobs run via Sidekiq.
