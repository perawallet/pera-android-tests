*** Settings ***
Library    AppiumLibrary
Resource    ../locators/settings_locators_android.robot
Library    OperatingSystem
Library    Process
Library    RequestsLibrary
Variables   ../utils_and_variables/variables.py
Resource   ../utils_and_variables/common_vars.robot

*** Keywords ***
Navigate to Settings Screen
    [Tags]    Settings
    [Documentation]    Keyword to navigate to the settings screen from account screen
    Wait Until Page Contains Element    ${ACCOUNT_SCREEN_SETTINGS_BUTTON}    timeout=30s
    Click Element    ${ACCOUNT_SCREEN_SETTINGS_BUTTON}
    Wait Until Page Contains Element    ${SETTINGS_SCREEN}    timeout=30s
    Capture Page Screenshot
    Log    Successfully navigated to settings screen.

Verify Settings Screen Elements
    [Tags]    Settings
    [Documentation]    Keyword to verify all main settings sections are displayed
    Wait Until Page Contains Element    ${SETTINGS_SCREEN}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECTION_SECURITY}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECTION_THEME}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECTION_NOTIFICATIONS}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECTION_PASSKEYS}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECTION_WALLET_CONNECT}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECTION_DEVELOPER}    timeout=30s
    Capture Page Screenshot
    Log    All settings sections are displayed correctly.

Navigate to Security Settings
    [Tags]    Settings    Security
    [Documentation]    Keyword to navigate to security settings screen
    Wait Until Page Contains Element    ${SETTINGS_ITEM_SECURITY}    timeout=30s
    Click Element    ${SETTINGS_ITEM_SECURITY}
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_SCREEN}    timeout=30s
    Capture Page Screenshot
    Log    Successfully navigated to security settings screen.

Verify Security Settings Elements
    [Tags]    Settings    Security
    [Documentation]    Keyword to verify all security settings elements are displayed
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_SCREEN}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_PIN_TOGGLE}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_CHANGE_PIN_BUTTON}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_BIOMETRIC_TOGGLE}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_ADVANCED_TOGGLE}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_REKEY_TOGGLE}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_ASSET_FREEZE_TOGGLE}    timeout=30s
    Capture Page Screenshot
    Log    All security settings elements are displayed correctly.

Toggle PIN Security
    [Tags]    Settings    Security
    [Documentation]    Keyword to toggle PIN security on/off
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_PIN_TOGGLE}    timeout=30s
    Click Element    ${SETTINGS_SECURITY_PIN_TOGGLE}
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_PIN_EDIT_VIEW}    timeout=30s
    Capture Page Screenshot
    Log    PIN security toggle clicked, PIN edit view displayed.

Navigate to Theme Settings
    [Tags]    Settings    Theme
    [Documentation]    Keyword to navigate to theme settings screen
    Wait Until Page Contains Element    ${SETTINGS_ITEM_THEME}    timeout=30s
    Click Element    ${SETTINGS_ITEM_THEME}
    Wait Until Page Contains Element    ${SETTINGS_THEME_SCREEN}    timeout=30s
    Capture Page Screenshot
    Log    Successfully navigated to theme settings screen.

Verify Theme Settings Elements
    [Tags]    Settings    Theme
    [Documentation]    Keyword to verify all theme options are displayed
    Wait Until Page Contains Element    ${SETTINGS_THEME_SCREEN}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_THEME_SYSTEM_RADIO}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_THEME_LIGHT_RADIO}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_THEME_DARK_RADIO}    timeout=30s
    Capture Page Screenshot
    Log    All theme options are displayed correctly.

Select Light Theme
    [Tags]    Settings    Theme
    [Documentation]    Keyword to select light theme
    Wait Until Page Contains Element    ${SETTINGS_THEME_LIGHT_RADIO}    timeout=30s
    Click Element    ${SETTINGS_THEME_LIGHT_RADIO}
    Capture Page Screenshot
    Log    Light theme selected.

Select Dark Theme
    [Tags]    Settings    Theme
    [Documentation]    Keyword to select dark theme
    Wait Until Page Contains Element    ${SETTINGS_THEME_DARK_RADIO}    timeout=30s
    Click Element    ${SETTINGS_THEME_DARK_RADIO}
    Capture Page Screenshot
    Log    Dark theme selected.

Select System Theme
    [Tags]    Settings    Theme
    [Documentation]    Keyword to select system theme
    Wait Until Page Contains Element    ${SETTINGS_THEME_SYSTEM_RADIO}    timeout=30s
    Click Element    ${SETTINGS_THEME_SYSTEM_RADIO}
    Capture Page Screenshot
    Log    System theme selected.

Navigate to Notifications Settings
    [Tags]    Settings    Notifications
    [Documentation]    Keyword to navigate to notifications settings screen
    Wait Until Page Contains Element    ${SETTINGS_ITEM_NOTIFICATIONS}    timeout=30s
    Click Element    ${SETTINGS_ITEM_NOTIFICATIONS}
    Wait Until Page Contains Element    ${SETTINGS_NOTIFICATIONS_SCREEN}    timeout=30s
    Capture Page Screenshot
    Log    Successfully navigated to notifications settings screen.

Navigate to Passkeys Settings
    [Tags]    Settings    Passkeys
    [Documentation]    Keyword to navigate to passkeys settings screen
    Wait Until Page Contains Element    ${SETTINGS_ITEM_PASSKEYS}    timeout=30s
    Click Element    ${SETTINGS_ITEM_PASSKEYS}
    Wait Until Page Contains Element    ${SETTINGS_PASSKEYS_SCREEN}    timeout=30s
    Capture Page Screenshot
    Log    Successfully navigated to passkeys settings screen.

Navigate to Developer Settings
    [Tags]    Settings    Developer
    [Documentation]    Keyword to navigate to developer settings screen
    Wait Until Page Contains Element    ${SETTINGS_ITEM_DEVELOPER}    timeout=30s
    Click Element    ${SETTINGS_ITEM_DEVELOPER}
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_SCREEN}    timeout=30s
    Capture Page Screenshot
    Log    Successfully navigated to developer settings screen.

Verify Developer Settings Elements
    [Tags]    Settings    Developer
    [Documentation]    Keyword to verify developer settings elements
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_SCREEN}    timeout=30s
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_NODE_ITEM}    timeout=30s
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_DISPENSER_ITEM}    timeout=30s
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_MENU_ITEM}    timeout=30s
    Capture Page Screenshot
    Log    All developer settings elements are displayed correctly.

Navigate to Node Settings
    [Tags]    Settings    Developer    Node
    [Documentation]    Keyword to navigate to node settings from developer settings
    Navigate to Developer Settings
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_NODE_ITEM}    timeout=30s
    Click Element    ${DEVELOPER_SETTINGS_NODE_ITEM}
    Log    Navigated to node settings.

Navigate to Wallet Connect Details
    [Tags]    Settings    WalletConnect
    [Documentation]    Keyword to navigate to wallet connect details screen
    Wait Until Page Contains Element    ${SETTINGS_ITEM_WALLET_CONNECT}    timeout=30s
    Click Element    ${SETTINGS_ITEM_WALLET_CONNECT}
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_SCREEN}    timeout=30s
    Capture Page Screenshot
    Log    Successfully navigated to wallet connect details screen.

Verify Wallet Connect Details Elements
    [Tags]    Settings    WalletConnect
    [Documentation]    Keyword to verify wallet connect details elements
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_SCREEN}    timeout=30s
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_URL_LINK}    timeout=30s
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_DELETE_BUTTON}    timeout=30s
    Capture Page Screenshot
    Log    Wallet connect details elements verified.

Test Wallet Connect Delete Flow
    [Tags]    Settings    WalletConnect
    [Documentation]    Keyword to test wallet connect deletion flow
    Navigate to Wallet Connect Details
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_DELETE_BUTTON}    timeout=30s
    Click Element    ${WALLET_CONNECT_DETAILS_DELETE_BUTTON}
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_CONFIRM_DELETE_BUTTON}    timeout=30s
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_CANCEL_BUTTON}    timeout=30s
    Capture Page Screenshot
    Log    Wallet connect delete confirmation displayed.

Cancel Wallet Connect Deletion
    [Tags]    Settings    WalletConnect
    [Documentation]    Keyword to cancel wallet connect deletion
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_CANCEL_BUTTON}    timeout=30s
    Click Element    ${WALLET_CONNECT_DETAILS_CANCEL_BUTTON}
    Capture Page Screenshot
    Log    Wallet connect deletion cancelled.

Go Back from Settings
    [Tags]    Settings    Navigation
    [Documentation]    Keyword to navigate back from settings screen
    Wait Until Page Contains Element    ${BACK_BUTTON}    timeout=30s
    Click Element    ${BACK_BUTTON}
    Capture Page Screenshot
    Log    Navigated back from settings screen.
