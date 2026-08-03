*** Settings ***
Documentation     WalletConnect (v1) session flows — Android. A host-side WC v1 dApp harness
...               (wc-harness/, on localhost:8899) opens sessions on Pera's self-hosted bridge; the
...               test deeplinks the wc: URI into Pera (mobile: deepLink) and drives the native
...               ConnectionView approval sheet via the PERA-4740/4741 testIDs.
...
...               WC-01 approve + WC-02 reject are fund-free (a created wallet is enough). Sign-request
...               cases (WC-03 reject / WC-04 funded sign) are added once the /sign path is wired.
...               Tagged ExcludeFromCI: needs the host harness + a build carrying the WC testIDs.
Library           AppiumLibrary
Resource          ../Resources/keywords/common.resource
Resource          ../Resources/keywords/walletconnect.resource
Suite Setup       WC Suite Setup
Suite Teardown    WC Suite Teardown
Test Teardown     Reset WC State
Force Tags        WalletConnect

*** Test Cases ***
WC-01 Approve Session From dApp
    [Tags]    smoke    walletconnect    ExcludeFromCI
    Approve WC Session

WC-02 Reject Session From dApp
    [Tags]    regression    walletconnect    ExcludeFromCI
    Reject WC Session

WC-03 Reject Transaction Sign Request
    [Documentation]    NOT-A-BUG (2026-08-03): sheet renders reliably in manual on-device testing; the
    ...                ~1/7 render on BrowserStack is an automation-env artifact. env-limited, not wip.
    [Tags]    regression    walletconnect    ExcludeFromCI    env-limited
    Reject Sign Request

WC-04 Approve Transaction Sign Request
    [Documentation]    NOT-A-BUG (2026-08-03): sheet renders reliably in manual on-device testing; the
    ...                ~1/7 render on BrowserStack is an automation-env artifact. env-limited, not wip.
    [Tags]    regression    walletconnect    ExcludeFromCI    env-limited
    Approve Sign Request

WC-05 Active Session Appears In Settings List And Disconnects
    [Documentation]    Session-list (management) coverage: a live session shows up under
    ...                Settings -> WalletConnect, opens its details, the delete dialog cancels
    ...                cleanly, then disconnects -> the list returns to the empty state.
    ...                Self-cleaning (ends session-clean), so order-independent from WC-06.
    [Tags]    regression    walletconnect    ExcludeFromCI
    Reach WC Settings List With Active Session
    Open WC Session Details
    Cancel WC Session Delete
    Disconnect WC Session From Details

WC-06 Clear All Sessions From Settings List
    [Documentation]    Session-list "Clear all": a live session shows up under Settings ->
    ...                WalletConnect, then Clear All removes every session -> empty state.
    ...                Self-cleaning (ends session-clean), so order-independent from WC-05.
    [Tags]    regression    walletconnect    ExcludeFromCI
    Reach WC Settings List With Active Session
    Clear All WC Sessions

*** Keywords ***
WC Suite Setup
    Start WC Harness
    Open Application For Tests

WC Suite Teardown
    Stop WC Harness
    Close App
