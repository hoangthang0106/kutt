#!/usr/bin/env bash
# Deploy from fork without manual JWT creation. Run on the Ubuntu Docker host.
set -Eeuo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

if ! command -v docker >/dev/null 2>&1; then
  echo "ERROR: Docker is not installed."
  exit 1
fi
if ! docker compose version >/dev/null 2>&1; then
  echo "ERROR: Docker Compose v2 is required."
  exit 1
fi
if ! docker info >/dev/null 2>&1; then
  echo "ERROR: Docker daemon is unavailable or this user lacks Docker access."
  exit 1
fi

if command -v ss >/dev/null 2>&1 && ! docker ps --format '{{.Names}}' | grep -qx 'kutt'; then
  if ss -H -ltn 'sport = :18900' | grep -q .; then
    echo "ERROR: Port 18900 is already listening. Installation stopped."
    exit 1
  fi
fi

# The container initializes its JWT secret once in the named data volume.
# Optional settings: KUTT_SITE_NAME, KUTT_DOMAIN, KUTT_FORCE_HTTP in .env
docker compose config --quiet
docker compose up -d --build

echo
docker compose ps
echo
echo "Kutt address (LAN default): http://192.168.20.194:18900"
echo "First access: create the administrator account."
echo "Check logs: docker compose logs --tail=80 server"
