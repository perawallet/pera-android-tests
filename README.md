# Pera Algo Wallet Test Automation Android

This repository contains the automation framework and test scripts for the Pera Algo Wallet Android application. The framework is built using Robot Framework, BrowserStack and Appium, leveraging Python for extended functionality.

## Overview

This automation suite aims to provide comprehensive testing for the Pera Algo Wallet mobile application on Android platforms. It includes tests for various functionalities, ensuring the stability and reliability of the wallet.

## Project Structure
root/
├── README.md
├── Resources
│    ├── keywords
│    ├── locators
│    ├── test_data
│    └── utils_and_variables
├── Tests
│   ├── OnboardingTestAndroid.robot
│   └── ... (other tests)
├── browserstack.yml
├── results
│   ├── log.html
│   ├── output.xml
│   └── report.html
└── requirements.txt


* **`Tests/`**: Contains Robot Framework test files specifically for the Android version of the Pera Algo Wallet app.
* **`Resources/`**: Holds Robot Framework resource files containing locators, reusable keywords, and other vars that are used for Android tests.
* **`browserstack.yml`**: Configuration file for running tests on BrowserStack's cloud platform.
* **`requirements.txt`**: Lists the Python dependencies required to run the automation framework.
* **`README.md`**: This file, providing an overview of the project.

## Setup

### Prerequisites

* **Python:** Ensure you have Python 3.7 or higher installed.
* **pip:** Python package installer.
* **Appium:** Make sure Appium server is installed and configured for mobile automation.
* **Appium Client Libraries:** The necessary Python Appium client libraries are listed in `requirements.txt`.
* **Robot Framework:** The base automation framework.
* **Robot Framework Libraries:** `robotframework-appiumlibrary`, `robotframework-seleniumlibrary`, `robotframework-requests`, etc.
* **BrowserStack Account:** you need an active account and your credentials.
* **Android SDK and Emulators/Devices:** For local Android testing.
### Installation

1.  **Clone the repository:**
    ```bash
    git clone [https://github.com/perawallet/pera-android-test.git](https://github.com/perawallet/pera-android-test.git)
    cd pera-android-test
    ```

2.  **Create and activate a virtual environment (recommended):**
    ```bash
    python3 -m venv .venv
    source .venv/bin/activate  # On macOS/Linux
    # .venv\Scripts\activate  # On Windows
    ```

3.  **Install the required Python dependencies:**
    ```bash
    pip3 install -r requirements-dev.txt
    ```

### Configuration

* **BrowserStack:** Configure your BrowserStack credentials, app details, and desired devices in the `browserstack.yml` file.

## Running Tests

### Running Locally

To run tests locally on an emulator or simulator (assuming Appium server is running):

```bash
robot Tests/OnboardingTestAndroid.robot
You can also run specific test cases or use other Robot Framework command-line options. Refer to the Robot Framework documentation for more details.

Running on BrowserStack
To run tests on BrowserStack's cloud platform:

Ensure BrowserStack Local is running if your app accesses local resources (check browserstackLocal in browserstack.yml).

Navigate to the project root:

Bash

cd pera-android-test
Run the tests using the BrowserStack SDK:

Bash

browserstack-sdk robot Tests/OnboardingTestAndroid.robot
You can run specific test cases by appending them to the command.

View Results: Test execution results and debugging information can be found on the BrowserStack App Automate dashboard.

```

#### Testing

This project is tested with BrowserStack (open source license).