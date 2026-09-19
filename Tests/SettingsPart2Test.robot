*** Settings ***
Documentation       Part 2 — Settings screen test suite (Android) — parity with iOS (20 cases).
...                 Suite Setup opens the app once, creates a fresh wallet (PIN prompt dismissed),
...                 and navigates to the Settings screen. Test Setup re-establishes that anchor
...                 before every case, so one test leaving the list scrolled cannot cascade into
...                 the rest — which is what made four consecutive cases fail on items that pass
...                 in isolation.
...
...                 Split out of SettingsTest: at 20 cases that suite ran 66 minutes, past the hour
...                 the browserstack-sdk allows a single pabot process, where it is killed and the
...                 case in flight reports 'Execution terminated by signal' — a kill, not a defect.

Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/settings.resource

Suite Setup         Settings Suite Setup
Suite Teardown      Close App
Test Setup          Ensure On Settings Anchor
Test Teardown       Return To Settings Root


*** Test Cases ***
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
