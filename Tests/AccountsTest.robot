*** Settings ***
Documentation       Accounts — Android. Account detail (Home), account switcher, add-account entry,
...                 account-options sheet, receive QR, and the Menu tab. Fund-independent: one freshly
...                 created wallet covers everything here (the swap/send funded flows live elsewhere).
...
...                 One fresh launch + one wallet (Suite Setup), then all cases run on that session —
...                 the real-user journey (no re-create per case). The Menu tab-nav cases run FIRST
...                 (a lingering bottom-sheet backdrop from a sheet case can swallow a tab tap), then
...                 the sheet cases which each self-close; Test Teardown is a light safety net to Home.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/accounts.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App
Test Teardown       Return To Account Home

Force Tags          Accounts


*** Test Cases ***
ACC-01 Account Detail Screen Loads With Button Panel
    [Tags]    smoke    p0    severity:critical    reliability:stable    rc
    Verify Account Detail Screen

ACC-02 Menu Tab Loads With Entries
    [Tags]    smoke    p0    severity:critical    reliability:stable    rc
    Verify Menu Tab Entries

ACC-03 Menu Navigates To Settings
    [Tags]    regression    p1    severity:major    reliability:stable
    Menu Navigates To Settings

ACC-04 Account Switcher Shows Add Search And Close
    [Tags]    regression    p1    severity:major    reliability:stable
    Verify Account Switcher Controls

ACC-05 Close Account Switcher Returns To Account Screen
    [Tags]    regression    p1    severity:major    reliability:stable
    Close Account Switcher Returns Home

ACC-06 Add Account Opens Add Account Options
    [Tags]    regression    p1    severity:major    reliability:stable
    Open Add Account From Switcher

ACC-07 Account Options Sheet Opens From More
    [Tags]    smoke    p0    severity:critical    reliability:stable    rc
    Open Account Options Sheet

ACC-08 Receive QR Opens From Button Panel
    [Tags]    smoke    p0    severity:critical    reliability:stable    rc
    Open Receive QR From Panel
