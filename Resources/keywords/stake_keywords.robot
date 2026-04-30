*** Settings ***
Library    AppiumLibrary
Resource    ../locators/stake_locators.robot
Library    OperatingSystem
Library    Process
Library    RequestsLibrary
Variables   ../utils_and_variables/variables.py
Resource   ../utils_and_variables/common_vars.robot

*** Keywords ***
Navigate to Staking Screen
    [Tags]    Staking
    [Documentation]    Keyword to navigate to staking screen from main screen
    # Navigate to menu screen first, then find staking
    Wait Until Page Contains Element    ${MENU_BUTTON}    timeout=30s
    Click Element    ${MENU_BUTTON}
    # Look for staking button in menu
    Wait Until Page Contains Element    ${STAKING_BUTTON}    timeout=30s
    Click Element    ${STAKING_BUTTON}
    Wait Until Page Contains Element    ${STAKING_SCREEN}    timeout=30s
    Capture Page Screenshot
    Log    Successfully navigated to staking screen.

Verify Staking Screen Elements
    [Tags]    Staking
    [Documentation]    Keyword to verify all staking screen elements are displayed
    Wait Until Page Contains Element    ${STAKING_SCREEN}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_SUBTITLE}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_HELP_BUTTON}    timeout=30s
    Capture Page Screenshot
    Log    All staking screen elements are displayed correctly.

Verify Staking Projects List
    [Tags]    Staking
    [Documentation]    Keyword to verify staking projects list is displayed
    Wait Until Page Contains Element    ${STAKING_PROJECTS_LIST}    timeout=30s
    Capture Page Screenshot
    Log    Staking projects list is displayed.

Verify Staking Loading State
    [Tags]    Staking
    [Documentation]    Keyword to verify staking loading state
    Wait Until Page Contains Element    ${STAKING_LOADING_CONTAINER}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_SKELETON}    timeout=30s
    Capture Page Screenshot
    Log    Staking loading state is displayed.

Verify Staking Error State
    [Tags]    Staking
    [Documentation]    Keyword to verify staking error state
    Wait Until Page Contains Element    ${STAKING_ERROR_CONTAINER}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_ERROR_TITLE}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_ERROR_DESCRIPTION}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_RETRY_BUTTON}    timeout=30s
    Capture Page Screenshot
    Log    Staking error state is displayed.

Click Staking Retry Button
    [Tags]    Staking
    [Documentation]    Keyword to click staking retry button
    Wait Until Page Contains Element    ${STAKING_RETRY_BUTTON}    timeout=30s
    Click Element    ${STAKING_RETRY_BUTTON}
    Capture Page Screenshot
    Log    Staking retry button clicked.

Click Staking Help Button
    [Tags]    Staking
    [Documentation]    Keyword to click staking help button
    Wait Until Page Contains Element    ${STAKING_HELP_BUTTON}    timeout=30s
    Click Element    ${STAKING_HELP_BUTTON}
    Capture Page Screenshot
    Log    Staking help button clicked.

Verify Staking Help Sheet Elements
    [Tags]    Staking
    [Documentation]    Keyword to verify staking help sheet elements
    Wait Until Page Contains Element    ${STAKING_HELP_SHEET}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_HELP_TITLE}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_HELP_CLOSE_BUTTON}    timeout=30s
    Capture Page Screenshot
    Log    Staking help sheet elements are displayed.

Close Staking Help Sheet
    [Tags]    Staking
    [Documentation]    Keyword to close staking help sheet
    Wait Until Page Contains Element    ${STAKING_HELP_CLOSE_BUTTON}    timeout=30s
    Click Element    ${STAKING_HELP_CLOSE_BUTTON}
    Capture Page Screenshot
    Log    Staking help sheet closed.

Verify Staking Disclaimer Sheet Elements
    [Tags]    Staking
    [Documentation]    Keyword to verify staking disclaimer sheet elements
    Wait Until Page Contains Element    ${STAKING_DISCLAIMER_SHEET}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_DISCLAIMER_TITLE}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_DISCLAIMER_CONTENT}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_DISCLAIMER_ACCEPT_BUTTON}    timeout=30s
    Wait Until Page Contains Element    ${STAKING_DISCLAIMER_CLOSE_BUTTON}    timeout=30s
    Capture Page Screenshot
    Log    Staking disclaimer sheet elements are displayed.

Accept Staking Disclaimer
    [Tags]    Staking
    [Documentation]    Keyword to accept staking disclaimer
    Wait Until Page Contains Element    ${STAKING_DISCLAIMER_ACCEPT_BUTTON}    timeout=30s
    Click Element    ${STAKING_DISCLAIMER_ACCEPT_BUTTON}
    Capture Page Screenshot
    Log    Staking disclaimer accepted.

Close Staking Disclaimer
    [Tags]    Staking
    [Documentation]    Keyword to close staking disclaimer
    Wait Until Page Contains Element    ${STAKING_DISCLAIMER_CLOSE_BUTTON}    timeout=30s
    Click Element    ${STAKING_DISCLAIMER_CLOSE_BUTTON}
    Capture Page Screenshot
    Log    Staking disclaimer closed.

Verify Staking Project Card
    [Tags]    Staking
    [Documentation]    Keyword to verify staking project card elements
    [Arguments]    ${project_id}
    ${project_card}=    Set Variable    ${STAKING_PROJECT_CARD_PREFIX}${project_id}
    ${project_title}=    Set Variable    ${STAKING_PROJECT_TITLE_PREFIX}${project_id}
    ${project_description}=    Set Variable    ${STAKING_PROJECT_DESCRIPTION_PREFIX}${project_id}
    
    Wait Until Page Contains Element    ${project_card}    timeout=30s
    Wait Until Page Contains Element    ${project_title}    timeout=30s
    Wait Until Page Contains Element    ${project_description}    timeout=30s
    Capture Page Screenshot
    Log    Staking project card ${project_id} elements are displayed.

Click Staking Project Card
    [Tags]    Staking
    [Documentation]    Keyword to click staking project card
    [Arguments]    ${project_id}
    ${project_card}=    Set Variable    ${STAKING_PROJECT_CARD_PREFIX}${project_id}
    
    Wait Until Page Contains Element    ${project_card}    timeout=30s
    Click Element    ${project_card}
    Capture Page Screenshot
    Log    Staking project card ${project_id} clicked.

Test Complete Staking Flow
    [Tags]    Staking
    [Documentation]    Keyword to test complete staking flow
    Navigate to Staking Screen
    Verify Staking Screen Elements
    Verify Staking Projects List
    Click Staking Help Button
    Verify Staking Help Sheet Elements
    Close Staking Help Sheet
    Capture Page Screenshot
    Log    Complete staking flow tested successfully.
