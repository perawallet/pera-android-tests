*** Settings ***
Documentation       Onboarding suite - Android, part 3 (import and AddAccount surface).
...
...                 Split out of OnboardingTest on 2026-11-18 for the same reason that suite
...                 was split before: browserstack-sdk's wrapper enforces a 3600s pabot
...                 process timeout and applies its own default even when --processtimeout is
...                 passed, so the only reliable remedy is fewer cases per process. Twelve
...                 cases measured 45m42s, then 1h07m and were SIGTERMed — every case then
...                 reports a fatal error that reads as a product failure and is not one.
...
...                 Each case installs and sets up a wallet from scratch, so the per-case cost
...                 cannot be shared. Keep both suites well under the hour; if either creeps
...                 back up, split again rather than raising a timeout that the wrapper
...                 ignores.

Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/onboarding.resource

Test Setup          Open Application For Onboarding
Test Teardown       Close App


*** Test Cases ***
User Should Be Able To Recover Wallet With 25-Word Passphrase
    [Documentation]    User recovers a wallet by entering the 25-word recovery phrase.
    [Tags]    Onboarding    critical    p0    severity:blocker    reliability:stable
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Click Element    ${IMPORT_WALLET_BUTTON}
    User Should Be Able To Recover Wallet With 25-Word Passphrase

Rekeyed Accounts Should Be Detected During Import
    [Documentation]    Rekeyed accounts linked to imported wallet are detected and importable.
    [Tags]    Onboarding    regression    p1    severity:blocker    reliability:stable
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Click Element    ${IMPORT_WALLET_BUTTON}
    Rekeyed Accounts Should Be Detected And Importable

Confetti Animation Should Appear After Wallet Import
    [Documentation]    Confetti animation is shown after successful wallet import.
    [Tags]    Onboarding    regression    p1    severity:blocker    reliability:stable
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Click Element    ${IMPORT_WALLET_BUTTON}
    User Should Be Able To Recover Wallet With 25-Word Passphrase
    Confetti Animation Should Appear

See Other Options Reveals Watch Option
    [Documentation]    "See Other Options" on AddAccount reveals the Watch account option.
    [Tags]    Onboarding    regression    p1    severity:blocker    reliability:stable
    See Other Options Reveals Watch Option

Close AddAccount Screen Returns To Home
    [Documentation]    The native back key on AddAccount returns to the home screen.
    [Tags]    Onboarding    regression    p1    severity:blocker    reliability:stable
    Close Add Account Screen Returns To Home

All Import Option Buttons Accessible Via TestID
    [Documentation]    The import recovery-method options are all reachable by testID.
    [Tags]    Onboarding    smoke    p0    severity:blocker    reliability:stable    rc
    Verify All Import Account Options Accessible
