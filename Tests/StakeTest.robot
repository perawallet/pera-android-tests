*** Settings ***
Resource      ../Resources/keywords/common.resource
Resource      ../Resources/keywords/stake.resource
Test Setup    Open Application For Tests
Test Teardown    Close App

*** Test Cases ***
User Can Navigate To Staking Screen And See All Elements
    [Tags]    Staking    smoke
    [Documentation]    Staking screen is accessible from the bottom menu and all elements are visible.
    Navigate To Staking Screen
    Verify Staking Screen Elements

Staking Projects List Is Displayed
    [Tags]    Staking    smoke
    [Documentation]    Staking projects list is rendered on the staking screen.
    Navigate To Staking Screen
    Verify Staking Projects List

User Can Open And Close Staking Help Sheet
    [Tags]    Staking    regression
    [Documentation]    Staking help sheet opens with all elements and can be closed.
    Navigate To Staking Screen
    Open Staking Help Sheet
    Verify Staking Help Sheet Elements
    Close Staking Help Sheet

User Can Interact With A Staking Project Card
    [Tags]    Staking    regression
    [Documentation]    Staking project card elements are visible and the card is tappable.
    Navigate To Staking Screen
    Verify Staking Projects List
    Verify Staking Project Card    tinyman
    Click Staking Project Card    tinyman

Complete Staking Flow End To End
    [Tags]    Staking    critical
    [Documentation]    Full staking flow: navigate → verify elements → projects → help sheet.
    Navigate To Staking Screen
    Verify Staking Screen Elements
    Verify Staking Projects List
    Open Staking Help Sheet
    Verify Staking Help Sheet Elements
    Close Staking Help Sheet
