#!/usr/bin/env bash
set -euo pipefail
source "$__SLUG_UPPER___HOME/lib/resolve-dir.sh"
source "$__SLUG_UPPER___SCRIPT_DIR/lib/env.sh"
source "$__SLUG_UPPER___SCRIPT_DIR/lib/compose.sh"

usage() {
  cat <<'USAGE'
Usage: __SLUG__ logs <container> [--tail <n>] [--no-follow]

  <container>   a local Docker container (or alias); follows its logs
  --tail <n>    lines of history to start from (default: all)
  --no-follow   print and exit instead of streaming
USAGE
}

TARGET=""; TAIL=all; FOLLOW=1
while [ $# -gt 0 ]; do
  case "$1" in
    --tail)
      [ $# -ge 2 ] || { echo "Error: --tail needs a number" >&2; exit 1; }
      TAIL="$2"; shift
      case "$TAIL" in ''|*[!0-9]*) echo "Error: --tail must be a number" >&2; exit 1 ;; esac ;;
    --no-follow) FOLLOW=0 ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "Error: unknown option $1" >&2; usage >&2; exit 1 ;;
    *) [ -z "$TARGET" ] || { echo "Error: only one target allowed" >&2; exit 1; }; TARGET="$1" ;;
  esac
  shift
done
[ -n "$TARGET" ] || { usage >&2; exit 1; }
TARGET=$(resolve_alias "$TARGET")

___SLUG___check_docker
resolve_container "$TARGET" >/dev/null || exit 1
follow=(); [ "$FOLLOW" = 1 ] && follow=(-f)
exec docker logs --tail "$TAIL" ${follow[@]+"${follow[@]}"} "$TARGET"
