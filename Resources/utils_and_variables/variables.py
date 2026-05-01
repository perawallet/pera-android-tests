import os

BROWSERSTACK_USERNAME = os.getenv('BROWSERSTACK_USERNAME')
BROWSERSTACK_ACCESS_KEY = os.getenv('BROWSERSTACK_ACCESS_KEY')
BROWSERSTACK_URL = "https://hub-cloud.browserstack.com/wd/hub"
BROWSERSTACK_UPLOAD_URL = "https://api-cloud.browserstack.com/app-automate/upload"

# Test variables for SendReceive tests
TEST_RECIPIENT_ADDRESS = "CXAQUTGRXL44JG3M2ASPCYLDCJAR4UZRIPOPSNIZBFGZKTLNOOJGHT5QMI"
TEST_AMOUNT = "0.001"