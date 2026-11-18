*** Settings ***
Library     AppiumLibrary
Library     Process
Library     OperatingSystem
Library     String
Library     Collections
Resource    ../keywords/common.resource


*** Variables ***
${WC_HARNESS}               http://localhost:8899
${WC_HARNESS_DIR}           ${EXECDIR}${/}wc-harness
${STAGING_PACKAGE}          %{APP_PACKAGE=com.algorand.perarn.staging}
# #1072 + PERA-4741 testIDs (tolerant: resource-id or content-desc on Android)
${WC_CONNECT_BUTTON}        xpath=//*[@resource-id='wc_connect_button' or @content-desc='wc_connect_button']
${WC_REJECT_BUTTON}         xpath=//*[@resource-id='wc_reject_button' or @content-desc='wc_reject_button']
${WC_SUCCESS}               xpath=//*[@resource-id='wc_connection_success' or @content-desc='wc_connection_success']
${WC_ACCOUNT_ROW_ANY}       xpath=//*[starts-with(@resource-id,'wc_account_row_') or starts-with(@content-desc,'wc_account_row_')]
${WC_CLOSE_TEXT}            xpath=//*[@text='Close' or @content-desc='Close']
# Signing-request sheet (PERA-4740 signing_reject_button + pre-existing sign-request-view / signing-confirm-slide)
${WC_SIGN_REQUEST}          xpath=//*[@resource-id='sign-request-view' or @content-desc='sign-request-view']
${WC_SIGN_REJECT}           xpath=//*[@resource-id='signing_reject_button' or @content-desc='signing_reject_button']
${WC_SIGN_SLIDE}            xpath=//*[@resource-id='signing-confirm-slide' or @content-desc='signing-confirm-slide']
# Any signing-sheet control = the request surfaced (the sheet may be SignRequestView OR
# SingleTransactionScreen's review + SigningActionButtons).
${WC_SIGN_SHEET_ANY}        xpath=//*[@resource-id='sign-request-view' or @resource-id='signing_transaction_review' or @resource-id='signing-confirm-slide' or @resource-id='signing_reject_button' or @content-desc='sign-request-view' or @content-desc='signing-confirm-slide' or @content-desc='signing_reject_button']
# WC-07/08/09 — distinct signing surfaces via algo_signData (ARC-60 / arbitrary-data) + grouped algo_signTxn.
${WC_ARBITRARY_SHEET}       xpath=//*[@resource-id='arbitrary-data-confirm-slide' or @content-desc='arbitrary-data-confirm-slide']
${WC_ARBITRARY_REJECT}      xpath=//*[@resource-id='arbitrary-data-reject-button' or @content-desc='arbitrary-data-reject-button']
${WC_ARC60_SHEET}           xpath=//*[@resource-id='arc60-confirm-slide' or @content-desc='arc60-confirm-slide']
${WC_GROUP_SHEET}           xpath=//*[@resource-id='signing-confirm-slide' or @content-desc='signing-confirm-slide' or @resource-id='signing_reject_button' or @content-desc='signing_reject_button' or @resource-id='group_detail_screen' or @content-desc='group_detail_screen']
${WC_GROUP_ROW}             xpath=//*[@resource-id='group_preview_item' or @content-desc='group_preview_item']
${WC_GROUP_DETAIL}          xpath=//*[@resource-id='group_detail_screen' or @content-desc='group_detail_screen']
# --- Settings -> WalletConnect session list (WC-05/06). Existing app testIDs; tolerant resource-id
#    OR content-desc on Android. Container PWScreens (wallet_connect_screen / _details_screen) are
#    accessible:false -> anchor on the accessible row/buttons, never the screen container. ---
${WC_MENU_TAB}              xpath=//*[@resource-id='Menu' or @content-desc='Menu']
${WC_MENU_SETTINGS}         xpath=//*[@resource-id='menu_settings_button' or @content-desc='menu_settings_button']
${WC_SETTINGS_ITEM}         xpath=//*[@resource-id='settings_item_walletconnect_sessions' or @content-desc='settings_item_walletconnect_sessions']
${WC_SESSION_ITEM}          xpath=//*[@resource-id='wallet_connect_session_item' or @content-desc='wallet_connect_session_item']
${WC_EMPTY_CONNECT}         xpath=//*[@resource-id='wallet_connect_connect_button' or @content-desc='wallet_connect_connect_button']
${WC_CLEAR_ALL}             xpath=//*[@resource-id='wallet_connect_clear_all_button' or @content-desc='wallet_connect_clear_all_button']
${WC_DETAILS_DELETE}        xpath=//*[@resource-id='wallet_connect_details_delete_button' or @content-desc='wallet_connect_details_delete_button']
${WC_DETAILS_CONFIRM}       xpath=//*[@resource-id='wallet_connect_details_confirm_delete_button' or @content-desc='wallet_connect_details_confirm_delete_button']
${WC_DETAILS_CANCEL}        xpath=//*[@resource-id='wallet_connect_details_cancel_button' or @content-desc='wallet_connect_details_cancel_button']
# The clear-all (delete all) confirm dialog is a native @rneui Dialog.Button with NO testID -> match label.
${WC_DELETE_ALL_CONFIRM}    xpath=//*[@text='Delete' or @content-desc='Delete']


*** Keywords ***
Start WC Harness
    [Documentation]    Launch the host-side WC v1 dApp harness (localhost:8899) that opens sessions on
    ...                Pera's bridge. Waits until the HTTP surface answers.
    ${proc}=    Start Process
    ...    node
    ...    harness.cjs
    ...    cwd=${WC_HARNESS_DIR}
    ...    stdout=/tmp/wc_harness_run.log
    ...    stderr=STDOUT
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
    Safe Screenshot

Approve WC Session
    [Documentation]    WC-01: select an account (enables Connect), connect, assert success in-app AND
    ...                that the dApp side (harness) sees the session connect.
    Open WC Approval Sheet
    Wait Until Page Contains Element    ${WC_ACCOUNT_ROW_ANY}    timeout=15s
    Click Element    ${WC_ACCOUNT_ROW_ANY}
    Click Element    ${WC_CONNECT_BUTTON}
    Wait Until Page Contains Element    ${WC_SUCCESS}    timeout=30s
    Wait Until Keyword Succeeds    20s    2s    Harness Should Be Connected
    Safe Screenshot

Reject WC Session
    [Documentation]    WC-02: open the approval sheet, tap Cancel/Reject, confirm the dApp never connects.
    Open WC Approval Sheet
    Click Element    ${WC_REJECT_BUTTON}
    Sleep    3s
    ${r}=    Run    curl -s ${WC_HARNESS}/status
    Should Contain    ${r}    "connected":false
    Safe Screenshot

Harness Should Be Connected
    ${r}=    Run    curl -s ${WC_HARNESS}/status
    Should Contain    ${r}    "connected":true

Connect Then Open Sign Request
    [Documentation]    Shared setup for WC-03/04: approve a session, dismiss the success sheet, then
    ...                have the dApp (harness) send an algo_signTxn so the signing sheet appears.
    Approve WC Session
    common.Click If Present    ${WC_CLOSE_TEXT}
    Sleep    1s
    # dApp sends ONE algo_signTxn (self, amount-0, on the wallet's active network); settle, then wait
    # for the signing sheet. (Re-sending queues duplicate requests and suppresses the sheet.)
    Run    curl -s -X POST -d 'mainnet' ${WC_HARNESS}/sign
    Sleep    3s
    Wait Until Page Contains Element    ${WC_SIGN_SHEET_ANY}    timeout=45s
    Safe Screenshot

Connect Then Send Sign Kind
    [Documentation]    Shared setup for WC-07/08/09: approve a session, dismiss the success sheet, then
    ...                have the dApp (harness) send a SPECIFIC sign request and wait for that request's
    ...                signing sheet. Same WC v1 channel as WC-03/04, so the sheet renders only
    ...                intermittently on BrowserStack (env-limited — see the sign-sheet finding).
    [Arguments]    ${endpoint}    ${sheet_locator}
    Approve WC Session
    common.Click If Present    ${WC_CLOSE_TEXT}
    Sleep    1s
    Run    curl -s -X POST -d 'mainnet' ${WC_HARNESS}${endpoint}
    Sleep    3s
    Wait Until Page Contains Element    ${sheet_locator}    timeout=45s
    Safe Screenshot

Drill Into Group Detail
    [Documentation]    WC-09 drill-in: tap the group preview row (group_preview_item) and confirm it
    ...                navigates to the group detail screen (group_detail_screen). Tolerant caller:
    ...                the harness's 2 grouped txns may render as one group row or as separate rows
    ...                depending on the signing pipeline, so callers wrap this in Run Keyword And Ignore Error.
    Wait Until Page Contains Element    ${WC_GROUP_ROW}    timeout=8s
    Click Element    ${WC_GROUP_ROW}
    Wait Until Page Contains Element    ${WC_GROUP_DETAIL}    timeout=15s

Reject Sign Request
    [Documentation]    WC-03: dApp requests a signature -> signing sheet -> Reject -> harness sees the
    ...                request rejected (no chain write; the txn is a self amount-0 payment anyway).
    Connect Then Open Sign Request
    Click Element    ${WC_SIGN_REJECT}
    # WC v1 doesn't reliably relay a rejection back to the dApp, so assert the WALLET-side outcome:
    # tapping Reject dismisses the signing sheet.
    #
    # Scoped to the sheet ITSELF, not ${WC_SIGN_SHEET_ANY}. That locator is a seven-way OR that
    # also names signing_transaction_review and signing-confirm-slide — inner screens of
    # SigningRoutes, which sets detachInactiveScreens={false} and therefore keeps them in the page
    # source after they stop being current. An absence oracle over those can fail while the sheet
    # has in fact closed.
    #
    # Stated as what it is: REASONED from the navigator, not measured. It may also explain the
    # ~1/7 BrowserStack-only flake recorded against WC-03/WC-04, but that is a hypothesis and this
    # change is justified without it — the wide locator is wrong in shape here either way.
    ${sheet_gone}=    Set Variable
    ...    xpath=//*[@resource-id='sign-request-view' or @content-desc='sign-request-view' or @resource-id='signing_reject_button' or @content-desc='signing_reject_button']
    Wait Until Page Does Not Contain Element    ${sheet_gone}    timeout=25s
    Safe Screenshot

Approve Sign Request
    [Documentation]    WC-04: dApp requests a signature -> signing sheet -> slide-to-sign -> the wallet
    ...                signs and returns the signature to the dApp (harness). Signing only, never
    ...                submitted, and the txn is a self amount-0 payment -> no transfer, no on-chain send.
    Connect Then Open Sign Request
    Drag WC Sign Slide
    Wait Until Keyword Succeeds    25s    2s    Harness Sign Done
    Safe Screenshot

Drag WC Sign Slide
    [Documentation]    Drag the PWSlideToConfirm thumb left -> right (a tap does nothing).
    ${loc}=    Get Element Location    ${WC_SIGN_SLIDE}
    ${size}=    Get Element Size    ${WC_SIGN_SLIDE}
    ${y}=    Evaluate    int(${loc}[y] + ${size}[height] / 2)
    ${x1}=    Evaluate    int(${loc}[x] + ${size}[width] * 0.10)
    ${x2}=    Evaluate    int(${loc}[x] + ${size}[width] * 0.95)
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
    common.Click If Present    ${WC_REJECT_BUTTON}
    Run Keyword And Ignore Error    common.Robust Back
    Sleep    1s
    Run Keyword And Ignore Error    common.Robust Back

Reach WC Settings List With Active Session
    [Documentation]    WC-05/06 setup: approve a live WC session, dismiss the success sheet, then
    ...                Menu -> Settings -> WalletConnect. With an active session the screen shows the
    ...                session list (not the empty state), so assert the session row renders.
    Approve WC Session
    common.Click If Present    ${WC_CLOSE_TEXT}
    Sleep    1s
    Wait Until Page Contains Element    ${WC_MENU_TAB}    timeout=30s
    Click Element    ${WC_MENU_TAB}
    Wait Until Page Contains Element    ${WC_MENU_SETTINGS}    timeout=30s
    Click Element    ${WC_MENU_SETTINGS}
    Wait Until Page Contains Element    ${WC_SETTINGS_ITEM}    timeout=30s
    Click Element    ${WC_SETTINGS_ITEM}
    Wait Until Page Contains Element    ${WC_SESSION_ITEM}    timeout=30s
    Safe Screenshot

Open WC Session Details
    [Documentation]    Tap the session row -> the WalletConnect session details screen (anchor on the
    ...                accessible delete button; the details PWScreen container is accessible:false).
    Click Element    ${WC_SESSION_ITEM}
    Wait Until Page Contains Element    ${WC_DETAILS_DELETE}    timeout=30s
    Safe Screenshot

Cancel WC Session Delete
    [Documentation]    Open the delete confirmation dialog, then Cancel -> stays on the details screen
    ...                with the session intact (delete button still present).
    Click Element    ${WC_DETAILS_DELETE}
    Wait Until Page Contains Element    ${WC_DETAILS_CANCEL}    timeout=20s
    Click Element    ${WC_DETAILS_CANCEL}
    Wait Until Page Contains Element    ${WC_DETAILS_DELETE}    timeout=20s
    Safe Screenshot

Disconnect WC Session From Details
    [Documentation]    Delete -> confirm -> the session is removed and the list returns to the empty
    ...                state (connect button shown, no session row). Leaves the wallet session-clean.
    ...                The screen only pops back to the (now empty) list AFTER disconnect() resolves —
    ...                a WC v1 bridge round-trip that is slow when the socket idled during navigation —
    ...                so the empty-state wait is generous (90s), not a UI-render wait.
    Click Element    ${WC_DETAILS_DELETE}
    Wait Until Page Contains Element    ${WC_DETAILS_CONFIRM}    timeout=20s
    Click Element    ${WC_DETAILS_CONFIRM}
    Wait Until Page Contains Element    ${WC_EMPTY_CONNECT}    timeout=90s
    Page Should Not Contain Element    ${WC_SESSION_ITEM}
    Safe Screenshot

Clear All WC Sessions
    [Documentation]    From the populated list, Clear All -> confirm the delete-all dialog -> the list
    ...                returns to the empty state. Leaves the wallet session-clean. deleteAllSessions()
    ...                also does a per-session bridge disconnect, so the empty-state wait is generous.
    Click Element    ${WC_CLEAR_ALL}
    Wait Until Page Contains Element    ${WC_DELETE_ALL_CONFIRM}    timeout=20s
    Click Element    ${WC_DELETE_ALL_CONFIRM}
    Wait Until Page Contains Element    ${WC_EMPTY_CONNECT}    timeout=90s
    Page Should Not Contain Element    ${WC_SESSION_ITEM}
    Safe Screenshot
