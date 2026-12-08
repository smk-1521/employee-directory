#!/bin/sh
# Runs on every container start. The SQLite file lives inside the container,
# so each start (deploy or wake-up) creates a fresh database and seeds it.
# The seeder uses dates relative to today, so the 5-year boundary cases in
# SPEC.md stay correct whenever it runs.
set -e

[ -f .env ] || cp .env.example .env
php artisan key:generate --force
touch database/database.sqlite
php artisan migrate --force --seed

exec php artisan serve --host=0.0.0.0 --port="${PORT:-8000}"
