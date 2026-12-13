#!/usr/bin/env bash
# Offline test of build-switch's App Management preflight (fake launchctl and sudo).
# Usage: scripts/test-build-switch-preflight.sh [repo-dir]. Runs the block under sh (as build-switch does) and bash.
set -euo pipefail
repo=${1:-$(cd "$(dirname "$0")/.." && pwd)}
bs="$repo/target/aarch64-darwin/build-switch"
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
fail=0
err() { echo "FAIL: $*" >&2; fail=1; }

sed -n '/^# >>> app-management-preflight/,/^# <<< app-management-preflight/p' "$bs" >"$t/preflight.sh"
grep -q '^app_management_preflight()' "$t/preflight.sh" || { echo "FAIL: preflight block not found in $bs" >&2; exit 1; }

# build-switch must run the preflight before the build and the switch.
pre=$(grep -n '^app_management_preflight || exit 1$' "$bs" | cut -d: -f1 || true)
build=$(grep -n "nix --extra-experimental-features 'nix-command flakes' build" "$bs" | cut -d: -f1 || true)
switch=$(grep -n 'darwin-rebuild switch' "$bs" | cut -d: -f1 || true)
if [ -z "$pre" ] || [ -z "$build" ] || [ -z "$switch" ] || [ "$pre" -ge "$build" ] || [ "$pre" -ge "$switch" ]; then
  err "build-switch must call 'app_management_preflight || exit 1' before the build (pre=$pre build=$build switch=$switch)"
fi

mkdir -p "$t/bin"
cat >"$t/bin/launchctl" <<'EOF'
#!/bin/sh
[ "$1" = managername ] && { echo "$FAKE_MANAGER"; exit 0; }
exit 1
EOF
cat >"$t/bin/sudo" <<'EOF'
#!/bin/sh
echo "sudo $*" >>"$FAKE_LOG"
if [ "$1" = -v ]; then exit "${FAKE_SUDO_V:-0}"; fi
if [ "$1" = touch ] && [ "${FAKE_TOUCH_FAIL:-0}" = 1 ]; then echo "touch: $2: Operation not permitted" >&2; exit 1; fi
if [ "$1" = touch ] && [ "${FAKE_TOUCH_FAIL:-0}" = 2 ]; then echo "touch: $2: No space left on device" >&2; exit 1; fi
exec "$@"
EOF
chmod +x "$t/bin/launchctl" "$t/bin/sudo"

# run <shell>: sources the extracted block and calls the preflight; prints its exit code
run() {
  local sh=$1 rc=0
  : >"$t/log"
  # shellcheck disable=SC2016 # $1 is expanded by the inner shell
  PATH="$t/bin:$PATH" FAKE_LOG="$t/log" "$sh" -ec '. "$1"; app_management_preflight' sh "$t/preflight.sh" >"$t/out" 2>"$t/errout" || rc=$?
  echo "$rc"
}

for sh in sh bash; do
  apps="$t/apps-$sh"
  export SABLE_NIX_APPS_DIR="$apps" FAKE_MANAGER=Aqua FAKE_TOUCH_FAIL=0 FAKE_SUDO_V=0 TERM_PROGRAM=Apple_Terminal
  unset SABLE_SKIP_APP_MANAGEMENT_CHECK

  # 1. first build: no Nix Apps yet, nothing to check, no sudo
  [ "$(run "$sh")" = 0 ] || err "$sh: no apps dir should pass"
  [ ! -s "$t/log" ] || err "$sh: no apps dir must not call sudo"

  # 2. permission granted: passes and touches each app like nix-darwin does
  mkdir -p "$apps/Slack.app" "$apps/Zoom.app"
  [ "$(run "$sh")" = 0 ] || err "$sh: granted permission should pass: $(cat "$t/errout")"
  { [ -e "$apps/Slack.app/.DS_Store" ] && [ -e "$apps/Zoom.app/.DS_Store" ]; } || err "$sh: should touch every app bundle"

  # 3. permission missing in a graphical session: fails before the build with the exact fix
  export FAKE_TOUCH_FAIL=1
  [ "$(run "$sh")" = 1 ] || err "$sh: missing App Management should fail"
  for want in 'error: permission denied when trying to update apps, aborting activation' \
              'nothing was built or changed; macOS said: touch: ' \
              'System Settings > Privacy & Security > App Management: turn on Terminal' \
              'Quit Terminal completely (Cmd-Q), reopen it' \
              'cd /etc/nix-darwin && nix run path:.#build-switch' \
              'Full Disk Access is not needed'; do
    grep -qF "$want" "$t/errout" || err "$sh: message lacks: $want"
  done

  # 4. the terminal's own name is used
  export TERM_PROGRAM=ghostty
  run "$sh" >/dev/null
  grep -qF 'App Management: turn on Ghostty' "$t/errout" || err "$sh: should name Ghostty"
  export TERM_PROGRAM=Apple_Terminal

  # 5. not a graphical session (Iru bootstrap, SSH): skip, never call sudo
  export FAKE_MANAGER=Background
  [ "$(run "$sh")" = 0 ] || err "$sh: non-Aqua session should defer to nix-darwin"
  [ ! -s "$t/log" ] || err "$sh: non-Aqua session must not call sudo"
  export FAKE_MANAGER=Aqua

  # 6. explicit skip
  export SABLE_SKIP_APP_MANAGEMENT_CHECK=1
  [ "$(run "$sh")" = 0 ] || err "$sh: SABLE_SKIP_APP_MANAGEMENT_CHECK=1 should skip"
  unset SABLE_SKIP_APP_MANAGEMENT_CHECK

  # 7. a sudo failure is reported as sudo, not as App Management
  export FAKE_SUDO_V=1
  [ "$(run "$sh")" = 1 ] || err "$sh: failed sudo should fail"
  grep -qF 'sudo failed' "$t/errout" || err "$sh: should say sudo failed"
  if grep -qF 'App Management' "$t/errout"; then err "$sh: sudo failure must not blame App Management"; fi
  export FAKE_SUDO_V=0

  # 8. a different write error is shown as is, not blamed on App Management
  export FAKE_TOUCH_FAIL=2
  [ "$(run "$sh")" = 1 ] || err "$sh: other write errors should fail"
  grep -qF 'No space left on device' "$t/errout" || err "$sh: should show the real error"
  if grep -qF 'App Management' "$t/errout"; then err "$sh: a full disk must not blame App Management"; fi
  export FAKE_TOUCH_FAIL=0
done

# The runbook carries the searchable error text, the grant step and a troubleshooting row.
rb="$repo/docs/new-mac-runbook.md"
grep -qF 'permission denied when trying to update apps, aborting activation' "$rb" || err "runbook lacks the exact error text"
grep -qF 'Privacy & Security > App Management' "$rb" || err "runbook lacks the App Management step"

if [ "$fail" = 0 ]; then echo "build-switch preflight: PASS"; else exit 1; fi
