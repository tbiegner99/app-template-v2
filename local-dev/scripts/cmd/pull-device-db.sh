#!/usr/bin/env bash
set -eo pipefail
source "$__SLUG_UPPER___HOME/lib/resolve-dir.sh"
source "$__SLUG_UPPER___SCRIPT_DIR/lib/env.sh"

ANDROID_PACKAGE="com.mineSafe.mobile"
IOS_BUNDLE_ID="com.mineSafe.mobile"
DB_NAME="app.db"
OUTPUT_FILE="$PWD/__SLUG__-$(date +%Y%m%d-%H%M%S).db"
OPEN_AFTER=false
ADB_SERIAL=""
IOS_DEVICE=""
IOS=false
LIST_ONLY=false

usage() {
  cat <<EOF
Usage: __SLUG__ pull-device-db [options]

Options:
  -ios         Pull from iOS device/simulator (default: Android)
  -o           Open the database file after pulling
  -s <id>      Device serial (Android) or UDID/name (iOS)
  -l           List every *.db file on the device instead of pulling one
  -h           Show this help

Examples:
  __SLUG__ pddb
  __SLUG__ pddb -ios -o
  __SLUG__ pddb -ios -s "Thomas's iPad" -o
  __SLUG__ pddb -s emulator-5554 -o
EOF
}

# Pre-scan for -ios before getopts (getopts doesn't handle multi-char flags)
args=()
for arg in "$@"; do
  if [ "$arg" = "-ios" ]; then
    IOS=true
  else
    args+=("$arg")
  fi
done
set -- "${args[@]+"${args[@]}"}"

while getopts "os:lh" opt; do
  case "$opt" in
    o) OPEN_AFTER=true ;;
    s) ADB_SERIAL="$OPTARG"; IOS_DEVICE="$OPTARG" ;;
    l) LIST_ONLY=true ;;
    h) usage; exit 0 ;;
    *) usage; exit 1 ;;
  esac
done

_pull_ios() {
  # Prefer booted simulator (faster, no trust prompt)
  if xcrun simctl list devices 2>/dev/null | grep -q "Booted"; then
    echo "Pulling from booted iOS simulator..."
    local container
    container="$(xcrun simctl get_app_container booted "$IOS_BUNDLE_ID" data 2>/dev/null)" \
      || { echo "Error: app '$IOS_BUNDLE_ID' not found on booted simulator." >&2; exit 1; }
    local db_path
    db_path="$(find "$container" -name "$DB_NAME" 2>/dev/null | head -1)"
    [ -n "$db_path" ] || { echo "Error: $DB_NAME not found in simulator container." >&2; exit 1; }
    cp "$db_path" "$OUTPUT_FILE"
    return
  fi

  # Real device via devicectl (Xcode 15+)
  local device_list
  device_list="$(xcrun devicectl list devices 2>/dev/null)"

  local udid=""
  if [ -n "$IOS_DEVICE" ]; then
    if echo "$IOS_DEVICE" | grep -qE '^[0-9A-F]{8}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{12}$'; then
      udid="$IOS_DEVICE"
    else
      udid="$(echo "$device_list" | grep -F "$IOS_DEVICE" | grep -Eo '[0-9A-F]{8}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{12}' | head -1 || true)"
      [ -n "$udid" ] || { echo "Error: no device found matching '$IOS_DEVICE'." >&2; exit 1; }
    fi
  else
    udid="$(echo "$device_list" | grep -Eo '[0-9A-F]{8}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{12}' | head -1 || true)"
  fi

  [ -n "$udid" ] || { echo "Error: no iOS device found. Connect a device or boot a simulator." >&2; exit 1; }

  local device_label=""
  device_label="$(echo "$device_list" | grep "$udid" | sed 's/  */ /g' | cut -d' ' -f1-2 | xargs || true)"
  echo "Pulling from iOS device: ${device_label:-$udid}..."

  local tmp_dir
  tmp_dir="$(mktemp -d)"
  trap 'rm -rf "$tmp_dir"' EXIT

  xcrun devicectl device copy from \
    --device "$udid" \
    --domain-type appDataContainer \
    --domain-identifier "$IOS_BUNDLE_ID" \
    --source "." \
    --destination "$tmp_dir" \
    || { echo "Error: could not copy app container. Is the app installed?" >&2; exit 1; }

  local db_path=""
  db_path="$(find "$tmp_dir" -name "$DB_NAME" 2>/dev/null | head -1 || true)"
  [ -n "$db_path" ] || { echo "Error: $DB_NAME not found in app container." >&2; exit 1; }
  cp "$db_path" "$OUTPUT_FILE"
}

_pull_android() {
  if ! command -v adb >/dev/null 2>&1; then
    echo "Error: adb not found. Ensure Android SDK platform-tools is in PATH." >&2
    exit 1
  fi

  local adb_args=()
  [ -n "$ADB_SERIAL" ] && adb_args+=(-s "$ADB_SERIAL")

  adb "${adb_args[@]+"${adb_args[@]}"}" devices 2>/dev/null | grep -q "device$" \
    || { echo "Error: no Android device connected." >&2; exit 1; }

  echo "Pulling from Android device..."
  local device_path="/data/data/$ANDROID_PACKAGE/databases/$DB_NAME"

  # Stream straight off the device rather than staging under /sdcard: on API
  # 29+ scoped storage means run-as often cannot write there.
  adb "${adb_args[@]+"${adb_args[@]}"}" exec-out run-as "$ANDROID_PACKAGE" cat "$device_path" > "$OUTPUT_FILE" \
    || { echo "Error: could not access app database. Is the app installed and debuggable?" >&2; rm -f "$OUTPUT_FILE"; exit 1; }

  # exec-out can exit 0 even when run-as failed, leaving its message (or
  # nothing) in the file, so check it really is a SQLite database.
  if [ "$(head -c 15 "$OUTPUT_FILE")" != "SQLite format 3" ]; then
    echo "Error: did not get a database — does '$DB_NAME' exist on the device? Is the app installed and debuggable?" >&2
    rm -f "$OUTPUT_FILE"
    exit 1
  fi
}

_list_ios() {
  local dir
  if xcrun simctl list devices 2>/dev/null | grep -q "Booted"; then
    dir="$(xcrun simctl get_app_container booted "$IOS_BUNDLE_ID" data 2>/dev/null)" \
      || { echo "Error: app '$IOS_BUNDLE_ID' not found on booted simulator." >&2; exit 1; }
  else
    local udid="$IOS_DEVICE"
    if ! echo "$udid" | grep -qE '^[0-9A-F]{8}-([0-9A-F]{4}-){3}[0-9A-F]{12}$'; then
      udid="$(xcrun devicectl list devices 2>/dev/null | grep -F "${IOS_DEVICE:-}" \
        | grep -Eo '[0-9A-F]{8}-([0-9A-F]{4}-){3}[0-9A-F]{12}' | head -1 || true)"
    fi
    [ -n "$udid" ] || { echo "Error: no iOS device found. Connect a device or boot a simulator." >&2; exit 1; }
    dir="$(mktemp -d)"
    trap "rm -rf '$dir'" EXIT
    xcrun devicectl device copy from --device "$udid" --domain-type appDataContainer \
      --domain-identifier "$IOS_BUNDLE_ID" --source "." --destination "$dir" \
      || { echo "Error: could not copy app container. Is the app installed?" >&2; exit 1; }
  fi
  find "$dir" -name "*.db" 2>/dev/null | sed 's|.*/||' | sort
}

_list_android() {
  command -v adb >/dev/null 2>&1 \
    || { echo "Error: adb not found. Ensure Android SDK platform-tools is in PATH." >&2; exit 1; }
  local adb_args=()
  [ -n "$ADB_SERIAL" ] && adb_args+=(-s "$ADB_SERIAL")
  local listing
  listing="$(adb "${adb_args[@]+"${adb_args[@]}"}" shell "run-as $ANDROID_PACKAGE ls /data/data/$ANDROID_PACKAGE/databases/" 2>/dev/null | tr -d '\r')" \
    || { echo "Error: could not list app databases. Is the app installed and debuggable?" >&2; exit 1; }
  printf '%s\n' "$listing" | grep -E '\.db$' | sort || echo "(none found)"
}

if $LIST_ONLY; then
  if $IOS; then _list_ios; else _list_android; fi
  exit 0
fi

if $IOS; then
  _pull_ios
else
  _pull_android
fi

echo "Saved to: $OUTPUT_FILE"
$OPEN_AFTER && open "$OUTPUT_FILE" || true
