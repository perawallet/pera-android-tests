import os
from urllib.parse import quote

# Target: "local" runs against a connected device via a local Appium server;
# "browserstack" preserves the repository's cloud-grid default.
TEST_TARGET = os.getenv("TEST_TARGET", "browserstack")

BROWSERSTACK_USERNAME = os.getenv("BROWSERSTACK_USERNAME")
BROWSERSTACK_ACCESS_KEY = os.getenv("BROWSERSTACK_ACCESS_KEY")
BROWSERSTACK_URL = "https://hub-cloud.browserstack.com/wd/hub"

# NOTE: on-chain sends are self-sends to SR_SELF_ADDRESS (KQB4 on Android) only — never to a third
# address. A former hardcoded TEST_RECIPIENT_ADDRESS/TEST_AMOUNT here was dead (unreferenced) and named
# a non-KQB4/46BWX address; removed to keep the two-account send rule enforceable by inspection.

# Local Appium session config (overridable via env).
APPIUM_SERVER_URL = os.getenv("APPIUM_SERVER_URL", "http://127.0.0.1:4723")
# Metro URL for Expo development-client builds on a connected device (LAN IP:8081).
EXPO_DEV_SERVER_URL = os.getenv("EXPO_DEV_SERVER_URL", "http://192.168.1.124:8081")
ANDROID_DEVICE_UDID = os.getenv("ANDROID_DEVICE_UDID", "")
ANDROID_DEVICE_NAME = os.getenv("ANDROID_DEVICE_NAME", "Android Device")
ANDROID_PLATFORM_VERSION = os.getenv("ANDROID_PLATFORM_VERSION", "")
APP_PACKAGE = os.getenv("APP_PACKAGE", "com.algorand.perarn.staging")
APP_ACTIVITY = os.getenv("APP_ACTIVITY", "com.algorand.perarn.staging.MainActivity")

# Expo development-client builds boot to the dev launcher unless the launch intent
# carries the Metro URL. Set EXPO_DEV_CLIENT_SCHEME (e.g. "exp+pera") to have the
# Appium session start the activity via the dev-client VIEW intent instead. Left
# unset for release builds, which launch normally.
EXPO_DEV_CLIENT_SCHEME = os.getenv("EXPO_DEV_CLIENT_SCHEME", "")
EXPO_DEV_CLIENT_URL = (
    f"{EXPO_DEV_CLIENT_SCHEME}://expo-development-client/"
    f"?url={quote(EXPO_DEV_SERVER_URL, safe='')}"
    if EXPO_DEV_CLIENT_SCHEME
    else ""
)
# The dev client is started by us (see Launch Expo Dev Client At Metro), so the
# Appium session must attach rather than relaunch and lose the Metro URL.
EXPO_AUTO_LAUNCH = not EXPO_DEV_CLIENT_SCHEME
EXPO_DEV_CLIENT_BOOT_WAIT = os.getenv("EXPO_DEV_CLIENT_BOOT_WAIT", "35s")
ANDROID_ADB = os.getenv(
    "ANDROID_ADB",
    os.path.expanduser("~/Library/Android/sdk/platform-tools/adb"),
)

# Hosts the app must be able to resolve FROM THE DEVICE. A device whose resolver
# does not answer for these still looks healthy — the app launches and every screen
# renders — and only chain-backed assertions fail, which reads as a broken test
# rather than a broken device. Checked before the session opens; see
# `Assert Device Can Reach Pera Api`.
NETWORK_PREFLIGHT_HOSTS = [
    host.strip()
    for host in os.getenv(
        "NETWORK_PREFLIGHT_HOSTS",
        "mainnet.api.perawallet.app,mainnet-api.algonode.cloud",
    ).split(",")
    if host.strip()
]
# Set NETWORK_PREFLIGHT=0 for suites that never touch the chain, or to run offline.
NETWORK_PREFLIGHT = os.getenv("NETWORK_PREFLIGHT", "1") not in ("0", "false", "False", "")

# Clearing app data also wipes the dev client's saved Metro URL and the wallet the
# non-onboarding suites rely on, so local runs keep state by default. Onboarding
# overrides this to 0 — it needs an account-less welcome screen.
ANDROID_NO_RESET = os.getenv("ANDROID_NO_RESET", "1") not in ("0", "false", "False", "")

# Skip per-session UiAutomator2 server reinstall + device init to shave ~5s off
# every session. Safe once the helper server is installed (i.e. after the first
# local run). Set SKIP_APPIUM_INIT=0 for the very first run on a fresh device.
SKIP_APPIUM_INIT = os.getenv("SKIP_APPIUM_INIT", "1") not in ("0", "false", "False", "")

# Session strategy for local runs:
#   "clean"  (default) — every test gets a fresh Appium session + cleared data +
#            fresh account. Full isolation; slow (~10-15s/test overhead).
#   "shared" — open ONE session + set up the account once, then between tests just
#            cold-restart the app to home (~2s; keeps data + granted permissions, so
#            no permission dialog). Fast, but state can leak between tests — intended
#            to be paired with a clean re-run of any failures:
#              SESSION_MODE=shared robot --output shared.xml ...
#              SESSION_MODE=clean  robot --rerunfailed shared.xml --output clean.xml ...
#              rebot --merge shared.xml clean.xml
# Onboarding always runs clean (each test needs an account-less welcome screen).
SESSION_MODE = os.getenv("SESSION_MODE", "clean")

# Tracks whether a reusable local session is already open in the current run.
SESSION_OPEN = False
REUSE_SESSION = False
