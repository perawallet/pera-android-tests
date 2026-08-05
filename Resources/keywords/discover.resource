*** Settings ***
Library     AppiumLibrary
Resource    ../locators/discover.resource
Resource    ../keywords/common.resource


*** Keywords ***
Dismiss Discover Age Gate If Present
    [Documentation]    Discover is age-gated (shared AgeGate). On first open a declaration sheet may
    ...                appear — accept "I am 18 or older". Tolerant no-op once already accepted.
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${DISCOVER_AGE_CONFIRM}    timeout=10s
    Run Keyword If    ${present}    Click Element    ${DISCOVER_AGE_CONFIRM}
    Run Keyword If    ${present}    Sleep    1s

Open Discover Tab
    [Documentation]    Tap the Discover tab (always in the bottom tab bar, regardless of current
    ...                screen) + clear the age gate. Does NOT gate on a Home element (the full-screen
    ...                Discover WebView hides Home, which broke re-navigation in D-03).
    Wait Until Page Contains Element    ${DISCOVER_TAB}    timeout=40s
    Click Element    ${DISCOVER_TAB}
    Dismiss Discover Age Gate If Present

Verify Discover WebView Loaded
    [Documentation]    D-01: the Discover tab mounts the full-screen WebView (remote Pera discover site).
    ...                Assert the WebView element renders (generous wait for the remote load).
    Open Discover Tab
    Wait Until Page Contains Element    ${DISCOVER_WEBVIEW}    timeout=60s
    Page Should Contain Element    ${DISCOVER_WEBVIEW}
    Page Should Not Contain Element    ${DISCOVER_AGE_RETRY}
    Capture Page Screenshot

Verify Discover Age Declaration Flow
    [Documentation]    D-02: on first Discover open the age-declaration sheet is shown; accepting
    ...                "18 or older" proceeds to the WebView. Skip if age is already accepted.
    Wait Until Page Contains Element    ${DISCOVER_TAB}    timeout=20s
    Click Element    ${DISCOVER_TAB}
    ${decl}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${DISCOVER_AGE_CONFIRM}    timeout=10s
    Run Keyword If    not ${decl}    Skip    Age already accepted this session (no declaration sheet).
    Click Element    ${DISCOVER_AGE_CONFIRM}
    Wait Until Page Contains Element    ${DISCOVER_WEBVIEW}    timeout=60s
    Capture Page Screenshot

Verify Discover Reloads After Tab Switch
    [Documentation]    D-03: Discover survives navigating away and back (WebView re-mounts/loads).
    ...                Re-taps the Discover tab directly after Home (no account-button gate, which the
    ...                full-screen WebView can delay).
    Verify Discover WebView Loaded
    Wait Until Page Contains Element    ${DISCOVER_HOME_TAB}    timeout=20s
    Click Element    ${DISCOVER_HOME_TAB}
    Sleep    2s
    Wait Until Page Contains Element    ${DISCOVER_TAB}    timeout=20s
    Click Element    ${DISCOVER_TAB}
    Dismiss Discover Age Gate If Present
    Wait Until Page Contains Element    ${DISCOVER_WEBVIEW}    timeout=60s
    Capture Page Screenshot
