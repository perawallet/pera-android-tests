*** Settings ***
Resource    ../Resources/keywords/common_keyword.robot
Resource    ../Resources/keywords/settings_keywords.robot
Test Setup     Open Test Application
Test Teardown  Close app

*** Test Cases ***
# Settings Tests
Test User should be able to navigate to Settings screen and verify all sections
    [Tags]    Settings
    [Documentation]    Test case to verify that user can navigate to settings screen and see all sections
    Navigate to Settings Screen
    Verify Settings Screen Elements

Test User should be able to navigate to Security Settings and verify all options
    [Tags]    Settings    Security
    [Documentation]    Test case to verify security settings navigation and elements
    Navigate to Settings Screen
    Navigate to Security Settings
    Verify Security Settings Elements

Test User should be able to toggle PIN security on/off
    [Tags]    Settings    Security
    [Documentation]    Test case to verify PIN security toggle functionality
    Navigate to Settings Screen
    Navigate to Security Settings
    Toggle PIN Security

Test User should be able to navigate to Theme Settings and verify all options
    [Tags]    Settings    Theme
    [Documentation]    Test case to verify theme settings navigation and options
    Navigate to Settings Screen
    Navigate to Theme Settings
    Verify Theme Settings Elements

Test User should be able to switch between different themes
    [Tags]    Settings    Theme
    [Documentation]    Test case to verify theme switching functionality
    Navigate to Settings Screen
    Navigate to Theme Settings
    Select Light Theme
    Select Dark Theme
    Select System Theme

Test User should be able to navigate to Notifications Settings
    [Tags]    Settings    Notifications
    [Documentation]    Test case to verify notifications settings navigation
    Navigate to Settings Screen
    Navigate to Notifications Settings

Test User should be able to navigate to Passkeys Settings
    [Tags]    Settings    Passkeys
    [Documentation]    Test case to verify passkeys settings navigation
    Navigate to Settings Screen
    Navigate to Passkeys Settings

Test User should be able to navigate to Developer Settings and verify all options
    [Tags]    Settings    Developer
    [Documentation]    Test case to verify developer settings navigation and elements
    Navigate to Settings Screen
    Navigate to Developer Settings
    Verify Developer Settings Elements

Test User should be able to navigate to Node Settings from Developer Settings
    [Tags]    Settings    Developer    Node
    [Documentation]    Test case to verify node settings navigation
    Navigate to Node Settings

Test User should be able to navigate to Wallet Connect Details and verify elements
    [Tags]    Settings    WalletConnect
    [Documentation]    Test case to verify wallet connect details navigation and elements
    Navigate to Settings Screen
    Navigate to Wallet Connect Details
    Verify Wallet Connect Details Elements

Test User should be able to test Wallet Connect delete confirmation flow
    [Tags]    Settings    WalletConnect
    [Documentation]    Test case to verify wallet connect deletion flow
    Navigate to Settings Screen
    Navigate to Wallet Connect Details
    Test Wallet Connect Delete Flow
    Cancel Wallet Connect Deletion

Test User should be able to navigate back from Settings to Account screen
    [Tags]    Settings    Navigation
    [Documentation]    Test case to verify navigation back from settings
    Navigate to Settings Screen
    Go Back from Settings
