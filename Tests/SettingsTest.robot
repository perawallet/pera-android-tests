*** Settings ***
Documentation       Settings screen test suite (Android) — parity with iOS (20 cases).
...                 Suite Setup opens the app once, creates a fresh wallet (PIN prompt dismissed),
...                 and navigates to the Settings screen. Test Setup re-establishes that anchor
...                 before every case, so one test leaving the list scrolled cannot cascade into
...                 the rest — which is what made four consecutive cases fail on items that pass
...                 in isolation.

Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/settings.resource

Suite Setup         Settings Suite Setup
Suite Teardown      Close App
Test Setup          Ensure On Settings Anchor
Test Teardown       Return To Settings Root


*** Test Cases ***
User Can Navigate To Settings And Verify All Sections
    [Tags]    Settings    smoke    p0    severity:critical    reliability:stable    rc
    Verify Settings Screen Elements

User Can Navigate To Security Settings And Verify All Options
    [Tags]    Settings    Security    p1    severity:blocker    reliability:stable
    Navigate To Security Settings
    Verify Security Settings Elements
    Go Back To Settings Screen

User Can Toggle PIN Security On Off
    [Tags]    Settings    Security    p1    severity:blocker    reliability:stable
    Navigate To Security Settings
    Toggle PIN Security And Dismiss
    Go Back To Settings Screen

User Can Navigate To Theme Settings And Verify All Options
    [Tags]    Settings    Theme    p1    severity:major    reliability:stable
    Navigate To Theme Settings
    Verify Theme Settings Elements
    Go Back To Settings Screen

User Can Switch Between Different Themes
    [Tags]    Settings    Theme    p1    severity:major    reliability:stable
    Navigate To Theme Settings
    Select Light Theme
    Select Dark Theme
    Select System Theme
    Go Back To Settings Screen

User Can Navigate To Notifications Settings
    [Tags]    Settings    Notifications    p1    severity:major    reliability:stable
    Navigate To Notifications Settings
    Go Back To Settings Screen

User Can Navigate To Passkeys Settings
    [Tags]    Settings    Passkeys    p1    severity:blocker    reliability:stable
    Navigate To Passkeys Settings
    Go Back To Settings Screen

User Can Navigate To Developer Settings And Verify All Options
    [Tags]    Settings    Developer    p1    severity:major    reliability:stable
    Navigate To Developer Settings
    Verify Developer Settings Elements
    Go Back To Settings Screen

User Can Navigate To Node Settings From Developer Settings
    [Tags]    Settings    Developer    Node    p1    severity:major    reliability:stable
    Navigate To Developer Settings
    Navigate To Node Settings
    Wait Until Page Contains Element    ${NODE_SETTINGS_MAINNET_RADIO}    timeout=30s
    Wait Until Page Contains Element    ${NODE_SETTINGS_TESTNET_RADIO}    timeout=30s
    Go Back To Developer Settings Screen
    Go Back To Settings Screen

User Can Navigate To Currency Settings And Verify Screen Loads
    [Tags]    Settings    Currency    p2    severity:minor    reliability:stable
    Navigate To Currency Settings
    Wait Until Page Contains Element    ${SETTINGS_CURRENCY_SEARCH_INPUT}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_CURRENCY_ITEM_USD}    timeout=30s
    Go Back To Settings Screen

User Can Search For A Currency In Currency Settings
    [Tags]    Settings    Currency    p1    severity:major    reliability:stable
    Navigate To Currency Settings
    Search Currency    EUR
    Wait Until Page Contains Element    ${SETTINGS_CURRENCY_ITEM_EUR}    timeout=30s
    Go Back To Settings Screen

User Can Select A Currency In Currency Settings
    [Tags]    Settings    Currency    p1    severity:major    reliability:stable
    Navigate To Currency Settings
    Select Currency By ID    eur
    Go Back To Settings Screen
    Navigate To Currency Settings
    Wait Until Page Contains Element    ${SETTINGS_CURRENCY_ITEM_EUR}    timeout=30s
    Select Currency By ID    usd
    Go Back To Settings Screen

User Can Expand Advanced Security And Toggle Rekey Support
    [Tags]    Settings    Security    p1    severity:blocker    reliability:stable
    Navigate To Security Settings
    Expand Advanced Security Panel
    Toggle Rekey Support And Restore
    Go Back To Settings Screen

User Can Expand Advanced Security And Toggle Asset Freeze Support
    [Tags]    Settings    Security    p1    severity:blocker    reliability:stable
    Navigate To Security Settings
    Expand Advanced Security Panel
    Toggle Asset Freeze Support And Restore
    Go Back To Settings Screen

User Can Navigate To Wallet Connect Settings And Verify Empty State
    [Tags]    Settings    WalletConnect    p2    severity:minor    reliability:stable
    Navigate To Wallet Connect Settings
    Verify Wallet Connect Empty State
    Go Back To Settings Screen

User Can Open And Dismiss The Rate App Bottom Sheet
    [Tags]    Settings    Support    p2    severity:minor    reliability:stable
    Open Rate App Bottom Sheet
    Dismiss Bottom Sheet By Swipe

User Can Open And Cancel The Remove All Accounts Confirmation
    [Tags]    Settings    Support    p2    severity:minor    reliability:stable
    Open Remove All Accounts Confirmation
    Cancel Remove All Accounts

User Can Navigate To Passkeys Settings And Verify Screen State
    [Tags]    Settings    Passkeys    p2    severity:blocker    reliability:stable
    Navigate To Passkeys Settings
    Verify Passkeys Screen State
    Go Back To Settings Screen

User Can Open The Terms Of Service Webview
    [Tags]    Settings    Support    p2    severity:minor    reliability:stable
    Open Terms Of Service
    Close WebView

User Can Open The Privacy Policy Webview
    [Tags]    Settings    Support    p2    severity:minor    reliability:stable
    Open Privacy Policy
    Close WebView


*** Keywords ***
Settings Suite Setup
    [Documentation]    Open app once, create a fresh wallet (PIN prompt auto-dismissed by
    ...                Open Application For Tests), and navigate to the Settings screen.
    Open Application For Tests
    Navigate To Settings Screen
