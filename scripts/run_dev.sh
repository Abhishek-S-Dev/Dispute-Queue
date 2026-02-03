#!/usr/bin/env bash
# Run the app locally. Set DATABASE_URL if your Postgres requires a password.
# Example: export DATABASE_URL="postgresql://postgres:YOUR_PASSWORD@localhost/dispute_queue_development"

set -e
cd "$(dirname "$0")/.."

if [ -z "$DATABASE_URL" ]; then
  echo "Tip: If DB connection fails, set DATABASE_URL (e.g. postgresql://user:pass@localhost/dispute_queue_development)"
fi

bin/rails db:prepare
bin/rails users:seed 2>/dev/null || true
bin/rails charges:seed 2>/dev/null || true

echo "Starting Rails on http://localhost:3000 (start Sidekiq in another terminal: bundle exec sidekiq)"
exec bin/rails server -b 0.0.0.0 -p 3000
