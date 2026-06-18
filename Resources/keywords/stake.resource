*** Settings ***
Library       AppiumLibrary
Library       OperatingSystem
Library       RequestsLibrary
Resource      ../locators/stake.resource

*** Keywords ***
Navigate To Staking Screen
    [Documentation]    Navigates to the staking screen via the bottom menu.
    Wait Until Page Contains Element    ${MENU_BUTTON}    timeout=30s
    Click Element    ${MENU_BUTTON}
    Wait Until Page Contains Element    ${STAKING_BUTTON}    timeout=30s
    Click Element    ${STAKING_BUTTON}
    Wait Until Page Contains Element    ${STAKING_SCREEN}    timeout=30s
    Capture Page Screenshot

Verify Staking Screen Elements
    [Documentation]    Verifies main staking screen elements are visible.
    Wait Until Page Contains Element    ${STAKING_SCREEN}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_SUBTITLE}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_HELP_BUTTON}    timeout=30s
    Capture Page Screenshot

Verify Staking Projects List
    Wait Until Page Contains Element    ${STAKING_PROJECTS_LIST}    timeout=30s
    Capture Page Screenshot

Open Staking Help Sheet
    Wait Until Page Contains Element    ${STAKING_HELP_BUTTON}    timeout=30s
    Click Element    ${STAKING_HELP_BUTTON}
    Capture Page Screenshot

Verify Staking Help Sheet Elements
    Wait Until Page Contains Element    ${STAKING_HELP_SHEET}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_HELP_TITLE}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_HELP_CLOSE_BUTTON}    timeout=30s
    Capture Page Screenshot

Close Staking Help Sheet
    Wait Until Page Contains Element    ${STAKING_HELP_CLOSE_BUTTON}    timeout=30s
    Click Element    ${STAKING_HELP_CLOSE_BUTTON}
    Capture Page Screenshot

Verify Staking Disclaimer Elements
    Wait Until Page Contains Element    ${STAKING_DISCLAIMER_SHEET}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_DISCLAIMER_TITLE}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_DISCLAIMER_CONTENT}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_DISCLAIMER_ACCEPT_BUTTON}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_DISCLAIMER_CLOSE_BUTTON}    timeout=30s
    Capture Page Screenshot

Accept Staking Disclaimer
    Wait Until Page Contains Element    ${STAKING_DISCLAIMER_ACCEPT_BUTTON}    timeout=30s
    Click Element    ${STAKING_DISCLAIMER_ACCEPT_BUTTON}
    Capture Page Screenshot

Close Staking Disclaimer
    Wait Until Page Contains Element    ${STAKING_DISCLAIMER_CLOSE_BUTTON}    timeout=30s
    Click Element    ${STAKING_DISCLAIMER_CLOSE_BUTTON}
    Capture Page Screenshot

Verify Staking Project Card
    [Arguments]    ${project_id}
    ${card_locator}=    Set Variable    ${STAKING_PROJECT_CARD_PREFIX}${project_id}
    ${title_locator}=   Set Variable    ${STAKING_PROJECT_TITLE_PREFIX}${project_id}
    ${desc_locator}=    Set Variable    ${STAKING_PROJECT_DESCRIPTION_PREFIX}${project_id}
    Wait Until Page Contains Element    ${card_locator}    timeout=30s
    Wait Until Page Contains Element    ${title_locator}    timeout=30s
    Wait Until Page Contains Element    ${desc_locator}    timeout=30s
    Capture Page Screenshot

Click Staking Project Card
    [Arguments]    ${project_id}
    ${card_locator}=    Set Variable    ${STAKING_PROJECT_CARD_PREFIX}${project_id}
    Wait Until Page Contains Element    ${card_locator}    timeout=30s
    Click Element    ${card_locator}
    Capture Page Screenshot
