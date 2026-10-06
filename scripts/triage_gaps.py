#!/usr/bin/env python3
"""Inter-test gap triage — separate ENVIRONMENTAL stalls from real failures before blaming a build.

Robot records starttime/endtime per test. The gap BETWEEN tests is time no keyword owned: suite
teardown, the harness, or the device doing nothing. A normal gap in this repo is 3-10 seconds.
A gap of minutes means the session stalled, and in a suite whose cases share state that single
stall shows up as a run of failures whose leaf errors all say "element did not appear" -- which
reads exactly like a broken build and is not one.

Worked example (ContactsTest, RC v7.1.8-rc.3, 2026-10-06):

    run                 result   wall   max gap
    rc2_135550          13/13    234s     10s
    rc3_092756          13/13    264s      6s
    rc3_verify_083533   13/13    220s      4s
    rc3_full             6/13    816s    466s   <- 7m46s stall after case 6

Same build, same browserstack.yml (only the app hash differed). Seven red tests, zero product
defects. Without this view the obvious conclusion is "rc.3 broke Contacts".

Read it like this:
  STALL  a gap > 120s. Treat every failure AFTER it as suspect until re-run; triage the stall
         itself, not the leaf error. If the suite chains state, add `Ensure On ...` guards (see
         ContactsTest) so the next run loses one case instead of all of them.
  slow   median gap > 20s. The device pool is degraded; failures are less trustworthy than usual
         and timings should not be compared against a healthy baseline.
  blank  gaps are normal -- failures here are worth triaging as real.

Usage:  python3 scripts/triage_gaps.py results_<run>/        # all chunks in a run
        python3 scripts/triage_gaps.py results_a/ results_b/ # compare runs
Dependency-free (stdlib only).
"""
import datetime
import glob
import os
import sys
import xml.etree.ElementTree as ET

STALL_SECS = 120
SLOW_MEDIAN_SECS = 20


def _t(value):
    return datetime.datetime.strptime(value, "%Y%m%d %H:%M:%S.%f")


def rows(root):
    for path in sorted(glob.glob(os.path.join(root, "*", "output.xml")) + glob.glob(os.path.join(root, "output.xml"))):
        name = os.path.basename(os.path.dirname(path)) or root
        try:
            tree = ET.parse(path).getroot()
        except ET.ParseError:
            # A run killed mid-write leaves truncated XML; report it rather than crashing the triage.
            yield name, None
            continue
        spans = []
        for test in tree.iter("test"):
            status = test.find("status")
            if status is not None and status.get("starttime") and status.get("endtime"):
                spans.append((status.get("starttime"), status.get("endtime"), status.get("status")))
        yield name, spans


def main():
    roots = sys.argv[1:] or ["."]
    print(f"{'chunk':<30}{'result':>9}  {'wall':>6} {'maxgap':>7} {'medgap':>7}  note")
    stalls = []
    for root in roots:
        for name, spans in rows(root):
            if spans is None:
                print(f"{name:<30}{'?':>9}  {'':>6} {'':>7} {'':>7}  unreadable output.xml (run killed mid-write?)")
                continue
            if not spans:
                continue
            passed = sum(1 for s in spans if s[2] == "PASS")
            wall = (_t(spans[-1][1]) - _t(spans[0][0])).total_seconds()
            gaps = [(_t(spans[i + 1][0]) - _t(spans[i][1])).total_seconds() for i in range(len(spans) - 1)] or [0.0]
            mx, md = max(gaps), sorted(gaps)[len(gaps) // 2]
            note = "STALL" if mx > STALL_SECS else ("slow" if md > SLOW_MEDIAN_SECS else "")
            if note == "STALL":
                stalls.append((name, mx))
            print(f"{name:<30}{passed}/{len(spans):<8}  {wall:6.0f} {mx:7.0f} {md:7.0f}  {note}")
    if stalls:
        print("\nSTALLS FOUND — do not read the failures after these as product defects without a re-run:")
        for name, mx in stalls:
            print(f"  {name}: {mx:.0f}s with no keyword running")
    return 0


if __name__ == "__main__":
    sys.exit(main())
