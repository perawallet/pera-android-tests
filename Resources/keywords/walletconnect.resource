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
