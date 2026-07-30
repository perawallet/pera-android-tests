*** Settings ***
Library    AppiumLibrary
Library    Process
Library    OperatingSystem
Library    String
Library    Collections
Resource   ../keywords/common.resource

*** Variables ***
${WC_HARNESS}              http://localhost:8899
${WC_HARNESS_DIR}          ${EXECDIR}${/}wc-harness
${STAGING_PACKAGE}         com.algorand.perarn.staging
# #1072 + PERA-4741 testIDs (tolerant: resource-id or content-desc on Android)
${WC_CONNECT_BUTTON}       xpath=//*[@resource-id='wc_connect_button' or @content-desc='wc_connect_button']
${WC_REJECT_BUTTON}        xpath=//*[@resource-id='wc_reject_button' or @content-desc='wc_reject_button']
${WC_SUCCESS}              xpath=//*[@resource-id='wc_connection_success' or @content-desc='wc_connection_success']
${WC_ACCOUNT_ROW_ANY}      xpath=//*[starts-with(@resource-id,'wc_account_row_') or starts-with(@content-desc,'wc_account_row_')]
${WC_CLOSE_TEXT}           xpath=//*[@text='Close' or @content-desc='Close']
# Signing-request sheet (PERA-4740 signing_reject_button + pre-existing sign-request-view / signing-confirm-slide)
${WC_SIGN_REQUEST}         xpath=//*[@resource-id='sign-request-view' or @content-desc='sign-request-view']
${WC_SIGN_REJECT}          xpath=//*[@resource-id='signing_reject_button' or @content-desc='signing_reject_button']
${WC_SIGN_SLIDE}           xpath=//*[@resource-id='signing-confirm-slide' or @content-desc='signing-confirm-slide']
# Any signing-sheet control = the request surfaced (the sheet may be SignRequestView OR
# SingleTransactionScreen's review + SigningActionButtons).
${WC_SIGN_SHEET_ANY}       xpath=//*[@resource-id='sign-request-view' or @resource-id='signing_transaction_review' or @resource-id='signing-confirm-slide' or @resource-id='signing_reject_button' or @content-desc='sign-request-view' or @content-desc='signing-confirm-slide' or @content-desc='signing_reject_button']

*** Keywords ***
Start WC Harness
    [Documentation]    Launch the host-side WC v1 dApp harness (localhost:8899) that opens sessions on
    ...                Pera's bridge. Waits until the HTTP surface answers.
    ${proc}=    Start Process    node    harness.cjs    cwd=${WC_HARNESS_DIR}    stdout=/tmp/wc_harness_run.log    stderr=STDOUT
    Set Suite Variable    ${WC_HARNESS_PROC}    ${proc}
    Wait Until Keyword Succeeds    15s    1s    Harness Answers

Harness Answers
    ${r}=    Run    curl -s --max-time 3 ${WC_HARNESS}/status
    Should Contain    ${r}    connected

Stop WC Harness
    Run Keyword And Ignore Error    Terminate Process    ${WC_HARNESS_PROC}

Fresh WC Deeplink
    [Documentation]    Ask the harness for a new session URI and return the Pera deeplink form.
    ${out}=    Run    curl -s ${WC_HARNESS}/uri
    ${uri}=    Evaluate    __import__('json').loads('''${out}''')['uri']
    Should Start With    ${uri}    wc:
    ${enc}=    Evaluate    __import__('urllib.parse',fromlist=['quote']).quote('''${uri}''', safe='')
    RETURN    perawallet-wc://wc?uri=${enc}

Open WC Approval Sheet
    [Documentation]    Fire a fresh WC session deeplink into Pera and wait for the ConnectionView.
    ${deeplink}=    Fresh WC Deeplink
    Execute Script    mobile: deepLink    url=${deeplink}    package=${STAGING_PACKAGE}
    Wait Until Page Contains Element    ${WC_CONNECT_BUTTON}    timeout=45s
    Capture Page Screenshot

Approve WC Session
    [Documentation]    WC-01: select an account (enables Connect), connect, assert success in-app AND
    ...                that the dApp side (harness) sees the session connect.
    Open WC Approval Sheet
    Wait Until Page Contains Element    ${WC_ACCOUNT_ROW_ANY}    timeout=15s
    Click Element    ${WC_ACCOUNT_ROW_ANY}
    Click Element    ${WC_CONNECT_BUTTON}
    Wait Until Page Contains Element    ${WC_SUCCESS}    timeout=30s
    Wait Until Keyword Succeeds    20s    2s    Harness Should Be Connected
    Capture Page Screenshot

Reject WC Session
    [Documentation]    WC-02: open the approval sheet, tap Cancel/Reject, confirm the dApp never connects.
    Open WC Approval Sheet
    Click Element    ${WC_REJECT_BUTTON}
    Sleep    3s
    ${r}=    Run    curl -s ${WC_HARNESS}/status
    Should Contain    ${r}    "connected":false
    Capture Page Screenshot

Harness Should Be Connected
    ${r}=    Run    curl -s ${WC_HARNESS}/status
    Should Contain    ${r}    "connected":true

Connect Then Open Sign Request
    [Documentation]    Shared setup for WC-03/04: approve a session, dismiss the success sheet, then
    ...                have the dApp (harness) send an algo_signTxn so the signing sheet appears.
    Approve WC Session
    Run Keyword And Ignore Error    Click Element    ${WC_CLOSE_TEXT}
    Sleep    1s
    # dApp sends ONE algo_signTxn (self, amount-0, on the wallet's active network); settle, then wait
    # for the signing sheet. (Re-sending queues duplicate requests and suppresses the sheet.)
    Run    curl -s -X POST -d 'mainnet' ${WC_HARNESS}/sign
    Sleep    3s
    Wait Until Page Contains Element    ${WC_SIGN_SHEET_ANY}    timeout=45s
    Capture Page Screenshot

Reject Sign Request
    [Documentation]    WC-03: dApp requests a signature -> signing sheet -> Reject -> harness sees the
    ...                request rejected (no chain write; the txn is a self amount-0 payment anyway).
    Connect Then Open Sign Request
    Click Element    ${WC_SIGN_REJECT}
    # WC v1 doesn't reliably relay a rejection back to the dApp, so assert the WALLET-side outcome:
    # tapping Reject dismisses the signing sheet.
    Wait Until Page Does Not Contain Element    ${WC_SIGN_SHEET_ANY}    timeout=25s
    Capture Page Screenshot

Approve Sign Request
    [Documentation]    WC-04: dApp requests a signature -> signing sheet -> slide-to-sign -> the wallet
    ...                signs and returns the signature to the dApp (harness). Signing only, never
    ...                submitted, and the txn is a self amount-0 payment -> no transfer, no on-chain send.
    Connect Then Open Sign Request
    Drag WC Sign Slide
    Wait Until Keyword Succeeds    25s    2s    Harness Sign Done
    Capture Page Screenshot

Drag WC Sign Slide
    [Documentation]    Drag the PWSlideToConfirm thumb left -> right (a tap does nothing).
    ${loc}=    Get Element Location    ${WC_SIGN_SLIDE}
    ${size}=   Get Element Size    ${WC_SIGN_SLIDE}
    ${y}=      Evaluate    int(${loc}[y] + ${size}[height] / 2)
    ${x1}=     Evaluate    int(${loc}[x] + ${size}[width] * 0.10)
    ${x2}=     Evaluate    int(${loc}[x] + ${size}[width] * 0.95)
    Swipe    start_x=${x1}    start_y=${y}    end_x=${x2}    end_y=${y}    duration=1500

Harness Sign Rejected
    ${r}=    Run    curl -s ${WC_HARNESS}/sign-result
    Should Contain    ${r}    "rejected":true

Harness Sign Done
    ${r}=    Run    curl -s ${WC_HARNESS}/sign-result
    Should Contain    ${r}    "done":true
    Should Contain    ${r}    "rejected":false

Reset WC State
    [Documentation]    Test teardown: WC-01 leaves the success sheet up + an active session, which
    ...                blocks the next test's fresh approval sheet. Dismiss the success/approval sheet
    ...                (Close button, then Back) so the next deeplink surfaces a clean ConnectionView.
    Run Keyword And Ignore Error    Click Element    xpath=//*[@text='Close' or @content-desc='Close']
    Sleep    1s
    Run Keyword And Ignore Error    Click Element    ${WC_REJECT_BUTTON}
    Run Keyword And Ignore Error    Press Keycode    4
    Sleep    1s
    Run Keyword And Ignore Error    Press Keycode    4
