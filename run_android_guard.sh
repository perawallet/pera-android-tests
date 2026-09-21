#!/usr/bin/env bash
# Android suite runner with the two things that kept invalidating baselines:
#   1. SECRETS SOURCED. MNEMONIC_25_WORD / MNEMONIC_24_WORD /
#      MNEMONIC_24_REKEYED_ACCOUNT are read from env by Resources/variables/common.resource.
#      A run without them fails 7 Onboarding/Rekey import tests for no reason - which is
#      exactly what polluted the 2026-08-22 baseline.
#   0. NO --processtimeout. The browserstack-sdk wrapper re-applies pabot's own 3600s
#      default, so passing it changes nothing; splitting long suites is the real fix.
#   2. PER-SUITE ISOLATION + timestamped output. One suite hanging, or a BrowserStack
#      observability blip, can no longer take the rest of the run with it, and a second
#      invocation cannot wipe the previous results.
set -uo pipefail
cd "$(dirname "$0")"
set -a; source /Users/anshoo/PeraAlgoWallet/.test-secrets.env 2>/dev/null; set +a
for v in MNEMONIC_25_WORD MNEMONIC_24_WORD MNEMONIC_24_REKEYED_ACCOUNT; do
  [ -z "${!v:-}" ] && echo "WARNING: $v is empty - import/rekey tests will fail for want of a fixture, not a bug"
done
OUT="${OUT:-results_and_$(date +%Y%m%d_%H%M%S)}"
mkdir -p "$OUT"; ln -sfn "$OUT" results_and_latest
STALL_SECS=600
HARDCAP_SECS=4200
SUITES="${SUITES:-$(ls Tests/*.robot | xargs -n1 basename | sed 's/\.robot//' | tr '\n' ' ')}"
# Run several suites at once. Measured: 25 suites are ~11 hours end to end one at a time, while
# the median suite is under half an hour — the wall clock was almost entirely idle waiting, not
# work. PARALLEL defaults to 3 rather than the full 5 BrowserStack allows, because that pool is
# shared with everyone else on the plan and a full-run hog would starve them.
PARALLEL="${PARALLEL:-3}"

run_suite() {
  s="$1"; log="$OUT/$s.log"
  echo "=== $s START $(date +%H:%M:%S) ==="
  browserstack-sdk robot --outputdir "$OUT/$s" --exclude ExcludeFromCI "Tests/$s.robot" > "$log" 2>&1 &
  pid=$!; start=$(date +%s)
  while kill -0 "$pid" 2>/dev/null; do
    sleep 30; now=$(date +%s)
    mtime=$(stat -f %m "$log" 2>/dev/null || echo "$now")
    if [ $(( now - mtime )) -ge "$STALL_SECS" ] || [ $(( now - start )) -ge "$HARDCAP_SECS" ]; then
      echo "=== $s KILLED (silent=$(( now-mtime ))s elapsed=$(( now-start ))s) ==="
      kill "$pid" 2>/dev/null; sleep 3; kill -9 "$pid" 2>/dev/null; break
    fi
  done
  wait "$pid" 2>/dev/null
  echo "=== $s END $(date +%H:%M:%S) ==="
}

# Longest suites first, so the tail of the run is short suites filling the last slots rather than
# one hour-long suite finishing alone.
ORDERED=$(for s in $SUITES; do printf '%s %s\n' "$(wc -l < "Tests/$s.robot" 2>/dev/null || echo 0)" "$s"; done | sort -rn | awk '{print $2}')

for s in $ORDERED; do
  while [ "$(jobs -rp | wc -l)" -ge "$PARALLEL" ]; do sleep 10; done
  run_suite "$s" &
  sleep 5   # stagger session creation; simultaneous starts get throttled
done
wait
echo "=== ALL ANDROID SUITES DONE $(date +%H:%M:%S) ==="
