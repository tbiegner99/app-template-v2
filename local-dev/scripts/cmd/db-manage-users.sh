#!/usr/bin/env bash
# db-manage-users.sh — creates/rotates a per-service Postgres role and
# grants it the table privileges that service needs (and nothing more), so
# a compromised mobile-facing service cannot reach admin-only tables.
#
# Local dev: connects with the superuser creds from .env and executes the
# CREATE ROLE / GRANT statements directly, then prints the generated
# password to the console — the role only exists in the throwaway local
# database, so this is fine to run interactively.
#
# --prod: never opens a connection. Just prints the exact SQL (with a
# freshly generated password) so a human runs it by hand against the real
# database via whatever secure channel that environment requires. This
# keeps real credentials out of shell history, scripts and git — never
# hardcode a role password in a committed migration.
#
# --out <file>: with --prod, write the SQL to <file> instead of stdout. The SQL
# sets the role password, so the file is a secret: it is created mode 600.
# Delete it once it has been run.
#
# --all: does the above for every service in turn.
#
# Adding a service: add a flag in the option loop, a menu entry, the --all list, and a
# GRANTS branch below. Keep each branch to the tables that service touches;
# when a new migration adds a table, add the grant for the service that owns
# it and re-run this command.
set -euo pipefail
source "$__SLUG_UPPER___HOME/lib/resolve-dir.sh"
source "$__SLUG_UPPER___SCRIPT_DIR/lib/env.sh"
source "$__SLUG_UPPER___SCRIPT_DIR/lib/compose.sh"

SERVICE=""
ROLE=""
PROD=false
ALL=false
OUT=""

while [ $# -gt 0 ]; do
  case "$1" in
    --admin)         SERVICE="admin" ;;
    --mobile)        SERVICE="mobile" ;;
    --notifications) SERVICE="notifications" ;;
    --prod)          PROD=true ;;
    --user)          shift; ROLE="${1:-}" ;;
    --all)           ALL=true ;;
    --out)           shift; OUT="${1:-}"; [ -n "$OUT" ] || { echo "Error: --out needs a file path" >&2; exit 1; } ;;
    *) echo "Error: unknown option '$1'" >&2; exit 1 ;;
  esac
  shift
done

if [ -n "$OUT" ] && [ "$PROD" != true ]; then
  echo "Error: --out only applies with --prod (without it the SQL is run, not printed)" >&2
  exit 1
fi

# --all: run this script once per service (each gets its own role and password).
if [ "$ALL" = true ]; then
  if [ -n "$SERVICE" ] || [ -n "$ROLE" ]; then
    echo "Error: --all cannot be combined with a service flag or --user" >&2
    exit 1
  fi
  _args=()
  [ "$PROD" = true ] && _args+=(--prod)
  if [ -n "$OUT" ]; then
    ( umask 077; : > "$OUT" )   # start empty and owner-only; each run appends
    _args+=(--out "$OUT")
  fi
  for _svc in mobile admin notifications; do
    echo ""
    echo "=================== $_svc ==================="
    __SLUG_UPPER___DBMU_APPEND=1 bash "${BASH_SOURCE[0]}" "--$_svc" --user "__SLUG___${_svc}_svc" ${_args[@]+"${_args[@]}"}
  done
  exit 0
fi

if [ -z "$SERVICE" ]; then
  echo "Which service is this role for?"
  echo "  1) admin"
  echo "  2) mobile"
  echo "  3) notifications"
  read -rp "Select [1/2/3]: " _choice
  case "$_choice" in
    1|admin)         SERVICE="admin" ;;
    2|mobile)        SERVICE="mobile" ;;
    3|notifications) SERVICE="notifications" ;;
    *) echo "Error: invalid selection '$_choice'" >&2; exit 1 ;;
  esac
fi

DEFAULT_ROLE="__SLUG___${SERVICE//-/_}_svc"
if [ -z "$ROLE" ]; then
  read -rp "Role name [$DEFAULT_ROLE]: " ROLE
  ROLE="${ROLE:-$DEFAULT_ROLE}"
fi

# 32 random alphanumeric chars — avoids quoting hazards in the generated
# SQL and in whatever shell/config the printed password gets pasted into.
# `|| true` guards against SIGPIPE: `head -c` closes the pipe once it has
# enough bytes, so `tr` (still writing into /dev/urandom's endless stream)
# gets killed and returns non-zero — with `pipefail` set that would abort
# the whole script even though the substitution itself succeeded.
PASSWORD=$( (LC_ALL=C tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 32) || true )

if [ "$SERVICE" = "admin" ]; then
  # Admin manages users; it only reads what it needs for dashboards and
  # log views. Add admin-owned tables (admins, roles, config) here.
  GRANTS=$(cat <<SQL
GRANT SELECT, INSERT, UPDATE, DELETE ON users TO $ROLE;
GRANT SELECT ON device_tokens, notification_logs TO $ROLE;
SQL
)
elif [ "$SERVICE" = "notifications" ]; then
  # The notification service owns notification_logs (read/write), reads
  # device_tokens, and may DELETE a token the push provider reported
  # unregistered. Token registration stays with the mobile service.
  GRANTS=$(cat <<SQL
GRANT SELECT, INSERT, UPDATE ON notification_logs TO $ROLE;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO $ROLE;
GRANT SELECT, DELETE ON device_tokens TO $ROLE;
SQL
)
else
  # The mobile service owns the application tables, so it gets the whole
  # schema; the REVOKEs below take back what belongs to other services.
  # Listing tables by name goes stale as features add them (sign-in fails
  # with "permission denied for table users"); a table created after this
  # ran is picked up by re-running the command.
  GRANTS=$(cat <<SQL
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO $ROLE;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO $ROLE;
-- Delivery logging belongs to the notification service.
REVOKE ALL ON notification_logs FROM $ROLE;
-- The Liquibase bookkeeping tables do not belong to this service.
REVOKE ALL ON databasechangelog, databasechangeloglock FROM $ROLE;
-- Add REVOKEs for admin-only tables here as they are introduced.
SQL
)
fi

SQL_STATEMENTS=$(cat <<SQL
DO \$\$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = '$ROLE') THEN
        CREATE ROLE $ROLE LOGIN;
    END IF;
END
\$\$;

ALTER ROLE $ROLE WITH PASSWORD '$PASSWORD';

$GRANTS
SQL
)

if [ "$PROD" = true ]; then
  if [ -n "$OUT" ]; then
    # Appended when --all is driving. Owner-only before anything is written.
    [ "${__SLUG_UPPER___DBMU_APPEND:-}" = 1 ] || ( umask 077; : > "$OUT" )
    chmod 600 "$OUT"
    {
      echo "-- Role: $ROLE (service: $SERVICE). Run against the target database."
      echo ""
      echo "$SQL_STATEMENTS"
      echo ""
    } >> "$OUT"
    echo "SQL for $ROLE written to $OUT"
    echo "Generated password for $ROLE (store it in your secrets manager, not in a file): $PASSWORD"
    exit 0
  fi
  echo ""
  echo "-- Run the following against the target database (role: $ROLE):"
  echo ""
  echo "$SQL_STATEMENTS"
  echo ""
  echo "Generated password (store it in your secrets manager, not in a file): $PASSWORD"
  exit 0
fi

___SLUG___check_docker
_pg=$(resolve_alias postgres)
docker inspect --format '{{.State.Status}}' "$_pg" 2>/dev/null | grep -q "running" \
  || { echo "postgres container is not running — run: __SLUG__ start $_pg" >&2; exit 1; }

echo "Applying role/grants for $ROLE against $DB_NAME..."
PGPASSWORD="$DB_PASS" psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" \
  -v ON_ERROR_STOP=1 -c "$SQL_STATEMENTS"

echo ""
echo "Role '$ROLE' ready. Password: $PASSWORD"
echo "Set this as DB_PASS in the corresponding service's .env."
