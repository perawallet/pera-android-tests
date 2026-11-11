*** Settings ***
Documentation       Accounts — Android, part 2. The account-options journeys: remove, rename, view
...                 passphrase, switcher select and a real removal.
...
...                 Split out of AccountsTest: these cases each open a sheet that owns its dismissal,
...                 so the teardown has to relaunch to get back to Home. That costs minutes per case,
...                 and together with the basic screen cases the suite ran past the hour the
...                 browserstack-sdk allows a single pabot process, where it is killed mid-run.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/accounts.resource
# For Add Watch Account By Deeplink: ACC-P2-1/-2 add their 2nd account by deeplink because the
# switcher '+' is blocked by the account-home overlay scrim (PER-3019). No keyword-name collisions with accounts.
Resource            ../Resources/keywords/onboarding.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App
Test Teardown       Return To Account Home

Force Tags          Accounts


*** Test Cases ***
ACC-R1 Remove Account Shows Confirmation Then Cancel
    [Documentation]    PERA-4686: staged until a build carries the account-options-row testIDs.
    ...                Opens Remove via account_option_remove-account, asserts remove_account_confirm_button,
    ...                then dismisses WITHOUT executing (assert-only). Un-exclude once the build lands.
    [Tags]    regression    p1    severity:major    reliability:stable
    Remove Account Shows Confirmation

ACC-R2 Rename Account Updates Name
    [Documentation]    PERA-4686: rename via account_option_rename-account → rename_account_input →
    ...                rename_account_save_button; assert the new name shows. Non-destructive.
    [Tags]    regression    p1    severity:major    reliability:stable
    Rename Account Updates Name

ACC-R3 View Passphrase Reveal
    [Documentation]    PERA-4686: account_option_view-passphrase → acknowledge (4 rows) → reveal →
    ...                passphrase grid. Read-only; reveals the throwaway test wallet's mnemonic only.
    [Tags]    smoke    p0    severity:blocker    reliability:stable
    View Passphrase Reveal

ACC-P2-1 Switch Account Via Switcher Row
    [Documentation]    PERA-4686 Phase-2: add a 2nd account, then SELECT it from the switcher via the
    ...                per-account row testID (account_switcher_row_<address>). Runs after the ACC-R
    ...                cases so its extra account doesn't disturb them.
    [Tags]    regression    p1    severity:major    reliability:stable
    Switch Account Via Switcher Row

ACC-P2-2 Remove Account Executes
    [Documentation]    PERA-4686 Phase-2: remove an account for REAL (adds one first so the wallet is
    ...                never wiped) via the backup-warning Continue + confirm testIDs; asserts the
    ...                switcher row count drops by one.
    [Tags]    regression    p1    severity:major    reliability:stable
    Remove Account Executes
