#!/usr/bin/env python3
"""Composed-id audit — turn the drift gate's silence into a reviewable list.

check_testid_drift.py says "no unexplained ids" and that is not the same as "every id exists".
Its TEMPLATE-PREFIX rule accepts an id whenever ANY prefix of it (4 chars or more) is followed
by `${` somewhere in the app. The LEFTOVER is never checked against what the template can
actually produce, so a dead id is accepted whenever a live template happens to share its stem.

Device-caught 2026-11-12, and the reason this script exists:

    locator   view_contact_qr_button      -- does not exist, matched nothing, 2 cases failed
    app       view_contact_qr_${family}   -- CHAIN_FAMILIES = ['algorand', 'evm']

`view_contact_qr_` + `${` is in the app, so the gate accepted it. `button` is not a chain
family and never was. The gate was not lying; it cannot see this, by construction.

This script does not guess. It CLASSIFIES every referenced id by HOW it was resolved and prints
the template it leaned on plus the leftover, so a person can check the leftover against the
enum. LITERAL ids need no review. TEMPLATE-PREFIX ids are the ones that can rot invisibly.

Not a gate: it exits 0 always, needs the app checkout, and its output is a worklist, not a
verdict. Making it blocking would mean failing on every legitimately composed id.

Usage:  python3 scripts/audit_composed_ids.py [--app PATH] [--only-risky]
Dependency-free (stdlib only).
"""
import argparse
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "scripts"))
drift = __import__("check_testid_drift")


def classify(tid, app):
    """How, if at all, the app resolves this id. Order mirrors check_testid_drift.is_rendered."""
    if tid in app:
        return ("LITERAL", "", "")
    for cut in range(len(tid), 3, -1):
        stem = tid[:cut]
        m = re.search(re.escape(stem) + r"\$\{([A-Za-z0-9_.]+)\}", app)
        if m:
            return ("TEMPLATE-PREFIX", stem + "${" + m.group(1) + "}", tid[cut:])
        if re.search(re.escape(stem) + r"\$\{", app):
            return ("TEMPLATE-PREFIX", stem + "${...}", tid[cut:])
    for sep in ("-", "_"):
        idx = tid.rfind(sep)
        while idx > 0:
            head, tail = tid[:idx], tid[idx:]
            if head in app:
                if ("}" + tail) in app:
                    return ("COMPOSED-SUFFIX", "${...}" + tail, "")
                # BOTH ENDS dynamic: `${testID}_row_${index}` with testID defaulted in the
                # component, so neither end is written literally. Mirrors shape 4 of
                # check_testid_drift.is_rendered — without it this script reports ids the gate
                # already accepts, and an audit that cries wolf gets ignored, which is worse
                # than not having one.
                middle = re.sub(r"[A-Za-z0-9]+$", "", tail)
                if len(middle) > 1 and re.search(r"\}" + re.escape(middle) + r"\$\{", app):
                    return ("BOTH-ENDS", "${...}" + middle + "${...}", "")
            idx = tid.rfind(sep, 0, idx)
    return ("UNRESOLVED", "", "")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--app", default=os.environ.get("PERA_APP_SRC", drift.DEFAULT_APP))
    ap.add_argument("--only-risky", action="store_true",
                    help="print only ids resolved by a template prefix with a LEFTOVER")
    args = ap.parse_args()

    if not os.path.isdir(args.app):
        print("composed-id audit: app checkout not found at %s — skipped." % args.app)
        return 0
    app = drift.read_app(args.app)
    if not app:
        print("composed-id audit: no app sources read — skipped.")
        return 0

    found = {}
    for sub in ("Resources", "Tests"):
        for dirpath, _, files in os.walk(os.path.join(ROOT, sub)):
            for fn in files:
                if not fn.endswith((".resource", ".robot")):
                    continue
                path = os.path.join(dirpath, fn)
                with open(path, encoding="utf-8") as fh:
                    for ln, line in enumerate(fh, 1):
                        if line.lstrip().startswith("#"):
                            continue
                        for rx in drift.REFERENCE_RES:
                            for tid in rx.findall(line):
                                found.setdefault(tid, []).append(
                                    (os.path.relpath(path, ROOT), ln))

    buckets = {}
    for tid in sorted(found):
        kind, via, leftover = classify(tid, app)
        buckets.setdefault(kind, []).append((tid, via, leftover, found[tid][0]))

    total = len(found)
    print("composed-id audit: %d ids referenced\n" % total)
    for kind in ("LITERAL", "COMPOSED-SUFFIX", "BOTH-ENDS", "TEMPLATE-PREFIX", "UNRESOLVED"):
        rows = buckets.get(kind, [])
        print("  %-16s %4d" % (kind, len(rows)))
    print()

    # Narrow 108 template-prefix ids to the ones that can actually rot.
    #
    # A leftover usually looks like "<enumvalue>_<more literal>", e.g. account_network_ALGORAND_copy
    # against account_network_${chainId}: the trailing "_copy" is literal text the app must also
    # contain as "}_copy", and finding it means the composition is well formed — only the enum
    # value itself is taken on trust, and a wrong enum value is far rarer than a stale suffix.
    #
    # The dangerous shape is a leftover with NO such literal tail: the WHOLE leftover has to be a
    # value of the template variable. That is exactly view_contact_qr_button against
    # view_contact_qr_${family} — "button" had to be a chain family, and was not.
    risky = []
    for tid, via, leftover, where in buckets.get("TEMPLATE-PREFIX", []):
        if not leftover:
            continue
        rest = leftover[len(leftover.split("_")[0]):]
        if rest and ("}" + rest) in app:
            continue          # well-formed: the literal tail is in the app too
        risky.append((tid, via, leftover, where))
    print("REVIEW THESE — resolved only by a template prefix, with a leftover the gate never")
    print("checked against the template's real values (%d):\n" % len(risky))
    for tid, via, leftover, where in risky:
        print("  %-44s" % tid)
        print("      app template : %s" % via)
        print("      leftover     : %r   <- must be a value that template can produce" % leftover)
        print("      first use    : %s:%d" % where)
        print()

    if not args.only_risky:
        unres = buckets.get("UNRESOLVED", [])
        if unres:
            print("UNRESOLVED (the drift gate reports these separately):")
            for tid, _, _, where in unres:
                print("  %-44s %s:%d" % (tid, where[0], where[1]))
    return 0


if __name__ == "__main__":
    sys.exit(main())
