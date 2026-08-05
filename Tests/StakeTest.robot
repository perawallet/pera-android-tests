*** Settings ***
Documentation       Staking screen test suite (Android) — parity with iOS (6 cases).
...                 Suite Setup opens the app once, creates a fresh wallet, and navigates to the
...                 Staking screen. Tests share the session so disclaimer acceptance in the 5th
...                 test persists into the 6th (which verifies the disclaimer is skipped on a
...                 repeat tap). Each test starts from the staking-screen anchor.

Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/stake.resource

Suite Setup         Staking Suite Setup
Suite Teardown      Close App


*** Test Cases ***
User Can Navigate To Staking Screen And Verify All Sections
    [Tags]    Staking    p2    severity:minor    reliability:stable
    [Setup]    Skip If Staking Unavailable
    Verify Staking Screen Elements
    Verify Staking Projects Loaded

User Can See First Project Card On The Staking Screen
    [Tags]    Staking    p2    severity:minor    reliability:stable
    [Setup]    Skip If Staking Unavailable
    Wait Until Page Contains Element    ${STAKING_FIRST_PROJECT_CARD}    timeout=30s
    Capture Page Screenshot

User Can Open Staking Help Sheet And Verify Content
    [Tags]    Staking    Help    p2    severity:minor    reliability:stable
    [Setup]    Skip If Staking Unavailable
    Open Staking Help Sheet
    Verify Staking Help Sheet Elements
    Dismiss Staking Help Sheet

User Sees Disclaimer On First Project Tap And Accept Requires Scroll
    [Tags]    Staking    Disclaimer    p1    severity:major    reliability:stable
    [Setup]    Skip If Staking Unavailable
    Tap First Staking Project Card
    Verify Staking Disclaimer Appears
    Verify Disclaimer Accept Button Disabled
    Scroll Staking Disclaimer To Bottom
    Verify Disclaimer Accept Button Enabled
    Dismiss Staking Disclaimer Without Accepting

User Can Accept Staking Disclaimer And Open Project
    [Tags]    Staking    Disclaimer    p2    severity:minor    reliability:stable
    [Setup]    Skip If Staking Unavailable
    Tap First Staking Project Card
    Verify Staking Disclaimer Appears
    Accept Staking Disclaimer
    Go Back To Staking Screen

User Can Open Staking Project Directly After Disclaimer Accepted
    [Tags]    Staking    Disclaimer    p2    severity:minor    reliability:stable
    [Setup]    Skip If Staking Unavailable
    Tap First Staking Project Card
    Wait Until Page Contains Element    ${STAKING_BACK_BUTTON}    timeout=30s
    Capture Page Screenshot
    Go Back To Staking Screen


*** Keywords ***
Staking Suite Setup
    [Documentation]    Open app, CLEAR app data (mobile: clearApp wipes AsyncStorage incl.
    ...                stakingDisclaimerAccepted, so the disclaimer appears fresh for tests 4-5),
    ...                relaunch, create a fresh wallet, and navigate to the Staking screen.
    Open Application For Tests
    Navigate To Staking Screen
