# Pera Algo Wallet — Android Test Automation

Robot Framework + Appium E2E automation for the Pera Algo Wallet **Android** app, running on
BrowserStack App Automate. **39 suites / 294 cases** (208 run in CI). (iOS lives in `pera-ios-tests`.)

## Stack

| Component | Version |
|---|---|
| Framework | Robot Framework 7.4.2 |
| Driver | AppiumLibrary 3.2.1 (UiAutomator2) |
| Cloud | browserstack-sdk 1.46.0 |
| Language | Python 3.11 |
| Lint/format | Robocop 8.5.0 |

## Project Structure

```
.
├── .github/
│   ├── workflows/main.yml         # BrowserStack test run (schedule + dispatch + RC)
│   ├── workflows/lint.yml         # Robocop + send-address gate (push/PR)
│   ├── dependabot.yml             # weekly pip + actions updates
│   ├── CODEOWNERS · PULL_REQUEST_TEMPLATE.md · ISSUE_TEMPLATE/
├── Tests/                         # 20 test suites (*.robot) — see docs/COVERAGE.md
├── Resources/
│   ├── keywords/                  # 17 reusable keyword files (.resource)
│   ├── locators/                  # 13 element-locator files (accessibility_id first)
│   └── variables/                 # common.resource (timeouts/env) + config.py
├── wc-harness/                    # host-side WalletConnect v1 dApp harness (Node) for WC tests
├── scripts/                       # check_send_addresses.py (send-rule gate) · report_summary.py
├── docs/                          # CLASSIFICATION.md · COVERAGE.md
├── robocop.toml · .pre-commit-config.yaml
├── browserstack.yml · requirements.txt · requirements-dev.txt
```

## Setup

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt          # test deps
pip install -r requirements-dev.txt       # lint/format/pre-commit (optional)
pre-commit install                        # format + send-address gate on every commit
```

## Running tests

```bash
# Full regression on BrowserStack (what scheduled CI runs)
browserstack-sdk robot --outputdir results --exclude ExcludeFromCI Tests/

# RC mandatory smoke set (fast, run on every RC build)
browserstack-sdk robot --outputdir results --include rc Tests/

# By priority / module
browserstack-sdk robot --outputdir results --include p0 Tests/
browserstack-sdk robot --outputdir results --include swap Tests/

# Structural check without a device (fast; validates keyword/variable resolution)
robot --dryrun Tests/
```
> Tags are **case-insensitive** in Robot Framework. `robotframework-pabot` is installed for optional
> local parallel runs; CI runs sequentially (matrix/pabot parallelisation is a future optimisation).

### Connected Android device

Start Appium with the UiAutomator2 driver, connect the device with `adb`, and run:

```bash
TEST_TARGET=local \
ANDROID_DEVICE_UDID=<adb-serial> \
SKIP_APPIUM_INIT=0 \
robot --outputdir results Tests/
```

After the first session installs the Appium helpers, omit `SKIP_APPIUM_INIT=0`.
The app package and activity default to `com.algorand.perarn` and
`com.algorand.perarn.MainActivity`; override `APP_PACKAGE` or `APP_ACTIVITY` when needed.

Local runs use isolated sessions by default. For faster iteration, reuse one session and account:

```bash
TEST_TARGET=local SESSION_MODE=shared robot --output shared.xml Tests/
TEST_TARGET=local SESSION_MODE=clean robot --rerunfailed shared.xml --output clean.xml Tests/
rebot --merge shared.xml clean.xml
```

### Syntax validation

Resolve suite imports, keyword names, and argument counts without starting a device session:

```bash
python -m robot --dryrun --output NONE --report NONE --log NONE Tests/
```

## Test classification & tags

Every case is tagged on four axes — **module**, **priority** (`p0`/`p1`/`p2`), **severity**
(`blocker`/`critical`/`major`/`minor`), and **reliability** (`reliability:stable` /
`reliability:env-limited`). Excluded cases carry a **reason** tag (`needs-testid` / `needs-harness` /
`needs-funded` / `env-limited` / `wip`). The `rc` tag is the mandatory smoke set.
Full rubric: [`docs/CLASSIFICATION.md`](docs/CLASSIFICATION.md). Coverage matrix:
[`docs/COVERAGE.md`](docs/COVERAGE.md).

## CI/CD

`.github/workflows/main.yml`:
- **Triggers:** cron `0 0 * * 1,3,5` (**Mon/Wed/Fri 00:00 UTC**, full regression) · `workflow_dispatch`
  (with a `full`/`rc` choice) · `repository_dispatch` type `rc-build` (RN CI can fire the RC suite on an RC build).
- **Run:** `browserstack-sdk robot --exclude ExcludeFromCI` (full) or `--include rc` (RC), sequential, single device.
- **Flaky recovery:** failed tests are rerun once and merged (`--rerunfailed` + `rebot --merge`).
- **Reporting:** a GitHub **step-summary** (pass/fail/skip + failed cases), the HTML report published to the
  **`gh-pages`** branch under `reports/<run>/`, a 7-day artifact, and **BrowserStack Test Observability**.
- **Slack:** a run summary posts to `SLACK_WEBHOOK_URL` — **inert until that secret is set**.

`.github/workflows/lint.yml` runs Robocop (format-check blocking, lint report-only) + the send-address gate on every push/PR.

## Secrets (GitHub Actions)

| Secret | Purpose |
|---|---|
| `BROWSERSTACK_USERNAME` / `BROWSERSTACK_ACCESS_KEY` | BrowserStack auth |
| `MNEMONIC_25_WORD` / `MNEMONIC_24_WORD` | recovery phrases for import tests |
| `MNEMONIC_24_REKEYED_ACCOUNT` | rekeyed-account tests |
| `SEND_TESTNET_MNEMONICS` | funded testnet account (send-execution tests) |
| `SLACK_WEBHOOK_URL` | *(optional)* enables Slack notifications |

## Safety rule

On-chain sends may only ever target the two known own-accounts (KQB4 ↔ 46BWX) — never a third address.
`scripts/check_send_addresses.py` enforces this as a pre-commit + CI gate. Never commit mnemonics, wallet
backups, or QR-recover images.

## Contributing

See [`CONTRIBUTING.md`](CONTRIBUTING.md). Licensed under Apache-2.0 (see `LICENSE`). Test infrastructure runs
on BrowserStack's open-source plan (that's the BrowserStack account, not the code license).
