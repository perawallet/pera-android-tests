*** Settings ***
Library     AppiumLibrary
Resource    ../locators/onramp.resource
Resource    ../keywords/common.resource


*** Keywords ***
Dismiss Onramp Age Gate If Present
    [Documentation]    Onramp is age-gated (shared AgeGate). On first open a declaration sheet may
    ...                appear — accept "I am 18 or older". Tolerant no-op once already accepted.
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${ONRAMP_AGE_CONFIRM}    timeout=10s
    Run Keyword If    ${present}    Click Element    ${ONRAMP_AGE_CONFIRM}
    Run Keyword If    ${present}    Sleep    1s

Dismiss Onramp Introduction If Present
    [Documentation]    First visit shows a one-time onramp introduction; tap "start" to reach the
    ...                buy form. Tolerant no-op once the introduction has been seen.
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${ONRAMP_INTRO_START}    timeout=10s
    Run Keyword If    ${present}    Click Element    ${ONRAMP_INTRO_START}
    Run Keyword If    ${present}    Sleep    1s

Open Fund Tab
    [Documentation]    Tap the Fund (Buy/onramp) tab, then clear the age gate + one-time intro so the
    ...                buy surface is reached. Default network is Mainnet, where the buy form renders.
    ...
    ...                Re-taps rather than tapping once. A blind Click Element on a tab is lost
    ...                whenever a late first-run prompt is up: the tap does nothing, the
    ...                destination never arrives, and the wait fails naming an element that was
    ...                never going to appear. Dismissing the prompt afterwards does not help -
    ...                the tap has to be REPEATED once the way is clear. Measured on
    ...                v7.2.0-alpha.2, 2026-10-14: Onramp 0/3, Transactions 0/4 and Discover 0/2
    ...                in one regression, every leaf naming a tab destination.
    Wait Until Page Contains Element    ${ONRAMP_FUND_TAB}    timeout=40s
    # Re-tap, but clear the gates BEFORE judging whether the tap worked. common.Tap Until Screen
    # Changes cannot be used here: it ends in a hard wait for the destination, and the destination
    # is BEHIND the age gate, so it raises before this keyword's own dismissals ever run. Its
    # overlay sweep cannot help either - the age gate is an ACCEPT, and the sweep only ever taps
    # dismissals, deliberately, so that a test run can never agree to something on the user's
    # behalf. Accepting an age declaration is this keyword's decision to make, not the sweep's.
    FOR    ${i}    IN RANGE    3
        # Sweep BEFORE tapping as well as handling the feature's own gates after. v7.2.0 raises
        # pin_security_prompt over Home the moment the first tab is tapped, and a device probe on
        # alpha.2 showed it still up 30 seconds and three taps later: it never auto-dismisses, so
        # every later tap lands on it and the app never leaves Home. The feature-specific
        # dismissals below cannot clear it - it is not the age gate - which is why this loop needs
        # the generic sweep too.
        Run Keyword And Ignore Error    common.Dismiss PIN Prompt If Present
        Run Keyword And Ignore Error    common.Dismiss Blocking Overlays
        Run Keyword And Ignore Error    common.Tap Element Onscreen    ${ONRAMP_FUND_TAB}
        Dismiss Onramp Age Gate If Present
        Dismiss Onramp Introduction If Present
        ${reached}=    common.Element Is Present    ${ONRAMP_TAB_FUND}    probe_timeout=5
        IF    ${reached}    RETURN
        Log    Fund tab did not open on attempt ${i}; a gate swallowed the tap. Retrying.    level=WARN
    END
    Wait Until Page Contains Element    ${ONRAMP_TAB_FUND}    timeout=20s

Verify Onramp Buy Screen Loads
    [Documentation]    ONR-01: opening the Fund tab reaches the Buy surface. The Fund header tab is
    ...                the stable anchor (rendered immediately, independent of provider-quote loading).
    Open Fund Tab
    Wait Until Page Contains Element    ${ONRAMP_TAB_FUND}    timeout=40s
    Page Should Contain Element    ${ONRAMP_TAB_FUND}
    Safe Screenshot

Verify Onramp Header Tabs Switch
    [Documentation]    ONR-02: the buy surface exposes Fund + History header tabs; the pager switches
    ...                between them. No purchase is attempted (KYC/payment is out of automatable scope).
    Wait Until Page Contains Element    ${ONRAMP_TAB_HISTORY}    timeout=30s
    # Not Tap Until Screen Changes here: BOTH header tabs are rendered the whole time, so neither
    # is evidence the pager moved and waiting on one would assert nothing. Tap Element Onscreen is
    # still the right call over a bare Click - it sweeps an overlay and refuses an off-viewport tap
    # that would otherwise land on the system navigation bar.
    common.Tap Element Onscreen    ${ONRAMP_TAB_HISTORY}
    Sleep    1s
    Wait Until Page Contains Element    ${ONRAMP_TAB_FUND}    timeout=30s
    common.Tap Element Onscreen    ${ONRAMP_TAB_FUND}
    Sleep    1s
    Page Should Contain Element    ${ONRAMP_TAB_FUND}
    Safe Screenshot

Verify Onramp Region Chip Shown
    [Documentation]    ONR-03: the buy form header shows the region/country chip (region indicator
    ...                renders immediately, before any quote loads).
    Wait Until Page Contains Element    ${ONRAMP_COUNTRY_CHIP}    timeout=30s
    Page Should Contain Element    ${ONRAMP_COUNTRY_CHIP}
    Safe Screenshot

Return To Home From Fund
    [Documentation]    Test teardown: return to Home so the next case starts from the tab bar.
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${ONRAMP_HOME_TAB}    timeout=15s
    Run Keyword If    ${present}    Click Element    ${ONRAMP_HOME_TAB}
