#!/usr/bin/env bash
# scripts/apply-browserstack-app.sh
# Points browserstack.yml at a specific uploaded build.
#
# The committed `app:` is a manually uploaded build, so it goes stale the moment
# the app changes and a scheduled run quietly tests an old binary. CI uploads a
# fresh artifact and exports BROWSERSTACK_APP so the suite runs against the
# build actually being shipped. No-op when unset, so local runs keep using the
# pinned default.
#
# The value is validated before it is written: an app id can arrive from a
# repository_dispatch client_payload, which is attacker-influenced input.
set -euo pipefail

CONFIG="${BROWSERSTACK_CONFIG_FILE:-browserstack.yml}"

if [ -z "${BROWSERSTACK_APP:-}" ]; then
  echo "BROWSERSTACK_APP not set — using the app pinned in ${CONFIG}"
  exit 0
fi

# [[ =~ ]] and not `grep -qE`: grep anchors per LINE, so a multi-line value
# whose second line happens to be a valid id passes, and the rest is then
# carried into the rewrite below. bash's =~ anchors to the whole string.
if [[ ! "$BROWSERSTACK_APP" =~ ^bs://[a-f0-9]{32,64}$ ]]; then
  echo "Error: BROWSERSTACK_APP must be a bs:// app id, got '${BROWSERSTACK_APP}'" >&2
  exit 1
fi

if [ ! -f "$CONFIG" ]; then
  echo "Error: ${CONFIG} not found" >&2
  exit 1
fi

if ! grep -qE '^app:' "$CONFIG"; then
  echo "Error: no 'app:' key in ${CONFIG} to replace" >&2
  exit 1
fi

# awk -v and not sed: sed would splice the value into its own script text, so a
# crafted value becomes extra sed commands. Passed as an awk variable it is data
# and can never be executed, independent of the validation above.
# A temp file rather than -i, which is a GNU extension.
tmp=$(mktemp)
awk -v app="$BROWSERSTACK_APP" '/^app:/ { print "app: " app; next } { print }' "$CONFIG" >"$tmp"
mv "$tmp" "$CONFIG"

echo "Pointed ${CONFIG} at ${BROWSERSTACK_APP}"
