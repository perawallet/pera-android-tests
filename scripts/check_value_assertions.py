#!/usr/bin/env python3
"""Value-assertion gate — a test that reaches a money screen must assert a VALUE, not just a screen.

The suites are overwhelmingly existence-checked: repo-wide there are ~700 `Page Should Contain
Element` / `Wait Until Page Contains Element` calls against a handful of value-level assertions.
That means a build which renders every correct screen with the WRONG NUMBERS passes the whole
suite -- wrong balance, wrong amount, wrong fee, wrong recipient, all green. For a wallet that is
the most expensive blind spot available, and it is exactly the "money values are never asserted"
finding from the repo audit.

This gate makes it a build failure. A test whose call graph reaches a money context (balance,
amount, fee, portfolio, quote, price) must also reach at least one value-level assertion.

Existence assertions deliberately do NOT count. `Page Should Contain Element ${BALANCE}` proves a
balance element rendered; it says nothing about what it says.

BASELINE: the repo starts with many violations that cannot all be fixed at once -- several live in
funded tiers that need live TESTNET balance and a dispatched build. `scripts/value_assertions_baseline.txt`
records the known-unfixed set so the gate is enforceable TODAY: it fails on anything new or newly
regressed, and prints the baseline as visible debt rather than hiding it. Shrinking that file is the
work; nothing may be added to it without the same review as any other test change.

Usage:  python3 scripts/check_value_assertions.py            # exits 1 on a NEW violation
        python3 scripts/check_value_assertions.py --report   # full picture, always exits 0
        python3 scripts/check_value_assertions.py --write-baseline
Dependency-free (stdlib only).
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BASELINE = os.path.join(ROOT, "scripts", "value_assertions_baseline.txt")

# A test is "money context" when its call graph touches an IDENTIFIER naming money -- a locator
# variable like ${SWAP_PAY_AMOUNT} or a keyword like `Collect Account Balances`. Matched against
# identifiers, never prose: an early version scanned raw text and flagged a confetti-animation test
# because a nearby COMMENT contained the English word "quote". Comments are stripped, and a bare
# word in a docstring can no longer make a test look like it handles money.
MONEY_WORDS = r"(balance|amount|portfolio|fee|quote|price|payout|usd_value|fiat)"
# ${SWAP_PAY_AMOUNT}, ${ACC_BALANCE_TEXT} ...
MONEY_VAR_RE = re.compile(r"\$\{[^}]*" + MONEY_WORDS + r"[^}]*\}", re.I)
# `Collect Account Balances`, `Verify Swap Quote` ... a keyword call, not a sentence.
MONEY_KW_RE = re.compile(r"^\s*[A-Za-z][\w .'-]*\b" + MONEY_WORDS + r"\b[\w .'-]*(\s{2,}|\s*$)", re.I)


def strip_comments(text):
    """Robot comments are noise for intent detection and were a live false-positive source."""
    out = []
    for line in text.splitlines():
        stripped = line.split("#", 1)[0] if line.lstrip().startswith("#") else re.sub(r"\s{2,}#.*$", "", line)
        out.append(stripped)
    return "\n".join(out)


def is_money_context(text):
    text = strip_comments(text)
    if MONEY_VAR_RE.search(text):
        return True
    return any(MONEY_KW_RE.match(l) for l in text.splitlines())

# What counts as proof.
#
# The rule is deliberately simple, after two narrower versions produced false positives: ANY
# `Should ...` assertion counts, because every one of them compares something. What does NOT count is
# the existence family, which only proves an element rendered -- `Page Should Contain Element
# ${BALANCE}` says a balance element exists, never what it says.
#
# Narrower rules kept mis-firing on tests that were already doing the right thing through helpers:
# S-B-09 reads the receive amount with Get Text and asserts a decimal point; S-E-06 pulls the row
# text through Extract Price and asserts it is not None. Both are exactly what this gate wants, and
# both were wrongly flagged when it matched on a hand-listed set of assertion keywords.
# The `(?:\.\.\.\s+)?` is load-bearing and must match ANY_ASSERT_RE's. Without it a
# `Page Should Contain Element` written on a CONTINUATION line escaped this filter while
# ANY_ASSERT_RE (which always allowed the prefix) still credited it -- so an existence check
# counted as a value assertion purely because of where it sat on the line. Measured 2026-11-09:
# `Close Account Switcher` carries one as the argument of Run Keyword And Return Status, and the
# moment that keyword entered `Navigate To Swap` as the drawer workaround it silently credited
# TWELVE swap tests, five of which asserted no value whatsoever.
EXISTENCE_RE = re.compile(
    r"^\s*(?:\.\.\.\s+)?(Page Should Contain Element|Page Should Not Contain Element"
    r"|Wait Until Page Contains Element|Wait Until Page Does Not Contain Element"
    r"|Wait Until Element Is Visible|Wait Until Element Is Not Visible"
    r"|Element Should Be Visible|Element Should Not Be Visible)\b",
    re.I,
)
# NB the leading [\w ]*? must be allowed to match EMPTY: the keyword may itself START with "Should"
# (Should Be True, Should Contain). An earlier version required one character first, so the most
# common assertions in the repo never matched and every known-good test was flagged.
ANY_ASSERT_RE = re.compile(r"^\s*(?:\.\.\.\s+)?([\w ]*?Should[\w ]*?)(\s{2,}|\s*$)", re.I)


def asserts_a_value(text):
    """True when the test asserts something beyond 'an element rendered'."""
    for line in text.splitlines():
        if EXISTENCE_RE.match(line):
            continue
        if ANY_ASSERT_RE.match(line):
            return True
    return False


SETTING_RESOURCE = re.compile(r"^(?:Resource|Variables)\s+(\S.*?)\s*$", re.I)
SECTION_RE = re.compile(r"^\*+\s*(\w[\w\s]*?)\s*\**\s*$")


def read(path):
    try:
        with open(path, encoding="utf-8", errors="ignore") as fh:
            return fh.read()
    except OSError:
        return ""


def imports_of(path):
    """Resource imports declared in a file's Settings table, resolved to real paths."""
    out, section = [], None
    for line in read(path).splitlines():
        m = SECTION_RE.match(line)
        if m:
            section = m.group(1).strip().lower()
            continue
        if section != "settings":
            continue
        m = SETTING_RESOURCE.match(line.strip())
        if m:
            target = m.group(1).split("  ")[0].strip()
            target = target.replace("${CURDIR}", os.path.dirname(path))
            cand = os.path.normpath(os.path.join(os.path.dirname(path), target))
            if os.path.exists(cand):
                out.append(cand)
    return out


def graph(path, seen=None):
    """The suite's full import closure, so a keyword defined two hops away is still found."""
    seen = seen if seen is not None else set()
    if path in seen:
        return seen
    seen.add(path)
    for dep in imports_of(path):
        graph(dep, seen)
    return seen


def keyword_bodies(paths):
    """{keyword name: body text} across the given files."""
    bodies, section, name, buf = {}, None, None, []
    for path in paths:
        section, name, buf = None, None, []
        for line in read(path).splitlines():
            m = SECTION_RE.match(line)
            if m:
                if name:
                    bodies[name.lower()] = "\n".join(buf)
                section, name, buf = m.group(1).strip().lower(), None, []
                continue
            if section != "keywords":
                continue
            if line and not line[0].isspace():
                if name:
                    bodies[name.lower()] = "\n".join(buf)
                name, buf = line.strip(), []
            elif name:
                buf.append(line)
        if name:
            bodies[name.lower()] = "\n".join(buf)
    return bodies


CALL_RE = re.compile(r"^\s*(?:\$\{[^}]+\}\s*=\s*)?([A-Za-z][\w .'-]*?)(?:\s{2,}|\s*$)")


def called_keywords(body, known):
    """Keyword names invoked in a body, including via Run Keyword wrappers."""
    out = set()
    for line in body.splitlines():
        stripped = line.strip()
        if not stripped or stripped.startswith("#"):
            continue
        # Peel Run Keyword* wrappers so the wrapped keyword is still followed.
        stripped = re.sub(
            r"^(Run Keyword And Ignore Error|Run Keyword And Return Status|Run Keyword If|Run Keyword Unless|Run Keyword)\s+",
            "",
            stripped,
            flags=re.I,
        )
        m = CALL_RE.match(stripped)
        if not m:
            continue
        cand = m.group(1).strip().lower()
        cand = cand.split(".")[-1] if "." in cand.split("  ")[0] else cand
        if cand in known:
            out.add(cand)
    return out


def expand(seed_body, bodies, depth=6):
    """All body text reachable from a test, following keyword calls."""
    texts, frontier, seen = [seed_body], called_keywords(seed_body, bodies), set()
    for _ in range(depth):
        nxt = set()
        for kw in frontier:
            if kw in seen:
                continue
            seen.add(kw)
            body = bodies.get(kw, "")
            texts.append(body)
            nxt |= called_keywords(body, bodies)
        frontier = nxt - seen
        if not frontier:
            break
    return "\n".join(texts)


def tests_of(path):
    """{test name: body} from a suite's Test Cases table."""
    out, section, name, buf = {}, None, None, []
    for line in read(path).splitlines():
        m = SECTION_RE.match(line)
        if m:
            if name:
                out[name] = "\n".join(buf)
            section, name, buf = m.group(1).strip().lower(), None, []
            continue
        if section not in ("test cases", "tasks"):
            continue
        if line and not line[0].isspace():
            if name:
                out[name] = "\n".join(buf)
            name, buf = line.strip(), []
        elif name:
            buf.append(line)
    if name:
        out[name] = "\n".join(buf)
    return out


def analyse():
    tests_dir = os.path.join(ROOT, "Tests")
    findings = []
    for fname in sorted(os.listdir(tests_dir)):
        if not fname.endswith(".robot"):
            continue
        suite = os.path.join(tests_dir, fname)
        bodies = keyword_bodies(sorted(graph(suite)))
        for tname, tbody in tests_of(suite).items():
            reach = expand(tbody, bodies)
            if not is_money_context(reach):
                continue
            has_value = asserts_a_value(reach)
            if not has_value:
                existence = sum(1 for l in reach.splitlines() if EXISTENCE_RE.match(l))
                findings.append((f"{fname[:-6]}::{tname}", existence))
    return findings


def load_baseline():
    if not os.path.exists(BASELINE):
        return set()
    return {
        l.split("  #")[0].strip()
        for l in read(BASELINE).splitlines()
        if l.strip() and not l.startswith("#")
    }


def main():
    args = sys.argv[1:]
    findings = analyse()
    ids = {f[0] for f in findings}

    if "--write-baseline" in args:
        with open(BASELINE, "w", encoding="utf-8") as fh:
            fh.write(
                "# Money-context tests that assert no VALUE. Generated by check_value_assertions.py.\n"
                "# This is tracked debt, not permission: shrink it, never grow it. A new entry needs\n"
                "# the same review as any other test change.\n"
            )
            for tid, existence in sorted(findings):
                fh.write(f"{tid}  # {existence} existence-only assertion(s)\n")
        print(f"baseline written: {len(findings)} known violation(s) -> {os.path.relpath(BASELINE, ROOT)}")
        return 0

    baseline = load_baseline()

    if "--report" in args:
        print(f"VALUE-ASSERTION REPORT — {len(findings)} money-context test(s) assert no value:")
        for tid, existence in sorted(findings):
            mark = "  " if tid in baseline else "NEW"
            print(f"  {mark} {tid}  ({existence} existence-only)")
        print(f"\n  baseline: {len(baseline)}   new: {len(ids - baseline)}")
        return 0

    new = sorted(ids - baseline)
    if new:
        print("VALUE-ASSERTION GATE FAILED — these money-context tests assert no value:")
        for tid in new:
            print(f"  {tid}")
        print(
            "\nA test that reaches a balance/amount/fee screen must assert what it SAYS, not just\n"
            "that it rendered. Existence checks do not count. Add a value-level assertion\n"
            "(Should Be Equal As Numbers / Element Text Should Be / Should Match Regexp / Should Be Sorted)."
        )
        return 1

    fixed = sorted(baseline - ids)
    if fixed:
        print("value-assertion gate OK — and these left the baseline (remove them from it):")
        for tid in fixed:
            print(f"  + {tid}")
        return 0

    print(f"value-assertion gate OK — no new violations ({len(baseline)} known, tracked in the baseline).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
