#!/usr/bin/env bash
# verify: the one command that proves a head (bot-ops tools/prove.py runs ./verify.sh for repos it has no entry for).
# Same check CI runs (.github/workflows/check.yml).
set -euo pipefail
cd "$(dirname "$0")"
exec scripts/check-baseline.sh
