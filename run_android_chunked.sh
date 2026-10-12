#!/usr/bin/env bash
# Android runner that cannot lose a suite to pabot's 3600s cap.
#
# Why this exists: the browserstack-sdk wrapper runs robot through pabot and re-applies
# pabot's own 3600s processtimeout, ignoring --processtimeout. In the rc.2 run that killed
# NINE suites - SwapFormTest finished all 15 of its tests and still reported 0/0 because the
# process died before results were merged. The fix is to keep every invocation short: each
# suite is split into chunks sized from its MEASURED seconds/test (chunk_plan.py), so no
# single process approaches the cap. Chunk 2 of a suite re-runs Suite Setup, which also gives
# it a clean device state instead of inheriting a cascade from chunk 1.
set -uo pipefail
cd "$(dirname "$0")"
set -a; source /Users/anshoo/PeraAlgoWallet/.test-secrets.env 2>/dev/null; set +a
for v in MNEMONIC_25_WORD MNEMONIC_24_WORD MNEMONIC_24_REKEYED_ACCOUNT; do
  [ -z "${!v:-}" ] && echo "WARNING: $v empty - import/rekey tests will fail for want of a fixture, not a bug"
done

OUT="${OUT:-results_and_$(date +%Y%m%d_%H%M%S)}"
mkdir -p "$OUT"; ln -sfn "$OUT" results_and_latest
PARALLEL="${PARALLEL:-5}"     # BrowserStack plan cap is 5; 3 gave only 2.1x effective parallelism
STALL_SECS=900                # no log write for this long => wedged
HARDCAP_SECS=3000             # below pabot's 3600 so we kill cleanly and keep partial results

NAMEDIR="$OUT/.testnames"
echo "=== PLAN ==="; python3 chunk_plan.py "$NAMEDIR" | tee "$OUT/chunk_plan.tsv" | \
  awk -F'\t' '{printf "  %-26s %2s tests, %s chunk(s)\n",$1,$2,$4}'
echo "=== START $(date +%H:%M:%S) | parallel=$PARALLEL ==="

run_chunk() {
  local suite="$1" idx="$2"; shift 2
  local tag="${suite}__c${idx}"
  local log="$OUT/${tag}.log"
  local args=(); local t
  for t in "$@"; do args+=(--test "$t"); done
  echo "=== $tag START $(date +%H:%M:%S) ($# tests) ==="
  browserstack-sdk robot --outputdir "$OUT/$tag" --exclude ExcludeFromCI \
    "${args[@]}" "Tests/${suite}.robot" > "$log" 2>&1 &
  local pid=$! start; start=$(date +%s)
  while kill -0 "$pid" 2>/dev/null; do
    sleep 30; local now mtime; now=$(date +%s)
    mtime=$(stat -f %m "$log" 2>/dev/null || echo "$now")
    if [ $(( now - mtime )) -ge "$STALL_SECS" ] || [ $(( now - start )) -ge "$HARDCAP_SECS" ]; then
      echo "=== $tag KILLED (silent=$(( now-mtime ))s elapsed=$(( now-start ))s) ==="
      kill "$pid" 2>/dev/null; sleep 3; kill -9 "$pid" 2>/dev/null; break
    fi
  done
  wait "$pid" 2>/dev/null
  echo "=== $tag END $(date +%H:%M:%S) ==="
}

# Heaviest suites first so the tail of the run is short chunks, not one long straggler.
# NB bash 3.2: no mapfile, and a `sort | while` pipeline would run the loop in a subshell where
# `jobs -rp` sees nothing and the final `wait` returns immediately. Redirect, don't pipe.
sort -t"$(printf '\t')" -k2,2nr "$OUT/chunk_plan.tsv" > "$OUT/.plan_sorted.tsv"

while IFS="$(printf '\t')" read -r suite total size chunks; do
  [ -z "$suite" ] && continue
  namefile="$NAMEDIR/$suite.txt"
  if [ ! -s "$namefile" ]; then
    echo "=== $suite SKIPPED (fully ExcludeFromCI) ==="
    continue
  fi
  NAMES=()
  while IFS= read -r line; do
    [ -n "$line" ] && NAMES+=("$line")
  done < "$namefile"
  i=0; n=1
  while [ "$i" -lt "${#NAMES[@]}" ]; do
    slice=("${NAMES[@]:$i:$size}")
    while [ "$(jobs -rp | wc -l)" -ge "$PARALLEL" ]; do sleep 10; done
    run_chunk "$suite" "$n" "${slice[@]}" &
    sleep 5                         # stagger session creation; simultaneous starts get throttled
    i=$(( i + size )); n=$(( n + 1 ))
  done
done < "$OUT/.plan_sorted.tsv"

wait
echo "=== ALL ANDROID CHUNKS DONE $(date +%H:%M:%S) ==="
