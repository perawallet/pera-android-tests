#!/usr/bin/env python3
"""Summarise a Robot Framework results/output.xml for CI.

Modes (argv[1]): md (GitHub step summary) | slack (Slack payload JSON to stdout) | exitcode (1 if fails).
Context comes from the environment (no interpolation into code — injection-safe):
RUN_LABEL, PLATFORM, RUN_URL, RUN_NUMBER.
"""
import os
import sys
import json

# output.xml is our own Robot-generated output (trusted), but prefer defusedxml if present.
try:
    from defusedxml.ElementTree import parse
except Exception:  # pragma: no cover
    from xml.etree.ElementTree import parse

OUT = "results/output.xml"
mode = sys.argv[1] if len(sys.argv) > 1 else "md"
label = os.environ.get("RUN_LABEL", "Test run")
platform = os.environ.get("PLATFORM", "")
run_url = os.environ.get("RUN_URL", "")
run_number = os.environ.get("RUN_NUMBER", "")
build_label = os.environ.get("BUILD_LABEL", "")  # e.g. "v7.0.2-RC.2 (10331)"; set from the dispatch payload

# "start" mode runs BEFORE the suite, so there is no output.xml yet — emit the
# kickoff Slack payload from the environment and exit before counts().
if mode == "start":
    text = f":arrow_forward:  *{platform} — {label}* started"
    if build_label:
        text += f"  ·  `{build_label}`"
    text += f"  ·  <{run_url}|run>"
    json.dump({"text": text}, sys.stdout)
    sys.exit(0)


def counts():
    root = parse(OUT).getroot()
    tests = list(root.iter("test"))
    fails = [t.get("name") for t in tests if t.find("status").get("status") == "FAIL"]
    skips = [t for t in tests if t.find("status").get("status") == "SKIP"]
    passed = len(tests) - len(fails) - len(skips)
    return passed, fails, len(skips), len(tests)


try:
    passed, fails, nskip, total = counts()
except Exception as exc:  # no results (run crashed before writing output.xml)
    if mode == "exitcode":
        sys.exit(1)
    if mode == "slack":
        json.dump({"text": f":warning:  *{platform} — {label}* produced no results. <{run_url}|Run>"}, sys.stdout)
    else:
        print(f"No results to summarise ({exc}).")
    sys.exit(0)

if mode == "exitcode":
    sys.exit(1 if fails else 0)

if mode == "slack":
    icon = ":white_check_mark:" if not fails else ":x:"
    header = f"{icon}  *{platform} — {label}*"
    if build_label:
        header += f"  ·  `{build_label}`"
    lines = [
        header,
        f"Passed {passed}  ·  Failed {len(fails)}  ·  Skipped {nskip}  ·  Total {total}",
        f"<{run_url}|Run> · report: gh-pages/reports/{run_number}",
    ]
    if fails:
        lines.append("Failed: " + ", ".join(f"`{n}`" for n in fails[:15]))
    json.dump({"text": "\n".join(lines)}, sys.stdout)
    sys.exit(0)

# markdown
print(f"## {platform} — {label}\n")
print("| Passed | Failed | Skipped | Total |")
print("|-------:|-------:|--------:|------:|")
print(f"| {passed} | {len(fails)} | {nskip} | {total} |\n")
if fails:
    print("### Failed\n")
    for name in fails:
        print(f"- `{name}`")
