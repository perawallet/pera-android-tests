#!/usr/bin/env python3
"""Cross-repo id check — catch a drift fix that landed on one platform and not the other.

The app is shared, so an id that drifts drifts for BOTH suites. A fix for it is therefore a
two-repo change, and nothing enforced that.

Missed exactly this on 2026-11-12: `view_contact_qr_button` was corrected to
`view_contact_qr_algorand` on Android and left stale on iOS, where it was live in ContactsTest and
would have timed out. The per-repo audit had it in its review list and I read only the unresolved
bucket. The cross-repo view makes it a one-line answer instead of a careful read:

    view_contact_qr   android only : view_contact_qr_algorand
                      ios only     : view_contact_qr_button

WHAT IT LOOKS FOR: two ids sharing a stem where each repo has one the other does not. That is the
signature of one side being updated. An id present in only one repo is NOT reported — plenty are
legitimately platform-specific, and flagging those would bury the real signal.

WHAT IT CANNOT DO: it compares the suites to each other, not to the app. Both can be stale in the
same way and this stays quiet. Pair it with audit_composed_ids.py, which compares against app
source.

Not a gate: needs both checkouts, exits 0 always, output is a worklist.

Usage:  python3 scripts/check_cross_repo_ids.py [--other ../pera-ios-tests]
Dependency-free (stdlib only).
"""
import argparse
import collections
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEFAULT_OTHER = os.path.join(os.path.dirname(ROOT), "pera-ios-tests")
if os.path.basename(ROOT).startswith("pera-ios"):
    DEFAULT_OTHER = os.path.join(os.path.dirname(ROOT), "pera-android-tests")


def referenced(repo):
    sys.path.insert(0, os.path.join(repo, "scripts"))
    sys.modules.pop("check_testid_drift", None)
    try:
        drift = __import__("check_testid_drift")
    finally:
        sys.path.pop(0)
    found = set()
    for sub in ("Resources", "Tests"):
        for dirpath, _, files in os.walk(os.path.join(repo, sub)):
            for fn in files:
                if not fn.endswith((".resource", ".robot")):
                    continue
                with open(os.path.join(dirpath, fn), encoding="utf-8") as fh:
                    for line in fh:
                        if line.lstrip().startswith("#"):
                            continue
                        for rx in drift.REFERENCE_RES:
                            found.update(rx.findall(line))
    return found


def stem(tid):
    """Everything but the last segment. Needs 3+ segments, or `a_b` pairs every unrelated id."""
    parts = tid.replace("-", "_").split("_")
    return "_".join(parts[:-1]) if len(parts) > 2 else None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--other", default=DEFAULT_OTHER)
    args = ap.parse_args()

    if not os.path.isdir(os.path.join(args.other, "Resources")):
        print("cross-repo ids: other checkout not found at %s — skipped." % args.other)
        return 0

    mine, theirs = referenced(ROOT), referenced(args.other)
    here, there = os.path.basename(ROOT), os.path.basename(args.other)

    by_mine, by_theirs = collections.defaultdict(set), collections.defaultdict(set)
    for tid in mine:
        s = stem(tid)
        if s:
            by_mine[s].add(tid)
    for tid in theirs:
        s = stem(tid)
        if s:
            by_theirs[s].add(tid)

    hits = []
    for s in set(by_mine) & set(by_theirs):
        only_mine, only_theirs = by_mine[s] - by_theirs[s], by_theirs[s] - by_mine[s]
        if only_mine and only_theirs:
            hits.append((s, sorted(only_mine), sorted(only_theirs)))

    print("cross-repo ids: %d referenced here, %d there, %d shared"
          % (len(mine), len(theirs), len(mine & theirs)))
    if not hits:
        print("cross-repo ids OK — no stem where each repo has an id the other does not.")
        return 0

    print("\nSame stem, different ids — one side is probably stale (%d):\n" % len(hits))
    for s, only_mine, only_theirs in sorted(hits):
        print("  %s" % s)
        print("      %-22s %s" % (here + " only:", ", ".join(only_mine)))
        print("      %-22s %s" % (there + " only:", ", ".join(only_theirs)))
    print("\nCheck both against app source before changing either — the app is shared, so the\n"
          "id that is right is right for both suites.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
