# Pera Algo Wallet Test Automation

This repository contains the automation framework and test scripts for the Pera Algo Wallet application. The framework is built using Robot Framework and Appium, leveraging Python for extended functionality.

## Overview

This automation suite aims to provide comprehensive testing for the Pera Algo Wallet mobile application on both Android and iOS platforms. It includes tests for various functionalities, ensuring the stability and reliability of the wallet.

## Project Structure
root/
├── Tests/
│   ├── android/
│   │   └── SingleTestAndroid.robot
│   │   └── ... (other Android test files)
│   └── ios/
│       └── SingleTestiOS.robot
│       └── ... (other iOS test files)
├── Resources/
│   ├── common/
│   │   └── KeywordsFile.robot
│   │   └── ... (other common keywords)
│   └── locators.py
├── log/
├── pabot_results/
├── .gitignore
├── browserstack.yml
├── requirements.txt
└── README.md


* **`Tests/android/`**: Contains Robot Framework test files specifically for the Android version of the Pera Algo Wallet app.
* **`Tests/ios/`**: Contains Robot Framework test files specifically for the iOS version of the Pera Algo Wallet app.
* **`Resources/common/`**: Holds Robot Framework resource files containing reusable keywords that are used across both Android and iOS tests.
* **`Resources/locators.py`**: A Python file that likely defines element locators (e.g., using dictionaries) for the application UI elements.
* **`log/`**: Directory where Robot Framework output logs are stored (should be ignored by Git).
* **`pabot_results/`**: Directory where parallel test execution results from Pabot are stored (should be ignored by Git).
* **.gitignore**: Specifies intentionally untracked files that Git should ignore.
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
* **Robot Framework Libraries:** `robotframework-appiumlibrary`, `robotframework-seleniumlibrary` (if used for web components), `robotframework-requests` (if used for API interactions), etc.
* **BrowserStack Account:** If you intend to run tests on BrowserStack, you need an active account and your credentials.
* **Android SDK and Emulators/Devices:** For local Android testing.
* **Xcode and iOS Simulators/Devices:** For local iOS testing.

### Installation

1.  **Clone the repository:**
    ```bash
    git clone [https://github.com/anshoo27/Pera-Algo-Wallet-Test-Automation.git](https://github.com/anshoo27/Pera-Algo-Wallet-Test-Automation.git)
    cd Pera-Algo-Wallet-Test-Automation
    ```

2.  **Create and activate a virtual environment (recommended):**
    ```bash
    python3 -m venv .venv
    source .venv/bin/activate  # On macOS/Linux
    # .venv\Scripts\activate  # On Windows
    ```

3.  **Install the required Python dependencies:**
    ```bash
    pip3 install -r requirements.txt
    ```

### Configuration

* **BrowserStack:** Configure your BrowserStack credentials, app details, and desired devices in the `browserstack.yml` file.

## Running Tests

### Running Locally

To run tests locally on an emulator or simulator (assuming Appium server is running):

```bash
robot Tests/android/SingleTestAndroid.robot
robot Tests/ios/SingleTestiOS.robot
You can also run specific test cases or use other Robot Framework command-line options. Refer to the Robot Framework documentation for more details.

Running on BrowserStack
To run tests on BrowserStack's cloud platform:

Ensure BrowserStack Local is running if your app accesses local resources (check browserstackLocal in browserstack.yml).

Navigate to the project root:

Bash

cd Pera-Algo-Wallet-Test-Automation
Run the tests using the BrowserStack SDK:

Bash

browserstack-sdk robot Tests/android/SingleTestAndroid.robot
browserstack-sdk robot Tests/ios/SingleTestiOS.robot
You can run specific test cases by appending them to the command.

View Results: Test execution results and debugging information can be found on the BrowserStack App Automate dashboard.

```

#### Testing

This project is tested with BrowserStack (open source license).