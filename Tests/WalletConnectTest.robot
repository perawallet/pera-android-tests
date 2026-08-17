*** Settings ***
Documentation       WalletConnect (v1) session flows — Android. A host-side WC v1 dApp harness
...                 (wc-harness/, on localhost:8899) opens sessions on Pera's self-hosted bridge; the
...                 test deeplinks the wc: URI into Pera (mobile: deepLink) and drives the native
...                 ConnectionView approval sheet via the PERA-4740/4741 testIDs.
...
...                 WC-01 approve + WC-02 reject are fund-free (a created wallet is enough). Sign-request
...                 cases (WC-03 reject / WC-04 funded sign) are added once the /sign path is wired.
...
...                 CURRENTLY UNPASSABLE — protocol mismatch, not an app defect. The harness is a
...                 WalletConnect **v1** dApp (`@walletconnect/client@^1.8.0`) talking to Pera's
...                 self-hosted v1 bridge, but the app carries no `@walletconnect/*` dependency and
...                 is v2-era (cf. PERA-4671, which ratifies v2 sessions as non-migratable). So no
...                 session request ever reaches the wallet and every case dies waiting for
...                 `wc_connect_button` — a testID that does exist (ConnectionView.tsx:175), which is
...                 how we know the locators are fine and the transport is not. Re-enabling these
...                 means porting wc-harness/ to WC v2; until then they are excluded rather than left
...                 as six permanent reds.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/walletconnect.resource

Suite Setup         WC Suite Setup
Suite Teardown      WC Suite Teardown
Test Teardown       Reset WC State

Force Tags          WalletConnect    ExcludeFromCI


*** Test Cases ***
WC-01 Approve Session From dApp
    [Tags]    smoke    walletconnect    ExcludeFromCI    p0    severity:critical    reliability:stable    needs-harness
    Approve WC Session

WC-02 Reject Session From dApp
    [Tags]    regression
    ...    walletconnect
    ...    ExcludeFromCI
    ...    p1
    ...    severity:major
    ...    reliability:stable
    ...    needs-harness
    Reject WC Session

WC-03 Reject Transaction Sign Request
    [Documentation]    NOT-A-BUG (2026-08-03): sheet renders reliably in manual on-device testing; the
    ...                ~1/7 render on BrowserStack is an automation-env artifact. env-limited, not wip.
    [Tags]    regression
    ...    walletconnect
    ...    ExcludeFromCI
    ...    env-limited
    ...    p1
    ...    severity:major
    ...    reliability:env-limited
    Reject Sign Request

WC-04 Approve Transaction Sign Request
    [Documentation]    NOT-A-BUG (2026-08-03): sheet renders reliably in manual on-device testing; the
    ...                ~1/7 render on BrowserStack is an automation-env artifact. env-limited, not wip.
    [Tags]    regression
    ...    walletconnect
    ...    ExcludeFromCI
    ...    env-limited
    ...    p1
    ...    severity:major
    ...    reliability:env-limited
    Approve Sign Request

WC-05 Active Session Appears In Settings List And Disconnects
    [Documentation]    Session-list (management) coverage: a live session shows up under
    ...                Settings -> WalletConnect, opens its details, the delete dialog cancels
    ...                cleanly, then disconnects -> the list returns to the empty state.
    ...                Self-cleaning (ends session-clean), so order-independent from WC-06.
    [Tags]    regression
    ...    walletconnect
    ...    ExcludeFromCI
    ...    p1
    ...    severity:major
    ...    reliability:stable
    ...    needs-harness
    Reach WC Settings List With Active Session
    Open WC Session Details
    Cancel WC Session Delete
    Disconnect WC Session From Details

WC-06 Clear All Sessions From Settings List
    [Documentation]    Session-list "Clear all": a live session shows up under Settings ->
    ...                WalletConnect, then Clear All removes every session -> empty state.
    ...                Self-cleaning (ends session-clean), so order-independent from WC-05.
    [Tags]    regression
    ...    walletconnect
    ...    ExcludeFromCI
    ...    p1
    ...    severity:major
    ...    reliability:stable
    ...    needs-harness
    Reach WC Settings List With Active Session
    Clear All WC Sessions

WC-07 Arbitrary Data Sign Request Sheet
    [Documentation]    dApp sends algo_signData (arbitrary-data array shape) -> the arbitrary-data
    ...                signing sheet renders (arbitrary-data-confirm-slide) with BOTH its confirm slide
    ...                and its reject control (arbitrary-data-reject-button). Exercises a DISTINCT handler
    ...                path from WC-03/04's payment sign. env-limited (same ~1/7 sheet render); the reject
    ...                assertion needs a build carrying the signing control-testIDs (app PR).
    [Tags]    regression    walletconnect    ExcludeFromCI    wip    p1    severity:major    reliability:stable
    Connect Then Send Sign Kind    /sign-arbitrary    ${WC_ARBITRARY_SHEET}
    Wait Until Page Contains Element    ${WC_ARBITRARY_REJECT}    timeout=10s
    Capture Page Screenshot

# WC-08 ARC-60 sign — DEFERRED: the harness /sign-arc60 endpoint exists, but the request fails
# deterministically on device (not the ~1/7 flake). The wallet's ARC-60 path needs a bare-object
# `algo_signData` params that routes to handleArc60SignData plus a valid SIWA `data` blob; the current
# harness payload gets rejected. Not a capability issue (a created Algo25/HD account CAN sign ARC-60).
# Revisit with a proper SIWA payload + param-serialization check.

WC-09 Group Sign Request Sheet
    [Documentation]    dApp sends a grouped algo_signTxn (2 self amount-0 txns, shared group id) -> the
    ...                group signing review renders with its reject control (signing_reject_button), then
    ...                tapping the group preview row (group_preview_item) drills into the group detail
    ...                (group_detail_screen). Never submitted. env-limited (same ~1/7 sheet render); the
    ...                reject + drill-in need a build carrying the signing control-testIDs (app PR). The
    ...                drill-in is tolerant (the harness's 2 txns may render as a group row or as separate
    ...                rows depending on the signing pipeline) — the reject control is the hard assertion.
    [Tags]    regression    walletconnect    ExcludeFromCI    wip    p1    severity:major    reliability:stable
    Connect Then Send Sign Kind    /sign-group    ${WC_GROUP_SHEET}
    Wait Until Page Contains Element    ${WC_SIGN_REJECT}    timeout=10s
    Run Keyword And Ignore Error    Drill Into Group Detail
    Capture Page Screenshot


*** Keywords ***
WC Suite Setup
    Start WC Harness
    Open Application For Tests

WC Suite Teardown
    Stop WC Harness
    Close App
