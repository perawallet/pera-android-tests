*** Settings ***
Resource      ../Resources/keywords/common.resource
Resource      ../Resources/keywords/settings.resource
Test Setup    Open Application For Tests
Test Teardown    Close App

*** Test Cases ***
User Can Navigate To Settings And See All Sections
    [Tags]    Settings    smoke
    [Documentation]    Settings screen is accessible and all main sections are visible.
    Navigate To Settings
    Verify Settings Screen Elements

User Can Navigate To Security Settings And See All Options
    [Tags]    Settings    smoke
    [Documentation]    Security settings screen is accessible with all controls visible.
    Navigate To Settings
    Navigate To Security Settings
    Verify Security Settings Elements

User Can Toggle PIN Security
    [Tags]    Settings    regression
    [Documentation]    PIN security toggle opens the PIN edit view.
    Navigate To Settings
    Navigate To Security Settings
    Toggle PIN Security

User Can Navigate To Theme Settings And See All Options
    [Tags]    Settings    regression
    [Documentation]    Theme settings screen shows all three theme options.
    Navigate To Settings
    Navigate To Theme Settings
    Verify Theme Settings Elements

User Can Switch Between Themes
    [Tags]    Settings    regression
    [Documentation]    User can switch between Light, Dark, and System themes.
    Navigate To Settings
    Navigate To Theme Settings
    Select Light Theme
    Select Dark Theme
    Select System Theme

User Can Navigate To Notifications Settings
    [Tags]    Settings    regression
    [Documentation]    Notifications settings screen is accessible.
    Navigate To Settings
    Navigate To Notifications Settings

User Can Navigate To Passkeys Settings
    [Tags]    Settings    regression
    [Documentation]    Passkeys settings screen is accessible.
    Navigate To Settings
    Navigate To Passkeys Settings

User Can Navigate To Developer Settings And See All Options
    [Tags]    Settings    regression
    [Documentation]    Developer settings screen is accessible with all options visible.
    Navigate To Settings
    Navigate To Developer Settings
    Verify Developer Settings Elements

User Can Navigate To Node Settings From Developer Settings
    [Tags]    Settings    regression
    [Documentation]    Node settings are accessible from developer settings.
    Navigate To Settings
    Navigate To Node Settings

User Can Navigate To Wallet Connect Details And See All Elements
    [Tags]    Settings    regression
    [Documentation]    Wallet Connect details screen is accessible with all elements visible.
    Navigate To Settings
    Navigate To Wallet Connect Details
    Verify Wallet Connect Details Elements

User Can Initiate And Cancel Wallet Connect Deletion
    [Tags]    Settings    regression
    [Documentation]    Wallet Connect delete flow shows confirmation, which can be cancelled.
    Navigate To Settings
    Navigate To Wallet Connect Details
    Start Wallet Connect Delete Flow
    Cancel Wallet Connect Deletion

User Can Navigate Back From Settings To Account Screen
    [Tags]    Settings    regression
    [Documentation]    Back navigation from settings returns to the account screen.
    Navigate To Settings
    Go Back From Settings
