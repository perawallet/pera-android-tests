*** Settings ***
Documentation       Onboarding suite - Android.
...                 SPLIT across two suites: an 18-case run exceeded the one-hour pabot
...                 process timeout that browserstack-sdk enforces, so the case in flight
...                 was SIGTERMed and every case after it reported a fatal error - which
...                 reads as a product failure and is not one. Keeping each suite (and so
...                 each process) well under the hour is the reliable remedy:
...                 --processtimeout is accepted into pabot's options, but the SDK wrapper
...                 still applies its own 3600s default, so passing it does not help.

Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/onboarding.resource

Test Setup          Open Application For Onboarding
Test Teardown       Close App


*** Test Cases ***
UI Should Prompt User To Create Or Import Wallet
    [Documentation]    Welcome screen shows both entry points: create and import.
    [Tags]    Onboarding    smoke    p0    severity:blocker    reliability:stable    rc
    UI Should Prompt To Create Or Import Wallet

User Should Be Able To Create A New Wallet And Name It
    [Documentation]    User creates a new wallet and assigns a name.
    # release-gate: the single case the RN release pipeline blocks on. Keep it
    # the only one carrying that tag — a gate with more than one reason to be
    # red stops being read as "the app is broken". `smoke` is deliberately not
    # reused for that: it also covers UI-inventory cases that say nothing about
    # whether the app launches.
    [Tags]    Onboarding    release-gate    smoke    p0    severity:blocker    reliability:stable    rc
    User Should Be Able To Create A New Wallet
    # The keyword above ends on the Finish tap and a screenshot, and that tap is
    # where the wallet is actually committed to the keystore. Without landing
    # Home explicitly, a crash or keystore failure at commit time still passes —
    # which would make the release gate green for the one thing it exists to catch.
    Dismiss PIN Prompt If Showing
    Dismiss Banners Carousel Modal If Present
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=60s

Confetti Animation Should Appear After Wallet Creation
    [Documentation]    Confetti animation is shown after successful wallet creation.
    [Tags]    Onboarding    regression    p1    severity:blocker    reliability:stable
    User Should Be Able To Create A New Wallet
    Confetti Animation Should Appear

Existing Wallet Indicator Should Show With Add Account Option
    [Documentation]    When a wallet exists, the UI shows an indicator and add-account option.
    [Tags]    Onboarding    regression    p1    severity:blocker    reliability:stable
    Wait Until Page Contains Element    ${CREATE_WALLET_BUTTON}    timeout=30s
    Click Element    ${CREATE_WALLET_BUTTON}
    Handle Terms Gate If Present    timeout=30s
    Wait Until Page Contains Element    ${ACCOUNT_NAME_INPUT}    timeout=30s
    Input Text    ${ACCOUNT_NAME_INPUT}    ${TEST_ACCOUNT_NAME}
    # Not a bare Click: the naming form grew a networks section below the input
    # (isChoosingNetworks = networkRows.length > 1, true for any multi-chain wallet), so
    # Finish can sit below the fold. Appium calls a below-viewport element clickable and the
    # tap lands on the system nav bar, pressing HOME.
    common.Tap Element Onscreen    ${ACCOUNT_NAME_FINISH_BUTTON}
    # Dismiss the PIN prompt (covers Home ~3s after creation) and confirm Home before opening the
    # menu — the add-account button only exists once the account menu is open.
    Dismiss PIN Prompt If Showing
    Dismiss Banners Carousel Modal If Present
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s
    Existing Wallet Indicator Should Be Shown With Add Account Option

User Should See All Import Options
    [Documentation]    Import screen shows available wallet recovery methods.
    [Tags]    Onboarding    smoke    p0    severity:blocker    reliability:stable    rc
    User Should See Import Options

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

Add New Account To Existing Wallet
    [Documentation]    An existing user adds a new account to the wallet from AddAccount.
    [Tags]    Onboarding    regression    p1    severity:blocker    reliability:stable
    Add New Account To Existing Wallet
