#!/usr/bin/env bash
# The Iru profile "Sable: App Management (Terminal, Ghostty)" pre-grants App Management (SystemPolicyAppBundles) only,
# Allow, to exactly Terminal and Ghostty, each pinned to its designated requirement. Usage: tests/test-app-management-pppc.sh [repo-dir]
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
if [ $# -gt 0 ]; then repo=$1; fi
python3 -I - "$repo/mdm/app-management-pppc.mobileconfig" "$repo/docs/iru.md" "$repo/docs/new-mac-runbook.md" <<'PY'
import plistlib, re, sys
d = plistlib.load(open(sys.argv[1], "rb"))
assert d["PayloadScope"] == "System" and d["PayloadType"] == "Configuration"
assert len(d["PayloadContent"]) == 1
p = d["PayloadContent"][0]
assert p["PayloadType"] == "com.apple.TCC.configuration-profile-policy"
s = p["Services"]
assert set(s) == {"SystemPolicyAppBundles"}, set(s)
want = {
    "com.apple.Terminal": 'identifier "com.apple.Terminal" and anchor apple',
    "com.mitchellh.ghostty": 'identifier "com.mitchellh.ghostty" and anchor apple generic and certificate 1[field.1.2.840.113635.100.6.2.6] /* exists */ and certificate leaf[field.1.2.840.113635.100.6.1.13] /* exists */ and certificate leaf[subject.OU] = "24VZTF6M5V"',
}
got = {e["Identifier"]: e for e in s["SystemPolicyAppBundles"]}
assert set(got) == set(want) and len(s["SystemPolicyAppBundles"]) == 2, sorted(got)
for i, e in got.items():
    assert e["Authorization"] == "Allow" and e["IdentifierType"] == "bundleID" and e["StaticCode"] is False, i
    assert e["CodeRequirement"] == want[i], i
ids = [p["PayloadUUID"], d["PayloadUUID"]]
assert len(set(ids)) == 2 and all(re.match(r"^[0-9A-F-]{36}$", x) for x in ids), ids
iru = open(sys.argv[2]).read()
assert 'Custom Profile "Sable: App Management (Terminal, Ghostty)"' in iru and "mdm/app-management-pppc.mobileconfig" in iru
assert "Sable: App Management (Terminal, Ghostty)" in open(sys.argv[3]).read()
print("ok app-management PPPC profile")
PY
