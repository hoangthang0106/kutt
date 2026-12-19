#!/usr/bin/env bash
# Install Kutt on the Ubuntu Docker host. Run with: bash install.sh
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

if [[ ! -f .env ]]; then
  umask 077
  if command -v openssl >/dev/null 2>&1; then
    secret="$(openssl rand -hex 32)"
  else
    secret="$(od -An -tx1 -N32 /dev/urandom | tr -d '[:space:]')"
  fi
  printf 'JWT_SECRET=%s\nKUTT_DOMAIN=192.168.20.194:18900\n' "$secret" > .env
  echo "Created private .env with a random JWT secret."
elif ! grep -q '^JWT_SECRET=.' .env; then
  echo "ERROR: .env exists, but JWT_SECRET is empty or missing."
  exit 1
fi

if command -v ss >/dev/null 2>&1 && ! docker ps --format '{{.Names}}' | grep -qx 'kutt'; then
  if ss -H -ltn 'sport = :18900' | grep -q .; then
    echo "ERROR: Port 18900 is already listening. Installation stopped."
    exit 1
  fi
fi

docker compose config --quiet
docker compose up -d --build

echo
docker compose ps
echo
echo "Kutt address: http://192.168.20.194:18900"
echo "First access: create the administrator account."
echo "Check logs: docker compose logs --tail=80 server"
