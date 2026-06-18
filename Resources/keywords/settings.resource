*** Settings ***
Library       AppiumLibrary
Library       OperatingSystem
Library       RequestsLibrary
Resource      ../locators/settings.resource

*** Keywords ***
Navigate To Settings
    [Documentation]    Navigates to the settings screen from the account screen.
    Wait Until Page Contains Element    ${SETTINGS_BUTTON}    timeout=30s
    Click Element    ${SETTINGS_BUTTON}
    Wait Until Page Contains Element    ${SETTINGS_SCREEN}    timeout=30s
    Capture Page Screenshot

Verify Settings Screen Elements
    [Documentation]    Verifies all main settings sections are visible.
    Wait Until Page Contains Element    ${SETTINGS_SCREEN}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECTION_SECURITY}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECTION_THEME}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECTION_NOTIFICATIONS}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECTION_PASSKEYS}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECTION_WALLET_CONNECT}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_SECTION_DEVELOPER}    timeout=30s
    Capture Page Screenshot

Navigate To Security Settings
    [Documentation]    Opens the security settings screen.
    Wait Until Page Contains Element    ${SETTINGS_ITEM_SECURITY}    timeout=30s
    Click Element    ${SETTINGS_ITEM_SECURITY}
    Wait Until Page Contains Element    ${SECURITY_SCREEN}    timeout=30s
    Capture Page Screenshot

Verify Security Settings Elements
    [Documentation]    Verifies all security setting controls are visible.
    Wait Until Page Contains Element    ${SECURITY_SCREEN}    timeout=30s
    Wait Until Page Contains Element    ${SECURITY_PIN_TOGGLE}    timeout=30s
    Wait Until Page Contains Element    ${SECURITY_CHANGE_PIN_BUTTON}    timeout=30s
    Wait Until Page Contains Element    ${SECURITY_BIOMETRIC_TOGGLE}    timeout=30s
    Wait Until Page Contains Element    ${SECURITY_ADVANCED_TOGGLE}    timeout=30s
    Wait Until Page Contains Element    ${SECURITY_REKEY_TOGGLE}    timeout=30s
    Wait Until Page Contains Element    ${SECURITY_ASSET_FREEZE_TOGGLE}    timeout=30s
    Capture Page Screenshot

Toggle PIN Security
    [Documentation]    Taps the PIN security toggle and verifies the PIN edit view appears.
    Wait Until Page Contains Element    ${SECURITY_PIN_TOGGLE}    timeout=30s
    Click Element    ${SECURITY_PIN_TOGGLE}
    Wait Until Page Contains Element    ${SECURITY_PIN_EDIT_VIEW}    timeout=30s
    Capture Page Screenshot

Navigate To Theme Settings
    [Documentation]    Opens the theme settings screen.
    Wait Until Page Contains Element    ${SETTINGS_ITEM_THEME}    timeout=30s
    Click Element    ${SETTINGS_ITEM_THEME}
    Wait Until Page Contains Element    ${THEME_SCREEN}    timeout=30s
    Capture Page Screenshot

Verify Theme Settings Elements
    [Documentation]    Verifies all theme options are visible.
    Wait Until Page Contains Element    ${THEME_SCREEN}    timeout=30s
    Wait Until Page Contains Element    ${THEME_SYSTEM_RADIO}    timeout=30s
    Wait Until Page Contains Element    ${THEME_LIGHT_RADIO}    timeout=30s
    Wait Until Page Contains Element    ${THEME_DARK_RADIO}    timeout=30s
    Capture Page Screenshot

Select Light Theme
    Wait Until Page Contains Element    ${THEME_LIGHT_RADIO}    timeout=30s
    Click Element    ${THEME_LIGHT_RADIO}
    Capture Page Screenshot

Select Dark Theme
    Wait Until Page Contains Element    ${THEME_DARK_RADIO}    timeout=30s
    Click Element    ${THEME_DARK_RADIO}
    Capture Page Screenshot

Select System Theme
    Wait Until Page Contains Element    ${THEME_SYSTEM_RADIO}    timeout=30s
    Click Element    ${THEME_SYSTEM_RADIO}
    Capture Page Screenshot

Navigate To Notifications Settings
    Wait Until Page Contains Element    ${SETTINGS_ITEM_NOTIFICATIONS}    timeout=30s
    Click Element    ${SETTINGS_ITEM_NOTIFICATIONS}
    Wait Until Page Contains Element    ${NOTIFICATIONS_SCREEN}    timeout=30s
    Capture Page Screenshot

Navigate To Passkeys Settings
    Wait Until Page Contains Element    ${SETTINGS_ITEM_PASSKEYS}    timeout=30s
    Click Element    ${SETTINGS_ITEM_PASSKEYS}
    Wait Until Page Contains Element    ${PASSKEYS_SCREEN}    timeout=30s
    Capture Page Screenshot

Navigate To Developer Settings
    Wait Until Page Contains Element    ${SETTINGS_ITEM_DEVELOPER}    timeout=30s
    Click Element    ${SETTINGS_ITEM_DEVELOPER}
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_SCREEN}    timeout=30s
    Capture Page Screenshot

Verify Developer Settings Elements
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_SCREEN}    timeout=30s
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_NODE_ITEM}    timeout=30s
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_DISPENSER_ITEM}    timeout=30s
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_MENU_ITEM}    timeout=30s
    Capture Page Screenshot

Navigate To Node Settings
    Navigate To Developer Settings
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_NODE_ITEM}    timeout=30s
    Click Element    ${DEVELOPER_SETTINGS_NODE_ITEM}
    Capture Page Screenshot

Navigate To Wallet Connect Details
    Wait Until Page Contains Element    ${SETTINGS_ITEM_WALLET_CONNECT}    timeout=30s
    Click Element    ${SETTINGS_ITEM_WALLET_CONNECT}
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_SCREEN}    timeout=30s
    Capture Page Screenshot

Verify Wallet Connect Details Elements
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_SCREEN}    timeout=30s
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_URL_LINK}    timeout=30s
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_DELETE_BUTTON}    timeout=30s
    Capture Page Screenshot

Start Wallet Connect Delete Flow
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_DELETE_BUTTON}    timeout=30s
    Click Element    ${WALLET_CONNECT_DETAILS_DELETE_BUTTON}
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_CONFIRM_DELETE_BUTTON}    timeout=30s
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_CANCEL_BUTTON}    timeout=30s
    Capture Page Screenshot

Cancel Wallet Connect Deletion
    Wait Until Page Contains Element    ${WALLET_CONNECT_DETAILS_CANCEL_BUTTON}    timeout=30s
    Click Element    ${WALLET_CONNECT_DETAILS_CANCEL_BUTTON}
    Capture Page Screenshot

Go Back From Settings
    Wait Until Page Contains Element    ${BACK_BUTTON}    timeout=30s
    Click Element    ${BACK_BUTTON}
    Capture Page Screenshot
