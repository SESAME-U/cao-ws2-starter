#!/usr/bin/env bash
# Workshop 2: ask the load balancer which instance answers, twice a second.
# Leave it running in a terminal while you delete an instance or roll out a
# new image: every line should keep answering. Ctrl+C to stop.
set -uo pipefail
cd "$(dirname "$0")/.."

url=$(terraform -chdir=infra output -raw whoami_url 2>/dev/null) || {
  echo "No whoami_url output yet: run make apply first." >&2; exit 1; }

echo "Asking $url every 0.5 s. Ctrl+C to stop."
while true; do
  answer=$(curl -s --max-time 2 "$url" || true)
  printf '%s  %s\n' "$(date +%T)" "${answer:-NO ANSWER}"
  sleep 0.5
done
