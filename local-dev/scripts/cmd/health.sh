#!/usr/bin/env bash
# health — live table of container health. Checks one container per second,
# cycling through the list until Ctrl-C. Bash 3.2 compatible.
set -euo pipefail
source "$__SLUG_UPPER___HOME/lib/resolve-dir.sh"
source "$__SLUG_UPPER___SCRIPT_DIR/lib/env.sh"
source "$__SLUG_UPPER___SCRIPT_DIR/lib/compose.sh"

ONCE=0
TARGETS=()
for arg in "$@"; do
  case "$arg" in
    --once|-1) ONCE=1 ;;
    all) ;; # same as no arguments
    *) TARGETS+=("$(resolve_alias "$arg")") ;;
  esac
done

___SLUG___check_docker

if [ "${#TARGETS[@]}" -eq 0 ]; then
  for name in $(list_containers); do TARGETS+=("$name"); done
else
  for name in "${TARGETS[@]}"; do
    resolve_container "$name" >/dev/null || exit 1
  done
fi

COUNT=${#TARGETS[@]}
[ "$COUNT" -gt 0 ] || { echo "No containers found." >&2; exit 1; }

# healthy   = running and (no healthcheck or healthcheck passing)
# unhealthy = running but healthcheck failing or still starting
# down      = not running / does not exist
_status_of() {
  local info state health
  info=$(docker inspect --format '{{.State.Status}} {{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' "$1" 2>/dev/null) || { echo down; return; }
  state="${info%% *}"; health="${info##* }"
  if [ "$state" != "running" ]; then echo down
  elif [ "$health" = "none" ] || [ "$health" = "healthy" ]; then echo healthy
  else echo unhealthy
  fi
}

_row() { # name status [spinner-frame]
  local color reset=$'\033[0m' symbol
  case "$2" in
    healthy)   color=$'\033[32m'; symbol="●" ;;
    unhealthy) color=$'\033[33m'; symbol="●" ;;
    down)      color=$'\033[31m'; symbol="●" ;;
    *)         color=$'\033[90m'; symbol="○" ;;
  esac
  if [ -n "${3:-}" ]; then color=$'\033[36m'; symbol="$3"; fi
  printf "  %s%s %-10s%s  %s" "$color" "$symbol" "$2" "$reset" "$1"
}

if [ "$ONCE" -eq 1 ] || [ ! -t 1 ]; then
  overall=0
  for name in "${TARGETS[@]}"; do
    s=$(_status_of "$name")
    _row "$name" "$s"; echo
    [ "$s" = "healthy" ] || overall=1
  done
  exit $overall
fi

trap 'printf "\033[?25h\n"; exit 0' INT TERM
printf "\033[?25l"
printf "__SLUG__ health — Ctrl-C to exit\n\n"
for name in "${TARGETS[@]}"; do _row "$name" "checking"; printf "\n"; done

FRAMES=(⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏)
STATUSES=()
for name in "${TARGETS[@]}"; do STATUSES+=("checking"); done

_draw() { # index, status, [spinner-frame]
  local up=$((COUNT - $1))
  printf "\033[%dA\r\033[2K" "$up"
  _row "${TARGETS[$1]}" "$2" "${3:-}"
  printf "\033[%dB\r" "$up"
}

i=0
while true; do
  name="${TARGETS[$i]}"
  # spin on the row about to be checked for ~1s, then replace it with the result
  for f in 0 1 2 3 4 5 6 7 8 9; do
    _draw "$i" "${STATUSES[$i]}" "${FRAMES[$f]}"
    sleep 0.1
  done
  s=$(_status_of "$name")
  STATUSES[$i]="$s"
  _draw "$i" "$s"
  i=$(( (i + 1) % COUNT ))
done
