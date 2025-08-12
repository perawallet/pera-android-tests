import os

BROWSERSTACK_USERNAME = os.getenv('BROWSERSTACK_USERNAME')
BROWSERSTACK_ACCESS_KEY = os.getenv('BROWSERSTACK_ACCESS_KEY')
BROWSERSTACK_URL = "https://hub-cloud.browserstack.com/wd/hub"
BROWSERSTACK_UPLOAD_URL = "https://api-cloud.browserstack.com/app-automate/upload"

BROWSERSTACK_APP_ID_ANDROID = "bs://583dd00ee10b3857e874d3f1d941b44c4a06e88a"
PROJECT_NAME = "Pera Algo Wallet Android"
BUILD_NAME = f"Android Automation Test, Build #{os.getenv('GITHUB_RUN_NUMBER', 'Local')}"
TEST_SESSION_NAME_PREFIX = "Automated Pera Wallet Android Test"

ANDROID_CAPABILITIES = {
    "platformName": "android",
    "deviceName": "Samsung Galaxy S24 Ultra",
    "platformVersion": "14.0",
    "app": BROWSERSTACK_APP_ID_ANDROID,
    "automationName": "UiAutomator2",
    "autoGrantPermissions": True
}

def get_platform_capabilities(platform_name):
    if platform_name.lower() == 'android':
        return ANDROID_CAPABILITIES
    else:
        raise ValueError(f"Unsupported platform: {platform_name}. Choose 'android'.")




# import os
#
# BROWSERSTACK_USERNAME = os.getenv('BROWSERSTACK_USERNAME')
# BROWSERSTACK_ACCESS_KEY = os.getenv('BROWSERSTACK_ACCESS_KEY')
# BROWSERSTACK_URL = "https://hub-cloud.browserstack.com/wd/hub"
#
# # This value must be manually updated after each APK upload
# BROWSERSTACK_APP_ID_ANDROID = "bs://583dd00ee10b3857e874d3f1d941b44c4a06e88a"
#
# PROJECT_NAME = "Pera Algo Wallet Android"
# BUILD_NAME = f"Automation Test CI Build #{os.getenv('GITHUB_RUN_NUMBER', 'Local')}"
# TEST_SESSION_NAME_PREFIX = "Automated Pera Wallet Android Test"
#
# ANDROID_CAPABILITIES = {
#     "platformName": "android",
#     "deviceName": "Samsung Galaxy S24 Ultra",
#     "platformVersion": "14.0",
#     "automationName": "UiAutomator2",
#     "autoGrantPermissions": True,
#     "app": BROWSERSTACK_APP_ID_ANDROID
# }
#
# def get_platform_capabilities(platform_name):
#     if platform_name.lower() == 'android':
#         capabilities = ANDROID_CAPABILITIES.copy()
#         capabilities["bstack:options"] = {
#             "projectName": PROJECT_NAME,
#             "buildName": BUILD_NAME,
#             "sessionName": f"{TEST_SESSION_NAME_PREFIX} ({BUILD_NAME})",
#             "debug": True,
#             "networkLogs": True,
#             "appiumLogs": True,
#             "local": False,
#             "idleTimeout": 300
#         }
#         return capabilities
#     else:
#         raise ValueError(f"Unsupported platform: {platform_name}")