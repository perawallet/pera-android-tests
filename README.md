# Pera Algo Wallet — Android Test Automation

Robot Framework automation suite for the Pera Algo Wallet Android app, running on BrowserStack.

## Stack

| Component | Version |
|---|---|
| Framework | Robot Framework 7.x |
| Driver | Appium (robotframework-appiumlibrary) |
| Cloud | BrowserStack |
| Language | Python 3.11+ |

## Project Structure

```
.
├── .github/workflows/main.yml    # Nightly CI
├── Libraries/                    # Custom Python libraries
│   ├── file_utils.py
│   └── test_status.py
├── Resources/
│   ├── keywords/                 # Reusable keyword files (.resource)
│   │   ├── common.resource
│   │   ├── onboarding.resource
│   │   ├── send_receive.resource
│   │   ├── settings.resource
│   │   └── stake.resource
│   ├── locators/                 # Element locators (.resource)
│   │   ├── onboarding.resource
│   │   ├── send_receive.resource
│   │   ├── settings.resource
│   │   └── stake.resource
│   ├── test_data/                # Static test data and backup files
│   └── variables/                # Variables and config
│       ├── common.resource       # Timeout constants and env var bindings
│       └── config.py             # BrowserStack and test config
├── Tests/                        # Test suites
│   ├── OnboardingTest.robot
│   ├── SendReceiveTest.robot
│   ├── SettingsTest.robot
│   └── StakeTest.robot
├── browserstack.yml              # BrowserStack SDK config
├── requirements.txt              # Runtime dependencies
└── requirements-dev.txt          # Development dependencies
```

## Setup

### Prerequisites
- Python 3.11+
- pip

### Install

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements-dev.txt
```

## Running Tests

### Full suite on BrowserStack

```bash
browserstack-sdk robot --outputdir results Tests/
```

### By tag (smoke / critical / regression)

```bash
# Only smoke tests
browserstack-sdk robot --outputdir results --include smoke Tests/

# Skip tests excluded from CI
browserstack-sdk robot --outputdir results --exclude ExcludeFromCI Tests/
```

## Test Tags

Every test case carries two tags: **module** + **priority**.

| Priority | Meaning |
|---|---|
| `smoke` | Fastest critical-path checks — run on every build |
| `critical` | Core user journeys — always run |
| `regression` | Full coverage — nightly |
| `ExcludeFromCI` | Intentionally skipped in CI |

## Environment Variables (via GitHub Secrets)

| Secret | Description |
|---|---|
| `BROWSERSTACK_USERNAME` | BrowserStack account username |
| `BROWSERSTACK_ACCESS_KEY` | BrowserStack access key |
| `MNEMONIC_25_WORD` | 25-word recovery phrase for test account |
| `MNEMONIC_24_WORD` | 24-word recovery phrase for test account |
| `MNEMONIC_24_REKEYED_ACCOUNT` | Mnemonic for rekeyed account tests |

## Reports

Execution reports are written to `results/` (git-ignored).  
BrowserStack Test Observability dashboard shows live results and AI analysis.

This project is tested with BrowserStack (open source license).
