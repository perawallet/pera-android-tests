#!/usr/bin/env python3
"""Record a device run's results, so `reliability:stable` stops being a claim and becomes evidence.

A test tagged reliability:stable asserts that the committed code passes on a real device. Until
now that was my word for it, written into a tag by hand. Today that word was wrong twice in one
session: a recipient locator reasoned across from another screen matched nothing on device, and a
bare tap that a green run had already "proved" would have pressed HOME on any device where the row
sat lower. Neither could have been caught by reading the suite.

So the tag needs a source other than intent. This writes that source FROM a Robot output.xml --
the artifact a run produces, not a file anyone types. Pair it with check_stable_claims.py, which
refuses a NEW stable claim that has no PASS recorded here.

What this does and does not buy: it removes the ACCIDENTAL overclaim -- marking something stable
because the path looked right, or because an earlier version of it passed. It does not stop anyone
determined to fabricate an output.xml. That is the honest limit, and it is the right bar: the
failure being prevented is a confident mistake, not fraud.

Records the BUILD too. A case verified on a build that predates the screen it exercises proved
nothing about today's app, and the ledger should say which binary the evidence came from.

Usage:
    python3 scripts/record_device_run.py <output.xml> --build bs://<id>
    python3 scripts/record_device_run.py --show            # print the ledger
Dependency-free (stdlib only).
"""
import argparse
import datetime
import json
import os
import sys
import xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEDGER = os.path.join(ROOT, "scripts", "device_verification.json")


def load():
    if not os.path.exists(LEDGER):
        return {}
    with open(LEDGER, encoding="utf-8") as fh:
        return json.load(fh)


def save(data):
    with open(LEDGER, "w", encoding="utf-8") as fh:
        json.dump(data, fh, indent=2, sort_keys=True)
        fh.write("\n")


def record(xml_path, build):
    root = ET.parse(xml_path).getroot()
    # The RUNTIME the evidence came from, taken from the run's own output rather than from
    # whatever the recorder believes it used. Robot writes it as e.g.
    # "Rebot 7.4.2 (Python 3.13.6 on darwin)".
    #
    # Why it belongs beside the build id: a pass proves "this code, on this build, under THIS
    # runtime". A Robot major-version difference can hide an unresolved keyword, so a pass under
    # one version is not automatically a pass under another — and on 2026-11-12 the only
    # interpreter that could reach the iOS suites carried RF 6.1.1 against a pinned 7.4.2, which
    # is precisely the case this field makes visible instead of silently averaging away.
    runtime = root.get("generator") or "unknown"
    data = load()
    seen = {"PASS": 0, "FAIL": 0, "SKIP": 0}
    for test in root.iter("test"):
        status_el = test.find("status")
        if status_el is None:
            continue
        status = status_el.get("status")
        seen[status] = seen.get(status, 0) + 1
        name = test.get("name")
        if status != "PASS":
            # A failing run must not silently keep an older PASS alive: the whole point is that the
            # ledger describes the code as it stands. Drop the entry and let the gate ask again.
            data.pop(name, None)
            continue
        data[name] = {
            "build": build,
            "runtime": runtime,
            "recorded": datetime.date.today().isoformat(),
        }
    save(data)
    return seen


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("output_xml", nargs="?")
    ap.add_argument("--build", help="BrowserStack app id the run used, e.g. bs://abc123")
    ap.add_argument("--show", action="store_true")
    args = ap.parse_args()

    if args.show:
        data = load()
        if not data:
            print("device-verification ledger is empty")
            return 0
        for name in sorted(data):
            e = data[name]
            print(f"  PASS  {e['recorded']}  {e['build']}")
            print(f"        {e.get('runtime', '(runtime not recorded)')}  {name}")
        print(f"{len(data)} case(s) with a recorded device PASS")
        return 0

    if not args.output_xml or not args.build:
        ap.error("need <output.xml> and --build (or --show)")
    if not args.build.startswith("bs://"):
        ap.error("--build must be the bs:// app id the run actually used")

    seen = record(args.output_xml, args.build)
    print(f"recorded from {args.output_xml}: " + ", ".join(f"{k}={v}" for k, v in seen.items() if v))
    print(f"ledger: {os.path.relpath(LEDGER, ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
