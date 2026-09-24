#!/usr/bin/env bash
# Run the Lint workflow's gates with the versions CI actually installs.
#
# Robocop's formatter parses through Robot Framework, so its output depends on the RF version it
# runs against. A machine with a different RF than requirements.txt pins will report a clean tree
# and still turn CI red — which is exactly how a tags block that RF 6.1.1 accepted and RF 7.4.2
# reformats reached main. This script refuses to report success when the versions differ, because
# a green run against the wrong toolchain is worse than no run at all.
set -uo pipefail
cd "$(dirname "$0")/.."

PY="${PY:-./.venv/bin/python}"
[ -x "$PY" ] || PY=python3

want_rf=$(sed -n 's/^robotframework==\(.*\)$/\1/p' requirements.txt | head -1)
want_rc=$(sed -n 's/.*robotframework-robocop==\([0-9.]*\).*/\1/p' .github/workflows/lint.yml | head -1)
got_rf=$("$PY" -c 'import robot;print(robot.version.VERSION)' 2>/dev/null)
got_rc=$("$PY" -c 'import robocop;print(robocop.__version__)' 2>/dev/null)

drift=0
[ "$got_rf" = "$want_rf" ] || { echo "MISMATCH robotframework: local '$got_rf' vs pinned '$want_rf'"; drift=1; }
[ "$got_rc" = "$want_rc" ] || { echo "MISMATCH robocop:         local '$got_rc' vs CI '$want_rc'"; drift=1; }
if [ "$drift" -ne 0 ]; then
  echo
  echo "Refusing to report a verdict: the formatter would parse through a different Robot Framework"
  echo "than CI uses, so a pass here would say nothing about the Lint job. Point PY= at an"
  echo "interpreter with those versions, e.g.  PY=./.venv/bin/python $0"
  exit 2
fi

rc=0
echo "=== format --check (blocking in CI) ==="
"$PY" -m robocop format --check Tests/ Resources/ || rc=1
echo "=== lint check (report-only in CI) ==="
"$PY" -m robocop check Tests/ Resources/ || true
echo "=== variable-scope gate (blocking in CI) ==="
python3 scripts/check_variable_scope.py || rc=1
echo "=== send-address gate (blocking in CI) ==="
python3 scripts/check_send_addresses.py || rc=1
echo "=== value-assertion gate (blocking in CI) ==="
python3 scripts/check_value_assertions.py || rc=1
echo "=== tap-safety gate (blocking in CI) ==="
python3 scripts/check_tap_safety.py || rc=1
exit "$rc"
