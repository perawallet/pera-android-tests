# Pera Algo Wallet Android - Test Automation

This project contains the Robot Framework automation suite for the Pera Algo Wallet Android application.

## 🚀 Core Technologies
- **Framework**: [Robot Framework](https://robotframework.org/)
- **Driver**: [Appium](http://appium.io/) (via `robotframework-appiumlibrary`)
- **Cloud Testing**: [BrowserStack](https://www.browserstack.com/)
- **Language**: Python 3.9+

---

## 📂 Project Structure
```text
.
├── Resources/
│   ├── keywords/      # Reusable keywords (Onboarding, Common)
│   ├── locators/      # Element identification (Onboarding)
│   ├── test_data/     # Static test data
│   └── utils_and_variables/
├── Tests/             # Active test suites
│   └── OnboardingTestAndroid.robot
├── env/               # Local virtual environment
├── browserstack.yml   # BrowserStack SDK config
└── requirements.txt   # Core dependencies
```
> [!NOTE]
> Other test suites and resources are currently located in `Disabled/` folders to focus development on the Onboarding flow.

---

## 🛠️ Setup & Installation

### 1. Prerequisites
- **Python 3.9+**
- **pip** installed and updated.

### 2. Environment Setup
We recommend using the pre-configured local virtual environment or creating a new one:
```bash
# Create a virtual environment
python3 -m venv env

# Activate it (macOS)
source env/bin/activate

# Install dependencies
pip install -r requirements-dev.txt
```

### 3. IDE Configuration (VS Code)
To resolve library imports in VS Code:
1. Open the Command Palette (**Cmd+Shift+P**).
2. Type **Python: Select Interpreter**.
3. Select the interpreter located in `./env/bin/python`.

---

## 🧪 Running Tests

### Local Execution
Ensure your Appium server and Android device/emulator are ready:
```bash
robot Tests/OnboardingTestAndroid.robot
```

### BrowserStack Execution
Tests are optimized for BrowserStack's cloud platform:
```bash
# Using BrowserStack SDK
browserstack-sdk robot Tests/OnboardingTestAndroid.robot
```

---

## 🛡️ Best Practices & Standards
- **Wait Mechanisms**: Use `Wait Until Page Contains Element` instead of static sleeps.
- **Locators**: Keep locators decoupled in `Resources/locators/`.
- **Naming**: Use descriptive, human-readable names for keywords and test cases.

---

## 📊 Reports
Execution reports are generated in the `results/` directory (ignored by git).
- `report.html`: High-level summary.
- `log.html`: Detailed step-by-step logs.

#### Testing

This project is tested with BrowserStack (open source license).