#!/usr/bin/env python3
"""Regenerate docs/COVERAGE.md from the suites' resolved tags.

Runs a Robot Framework dry-run (so Force Tags are resolved exactly as CI sees
them), then counts per suite. Run from the repo root:

    python3 scripts/gen_coverage.py          # rewrite docs/COVERAGE.md
    python3 scripts/gen_coverage.py --check   # exit 1 if COVERAGE.md is stale

Keeps the matrix honest without a hand-edit — the reason it drifted before.
"""
import os
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PLATFORM = "iOS" if "ios" in os.path.basename(ROOT).lower() else "Android"
COVERAGE = os.path.join(ROOT, "docs", "COVERAGE.md")


def resolved_tags_xml():
    fd, path = tempfile.mkstemp(suffix=".xml")
    os.close(fd)
    subprocess.run(
        ["robot", "--dryrun", "--output", path, "--report", "NONE", "--log",
         "NONE", os.path.join(ROOT, "Tests")],
        check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
    )
    return path


def build():
    xml = resolved_tags_xml()
    root = ET.parse(xml).getroot()
    os.unlink(xml)
    parent = {c: p for p in root.iter() for c in p}
    suites, total = {}, dict(tot=0, p0=0, p1=0, p2=0, rc=0, ci=0)
    for test in root.iter("test"):
        tags = {t.text.lower() for t in test.findall("tag") if t.text}
        el = test
        name = "?"
        while el is not None:
            if el.tag == "suite" and el.get("source", "").endswith(".robot"):
                name = os.path.basename(el.get("source"))[:-6]
                break
            el = parent.get(el)
        s = suites.setdefault(name, dict(tot=0, p0=0, p1=0, p2=0, rc=0, ci=0))
        s["tot"] += 1
        for pr in ("p0", "p1", "p2"):
            if pr in tags:
                s[pr] += 1
        if "rc" in tags:
            s["rc"] += 1
        if "excludefromci" not in tags:
            s["ci"] += 1
    for s in suites.values():
        for k in total:
            total[k] += s[k]
    lines = [
        f"# Coverage Matrix — {PLATFORM}", "",
        "Generated from the suite tags (`docs/CLASSIFICATION.md`) via a dry-run — "
        f"regenerate with `python3 scripts/gen_coverage.py`. "
        f"**{len(suites)} suites · {total['tot']} cases · {total['ci']} run in CI "
        f"· {total['rc']} in the RC mandatory set.**", "",
        "| Suite | Total | p0 | p1 | p2 | rc | In CI |",
        "|---|---:|---:|---:|---:|---:|---:|",
    ]
    for n in sorted(suites):
        s = suites[n]
        lines.append(f"| {n} | {s['tot']} | {s['p0']} | {s['p1']} | {s['p2']} "
                     f"| {s['rc']} | {s['ci']} |")
    lines.append(f"| **Total** | **{total['tot']}** | **{total['p0']}** "
                 f"| **{total['p1']}** | **{total['p2']}** | **{total['rc']}** "
                 f"| **{total['ci']}** |")
    return "\n".join(lines) + "\n"


def main():
    new = build()
    if "--check" in sys.argv:
        cur = open(COVERAGE, encoding="utf-8").read() if os.path.exists(COVERAGE) else ""
        if cur != new:
            print("docs/COVERAGE.md is stale — run: python3 scripts/gen_coverage.py")
            sys.exit(1)
        print("docs/COVERAGE.md is current.")
        return
    open(COVERAGE, "w", encoding="utf-8").write(new)
    print(f"wrote {os.path.relpath(COVERAGE, ROOT)}")


if __name__ == "__main__":
    main()
