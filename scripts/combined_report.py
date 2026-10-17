#!/usr/bin/env python3
"""One report for a device-test run, across platforms and suites.

report_summary.py answers "how did this one run go" for one platform. That is
what CI needs per job, but it is not what a reader needs: Android and iOS post
separately, so the state of device testing is never in one place and nobody sees
the two together. This produces the single summary.

Usage:
    combined_report.py <mode> <platform>=<glob-or-path> [<platform>=<...> ...]

    combined_report.py slack android=results/*/output.xml ios=ios-results/*/output.xml
    combined_report.py md     android=results/output.xml

Modes: slack (payload JSON on stdout) | md (step summary) | exitcode (1 if any
failed) | json (a small machine-readable summary on stdout).

`json` exists because nothing publishes a machine-readable result today. The CI
drops output.xml before the gh-pages push (it has reached 207MB and GitHub
rejects anything over 100MB) and keeps it only in a run artifact, which another
repository cannot read. A per-scenario summary is a few KB, so it can sit beside
the HTML report and be read later by whatever produces the cross-platform view.

A platform may be given several result files — one per suite, as CI produces when
it runs a process per suite — and they are merged. Context comes from the
environment, never interpolated into code: BUILD_LABEL, RUN_URL.
"""
import glob
import json
import os
import sys
from collections import OrderedDict

try:
    from defusedxml.ElementTree import parse
except Exception:  # pragma: no cover - defusedxml is optional
    from xml.etree.ElementTree import parse


def scenario_id(test):
    """The id: tag if the suite uses them, else the test name.

    Tagging scenarios is what lets the same case be compared across platforms;
    a suite without id: tags still reports, it just compares by name.
    """
    for tag in test.iter("tag"):
        text = (tag.text or "").strip()
        if text.startswith("id:"):
            return text[3:]
    return test.get("name")


def read(paths):
    """Merge result files into {scenario: status} plus counts.

    Takes Robot output.xml, or a summary.json this script wrote earlier. The
    second form is what lets the cross-platform report be produced somewhere
    that cannot read the other platform's run artifact — it reads the small
    summary each run published instead.
    """
    status, counts, missing = OrderedDict(), {"PASS": 0, "FAIL": 0, "SKIP": 0}, []
    for path in paths:
        try:
            if path.endswith(".json"):
                with open(path) as handle:
                    payload = json.load(handle)
                for entry in payload.get("platforms", {}).values():
                    for name, state in entry.get("scenarios", {}).items():
                        counts[state] = counts.get(state, 0) + 1
                        status[name] = state
                continue
            root = parse(path).getroot()
        except Exception as exc:
            missing.append(f"{path} ({exc.__class__.__name__})")
            continue
        for test in root.iter("test"):
            state = test.find("status").get("status")
            counts[state] = counts.get(state, 0) + 1
            status[scenario_id(test)] = state
    return status, counts, missing


def parse_args(argv):
    platforms = OrderedDict()
    for arg in argv:
        if "=" not in arg:
            sys.exit(f"Expected <platform>=<path>, got: {arg}\n\n{__doc__}")
        name, pattern = arg.split("=", 1)
        paths = sorted(glob.glob(pattern)) or ([pattern] if os.path.exists(pattern) else [])
        platforms.setdefault(name, []).extend(paths)
        if not paths:
            platforms[name] = platforms[name]  # keep the platform, report it as empty
    return platforms


def parity(results):
    """Scenarios that did not reach the same outcome on every platform.

    A scenario skipped everywhere is in parity: the suites skip deliberately when
    the environment cannot run something, and failing on that makes the report
    red every time, which is how a report stops being read.
    """
    if len(results) < 2:
        return []
    names = set()
    for status, _, _ in results.values():
        names |= set(status)
    odd = []
    for name in sorted(names):
        seen = {p: s.get(name, "MISSING") for p, (s, _, _) in results.items()}
        values = set(seen.values())
        if len(values) > 1 or values <= {"FAIL"}:
            odd.append((name, seen))
    return odd


def main(argv):
    mode = argv[0] if argv else "md"
    platforms = parse_args(argv[1:])
    if not platforms:
        sys.exit(__doc__)

    results = OrderedDict((p, read(paths)) for p, paths in platforms.items())
    total_fail = sum(c.get("FAIL", 0) for _, c, _ in results.values())
    no_results = [p for p, (s, _, _) in results.items() if not s]

    if mode == "exitcode":
        return 1 if (total_fail or no_results) else 0

    if mode == "json":
        json.dump(
            {
                "build": os.environ.get("BUILD_LABEL", ""),
                "run_url": os.environ.get("RUN_URL", ""),
                "platforms": {
                    name: {"counts": counts, "scenarios": status}
                    for name, (status, counts, _) in results.items()
                },
            },
            sys.stdout,
            indent=1,
            sort_keys=True,
        )
        return 0

    build = os.environ.get("BUILD_LABEL", "")
    run_url = os.environ.get("RUN_URL", "")
    odd = parity(results)

    rows = []
    for name, (status, counts, bad) in results.items():
        if not status:
            rows.append((name, "—", "—", "—", "no results"))
            continue
        rows.append((
            name,
            str(counts.get("PASS", 0)),
            str(counts.get("FAIL", 0)),
            str(counts.get("SKIP", 0)),
            f"{len(bad)} unreadable" if bad else "",
        ))

    if mode == "slack":
        icon = ":x:" if (total_fail or no_results) else ":white_check_mark:"
        head = f"{icon}  *Device tests*"
        if build:
            head += f"  ·  `{build}`"
        lines = [head]
        for name, p, f, s, note in rows:
            line = f"• *{name}* — passed {p} · failed {f} · skipped {s}"
            if note:
                line += f"  _({note})_"
            lines.append(line)
        if len(results) > 1:
            lines.append(
                f"Parity: {len(odd)} scenario(s) not in agreement"
                if odd else "Parity: every scenario agrees across platforms"
            )
            for name, seen in odd[:10]:
                lines.append("    `" + name + "` — " + ", ".join(f"{p} {v}" for p, v in seen.items()))
        if run_url:
            lines.append(f"<{run_url}|run>")
        json.dump({"text": "\n".join(lines)}, sys.stdout)
        return 0

    print("## Device tests" + (f" — `{build}`" if build else "") + "\n")
    print("| Platform | Passed | Failed | Skipped | |")
    print("|---|---:|---:|---:|---|")
    for name, p, f, s, note in rows:
        print(f"| {name} | {p} | {f} | {s} | {note} |")
    if len(results) > 1:
        print(f"\n### Parity — {len(odd)} scenario(s) not in agreement\n")
        if odd:
            print("| Scenario | " + " | ".join(results) + " |")
            print("|---" * (len(results) + 1) + "|")
            for name, seen in odd:
                print(f"| `{name}` | " + " | ".join(seen[p] for p in results) + " |")
        else:
            print("Every scenario reached the same outcome on every platform.")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
