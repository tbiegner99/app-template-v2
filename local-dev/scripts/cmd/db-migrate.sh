#!/usr/bin/env bash
set -euo pipefail
source "$__SLUG_UPPER___HOME/lib/resolve-dir.sh"
source "$__SLUG_UPPER___SCRIPT_DIR/lib/env.sh"
source "$__SLUG_UPPER___SCRIPT_DIR/lib/compose.sh"
source "$__SLUG_UPPER___SCRIPT_DIR/lib/liquibase.sh"

___SLUG___check_docker

_pg=$(resolve_alias postgres)
docker inspect --format '{{.State.Status}}' "$_pg" 2>/dev/null | grep -q "running" \
  || { echo "postgres container is not running — run: __SLUG__ start $_pg" >&2; exit 1; }

echo "Running Liquibase migrations..."
___SLUG___run_liquibase_update

echo "Migrations complete."
