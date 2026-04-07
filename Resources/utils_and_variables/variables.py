import os

BROWSERSTACK_USERNAME = os.getenv('BROWSERSTACK_USERNAME')
BROWSERSTACK_ACCESS_KEY = os.getenv('BROWSERSTACK_ACCESS_KEY')
BROWSERSTACK_URL = "https://hub-cloud.browserstack.com/wd/hub"
BROWSERSTACK_UPLOAD_URL = "https://api-cloud.browserstack.com/app-automate/upload"

# Test Data for Send/Receive functionality
TEST_RECIPIENT_ADDRESS = "X2F7A3N4J4K7F3P4L4Q5R6S7T8U9V0W1X2Y3Z4"
TEST_AMOUNT = "1.5"

# BROWSERSTACK_APP_ID_ANDROID = "bs://<app-id-ios>"  # Replace with your actual app ID after uploading the app
# PROJECT_NAME = "Pera Algo Wallet Android"
# BUILD_NAME = f"Android Automation Test, Build #{os.getenv('GITHUB_RUN_NUMBER', 'Local')}"
# TEST_SESSION_NAME_PREFIX = "Automated Pera Wallet Android Test"
#
# CAPABILITIES  = {
#             "platformName": "android",
#             "deviceName": "Samsung Galaxy S24 Ultra",
#             "platformVersion": "14.0",
#             "app": BROWSERSTACK_APP_ID_ANDROID,
#             "automationName": "UiAutomator2",
#             "autoGrantPermissions": True,
#             "projectName": PROJECT_NAME,
#             "buildName": BUILD_NAME,
#             "sessionName": f"{TEST_SESSION_NAME_PREFIX} ({BUILD_NAME})",
#             "debug": True,
#             "networkLogs": True,
#             "appiumLogs": True,
#             "local": False,
#             "testObservability": True,
#             "video": True,
#             "deviceLogs": True,
#             "acceptInsecureCerts": True,
#             "idleTimeout": 300
#         }
# def get_platform_capabilities(platform_name):
#     if platform_name.lower() == 'android':
#         return CAPABILITIES
#     else:
#         raise ValueError(f"Unsupported platform: {platform_name}. Choose 'android'.")