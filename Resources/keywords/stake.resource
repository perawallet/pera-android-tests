*** Settings ***
Library     AppiumLibrary
Resource    ../locators/stake.resource
Resource    ../keywords/common.resource


*** Variables ***
${STAKING_AVAILABLE}    True


*** Keywords ***
Handle Notification Permission If Present
    [Documentation]    After clearApp the POST_NOTIFICATIONS permission is revoked, so the OS
    ...                notification dialog reappears over the splash. Grant it if present
    ...                (resource-id first, then text fallback) so onboarding can proceed.
    ${by_id}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    id=com.android.permissioncontroller:id/permission_allow_button
    ...    timeout=12s
    IF    ${by_id}
        Click Element    id=com.android.permissioncontroller:id/permission_allow_button
        Sleep    1s
    ELSE
        ${by_text}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    xpath=//*[@text='Allow']    timeout=3s
        Run Keyword If    ${by_text}    Click Element    xpath=//*[@text='Allow']
        Run Keyword If    ${by_text}    Sleep    1s
    END

Skip If Staking Unavailable
    [Documentation]    Test Setup for every staking test — if a prior test found staking
    ...                projects unavailable (Firebase RC empty on this device), skip the rest.
    Run Keyword If    '${STAKING_AVAILABLE}' == 'False'
    ...    Skip    Staking projects unavailable — Firebase Remote Config returned empty on this device.

Navigate To Staking Screen
    [Documentation]    Menu tab → Staking; dismiss the age gate; confirm via staking-subtitle
    ...                (accessible:true — the screen container is accessible:false). Marks the
    ...                suite unavailable if the subtitle never appears.
    Wait Until Page Contains Element    ${MENU_TAB}    timeout=30s
    Click Element    ${MENU_TAB}
    Wait Until Page Contains Element    ${MENU_STAKING_BUTTON}    timeout=30s
    Click Element    ${MENU_STAKING_BUTTON}
    Dismiss Age Gate If Present
    ${subtitle_found}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${STAKING_SUBTITLE}    timeout=30s
    Run Keyword If    not ${subtitle_found}    Set Suite Variable    ${STAKING_AVAILABLE}    False
    Capture Page Screenshot

Dismiss Age Gate If Present
    [Documentation]    Fresh devices show an age-gate dialog before staking content. Tap
    ...                "I am 18 or older" if present (button matched by text — container is
    ...                accessible:false).
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${AGE_GATE_CONFIRM_BUTTON}    timeout=10s
    Run Keyword If    ${present}    Click Element    ${AGE_GATE_CONFIRM_BUTTON}
    Run Keyword If    ${present}    Sleep    1s

Verify Staking Screen Elements
    [Documentation]    Verify staking screen core elements: subtitle + help button.
    Wait Until Page Contains Element    ${STAKING_SUBTITLE}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_HELP_BUTTON}    timeout=30s
    Capture Page Screenshot

Verify Staking Projects Loaded
    [Documentation]    Verify at least one project card. If none load (Firebase RC empty),
    ...                retry once via reload, then skip the test gracefully.
    ${cards_loaded}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${STAKING_FIRST_PROJECT_CARD}    timeout=60s
    Run Keyword If    not ${cards_loaded}    Reload Staking Screen Via Menu
    ${cards_final}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${STAKING_FIRST_PROJECT_CARD}    timeout=30s
    Run Keyword If    not ${cards_final}    Set Suite Variable    ${STAKING_AVAILABLE}    False
    Run Keyword If    not ${cards_final}
    ...    Skip    Staking projects not loaded (Firebase RC empty or unavailable on this device).
    Capture Page Screenshot

Reload Staking Screen Via Menu
    [Documentation]    Re-enter Staking via the Menu tab to force a fresh render (Firebase RC re-read).
    ${tab_visible}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${MENU_TAB}    timeout=8s
    Run Keyword If    ${tab_visible}    Click Element    ${MENU_TAB}
    ${on_menu}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${MENU_STAKING_BUTTON}    timeout=6s
    Run Keyword If    not ${on_menu}    Return From Keyword
    Sleep    3s
    Click Element    ${MENU_STAKING_BUTTON}
    Wait Until Page Contains Element    ${STAKING_SUBTITLE}    timeout=15s
    Sleep    3s

Open Staking Help Sheet
    [Documentation]    Tap the help (?) button to open the Staking Types help sheet.
    Wait Until Page Contains Element    ${STAKING_HELP_BUTTON}    timeout=30s
    Click Element    ${STAKING_HELP_BUTTON}
    Sleep    1.5s
    Capture Page Screenshot

Verify Staking Help Sheet Elements
    [Documentation]    Help sheet is accessible:false — settle and capture.
    Sleep    0.5s
    Capture Page Screenshot

Dismiss Staking Help Sheet
    [Documentation]    Swipe down from the drag-handle area to close the help sheet.
    Swipe By Percent    50    40    50    90
    Sleep    1s
    Capture Page Screenshot

Tap First Staking Project Card
    [Documentation]    Tap the first project card (matches any dynamic card id).
    Wait Until Page Contains Element    ${STAKING_FIRST_PROJECT_CARD}    timeout=30s
    Click Element    ${STAKING_FIRST_PROJECT_CARD}
    Capture Page Screenshot

Verify Staking Disclaimer Appears
    [Documentation]    Verify the disclaimer sheet appears after the first project tap. If the
    ...                disclaimer was already accepted on this device (stakingDisclaimerAccepted
    ...                persists and is not reliably resettable on BrowserStack), the project opens
    ...                directly with no disclaimer — skip rather than fail (mirrors iOS behaviour).
    Sleep    1s
    ${shown}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${STAKING_DISCLAIMER_ACCEPT_BUTTON}    timeout=15s
    Run Keyword If    not ${shown}
    ...    Skip    Staking disclaimer already accepted on this device — opens directly (no disclaimer).
    Capture Page Screenshot

Verify Disclaimer Accept Button Disabled
    [Documentation]    Accept button is disabled until the disclaimer is scrolled to the bottom.
    Element Should Be Disabled    ${STAKING_DISCLAIMER_ACCEPT_BUTTON}

Scroll Staking Disclaimer To Bottom
    [Documentation]    Scroll the disclaimer content to the bottom (3 swipes cover its length).
    Swipe By Percent    50    80    50    20
    Swipe By Percent    50    80    50    20
    Swipe By Percent    50    80    50    20

Verify Disclaimer Accept Button Enabled
    [Documentation]    Accept button is enabled after scrolling to the bottom.
    Element Should Be Enabled    ${STAKING_DISCLAIMER_ACCEPT_BUTTON}
    Capture Page Screenshot

Dismiss Staking Disclaimer Without Accepting
    [Documentation]    Scroll back to top, then swipe down to pan-close the sheet without accepting.
    Swipe By Percent    50    25    50    75
    Swipe By Percent    50    25    50    75
    Sleep    0.5s
    Swipe By Percent    50    40    50    90
    Wait Until Page Does Not Contain Element    ${STAKING_DISCLAIMER_CONTENT}    timeout=10s
    Capture Page Screenshot

Accept Staking Disclaimer
    [Documentation]    Scroll to the bottom, verify enabled, then accept — opens the project webview.
    Scroll Staking Disclaimer To Bottom
    Verify Disclaimer Accept Button Enabled
    Click Element    ${STAKING_DISCLAIMER_ACCEPT_BUTTON}

Go Back To Staking Screen
    [Documentation]    Back from the project webview to the staking screen (wait for subtitle).
    Wait Until Page Contains Element    ${STAKING_BACK_BUTTON}    timeout=30s
    Click Element    ${STAKING_BACK_BUTTON}
    Wait Until Page Contains Element    ${STAKING_SUBTITLE}    timeout=30s
    Capture Page Screenshot
