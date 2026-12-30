#!/usr/bin/env bash
set -euo pipefail
source "$__SLUG_UPPER___HOME/lib/resolve-dir.sh"
source "$__SLUG_UPPER___SCRIPT_DIR/lib/env.sh"
source "$__SLUG_UPPER___SCRIPT_DIR/lib/compose.sh"

TARGET="${1:-}"
if [ -z "$TARGET" ] || [ $# -lt 2 ]; then
  echo "Usage: __SLUG__ exec <container> <command> [args...]" >&2; exit 1
fi
shift
TARGET=$(resolve_alias "$TARGET")

___SLUG___check_docker
resolve_container "$TARGET" >/dev/null || exit 1
# Allocate a TTY only when stdin is a terminal so piping still works
if [ -t 0 ] && [ -t 1 ]; then
  exec docker exec -it "$TARGET" "$@"
else
  exec docker exec -i "$TARGET" "$@"
fi
