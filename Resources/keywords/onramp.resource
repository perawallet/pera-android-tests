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
    Wait Until Page Contains Element    ${ONRAMP_FUND_TAB}    timeout=40s
    Click Element    ${ONRAMP_FUND_TAB}
    Dismiss Onramp Age Gate If Present
    Dismiss Onramp Introduction If Present

Verify Onramp Buy Screen Loads
    [Documentation]    ONR-01: opening the Fund tab reaches the Buy surface. The Fund header tab is
    ...                the stable anchor (rendered immediately, independent of provider-quote loading).
    Open Fund Tab
    Wait Until Page Contains Element    ${ONRAMP_TAB_FUND}    timeout=40s
    Page Should Contain Element    ${ONRAMP_TAB_FUND}
    Capture Page Screenshot

Verify Onramp Header Tabs Switch
    [Documentation]    ONR-02: the buy surface exposes Fund + History header tabs; the pager switches
    ...                between them. No purchase is attempted (KYC/payment is out of automatable scope).
    Wait Until Page Contains Element    ${ONRAMP_TAB_HISTORY}    timeout=30s
    Click Element    ${ONRAMP_TAB_HISTORY}
    Sleep    1s
    Wait Until Page Contains Element    ${ONRAMP_TAB_FUND}    timeout=30s
    Click Element    ${ONRAMP_TAB_FUND}
    Sleep    1s
    Page Should Contain Element    ${ONRAMP_TAB_FUND}
    Capture Page Screenshot

Verify Onramp Region Chip Shown
    [Documentation]    ONR-03: the buy form header shows the region/country chip (region indicator
    ...                renders immediately, before any quote loads).
    Wait Until Page Contains Element    ${ONRAMP_COUNTRY_CHIP}    timeout=30s
    Page Should Contain Element    ${ONRAMP_COUNTRY_CHIP}
    Capture Page Screenshot

Return To Home From Fund
    [Documentation]    Test teardown: return to Home so the next case starts from the tab bar.
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${ONRAMP_HOME_TAB}    timeout=15s
    Run Keyword If    ${present}    Click Element    ${ONRAMP_HOME_TAB}
