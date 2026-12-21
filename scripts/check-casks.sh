#!/usr/bin/env bash
# check-casks: fails when a Homebrew cask we install was renamed, deprecated or removed, or no longer installs the
# app we pin in the Dock and check in sable-doctor. Cursor's cask became grok-build-app (Grok Build.app) on
# Dec 1, 2026 and every new Mac got a "?" Dock icon and "FAIL Cursor.app" in sable-doctor until this check existed.
# Needs network (formulae.brew.sh). Run by .github/workflows/check.yml and by hand: scripts/check-casks.sh
set -euo pipefail
cd "$(dirname "$0")/.."
api="https://formulae.brew.sh/api/cask"
fail=0
# Casks whose app we pin in the Dock or check in sable-doctor: cask token=the .app it must install.
pinned=(
  "grok-build-app=Grok Build.app"
  "claude=Claude.app"
  "chatgpt=ChatGPT.app"
  "google-chrome=Google Chrome.app"
  "ghostty=Ghostty.app"
  "wispr-flow=Wispr Flow.app"
)
# Every cask token the Mac modules install: quoted tokens in each casks = [ ... ] list (default.nix and profile.nix),
# plus the profile-only ones added with lib.optional.
tokens=$(
  {
    awk '/casks = \[/ { f = 1 } f { print } f && /\]/ { f = 0 }' module/darwin/default.nix module/darwin/profile.nix | grep -v '^ *#' | grep -oE '"[a-z0-9][a-z0-9-]*"'
    grep -hoE 'sable.profile == "[a-z]+"\) "[a-z0-9-]+"' module/darwin/default.nix | grep -oE '"[a-z0-9-]+"$'
  } | tr -d '"' | sort -u
)
[ -n "$tokens" ] || { echo "FAIL  no casks found in module/darwin/default.nix" >&2; exit 1; }
for t in $tokens; do
  body=$(curl -fsS --retry 3 --retry-delay 2 -m 30 "$api/$t.json") || {
    echo "FAIL  cask $t: not in Homebrew (renamed or removed?); see cask_renames.json in Homebrew/homebrew-cask" >&2
    fail=1
    continue
  }
  printf '%s' "$body" | python3 -I -c '
import json, sys
d = json.load(sys.stdin)
sys.exit(1 if d.get("deprecated") or d.get("disabled") else 0)' || { echo "FAIL  cask $t is deprecated or disabled" >&2; fail=1; continue; }
  for p in "${pinned[@]}"; do
    [ "${p%%=*}" = "$t" ] || continue
    app="${p#*=}"
    printf '%s' "$body" | python3 -I -c '
import json, sys
apps = [a for x in json.load(sys.stdin)["artifacts"] for a in x.get("app", [])]
sys.exit(0 if sys.argv[1] in apps else 1)' "$app" || { echo "FAIL  cask $t no longer installs $app" >&2; fail=1; continue; }
    grep -q "/Applications/$app" module/darwin/default.nix module/darwin/profile.nix || { echo "FAIL  Dock does not pin /Applications/$app" >&2; fail=1; }
  done
  echo "ok    cask $t"
done
exit $fail
