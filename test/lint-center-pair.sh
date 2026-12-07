#!/bin/bash
# Checks for bin/omakeb-center-pair: on a centre-master display the first two
# windows share the centre column, stacked, before the side columns are used.
#
# What has to hold:
#   * it sends `addmaster` only when the workspace in view has exactly two
#     tiled windows and they are side by side (different x). Once they are
#     stacked, sending it again would be harmless today but is not ours to do.
#   * only on an output omakeb-monitor-apply centred: a user who switched
#     general:layout to master everywhere has not asked for any of this.
#   * floating, hidden (grouped) and fullscreen windows do not count, and
#     neither do windows on other workspaces.
#   * the config it depends on is shipped, and the watcher runs it.
#
# Driven through a fake hyprctl, so no compositor is involved.

set -uo pipefail
shopt -s lastpipe
cd "$(dirname "$0")/.."

fail=0
bad() { echo "  FAIL: $*"; fail=$((fail + 1)); }
ok()  { echo "  ok: $*"; }

SCRIPT_UNDER_TEST=bin/omakeb-center-pair
[[ -x $SCRIPT_UNDER_TEST ]] || { echo "  FAIL: $SCRIPT_UNDER_TEST missing or not executable"; exit 1; }
command -v jq >/dev/null 2>&1 || { echo "  skip: jq is not installed"; exit 0; }

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/run"

cat > "$tmp/bin/hyprctl" <<'FAKE'
#!/bin/bash
case "$*" in
  "activeworkspace -j") printf '{"id":1,"monitor":"%s","tiledLayout":"%s"}\n' "$FAKE_MONITOR" "$FAKE_LAYOUT" ;;
  "clients -j") cat "$FAKE_CLIENTS" ;;
  "dispatch layoutmsg "*) a="$*"; printf '%s\n' "${a#dispatch layoutmsg }" >> "$FAKE_DISPATCH" ;;
esac
exit 0
FAKE
chmod +x "$tmp/bin/hyprctl"

# win <x> [workspace] [floating] [hidden] [fullscreen]
win() {
  printf '{"at":[%s,46],"workspace":{"id":%s},"mapped":true,"floating":%s,"hidden":%s,"fullscreen":%s}' \
    "$1" "${2:-1}" "${3:-false}" "${4:-false}" "${5:-0}"
}
clients() { local IFS=,; printf '[%s]\n' "$*"; }

# check <yes|no> <label> ; clients json on stdin
check() {
  local want=$1 label=$2 got
  cat > "$tmp/clients.json"
  : > "$tmp/dispatch"
  FAKE_CLIENTS=$tmp/clients.json FAKE_DISPATCH=$tmp/dispatch \
  FAKE_MONITOR=${MONITOR:-DP-1} FAKE_LAYOUT=${LAYOUT:-master} \
  XDG_RUNTIME_DIR=$tmp/run PATH="$tmp/bin:$PATH" ./$SCRIPT_UNDER_TEST >/dev/null 2>&1
  got=$(cat "$tmp/dispatch")
  if [[ $want == yes ]]; then
    [[ $got == addmaster ]] && ok "$label" || bad "$label: expected addmaster, got '${got:-<nothing>}'"
  else
    [[ -z $got ]] && ok "$label" || bad "$label: expected nothing, got '$got'"
  fi
}

printf 'DP-1\n' > "$tmp/run/omakeb-center-master"

clients "$(win 772)" "$(win 3080)" | check yes "two side-by-side windows: the second joins the centre column"
clients "$(win 772)" "$(win 772)" | check no "two stacked windows: already done"
clients "$(win 772)" | check no "one window: nothing to pair"
clients "$(win 772)" "$(win 772)" "$(win 3080)" | check no "three windows: side columns are in use"
clients "$(win 772)" "$(win 3080 1 true)" | check no "a floating window does not count"
clients "$(win 772)" "$(win 3080 1 false true)" | check no "a hidden (grouped) window does not count"
clients "$(win 772)" "$(win 3080 1 false false 1)" | check no "a fullscreen window does not count"
clients "$(win 772)" "$(win 3080 2)" | check no "a window on another workspace does not count"
clients "$(win 772)" "$(win 3080)" | MONITOR=HDMI-A-1 check no "an output that was not centred is left alone"
clients "$(win 772)" "$(win 3080)" | LAYOUT=dwindle check no "a workspace not on master is left alone"
rm -f "$tmp/run/omakeb-center-master"
clients "$(win 772)" "$(win 3080)" | check no "nothing centred this session: nothing to do"

# --- the pieces it relies on --------------------------------------------------
grep -Eq '^[[:space:]]*allow_small_split[[:space:]]*=[[:space:]]*true' default/hypr/looknfeel.conf ||
  bad "looknfeel.conf does not set master:allow_small_split; Hyprland refuses addmaster with no slave window"
grep -q 'omakeb-center-pair' bin/omakeb-monitor-watch ||
  bad "omakeb-monitor-watch does not run omakeb-center-pair; the second window would stay in a side column"

echo
if (( fail )); then
  echo "centre-pair checks FAILED"
  exit 1
fi
echo "centre-pair checks passed"
