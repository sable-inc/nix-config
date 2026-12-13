#!/usr/bin/env bash
# shellcheck disable=SC2016,SC2034,SC2317,SC2329 # eval bodies are single-quoted on purpose; stubs are called by the sourced block
# Offline test for the trial-api-keys block and step of sable-setup: fake op and security at the paths the block
# uses. Fake values are random and neutral, made at runtime; each check prints a fixed label, never its arguments.
set -uo pipefail
repo=$1
S="$repo/module/darwin/bin/sable-setup"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bin" "$T/opdir" "$T/kc"
cat >"$T/bin/security" <<'EOF'
#!/usr/bin/env bash
echo "security $*" >>"$FAKE_DIR/argv.log"
[ "${FAKE_SEC_FAIL:-0}" = 1 ] && exit 51
kc="$FAKE_DIR/kc"
case "$1" in
  -i)
    while read -r cmd _u _a acct _s svc _w val; do
      [ "$cmd" = add-generic-password ] && [ "$acct" = sable ] && printf '%s' "$val" >"$kc/$svc"
    done
    exit 0 ;;
  find-generic-password)
    svc=$5; [ -f "$kc/$svc" ] || exit 44
    if [ "${6:-}" = -w ]; then /bin/cat "$kc/$svc"; echo; fi
    exit 0 ;;
  delete-generic-password)
    [ "${FAKE_SEC_NODELETE:-0}" = 1 ] && exit 0
    svc=$5; [ -f "$kc/$svc" ] || exit 44
    /bin/rm -f "$kc/$svc"; exit 0 ;;
  add-generic-password)   # the hidden prompt; empty stdin is a cancel
    svc=$7; IFS= read -r val || exit 1
    printf '%s' "$val" >"$kc/$svc"; exit 0 ;;
esac
exit 2
EOF
cat >"$T/opdir/op" <<'EOF'
#!/usr/bin/env bash
echo "op $*" >>"$FAKE_DIR/argv.log"
[ "${FAKE_OP_FAIL:-0}" = 1 ] && exit 1
[ -z "${OP_ACCOUNT:-}${OP_SERVICE_ACCOUNT_TOKEN:-}${OP_CONNECT_HOST:-}${OP_CONNECT_TOKEN:-}${OP_CONFIG_DIR:-}" ] || exit 4
[ "$1" = --account ] && [ "$2" = sable-team.1password.com ] || exit 5
[ "$3" = document ] && [ "$4" = get ] && [ "$5" = "Trial API keys" ] && [ "$7" = "Trial – trial2" ] || exit 3
/bin/cat "$FAKE_DIR/doc.env"
EOF
chmod 755 "$T/bin/security" "$T/opdir/op" "$T/opdir"
# Anything reached through PATH fails the test: the block must use its fixed paths.
mkdir -p "$T/pathbin"
for c in op security; do printf '#!/bin/sh\necho "PATH %s" >>"$FAKE_DIR/argv.log"; exit 99\n' "$c" >"$T/pathbin/$c"; chmod +x "$T/pathbin/$c"; done
# Text tools a document or key could be piped through: the block must not use them (decoys log and fail).
mkdir -p "$T/decoy"
for c in sed head tr cat grep awk cut wc printf; do printf '#!/bin/sh\necho "DECOY %s" >>"$FAKE_DIR/argv.log"; exit 99\n' "$c" >"$T/decoy/$c"; chmod +x "$T/decoy/$c"; done
export FAKE_DIR=$T PATH="$T/pathbin:$PATH"
export OP_ACCOUNT=other.1password.com OP_CONNECT_HOST=http://127.0.0.1:1 OP_SERVICE_ACCOUNT_TOKEN=x
have() { command -v "$1" >/dev/null 2>&1; }
you() { echo ">> $*"; }
slot_email() { echo trial2@sable.ai; }
eval "$(sed -n '/^# >>> trial-api-keys$/,/^# <<< trial-api-keys$/p' "$S")"
security_bin=$T/bin/security op_bin=$T/opdir/op op_owner_uid=$(id -u)
fail=0 n=0
t() { local label=$1; shift; n=$((n+1)); if "$@" >/dev/null 2>&1; then echo "ok   $label"; else echo "FAIL $label"; fail=1; fi; }
gen() { printf 'fake%s' "$(od -An -N16 -tx1 /dev/urandom | tr -d ' \n')"; }
OA=$(gen) AN=$(gen) ID=t$(gen) OLD_A=$(gen) OLD_B=$(gen)
doc() { printf 'TRIAL_ID=%s\nOPENAI_API_KEY=%s\nANTHROPIC_API_KEY=%s\n' "$1" "$OA" "$AN" >"$T/doc.env"; }
kc() { [ -f "$T/kc/$1" ] && cat "$T/kc/$1"; }
old_keys() { printf '%s' "$OLD_A" >"$T/kc/OPENAI_API_KEY"; printf '%s' "$OLD_B" >"$T/kc/ANTHROPIC_API_KEY"; }
gone() { [ ! -f "$T/kc/OPENAI_API_KEY" ] && [ ! -f "$T/kc/ANTHROPIC_API_KEY" ]; }
leaked() { grep -q -e "$OA" -e "$AN" -e "$OLD_A" -e "$OLD_B" "$@"; }
all_out=$T/all.out; : >"$all_out"

t "trials get keys by default" api_keys_wanted trial ""
t "trials get keys on yes" api_keys_wanted trial yes
t "API_KEYS=no: no keys" eval '! api_keys_wanted trial no'
t "other profiles: none by default" eval '! api_keys_wanted onboard ""'
t "other profiles: keys on yes" api_keys_wanted onboard yes

doc "$ID"
out=$(PATH="$T/decoy:$PATH" op_api_keys trial2 "$ID" 2>&1); rc=$?; printf '%s\n' "$out" >>"$all_out"
t "matching TRIAL_ID: both keys copied" test "$rc" = 0
t "document and keys never go through a text tool on PATH" eval '! grep -q "^DECOY " "$T/argv.log"'
t "OpenAI key stored" test "$(kc OPENAI_API_KEY)" = "$OA"
t "Anthropic key stored" test "$(kc ANTHROPIC_API_KEY)" = "$AN"
out=$(op_api_keys trial2 "$ID" 2>&1); printf '%s\n' "$out" >>"$all_out"
t "second run: already stored" eval 'printf "%s" "$out" | grep -q "matches 1Password"'
printf '%s' "$OLD_A" >"$T/kc/OPENAI_API_KEY"
op_api_keys trial2 "$ID" >>"$all_out" 2>&1
t "rotated key is replaced" test "$(kc OPENAI_API_KEY)" = "$OA"
printf 'TRIAL_ID="%s"\r\nOPENAI_API_KEY="%s"\r\nANTHROPIC_API_KEY=%s\n' "$ID" "$OA" "$AN" >"$T/doc.env"; rm -f "$T/kc/"*
op_api_keys trial2 "$ID" >>"$all_out" 2>&1
t "quotes and CRLF are accepted" test "$(kc OPENAI_API_KEY)" = "$OA"
printf 'TRIAL_ID=%s\nOPENAI_API_KEY=%s\n' "$ID" "$OA" >"$T/doc.env"; rm -f "$T/kc/"*; op_verified=""
op_api_keys trial2 "$ID" >>"$all_out" 2>&1; rc=$?
t "missing key line fails" test "$rc" = 1
t "missing key line: that key not stored" test ! -f "$T/kc/ANTHROPIC_API_KEY"
t "only the copied key counts as verified" test "$op_verified" = " OPENAI_API_KEY"
printf 'TRIAL_ID=%s\nOPENAI_API_KEY=bad key -w x;rm\nANTHROPIC_API_KEY=short\n' "$ID" >"$T/doc.env"; rm -f "$T/kc/"*
op_api_keys trial2 "$ID" >>"$all_out" 2>&1; rc=$?
t "odd characters are refused" eval '[ "$rc" = 1 ] && [ ! -f "$T/kc/OPENAI_API_KEY" ]'

doc "$ID"; rm -f "$T/kc/"*
op_api_keys trial2 "other-$ID" >>"$all_out" 2>&1; rc=$?
t "TRIAL_ID mismatch returns 3" test "$rc" = 3
t "TRIAL_ID mismatch stores nothing" gone
BAD_ID="bad$(gen);x"
printf 'TRIAL_ID=%s\nOPENAI_API_KEY=%s\nANTHROPIC_API_KEY=%s\n' "$BAD_ID" "$OA" "$AN" >"$T/doc.env"
out=$(op_api_keys trial2 "$ID" 2>&1); rc=$?; printf '%s\n' "$out" >>"$all_out"
t "unusable document TRIAL_ID returns 3" eval '[ "$rc" = 3 ] && gone'
t "unusable document TRIAL_ID is never printed" eval '! printf "%s" "$out" | grep -qF "${BAD_ID%;x}"'
t "unusable document TRIAL_ID: fixed message, no trial IDs" eval 'printf "%s" "$out" | grep -q "has no usable TRIAL_ID line" && ! printf "%s" "$out" | grep -qF "$ID"'
printf 'OPENAI_API_KEY=%s\nANTHROPIC_API_KEY=%s\n' "$OA" "$AN" >"$T/doc.env"
op_api_keys trial2 "$ID" >>"$all_out" 2>&1; rc=$?
t "document without TRIAL_ID returns 3" eval '[ "$rc" = 3 ] && gone'
printf '\n\n' >"$T/doc.env"
op_api_keys trial2 "$ID" >>"$all_out" 2>&1; rc=$?
t "readable but empty document returns 3" eval '[ "$rc" = 3 ] && gone'
doc "$ID"
op_api_keys trial2 "" >>"$all_out" 2>&1; rc=$?
t "trial-inputs.env without TRIAL_ID returns 3" eval '[ "$rc" = 3 ] && gone'
out=$(op_api_keys trial2 'x;y' 2>&1); rc=$?; printf '%s\n' "$out" >>"$all_out"
t "unusable TRIAL_ID returns 3" eval '[ "$rc" = 3 ] && gone'
t "unusable trial-inputs TRIAL_ID is never printed" eval '! printf "%s" "$out" | grep -qF "x;y"'

FAKE_OP_FAIL=1 op_api_keys trial2 "$ID" >>"$all_out" 2>&1; rc=$?
t "op cannot read: fall back (1)" test "$rc" = 1
op_api_keys trial3 "$ID" >>"$all_out" 2>&1; rc=$?
t "other slot's vault: fall back (1)" test "$rc" = 1
op_bin=$T/opdir/missing; op_verified=""
op_api_keys trial2 "$ID" >>"$all_out" 2>&1; rc=$?
t "op not installed at its path: fall back" eval '[ "$rc" = 1 ] && [ -z "$op_verified" ]'
op_bin=$T/opdir/op
chmod o+w "$T/opdir/op"; t "op writable by others is not trusted" eval '! op_trusted'; chmod o-w "$T/opdir/op"
chmod g+w "$T/opdir"; t "op directory writable by group is not trusted" eval '! op_trusted'; chmod g-w "$T/opdir"
op_owner_uid=$(( $(id -u) + 1 )); t "op owned by someone else is not trusted" eval '! op_trusted'; op_owner_uid=$(id -u)
ln -s "$T/opdir/op" "$T/opdir/op-link"; op_bin=$T/opdir/op-link
t "a symlinked op is not trusted" eval '! op_trusted'; op_bin=$T/opdir/op
t "op at its path, root-owned stand-in: trusted" op_trusted

old_keys
out=$(api_keys_remove 2>&1); rc=$?; printf '%s\n' "$out" >>"$all_out"
t "API_KEYS=no removes both keys" eval '[ "$rc" = 0 ] && gone'
t "API_KEYS=no says to close existing terminals" eval 'printf "%s" "$out" | grep -q "Close every Terminal window"'
out=$(api_keys_remove 2>&1); printf '%s\n' "$out" >>"$all_out"
t "nothing to remove still says to close terminals" eval 'printf "%s" "$out" | grep -q "Close every Terminal window"'
t "lookup 44 means confirmed absent" eval 'kc_lookup OPENAI_API_KEY; [ $? = 1 ]'
t "unreadable Keychain is a failed lookup" eval 'FAKE_SEC_FAIL=1 kc_lookup OPENAI_API_KEY; [ $? = 2 ]'
t "unreadable Keychain: removal fails" eval '! FAKE_SEC_FAIL=1 api_keys_remove'

# The real setup step, as sable-setup runs it for a trial (stdin empty: every hidden prompt is cancelled).
step() { # step <TRIAL_ID in trial-inputs.env> [API_KEYS] [inputs_fresh]: run the step in a subshell; exit 9 means it stopped
  ( set -e; profile=trial slot=trial2 api_keys=${2:-} inputs_id=$1 inputs_fresh=${3-1}
    say() { echo "== $*"; }; die() { echo "stopped: $*" >&2; exit 9; }; input() { [ "$1" = TRIAL_ID ] && echo "$inputs_id"; }
    eval "$(sed -n '/^# >>> trial-api-keys-step$/,/^# <<< trial-api-keys-step$/p' "$S")" ) </dev/null
}
doc "$ID"; rm -f "$T/kc/"*
out=$(step "$ID" 2>&1); rc=$?; printf '%s\n' "$out" >>"$all_out"
t "step: matching document stores both keys, no prompt" eval '[ "$rc" = 0 ] && [ "$(kc OPENAI_API_KEY)" = "$OA" ] && [ "$(kc ANTHROPIC_API_KEY)" = "$AN" ]'
t "step: nothing removed, no close-terminals note" eval '! printf "%s" "$out" | grep -q "Close every Terminal window"'
old_keys
out=$(FAKE_OP_FAIL=1 step "$ID" 2>&1); rc=$?; printf '%s\n' "$out" >>"$all_out"
t "step: op can't read: keys skipped, no hidden prompt, no earlier key left" eval '[ "$rc" = 0 ] && gone && ! printf "%s" "$out" | grep -q "hidden prompt below" && printf "%s" "$out" | grep -q "Skipping API keys"'
t "step: removal says to close existing terminals" eval 'printf "%s" "$out" | grep -q "Close every Terminal window"'
old_keys; doc "$ID"; : >"$T/argv.log"
out=$(step "$ID" "" "" 2>&1); rc=$?; printf '%s\n' "$out" >>"$all_out"
t "step: cached trial-inputs.env: keys skipped, op not run, no prompt, no earlier key left" eval '[ "$rc" = 0 ] && gone && ! grep -q "^op " "$T/argv.log" && ! printf "%s" "$out" | grep -q "hidden prompt below" && printf "%s" "$out" | grep -q "was not downloaded this run"'
old_keys; doc "other-$ID"
out=$(step "$ID" 2>&1); rc=$?; printf '%s\n' "$out" >>"$all_out"
t "step: TRIAL_ID mismatch stops" test "$rc" = 9
t "step: TRIAL_ID mismatch leaves no earlier key" gone
t "step: mismatch names both trial IDs" eval 'printf "%s" "$out" | grep -qF "is for trial other-$ID, but this Mac is being set up for trial $ID"'
old_keys; doc "$ID"
out=$(step "" 2>&1); rc=$?; printf '%s\n' "$out" >>"$all_out"
t "step: no TRIAL_ID in trial-inputs.env stops, no earlier key left" eval '[ "$rc" = 9 ] && gone'
old_keys; printf 'TRIAL_ID=%s\nOPENAI_API_KEY=%s\n' "$ID" "$OA" >"$T/doc.env"
out=$(step "$ID" 2>&1); printf '%s\n' "$out" >>"$all_out"
t "step: missing line: earlier Anthropic key removed before the prompt" eval '[ ! -f "$T/kc/ANTHROPIC_API_KEY" ] && [ "$(kc OPENAI_API_KEY)" = "$OA" ]'
t "step: matched TRIAL_ID, missing line: prompts only for that key" eval 'printf "%s" "$out" | grep -q "ANTHROPIC_API_KEY from 1Password .* hidden prompt below" && ! printf "%s" "$out" | grep -q "OPENAI_API_KEY from 1Password .* hidden prompt below"'
old_keys
out=$(FAKE_OP_FAIL=1 step "" 2>&1); rc=$?; printf '%s\n' "$out" >>"$all_out"
t "step: no TRIAL_ID and op can't read: stops, no prompt, no earlier key left" eval '[ "$rc" = 9 ] && gone && ! printf "%s" "$out" | grep -q "hidden prompt below"'
old_keys
out=$(FAKE_OP_FAIL=1 FAKE_SEC_NODELETE=1 step "$ID" 2>&1); rc=$?; printf '%s\n' "$out" >>"$all_out"
t "step: an earlier key that can't be removed stops before any prompt" eval '[ "$rc" = 9 ] && ! printf "%s" "$out" | grep -q "hidden prompt below"'
old_keys
out=$(step "$ID" no 2>&1); rc=$?; printf '%s\n' "$out" >>"$all_out"
t "step: API_KEYS=no removes keys and says to close terminals" eval '[ "$rc" = 0 ] && gone && printf "%s" "$out" | grep -q "Close every Terminal window"'

t "no key ever on an argv" eval '! leaked "$T/argv.log"'
t "no key ever printed" eval '! leaked "$all_out"'
t "op and security never run from PATH" eval '! grep -q "^PATH " "$T/argv.log"'

# Static guards in sable-setup.
blk=$(sed -n '/^# >>> trial-api-keys$/,/^# <<< trial-api-keys$/p;/^# >>> trial-api-keys-step$/,/^# <<< trial-api-keys-step$/p' "$S")
t "block and step call security and op only by fixed path" eval '! printf "%s\n" "$blk" | grep -vE "^[[:space:]]*#" | grep -qE "(^|[;&|(]|then|do|else)[[:space:]]*(security|op)[[:space:]]"'
fns=$(sed -n '/^doc_field()/,/^}/p;/^api_key_value()/,/^}/p;/^keychain_put()/,/^}/p;/^op_api_keys()/,/^}/p' "$S")
t "document and key functions use no text tool by name" eval '! printf "%s\n" "$fns" | grep -vE "^[[:space:]]*#" | grep -qE "(^|[;&|(]|then|do|else|\\$\\()[[:space:]]*(sed|head|tr|cat|grep|awk|cut|wc)([[:space:]]|\\)|$)"'
t "security is /usr/bin/security" grep -qxF 'security_bin=/usr/bin/security' "$S"
t "op is /usr/local/bin/op" grep -qE '^op_bin=/usr/local/bin/op( |$)' "$S"
t "only the one 1Password account host, no override" eval 'grep -qxF "op_account=sable-team.1password.com" "$S" && ! grep -q SABLE_OP_ACCOUNT "$S"'
t "idle slot with API_KEYS=no is still idle" grep -qF 'api_access=$api_keys; [ "$api_access" != no ] || api_access=""' "$S"
t "idle check ignores API_KEYS=no" grep -qF 'if [ -n "$repos$agent_path$api_access$vercel$gcp" ]' "$S"
t "trial run unsets inherited keys" grep -qF 'if [ "$profile" = trial ]; then unset OPENAI_API_KEY ANTHROPIC_API_KEY; fi' "$S"
rm_line=$(grep -nF 'api_keys_remove || die "an API key from an earlier trial' "$S" | head -1 | cut -d: -f1)
inst_line=$(grep -nF 'agent_cli claude ' "$S" | head -1 | cut -d: -f1)
ua_line=$(grep -nF '# >>> unattended-report' "$S" | head -1 | cut -d: -f1)
host_line=$(grep -nF 'host=$(scutil --get LocalHostName)' "$S" | head -1 | cut -d: -f1)
t "trial run removes earlier keys before the CLI installers" eval '[ -n "$rm_line" ] && [ -n "$inst_line" ] && [ "$rm_line" -lt "$inst_line" ]'
t "trial run removes earlier keys before the unattended exit" eval '[ -n "$ua_line" ] && [ "$rm_line" -lt "$ua_line" ]'
t "trial run removes earlier keys before the hostname check" eval '[ -n "$host_line" ] && [ "$rm_line" -lt "$host_line" ]'
t "only a freshly downloaded trial-inputs.env counts as fresh" eval '[ "$(grep -c "inputs_fresh=1" "$S")" = 1 ] && grep -qF "if fetch \"\$slot/trial-inputs.env\" \"\$inputs\"; then inputs_fresh=1;" "$S"'
t "idle slot removes leftover keys" eval 'awk "/No technical access listed/{f=1} f&&/api_keys_remove/{print; exit}" "$S" | grep -q api_keys_remove'
echo "$n checks, $([ $fail = 0 ] && echo all ok || echo FAILED)"
exit $fail
