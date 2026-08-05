import os

BROWSERSTACK_USERNAME = os.getenv("BROWSERSTACK_USERNAME")
BROWSERSTACK_ACCESS_KEY = os.getenv("BROWSERSTACK_ACCESS_KEY")
BROWSERSTACK_URL = "https://hub-cloud.browserstack.com/wd/hub"

# NOTE: on-chain sends are self-sends to SR_SELF_ADDRESS (KQB4 on Android) only — never to a third
# address. A former hardcoded TEST_RECIPIENT_ADDRESS/TEST_AMOUNT here was dead (unreferenced) and named
# a non-KQB4/46BWX address; removed to keep the two-account send rule enforceable by inspection.
