#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
log_file=$(mktemp)
port=${DOTNETIONS_SMOKE_PORT:-5088}

dotnet src/Dotnetions.Api/bin/Release/net10.0/Dotnetions.Api.dll \
  --urls "http://127.0.0.1:$port" >"$log_file" 2>&1 &
api_pid=$!
cleanup() {
  kill "$api_pid" 2>/dev/null || true
  wait "$api_pid" 2>/dev/null || true
  rm -f "$log_file"
}
trap cleanup EXIT

for ((attempt = 0; attempt < 30; attempt++)); do
  if ! kill -0 "$api_pid" 2>/dev/null; then
    break
  fi
  if grep -Fq "Now listening on: http://127.0.0.1:$port" "$log_file"; then
    response=$(curl --fail --silent --show-error "http://127.0.0.1:$port/health")
    if [[ "$response" == '{"status":"ok"}' ]]; then
      printf '%s\n' "$response"
      exit 0
    fi
    printf 'Respuesta inesperada: %s\n' "$response" >&2
    exit 1
  fi
  sleep 1
done

cat "$log_file" >&2
exit 1
