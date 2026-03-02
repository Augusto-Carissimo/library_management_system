#!/bin/bash
set -e

echo "Environment: $RAILS_ENV"

until PGPASSWORD=$POSTGRES_PASSWORD psql -h "$POSTGRES_HOST" -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c '\q'; do
  >&2 echo "Postgres is unavailable - sleeping"
  sleep 1
done

>&2 echo "Postgres is up - continuing"

if ! bundle check &>/dev/null; then
  >&2 echo "Installing missing gems..."
  bundle install
fi

if [ -f tmp/pids/server.pid ]; then
  rm tmp/pids/server.pid
fi

bundle exec rake db:create db:migrate db:seed
RAILS_ENV=test bundle exec rake db:create db:migrate

exec "$@"
