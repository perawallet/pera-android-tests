import os

BROWSERSTACK_USERNAME = os.getenv('BROWSERSTACK_USERNAME')
BROWSERSTACK_ACCESS_KEY = os.getenv('BROWSERSTACK_ACCESS_KEY')
BROWSERSTACK_URL = "https://hub-cloud.browserstack.com/wd/hub"
BROWSERSTACK_UPLOAD_URL = "https://api-cloud.browserstack.com/app-automate/upload"

BROWSERSTACK_APP_ID_IOS = "bs://11108fba63757f1ad0c97df0b29fade3b0a9640d"
BROWSERSTACK_APP_ID_ANDROID = "bs://022fbabc7c692f2ccd73287a7402925d431e988b"
PROJECT_NAME = "Pera Algo Wallet Android"
BUILD_NAME = f"Automation Test CI Build #{os.getenv('GITHUB_RUN_NUMBER', 'Local')}"
TEST_SESSION_NAME_PREFIX = "Automated Pera Wallet Android Test"

IOS_CAPABILITIES = {
    "platformName": "iOS",
    "deviceName": "iPhone 14 Pro",
    "platformVersion": "16",
    "app": BROWSERSTACK_APP_ID_IOS,
    "automationName": "XCUITest",
    "autoGrantPermissions": True
}

ANDROID_CAPABILITIES = {
    "platformName": "android",
    "deviceName": "Samsung Galaxy S24 Ultra",
    "platformVersion": "14.0",
    "app": BROWSERSTACK_APP_ID_ANDROID,
    "automationName": "UiAutomator2",
    "autoGrantPermissions": True
}

# This function must be at the global level for Robot Framework to see it
def get_platform_capabilities(platform_name):
    if platform_name.lower() == 'ios':
        return IOS_CAPABILITIES
    elif platform_name.lower() == 'android':
        return ANDROID_CAPABILITIES
    else:
        raise ValueError(f"Unsupported platform: {platform_name}. Choose 'ios' or 'android'.")
