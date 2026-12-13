#!/usr/bin/env bash
# shellcheck disable=SC2016,SC2034,SC2329 # eval bodies are single-quoted on purpose; stubs are called by the sourced block
# Offline test for the trial-api-keys block of sable-setup: fake op and security on PATH. Fake keys only.
set -uo pipefail
repo=$1
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bin" "$T/kc"
cat >"$T/bin/security" <<'EOF'
#!/usr/bin/env bash
echo "security $*" >>"$FAKE_DIR/argv.log"
kc="$FAKE_DIR/kc"
if [ "$1" = -i ]; then
  while read -r cmd _u _a acct _s svc _w val; do
    [ "$cmd" = add-generic-password ] && [ "$acct" = sable ] && printf '%s' "$val" >"$kc/$svc"
  done
  exit 0
fi
if [ "$1" = find-generic-password ]; then
  svc=$5; [ -f "$kc/$svc" ] || exit 44
  [ "${6:-}" = -w ] && cat "$kc/$svc" && echo
  exit 0
fi
exit 2
EOF
cat >"$T/bin/op" <<'EOF'
#!/usr/bin/env bash
echo "op $*" >>"$FAKE_DIR/argv.log"
[ "${FAKE_OP_FAIL:-0}" = 1 ] && exit 1
[ "$4" = get ] && [ "$5" = "Trial API keys" ] && [ "$7" = "Trial – trial2" ] || exit 3
cat "$FAKE_DIR/doc.env"
EOF
chmod +x "$T/bin/security" "$T/bin/op"
export FAKE_DIR=$T PATH="$T/bin:$PATH"
have() { command -v "$1" >/dev/null 2>&1; }
you() { :; }
slot_email() { echo trial2@sable.ai; }
eval "$(sed -n '/^# >>> trial-api-keys/,/^# <<< trial-api-keys/p' "$repo/module/darwin/bin/sable-setup")"
fail=0
t() { if "$@"; then echo "ok   $*"; else echo "FAIL $*"; fail=1; fi; }
OA=sk-proj-FAKEopenaiAAAAAAAAAAAAAAAA; AN=sk-ant-api03-FAKEanthropicBBBBBBBBBBBB
printf '# Sable trial API keys, slot trial2\nOPENAI_API_KEY=%s\nANTHROPIC_API_KEY=%s\n' "$OA" "$AN" >"$T/doc.env"
t api_keys_wanted trial ""; t api_keys_wanted trial yes; t eval '! api_keys_wanted trial no'
t eval '! api_keys_wanted onboard ""'; t api_keys_wanted onboard yes
out=$(op_api_keys trial2 2>&1); t test $? = 0
t test "$(cat "$T/kc/OPENAI_API_KEY")" = "$OA"; t test "$(cat "$T/kc/ANTHROPIC_API_KEY")" = "$AN"
t eval '! grep -q -e "$OA" -e "$AN" "$T/argv.log"'        # never on any argv
t eval '! printf "%s" "$out" | grep -q -e "$OA" -e "$AN"'  # never printed
out=$(op_api_keys trial2 2>&1); t eval 'printf "%s" "$out" | grep -q "matches 1Password"'
printf 'stale-key-XXXXXXXXXXXXXXXXXXXX' >"$T/kc/OPENAI_API_KEY"   # rotated: refreshed
op_api_keys trial2 >/dev/null 2>&1; t test "$(cat "$T/kc/OPENAI_API_KEY")" = "$OA"
printf 'OPENAI_API_KEY="%s"\r\nANTHROPIC_API_KEY=%s\n' "$OA" "$AN" >"$T/doc.env"; rm -f "$T/kc/"*
op_api_keys trial2 >/dev/null 2>&1; t test "$(cat "$T/kc/OPENAI_API_KEY")" = "$OA"   # quotes and CRLF
printf 'OPENAI_API_KEY=%s\n' "$OA" >"$T/doc.env"; rm -f "$T/kc/"*
t eval '! op_api_keys trial2 >/dev/null 2>&1'; t test ! -f "$T/kc/ANTHROPIC_API_KEY"   # missing line fails
printf 'OPENAI_API_KEY=sk-bad key -w x;rm\nANTHROPIC_API_KEY=short\n' >"$T/doc.env"; rm -f "$T/kc/"*
t eval '! op_api_keys trial2 >/dev/null 2>&1'; t test ! -f "$T/kc/OPENAI_API_KEY"     # odd chars refused
t eval '! FAKE_OP_FAIL=1 op_api_keys trial2 >/dev/null 2>&1'                           # op locked: fallback
t eval '! op_api_keys trial3 >/dev/null 2>&1'                                          # other slot vault
have() { [ "$1" != op ] && command -v "$1" >/dev/null 2>&1; }   # no op (fakes stay on PATH: never the real op)
op_verified=""; t eval '! op_api_keys trial2 >/dev/null 2>&1'; t test -z "$op_verified" # no op: fallback
have() { command -v "$1" >/dev/null 2>&1; }
printf 'OPENAI_API_KEY=%s\n' "$OA" >"$T/doc.env"; rm -f "$T/kc/"*; op_verified=""
op_api_keys trial2 >/dev/null 2>&1; t test "$op_verified" = " OPENAI_API_KEY"            # only the verified key skips the prompt
printf 'x' >"$T/kc/OPENAI_API_KEY"; printf 'y' >"$T/kc/ANTHROPIC_API_KEY"
security() { if [ "$1" = delete-generic-password ]; then rm -f "$T/kc/$5"; else command security "$@"; fi; }
t api_keys_remove >/dev/null; t test ! -f "$T/kc/OPENAI_API_KEY"; t test ! -f "$T/kc/ANTHROPIC_API_KEY"  # API_KEYS=no
unset -f security
t eval 'kc_lookup OPENAI_API_KEY; [ $? = 1 ]'                                            # 44: confirmed absent
security() { return 51; }                                                                # Keychain unreadable
t eval 'kc_lookup OPENAI_API_KEY; [ $? = 2 ]'; t eval '! api_keys_remove >/dev/null 2>&1'
unset -f security
# Static guards in sable-setup: an idle slot with API_KEYS=no is still idle (and drops old keys), and a trial run
# never carries the last trial's exported keys.
S="$repo/module/darwin/bin/sable-setup"
t grep -qF 'api_access=$api_keys; [ "$api_access" != no ] || api_access=""' "$S"
t grep -qF 'if [ -n "$repos$agent_path$api_access$vercel$gcp" ]' "$S"
t grep -qF 'if [ "$profile" = trial ]; then unset OPENAI_API_KEY ANTHROPIC_API_KEY; fi' "$S"
t eval 'awk "/No technical access listed/{f=1} f&&/api_keys_remove/{print; exit}" "$S" | grep -q api_keys_remove'
exit $fail
