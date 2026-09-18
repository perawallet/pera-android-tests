# Contributing

## Setup
```bash
python3 -m venv .venv && source .venv/bin/activate   # iOS: python3.9
pip install -r requirements.txt -r requirements-dev.txt
pre-commit install
```

## Adding or changing a test

1. **Locators** live in `Resources/locators/*.resource` — prefer `accessibility_id` (works cross-platform);
   fall back to `xpath=resource-id` (Android) / name/label (iOS) only when a testID isn't exposed as one.
2. **Keywords** live in `Resources/keywords/*.resource`; keep test cases thin and put logic in a keyword.
3. **Tag every case** on all four axes (see [`docs/CLASSIFICATION.md`](docs/CLASSIFICATION.md)):
   - a **module** tag, a **priority** (`p0`/`p1`/`p2`), a **severity** (`severity:*`), a **reliability**
     (`reliability:stable` | `reliability:env-limited`);
   - if it can't run in CI, add `ExcludeFromCI` **and** a reason tag (`needs-testid` / `needs-harness` /
     `needs-funded` / `env-limited` / `wip`);
   - add `rc` only for a stable `p0` happy-path that must gate every RC build.
4. **Assert real outcomes**, not just presence — for money paths assert amounts/balances/quotes where possible,
   and add negative/validation cases. Avoid wrapping the *only* assertion of a keyword in
   `Run Keyword And Ignore Error` (that makes it un-failable).

5. **Keep a suite under ~45 minutes of wall clock.** Each suite runs as its own process, and
   `browserstack-sdk` kills a process at 60 minutes: the case in flight is reported as
   `Execution terminated by signal` and every case after it as a fatal error, whatever their real
   state — it reads as a product hang and is not one. Passing `--processtimeout` does not change
   this; the SDK re-applies its own default. At roughly 4 minutes a case that means about a dozen
   cases, so split into a `<Name>Part2Test` suite rather than growing past it.

## Before you push

```bash
robot --dryrun Tests/            # must pass (keyword/variable resolution)
robocop check Tests/ Resources/  # lint (format-check is enforced in CI + pre-commit)
robocop format Tests/ Resources/ # apply formatting

# Reproduces the Lint job exactly, and refuses a verdict if the toolchain differs:
PY=./.venv/bin/python ./scripts/lint_like_ci.sh
python3 scripts/check_send_addresses.py   # send-address gate
```

Run the formatter against the Robot Framework version `requirements.txt` pins, not whatever is on
`PATH`. Robocop parses through RF, so its output depends on that version: a tags block RF 6.1.1
accepts is one RF 7.4.2 reformats, and a machine on the older RF reports a clean tree while the
Lint job fails on the same commit. `scripts/lint_like_ci.sh` compares both versions against the
pins and exits without a verdict rather than give a pass that says nothing about CI.
- **Device-validate** any test-logic change on BrowserStack and link the session in the PR — or state why
  not (e.g. needs a build carrying new testIDs) and how it was otherwise verified.
- If a change can affect ordering/teardown, run the affected suite **like CI** (`--exclude ExcludeFromCI`).

## Safety (non-negotiable)
On-chain sends may only target the two known accounts (**KQB4 ↔ 46BWX**) — never a third address; the
send-address gate enforces this. Never commit mnemonics, wallet backups, or QR-recover images.

## Bugs found by automation
If a failure is a real **app** defect (reproduces manually, not a BrowserStack artifact), file it in Jira on
the app board with the BrowserStack session (video + logs), repro steps, and build hash — and open a linked
GitHub issue using the "App bug found" template.
