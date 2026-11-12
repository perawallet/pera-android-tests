#!/usr/bin/env python3
"""testID drift detector — every id the suites look for should exist in the app.

A locator naming an id the app does not render never matches. That is not loud: the usual
shapes are a `Run Keyword And Return Status` probe that quietly reports False, a Skip guard
that then skips every run, or a fallback locator beside it that keeps the case green. The case
reports PASS or SKIP and nobody looks again. It has happened here twice:

  * `swap-top-pairs` became `swap-pair-chip-` and three cases skipped silently for weeks.
  * `swap-config-balance-chip-custom` was asserted for 10s on every run and had never existed.

and the sweep that produced this script found two more of the same shape:

  * `view_passphrase_bottom_sheet_word_<n>` — the app renders `passphrase_word_<n>`, so the
    fast path matched nothing and the text-scanning fallback carried the case.
  * `age-gate-declaration-confirm` (iOS) — ConfirmActionLayout only gives the confirm button a
    testID when an explicit `confirmTestID` is passed, and the age gate passes none.

NOT wired into pre-push or CI: it needs the APP checkout beside this repo, which CI does not
have. Run it locally after pulling app main, and whenever a suite starts skipping for no
visible reason.

Usage:  python3 scripts/check_testid_drift.py [--app PATH]
        PERA_APP_SRC=/path/to/pera-react-native/apps/mobile/src python3 scripts/check_testid_drift.py

WHAT IT CANNOT DO. The composed shapes below are matched across the whole app, not per
component, so an id can be "resolved" by a suffix some UNRELATED component composes. A proven
example: `age-gate-declaration-confirm` does not exist -- AgeDeclarationContent sets
testID='age-gate-declaration' and ConfirmActionLayout only gives the confirm button an id when
an explicit `confirmTestID` is passed, which the age gate never passes -- yet this script
accepts it, because `}-confirm` appears elsewhere in the app. Proving that needs following the
prop into the component, which a regex cannot do. So: a DRIFT line is worth acting on, but
silence is not proof an id exists. When a case skips for no visible reason, read the component.

Exit 0 when the app checkout is missing (nothing to compare against) or nothing is unknown;
1 when an id is referenced that the app source does not appear to render.
Dependency-free (stdlib only).
"""
import argparse
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEFAULT_APP = os.path.join(
    os.path.dirname(ROOT), "pera-react-native", "apps", "mobile", "src"
)

# Ids the app genuinely does not render, each with the reason it is still referenced.
# An entry here is a decision, not a silence: it says "absent, and we know why".
ALLOW = {
    "arc59_send_confirm_slide": "ARC59 inbox-send path is not built in the app yet; locator kept for when it is.",
    "arc59_go_back_button": "ARC59 inbox-send path is not built in the app yet; locator kept for when it is.",
    "SplashScreenLogo": "iOS native launch screen, not a React Native testID — it cannot appear in app source.",
    "debug_import_mnemonic_input": "Staging-only inject affordance the app does not expose; the iOS funded-import blocker.",
    "debug_import_mnemonic_submit": "Staging-only inject affordance the app does not expose; the iOS funded-import blocker.",
    "import_a_wallet_button": "Only reached from `Import Test Account Android`, which is dead in this repo (guarded by `not ${is_ios}`).",
    "algo25_wallet_button": "Only reached from `Import Test Account Android`, which is dead in this repo (guarded by `not ${is_ios}`).",
}

REFERENCE_RES = [
    re.compile(r"accessibility_id=([A-Za-z0-9_\-]+)"),
    re.compile(r"@resource-id='([A-Za-z0-9_\-]+)'"),
    re.compile(r"@content-desc='([A-Za-z0-9_\-]+)'"),
    re.compile(r"@name='([A-Za-z0-9_\-]+)'"),
    re.compile(
        r"starts-with\(@(?:resource-id|content-desc|name),\s*'([A-Za-z0-9_\-]+)'"
    ),
]


def read_app(app_src):
    blob = []
    for dirpath, _, files in os.walk(app_src):
        if "__tests__" in dirpath or "__integration__" in dirpath:
            continue
        for fn in files:
            if fn.endswith((".tsx", ".ts")):
                try:
                    with open(os.path.join(dirpath, fn), encoding="utf-8") as fh:
                        blob.append(fh.read())
                except OSError:
                    pass
    return "\n".join(blob)


def is_rendered(tid, app):
    """True when the app plausibly renders this id.

    Four shapes count, because a testID is rarely a literal in the source:
      1. the literal itself;
      2. a TEMPLATE PREFIX -- `asset_row_${index}` renders asset_row_0;
      3. a COMPOSED SUFFIX -- PWResultView renders `${testID}-primary`, so send_success-primary
         is real even though that exact string appears nowhere;
      4. BOTH ENDS dynamic -- PassphraseAcknowledgeContent renders `${testID}_row_${index}` with
         testID defaulting to 'passphrase_acknowledge_bottom_sheet', so
         passphrase_acknowledge_bottom_sheet_row_0 is real with neither end written literally.

    Shape 4 needs a guard: the middle must carry a word of its own ('_row_'), otherwise a bare
    '-' would match the `${a}-${b}` that appears in any codebase and whitelist everything.
    """
    if tid in app:
        return True
    for cut in range(len(tid), 3, -1):
        if re.search(re.escape(tid[:cut]) + r"\$\{", app):
            return True
    for sep in ("-", "_"):
        idx = tid.rfind(sep)
        while idx > 0:
            head, tail = tid[:idx], tid[idx:]
            if head in app:
                if ("}" + tail) in app:
                    return True
                middle = re.sub(r"[A-Za-z0-9]+$", "", tail)
                if len(middle) > 1 and re.search(
                    r"\}" + re.escape(middle) + r"\$\{", app
                ):
                    return True
            idx = tid.rfind(sep, 0, idx)
    return False


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--app", default=os.environ.get("PERA_APP_SRC", DEFAULT_APP))
    args = ap.parse_args()

    if not os.path.isdir(args.app):
        print(
            "testid-drift: app checkout not found at %s — skipped.\n"
            "              Pass --app or set PERA_APP_SRC to compare against the app." % args.app
        )
        return 0

    app = read_app(args.app)
    if not app:
        print("testid-drift: no app sources read from %s — skipped." % args.app)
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
                        for rx in REFERENCE_RES:
                            for tid in rx.findall(line):
                                found.setdefault(tid, []).append(
                                    (os.path.relpath(path, ROOT), ln)
                                )

    unknown = {t: v for t, v in sorted(found.items()) if not is_rendered(t, app)}
    allowed = {t: v for t, v in unknown.items() if t in ALLOW}
    drifted = {t: v for t, v in unknown.items() if t not in ALLOW}

    print("testid-drift: %d ids referenced, %d not rendered by the app (%d known)"
          % (len(found), len(unknown), len(allowed)))
    for tid, uses in allowed.items():
        print("  known   %-40s %s" % (tid, ALLOW[tid]))
    if not drifted:
        print("testid-drift gate OK — no unexplained ids.")
        print("  tip: scripts/audit_composed_ids.py reviews the composed-id resolutions this gate\n"
              "       trusts by prefix — a dead id can share a live template's stem and pass here.")
        return 0
    print("\nIds the app does not render, and that are not recorded as known:")
    for tid, uses in drifted.items():
        where = "  ".join("%s:%d" % u for u in uses[:3])
        print("  DRIFT   %-40s %s" % (tid, where))
    print("\nEither fix the locator to the id the app really renders, or add the id to ALLOW\n"
          "with the reason it is absent. A locator matching nothing fails silently.")
    return 1


if __name__ == "__main__":
    sys.exit(main())
