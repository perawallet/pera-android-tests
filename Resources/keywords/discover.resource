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
    ...
    ...                Re-taps rather than tapping once. A blind Click Element on a tab is lost
    ...                whenever a late first-run prompt is up: the tap does nothing, the
    ...                destination never arrives, and the wait fails naming an element that was
    ...                never going to appear. Dismissing the prompt afterwards does not help -
    ...                the tap has to be REPEATED once the way is clear. Measured on
    ...                v7.2.0-alpha.2, 2026-10-14: Onramp 0/3, Transactions 0/4 and Discover 0/2
    ...                in one regression, every leaf naming a tab destination.
    Wait Until Page Contains Element    ${DISCOVER_TAB}    timeout=40s
    # Same shape as Open Fund Tab: the WebView is behind the age gate, so a keyword that waits for
    # the destination before this one's dismissal runs would raise on a gate it was about to clear.
    FOR    ${i}    IN RANGE    3
        # Sweep BEFORE tapping: v7.2.0's pin_security_prompt comes up over Home on the first tab
        # tap and never auto-dismisses, so without this every later tap lands on it.
        Run Keyword And Ignore Error    common.Dismiss PIN Prompt If Present
        Run Keyword And Ignore Error    common.Dismiss Blocking Overlays
        Run Keyword And Ignore Error    common.Tap Element Onscreen    ${DISCOVER_TAB}
        Dismiss Discover Age Gate If Present
        ${reached}=    common.Element Is Present    ${DISCOVER_WEBVIEW}    probe_timeout=5
        IF    ${reached}    RETURN
        Log    Discover did not open on attempt ${i}; a gate swallowed the tap. Retrying.    level=WARN
    END

Verify Discover WebView Loaded
    [Documentation]    D-01: the Discover tab mounts the full-screen WebView (remote Pera discover site).
    ...                Assert the WebView element renders (generous wait for the remote load).
    Open Discover Tab
    Wait Until Page Contains Element    ${DISCOVER_WEBVIEW}    timeout=60s
    Page Should Contain Element    ${DISCOVER_WEBVIEW}
    Page Should Not Contain Element    ${DISCOVER_AGE_RETRY}
    Safe Screenshot

Verify Discover Age Declaration Flow
    [Documentation]    D-02: on first Discover open the age-declaration sheet is shown; accepting
    ...                "18 or older" proceeds to the WebView. Skip if age is already accepted.
    Wait Until Page Contains Element    ${DISCOVER_TAB}    timeout=20s
    common.Tap Element Onscreen    ${DISCOVER_TAB}
    ${decl}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${DISCOVER_AGE_CONFIRM}    timeout=10s
    Run Keyword If    not ${decl}    Skip    Age already accepted this session (no declaration sheet).
    common.Tap Until Screen Changes    ${DISCOVER_AGE_CONFIRM}    ${DISCOVER_WEBVIEW}    timeout=20s
    Wait Until Page Contains Element    ${DISCOVER_WEBVIEW}    timeout=60s
    Safe Screenshot

Verify Discover Reloads After Tab Switch
    [Documentation]    D-03: Discover survives navigating away and back (WebView re-mounts/loads).
    ...                Re-taps the Discover tab directly after Home (no account-button gate, which the
    ...                full-screen WebView can delay).
    Verify Discover WebView Loaded
    Wait Until Page Contains Element    ${DISCOVER_HOME_TAB}    timeout=20s
    common.Tap Element Onscreen    ${DISCOVER_HOME_TAB}
    Sleep    2s
    Wait Until Page Contains Element    ${DISCOVER_TAB}    timeout=20s
    Run Keyword And Ignore Error    common.Tap Element Onscreen    ${DISCOVER_TAB}
    Dismiss Discover Age Gate If Present
    Wait Until Page Contains Element    ${DISCOVER_WEBVIEW}    timeout=60s
    Safe Screenshot
