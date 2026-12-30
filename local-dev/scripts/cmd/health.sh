#!/usr/bin/env bash
# health — live table of container health. Checks one container per second,
# cycling through the list until Ctrl-C. Bash 3.2 compatible.
set -euo pipefail
source "$__SLUG_UPPER___HOME/lib/resolve-dir.sh"
source "$__SLUG_UPPER___SCRIPT_DIR/lib/env.sh"
source "$__SLUG_UPPER___SCRIPT_DIR/lib/compose.sh"

_health_usage() {
  cat <<'USAGE'
Usage: __SLUG__ health [options] [target ...|all]

Options:
  -e, --env <name>  Environment to check (default: local, or $__SLUG_UPPER___HEALTH_ENV)
      --staging     Shorthand for --env staging
  -1, --once        Single pass, exit 1 if anything is not healthy
  -h, --help        Show this help

local       checks the Docker containers (optionally limited to the names given).
<name>      probes a deployed environment over HTTP (no Docker needed). Targets are
            "api" and "web", with URLs taken from local-dev/.env, for example:
              __SLUG_UPPER___STAGING_API_URL=https://api.staging.example.com/api/__SLUG__/health
              __SLUG_UPPER___STAGING_WEB_URL=https://staging.example.com/
USAGE
}

ONCE=0
ENVIRONMENT="${__SLUG_UPPER___HEALTH_ENV:-local}"
TARGETS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --once|-1) ONCE=1 ;;
    --staging) ENVIRONMENT=staging ;;
    --env|-e)  shift; ENVIRONMENT="${1:-}"; [ $# -gt 0 ] || break ;;
    --env=*)   ENVIRONMENT="${1#--env=}" ;;
    -h|--help) _health_usage; exit 0 ;;
    all) ;; # same as no arguments
    -*) echo "Error: unknown option '$1'" >&2; _health_usage >&2; exit 1 ;;
    *) TARGETS+=("$1") ;;
  esac
  shift
done

case "$ENVIRONMENT" in
  ''|*[!A-Za-z0-9_]*) echo "Error: invalid environment name '$ENVIRONMENT'" >&2; exit 1 ;;
esac
ENV_KEY="$(printf '%s' "$ENVIRONMENT" | tr '[:lower:]' '[:upper:]')"

_remote_url_of() { # target -> URL, empty if not configured
  local var
  case "$1" in
    api) var="__SLUG_UPPER___${ENV_KEY}_API_URL" ;;
    web) var="__SLUG_UPPER___${ENV_KEY}_WEB_URL" ;;
    *) return 0 ;;
  esac
  printf '%s' "${!var:-}"
}

if [ "$ENVIRONMENT" != "local" ]; then
  if [ "${#TARGETS[@]}" -eq 0 ]; then
    for name in api web; do
      if [ -n "$(_remote_url_of "$name")" ]; then TARGETS+=("$name"); fi
    done
    [ "${#TARGETS[@]}" -gt 0 ] || { echo "Error: no URLs for '$ENVIRONMENT'. Set __SLUG_UPPER___${ENV_KEY}_API_URL / _WEB_URL in local-dev/.env" >&2; exit 1; }
  else
    for name in "${TARGETS[@]}"; do
      [ -n "$(_remote_url_of "$name")" ] || { echo "Error: unknown or unconfigured $ENVIRONMENT target '$name' (api, web)" >&2; exit 1; }
    done
  fi
else
  ___SLUG___check_docker
  if [ "${#TARGETS[@]}" -eq 0 ]; then
    for name in $(list_containers); do TARGETS+=("$name"); done
  else
    resolved=()
    for name in "${TARGETS[@]}"; do
      alias_name="$(resolve_alias "$name")"
      resolve_container "$alias_name" >/dev/null || exit 1
      resolved+=("$alias_name")
    done
    TARGETS=("${resolved[@]}")
  fi
fi

COUNT=${#TARGETS[@]}
[ "$COUNT" -gt 0 ] || { echo "No containers found." >&2; exit 1; }

# healthy   = running and (no healthcheck or healthcheck passing)
# unhealthy = running but healthcheck failing or still starting
# down      = not running / does not exist
_status_of() {
  if [ "$ENVIRONMENT" != "local" ]; then
    # healthy = 2xx/3xx; unhealthy = server answered with an error; down = no answer
    local code
    code=$(curl -s -o /dev/null -m 5 -w '%{http_code}' "$(_remote_url_of "$1")" 2>/dev/null) || code=000
    case "$code" in
      2??|3??) echo healthy ;;
      000) echo down ;;
      *) echo unhealthy ;;
    esac
    return
  fi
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
printf "__SLUG__ health (%s) — Ctrl-C to exit\n\n" "$ENVIRONMENT"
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
