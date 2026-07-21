*** Settings ***
Documentation     Accounts — Android. Account detail (Home), account switcher, add-account entry,
...               account-options sheet, receive QR, and the Menu tab. Fund-independent: one freshly
...               created wallet covers everything here (the swap/send funded flows live elsewhere).
...
...               One fresh launch + one wallet (Suite Setup), then all cases run on that session —
...               the real-user journey (no re-create per case). The Menu tab-nav cases run FIRST
...               (a lingering bottom-sheet backdrop from a sheet case can swallow a tab tap), then
...               the sheet cases which each self-close; Test Teardown is a light safety net to Home.
Library           AppiumLibrary
Resource          ../Resources/keywords/common.resource
Resource          ../Resources/keywords/accounts.resource
Suite Setup       Open Application For Tests
Suite Teardown    Close App
Test Teardown     Return To Account Home
Force Tags        Accounts

*** Test Cases ***
ACC-01 Account Detail Screen Loads With Button Panel
    [Tags]    smoke
    Verify Account Detail Screen

ACC-02 Menu Tab Loads With Entries
    [Tags]    smoke
    Verify Menu Tab Entries

ACC-03 Menu Navigates To Settings
    [Tags]    regression
    Menu Navigates To Settings

ACC-04 Account Switcher Shows Add Search And Close
    [Tags]    regression
    Verify Account Switcher Controls

ACC-05 Close Account Switcher Returns To Account Screen
    [Tags]    regression
    Close Account Switcher Returns Home

ACC-06 Add Account Opens Add Account Options
    [Tags]    regression
    Open Add Account From Switcher

ACC-07 Account Options Sheet Opens From More
    [Tags]    smoke
    Open Account Options Sheet

ACC-08 Receive QR Opens From Button Panel
    [Tags]    smoke
    Open Receive QR From Panel

ACC-R1 Remove Account Shows Confirmation Then Cancel
    [Tags]    regression    needs-accounts-testids    ExcludeFromCI
    [Documentation]    BLOCKED: account-options rows have no testID; matching the "Remove Account"
    ...                label is unreliable. Needs an app PR adding a remove-option-row testID.
    ...                Activate once that ships. Asserts the confirmation only — never executes remove.
    Remove Account Shows Confirmation
