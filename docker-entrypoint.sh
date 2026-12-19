#!/bin/sh
# Kutt startup for Portainer Git stacks and Docker Compose.
# Keep the JWT signing secret in a persistent SQLite data volume.
set -eu

secret_file="/var/lib/kutt/jwt_secret"

if [ ! -s "$secret_file" ]; then
  umask 077
  if [ -n "${JWT_SECRET:-}" ]; then
    printf '%s' "$JWT_SECRET" > "$secret_file"
  else
    od -An -tx1 -N32 /dev/urandom | tr -d '[:space:]' > "$secret_file"
  fi
  echo "Initialized persistent JWT secret."
fi

# JWT_SECRET_FILE is read by server/env.js at startup.
# The data volume persists across container restarts and upgrades.
npm run migrate
exec npm start
