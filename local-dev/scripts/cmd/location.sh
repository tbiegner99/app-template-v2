#!/usr/bin/env bash
set -eo pipefail
source "$__SLUG_UPPER___HOME/lib/resolve-dir.sh"
source "$__SLUG_UPPER___SCRIPT_DIR/lib/env.sh"

# Simulated location for iOS simulators and Android emulators.
# Neither platform reports its mocked position back through a supported API, so the last position we sent is
# remembered per device in $STATE_DIR; `move` starts from it. With no saved position, an Android emulator is asked
# for the last location its apps received (dumpsys location); an iOS simulator cannot be asked.

STATE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/__SLUG__/location"

usage() {
  cat <<'USAGE'
Usage: __SLUG__ location <subcommand> [options]

Subcommands:
  set <lat> <lon>              Jump to a coordinate, or to a point offset from it
  move <direction> <meters>    Move from the last known location
  show                         Print the last known location

Options:
  -d, --device <id|name>   iOS simulator UDID/name or Android emulator serial.
                           Optional when exactly one simulator/emulator is running.
  -m, --distance <dist>    (set) Offset from the coordinate, in meters (default 0).
                           Suffix m or km, e.g. 250, 250m, 1.5km.
  -b, --direction <dir>    (set) Direction of the offset (default n).
  -s, --speed <speed>      (move) Travel at this speed instead of jumping.
                           A number is m/s; suffix kmh or mph for other units
                           (e.g. 50kmh). Presets: walk (1.4 m/s), run (3),
                           bike (5), drive (14).
  -i, --interval <secs>    (move) Seconds between frames (default 1)
  -h, --help               Show this help

Direction: n, ne, e, se, s, sw, w, nw, or a compass bearing in degrees
(0 = north, 90 = east).

Examples:
  __SLUG__ location set 40.7128 -74.0060
  __SLUG__ location set 40.7128 -74.0060 --distance 250m --direction ne
  __SLUG__ location move north 200
  __SLUG__ location move e 500 --speed walk -d "iPhone 16"
  __SLUG__ location move 45 1000 --speed 60kmh -i 0.5 -d emulator-5554
USAGE
}

die() { echo "Error: $*" >&2; exit 1; }

# --- argument parsing -------------------------------------------------------
SUB="${1:-}"
[ -n "$SUB" ] && shift || true
case "$SUB" in
  -h|--help|help|"") usage; exit 0 ;;
  set|move|show) ;;
  *) usage >&2; die "unknown subcommand '$SUB'" ;;
esac

DEVICE=""
SPEED=""
DISTANCE="0"
DIRECTION="n"
INTERVAL="1"
POS=()
while [ $# -gt 0 ]; do
  case "$1" in
    -d|--device)   [ $# -ge 2 ] || die "$1 needs a value"; DEVICE="$2"; shift 2 ;;
    -s|--speed)    [ $# -ge 2 ] || die "$1 needs a value"; SPEED="$2"; shift 2 ;;
    -m|--distance) [ $# -ge 2 ] || die "$1 needs a value"; DISTANCE="$2"; shift 2 ;;
    -b|--direction) [ $# -ge 2 ] || die "$1 needs a value"; DIRECTION="$2"; shift 2 ;;
    -i|--interval) [ $# -ge 2 ] || die "$1 needs a value"; INTERVAL="$2"; shift 2 ;;
    -h|--help)     usage; exit 0 ;;
    # a leading '-' followed by a digit/dot is a negative number, not a flag
    -[0-9.]*)      POS+=("$1"); shift ;;
    -*)            die "unknown option '$1'" ;;
    *)             POS+=("$1"); shift ;;
  esac
done

is_number() { [[ "$1" =~ ^-?([0-9]+\.?[0-9]*|\.[0-9]+)$ ]]; }

# --- device resolution ------------------------------------------------------
# Sets DEV_KIND (ios|android), DEV_ID, DEV_LABEL.
UUID_RE='[0-9A-F]{8}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{12}'

booted_sims() {   # lines: "<udid>|<name>"
  command -v xcrun >/dev/null 2>&1 || return 0
  xcrun simctl list devices booted 2>/dev/null | while IFS= read -r line; do
    udid="$(echo "$line" | grep -Eo "$UUID_RE" | head -1 || true)"
    [ -n "$udid" ] || continue
    echo "$udid|$(echo "$line" | sed 's/ (.*//' | xargs)"
  done
}

running_emulators() {   # lines: serial
  command -v adb >/dev/null 2>&1 || return 0
  adb devices 2>/dev/null | awk '$1 ~ /^emulator-/ && $2 == "device" {print $1}'
}

resolve_device() {
  local sims emus entry
  sims="$(booted_sims)"
  emus="$(running_emulators)"

  if [ -n "$DEVICE" ]; then
    if printf '%s\n' "$emus" | grep -qx "$DEVICE"; then
      DEV_KIND=android; DEV_ID="$DEVICE"; DEV_LABEL="$DEVICE"; return
    fi
    entry="$(printf '%s\n' "$sims" | grep -iF -- "$DEVICE" || true)"
    if [ -n "$entry" ]; then
      [ "$(printf '%s\n' "$entry" | grep -c .)" -eq 1 ] \
        || die "'$DEVICE' matches more than one booted simulator — use its UDID."
      DEV_KIND=ios; DEV_ID="${entry%%|*}"; DEV_LABEL="${entry#*|}"; return
    fi
    die "no booted simulator or running emulator matches '$DEVICE'. Run: __SLUG__ devices"
  fi

  local count=0
  count=$(( $(printf '%s\n' "$sims" | grep -c . || true) + $(printf '%s\n' "$emus" | grep -c . || true) ))
  [ "$count" -gt 0 ] || die "no booted iOS simulator or running Android emulator found."
  [ "$count" -eq 1 ] || die "multiple devices running — pick one with -d. Run: __SLUG__ devices"
  if [ -n "$sims" ]; then
    DEV_KIND=ios; DEV_ID="${sims%%|*}"; DEV_LABEL="${sims#*|}"
  else
    DEV_KIND=android; DEV_ID="$emus"; DEV_LABEL="$emus"
  fi
}

# --- state ------------------------------------------------------------------
state_file() { echo "$STATE_DIR/$DEV_ID"; }

# Android only: the last position any app received, from the emulator's location service. Prints "<lat> <lon>"
# (gps preferred, then fused, then network), or nothing if the device has none yet. iOS simulators have no way to
# report a position back.
read_android_location() {
  adb -s "$DEV_ID" shell dumpsys location 2>/dev/null | tr -d '\r' \
    | sed -nE 's/.*last location=Location\[(gps|fused|network) (-?[0-9.]+),(-?[0-9.]+) .*/\1 \2 \3/p' \
    | awk '{ rank = ($1 == "gps") ? 1 : ($1 == "fused") ? 2 : 3; if (!best || rank < best) { best = rank; lat = $2; lon = $3 } }
           END { if (best) print lat, lon }'
}

load_state() {   # sets CUR_LAT CUR_LON
  local f; f="$(state_file)"
  if [ ! -f "$f" ] && [ "$DEV_KIND" = android ]; then
    local found; found="$(read_android_location)"
    if [ -n "$found" ]; then
      read -r CUR_LAT CUR_LON <<< "$found"
      save_state "$CUR_LAT" "$CUR_LON"
      echo "[$DEV_LABEL] no saved location; read $CUR_LAT, $CUR_LON from the emulator" >&2
      return
    fi
  fi
  if [ ! -f "$f" ]; then
    if [ "$DEV_KIND" = android ]; then
      die "no known location for $DEV_LABEL and the emulator has none yet — run '__SLUG__ location set <lat> <lon>' first."
    fi
    die "no known location for $DEV_LABEL — an iOS simulator can't report its position, so run '__SLUG__ location set <lat> <lon>' first."
  fi
  read -r CUR_LAT CUR_LON < "$f"
}

save_state() { mkdir -p "$STATE_DIR"; echo "$1 $2" > "$(state_file)"; }

# --- sending ----------------------------------------------------------------
send_location() {   # lat lon
  if [ "$DEV_KIND" = ios ]; then
    xcrun simctl location "$DEV_ID" set "$1,$2" >/dev/null
  else
    # emulator console takes longitude first
    adb -s "$DEV_ID" emu geo fix "$2" "$1" >/dev/null
  fi
  save_state "$1" "$2"
}

# --- subcommands ------------------------------------------------------------
# Prints a distance in meters from "250", "250m" or "1.5km", or exits non-zero on a bad value.
parse_distance() {
  local d="$1" num
  case "$d" in
    *km) num="${d%km}"; is_number "$num" || return 1; awk -v n="$num" 'BEGIN{printf "%.6f", n*1000}' ;;
    *m)  num="${d%m}";  is_number "$num" || return 1; echo "$num" ;;
    *)   is_number "$d" || return 1; echo "$d" ;;
  esac
}

cmd_set() {
  [ "${#POS[@]}" -eq 2 ] || { usage >&2; die "set needs <lat> <lon>"; }
  is_number "${POS[0]}" && is_number "${POS[1]}" || die "lat/lon must be numbers."
  awk -v a="${POS[0]}" -v o="${POS[1]}" 'BEGIN{exit !(a>=-90 && a<=90 && o>=-180 && o<=180)}' \
    || die "lat must be within ±90 and lon within ±180."
  local meters bearing lat="${POS[0]}" lon="${POS[1]}"
  meters="$(parse_distance "$DISTANCE")" || die "bad distance '$DISTANCE' (try 250, 250m, 1.5km)."
  awk -v m="$meters" 'BEGIN{exit !(m>=0)}' || die "distance can't be negative."
  bearing="$(parse_bearing "$DIRECTION")" || die "bad direction '$DIRECTION' (n/ne/e/se/s/sw/w/nw or degrees)."

  local label="${POS[0]}, ${POS[1]}"
  if awk -v m="$meters" 'BEGIN{exit !(m>0)}'; then
    # same flat-earth offset as `move`
    read -r lat lon < <(awk -v lat="$lat" -v lon="$lon" -v b="$bearing" -v d="$meters" 'BEGIN {
      r = 3.14159265358979 / 180; m_per_deg = 111320
      printf "%.7f %.7f\n", lat + d * cos(b * r) / m_per_deg, lon + d * sin(b * r) / (m_per_deg * cos(lat * r))
    }')
    awk -v a="$lat" -v o="$lon" 'BEGIN{exit !(a>=-90 && a<=90 && o>=-180 && o<=180)}' \
      || die "that offset from ${POS[0]}, ${POS[1]} falls outside valid coordinates."
    local shown="$DISTANCE"
    [[ "$shown" =~ [0-9]$ ]] && shown="${shown}m"
    label="$lat, $lon ($shown $DIRECTION of ${POS[0]}, ${POS[1]})"
  fi
  resolve_device
  send_location "$lat" "$lon"
  echo "[$DEV_LABEL] location set to $label"
}

cmd_show() {
  resolve_device
  load_state
  echo "[$DEV_LABEL] last known location: $CUR_LAT, $CUR_LON"
}

# Prints speed in m/s, or exits non-zero on a bad value.
parse_speed() {
  local s="$1" num unit
  case "$s" in
    walk)  echo 1.4; return ;;
    run)   echo 3;   return ;;
    bike)  echo 5;   return ;;
    drive) echo 14;  return ;;
  esac
  num="$(echo "$s" | sed -E 's/(mps|m\/s|kmh|km\/h|mph)$//')"
  unit="${s#"$num"}"
  is_number "$num" || return 1
  case "$unit" in
    ""|mps|m/s) awk -v n="$num" 'BEGIN{printf "%.6f", n}' ;;
    kmh|km/h)   awk -v n="$num" 'BEGIN{printf "%.6f", n/3.6}' ;;
    mph)        awk -v n="$num" 'BEGIN{printf "%.6f", n*0.44704}' ;;
    *)          return 1 ;;
  esac
}

parse_bearing() {
  case "$(echo "$1" | tr '[:upper:]' '[:lower:]')" in
    n|north) echo 0 ;;     ne|northeast) echo 45 ;;
    e|east)  echo 90 ;;    se|southeast) echo 135 ;;
    s|south) echo 180 ;;   sw|southwest) echo 225 ;;
    w|west)  echo 270 ;;   nw|northwest) echo 315 ;;
    *) is_number "$1" || return 1; echo "$1" ;;
  esac
}

cmd_move() {
  [ "${#POS[@]}" -eq 2 ] || { usage >&2; die "move needs <direction> <meters>"; }
  local bearing meters speed_ms=""
  bearing="$(parse_bearing "${POS[0]}")" || die "bad direction '${POS[0]}' (n/ne/e/se/s/sw/w/nw or degrees)."
  meters="${POS[1]}"
  is_number "$meters" && awk -v m="$meters" 'BEGIN{exit !(m>0)}' || die "meters must be a positive number."
  is_number "$INTERVAL" && awk -v i="$INTERVAL" 'BEGIN{exit !(i>0)}' || die "--interval must be a positive number."
  if [ -n "$SPEED" ]; then
    speed_ms="$(parse_speed "$SPEED")" || die "bad speed '$SPEED' (try 1.4, 50kmh, 30mph, walk, run, bike, drive)."
    awk -v s="$speed_ms" 'BEGIN{exit !(s>0)}' || die "speed must be positive."
  fi

  resolve_device
  load_state

  # One line per frame: "<i> <n> <lat> <lon> <meters_travelled>". No speed means a single jump.
  local frames
  frames="$(awk -v lat="$CUR_LAT" -v lon="$CUR_LON" -v b="$bearing" -v d="$meters" \
                -v v="${speed_ms:-0}" -v dt="$INTERVAL" '
    BEGIN {
      pi = 3.14159265358979; r = pi / 180; m_per_deg = 111320
      n = 1
      if (v > 0) { step = v * dt; n = int(d / step); if (n * step < d) n++; if (n < 1) n = 1 }
      dlat = d * cos(b * r) / m_per_deg
      dlon = d * sin(b * r) / (m_per_deg * cos(lat * r))
      for (i = 1; i <= n; i++) {
        f = i / n
        printf "%d %d %.7f %.7f %.1f\n", i, n, lat + dlat * f, lon + dlon * f, d * f
      }
    }')"

  local total_label="$meters m"
  [ -n "$speed_ms" ] && total_label="$meters m at $speed_ms m/s (every ${INTERVAL}s)"
  echo "[$DEV_LABEL] moving ${POS[0]} $total_label from $CUR_LAT, $CUR_LON"

  local i n lat lon travelled first=true
  while read -r i n lat lon travelled; do
    $first || sleep "$INTERVAL"
    first=false
    send_location "$lat" "$lon"
    printf "  frame %d/%d  %s, %s  (%s/%s m)\n" "$i" "$n" "$lat" "$lon" "$travelled" "$meters"
  done <<< "$frames"
}

case "$SUB" in
  set)  cmd_set ;;
  move) cmd_move ;;
  show) cmd_show ;;
esac
