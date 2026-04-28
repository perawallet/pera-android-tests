*** Settings ***
Resource    ../Resources/keywords/common_keyword.robot
Resource    ../Resources/keywords/stake_keywords.robot
Test Setup     Open Test Application
Test Teardown  Close app

*** Test Cases ***
# Staking Tests
Test User should be able to navigate to Staking screen and verify all elements
    [Tags]    Staking
    [Documentation]    Test case to verify that user can navigate to staking screen and see all elements
    Navigate to Staking Screen
    Verify Staking Screen Elements

Test User should be able to verify staking projects list is displayed
    [Tags]    Staking
    [Documentation]    Test case to verify staking projects list is displayed
    Navigate to Staking Screen
    Verify Staking Projects List

Test User should be able to verify staking loading state
    [Tags]    Staking
    [Documentation]    Test case to verify staking loading state is displayed
    Navigate to Staking Screen
    Verify Staking Loading State

Test User should be able to verify staking error state and retry
    [Tags]    Staking
    [Documentation]    Test case to verify staking error state and retry functionality
    Navigate to Staking Screen
    Verify Staking Error State
    Click Staking Retry Button

Test User should be able to open staking help sheet and verify elements
    [Tags]    Staking
    [Documentation]    Test case to verify staking help sheet functionality
    Navigate to Staking Screen
    Click Staking Help Button
    Verify Staking Help Sheet Elements
    Close Staking Help Sheet

Test User should be able to open staking disclaimer sheet and verify elements
    [Tags]    Staking
    [Documentation]    Test case to verify staking disclaimer sheet functionality
    Navigate to Staking Screen
    # Note: This test assumes disclaimer sheet is opened via app logic
    # In real scenario, this would be triggered by user action
    Verify Staking Disclaimer Sheet Elements
    Close Staking Disclaimer

Test User should be able to accept staking disclaimer
    [Tags]    Staking
    [Documentation]    Test case to verify staking disclaimer acceptance
    Navigate to Staking Screen
    # Note: This test assumes disclaimer sheet is opened via app logic
    Verify Staking Disclaimer Sheet Elements
    Accept Staking Disclaimer

Test User should be able to interact with staking project cards
    [Tags]    Staking
    [Documentation]    Test case to verify staking project card interactions
    Navigate to Staking Screen
    Verify Staking Projects List
    Verify Staking Project Card    tinyman
    Click Staking Project Card    tinyman

Test Complete Staking Flow - Verify all staking functionality
    [Tags]    Staking
    [Documentation]    Test case to verify complete staking flow
    Test Complete Staking Flow
