*** Settings ***
Resource      ../Resources/keywords/common.resource
Resource      ../Resources/keywords/onboarding.resource
Test Setup    Open Application For Onboarding
Test Teardown    Close App

*** Test Cases ***
UI Should Prompt User To Create Or Import Wallet
    [Tags]    Onboarding    smoke
    [Documentation]    Welcome screen shows both entry points: create and import.
    UI Should Prompt To Create Or Import Wallet

User Should Be Able To Create A New Wallet And Name It
    [Tags]    Onboarding    smoke
    [Documentation]    User creates a new wallet and assigns a name.
    User Should Be Able To Create A New Wallet

Confetti Animation Should Appear After Wallet Creation
    [Tags]    Onboarding    regression
    [Documentation]    Confetti animation is shown after successful wallet creation.
    User Should Be Able To Create A New Wallet
    Confetti Animation Should Appear

Existing Wallet Indicator Should Show With Add Account Option
    [Tags]    Onboarding    regression
    [Documentation]    When a wallet exists, the UI shows an indicator and add-account option.
    Wait Until Page Contains Element    ${CREATE_WALLET_BUTTON}    timeout=30s
    Click Element    ${CREATE_WALLET_BUTTON}
    Handle Terms Gate If Present
    Wait Until Page Contains Element    ${ACCOUNT_NAME_INPUT}    timeout=30s
    Input Text    ${ACCOUNT_NAME_INPUT}    ${TEST_ACCOUNT_NAME}
    Click Element    ${ACCOUNT_NAME_FINISH_BUTTON}
    # Dismiss the PIN prompt (covers Home ~3s after creation) and confirm Home before opening the
    # menu — the add-account button only exists once the account menu is open.
    Dismiss PIN Prompt If Showing
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s
    Existing Wallet Indicator Should Be Shown With Add Account Option

User Should See All Import Options
    [Tags]    Onboarding    smoke
    [Documentation]    Import screen shows available wallet recovery methods.
    User Should See Import Options

User Should Be Able To Recover Wallet With 25-Word Passphrase
    [Tags]    Onboarding    critical
    [Documentation]    User recovers a wallet by entering the 25-word recovery phrase.
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Click Element    ${IMPORT_WALLET_BUTTON}
    User Should Be Able To Recover Wallet With 25-Word Passphrase

Rekeyed Accounts Should Be Detected During Import
    [Tags]    Onboarding    regression
    [Documentation]    Rekeyed accounts linked to imported wallet are detected and importable.
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Click Element    ${IMPORT_WALLET_BUTTON}
    Rekeyed Accounts Should Be Detected And Importable

Confetti Animation Should Appear After Wallet Import
    [Tags]    Onboarding    regression
    [Documentation]    Confetti animation is shown after successful wallet import.
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Click Element    ${IMPORT_WALLET_BUTTON}
    User Should Be Able To Recover Wallet With 25-Word Passphrase
    Confetti Animation Should Appear

See Other Options Reveals Watch Option
    [Tags]    Onboarding    regression
    [Documentation]    "See Other Options" on AddAccount reveals the Watch account option.
    See Other Options Reveals Watch Option

Close AddAccount Screen Returns To Home
    [Tags]    Onboarding    regression
    [Documentation]    The native back key on AddAccount returns to the home screen.
    Close Add Account Screen Returns To Home

All Import Option Buttons Accessible Via TestID
    [Tags]    Onboarding    smoke
    [Documentation]    The import recovery-method options are all reachable by testID.
    Verify All Import Account Options Accessible

Add New Account To Existing Wallet
    [Tags]    Onboarding    regression
    [Documentation]    An existing user adds a new account to the wallet from AddAccount.
    Add New Account To Existing Wallet

Import Watch Account Via Direct Address
    [Tags]    Onboarding    regression
    [Documentation]    A watch-only account can be added by entering a direct Algorand address.
    Import Watch Account Via Direct Address

Change Node To Testnet Then Restore Mainnet
    [Tags]    Onboarding    regression
    [Documentation]    User switches the node to Testnet via Developer Settings, then restores Mainnet.
    Change Node To Testnet And Restore Mainnet

Recover Wallet With 24-Word Universal Passphrase
    [Tags]    Onboarding    critical    CI
    [Documentation]    Recovers a Universal (HD) wallet via 24-word passphrase. CI-only (needs the
    ...                MNEMONIC_24_WORD GitHub secret — fails locally without it).
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Click Element    ${IMPORT_WALLET_BUTTON}
    Recover Wallet With 24 Word Universal Passphrase

Import Universal And Algo25 Accounts Via Passphrases
    [Tags]    Onboarding    regression    CI
    [Documentation]    Imports a 24-word Universal wallet then a 25-word Algo25 account. CI-only.
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Click Element    ${IMPORT_WALLET_BUTTON}
    Import Universal Then Algo25 Passphrases

Scan For Rekeyed Accounts After Importing An Account
    [Tags]    Onboarding    regression    CI
    [Documentation]    Imports a rekeyed account then rescans for new rekeyed addresses. CI-only.
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Click Element    ${IMPORT_WALLET_BUTTON}
    Scan For Rekeyed Accounts After Importing

Scan For Rekeyed Accounts When Skipped Earlier
    [Tags]    Onboarding    regression    CI
    [Documentation]    Imports a rekeyed account, skips the rekeyed import, then rescans later. CI-only.
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Click Element    ${IMPORT_WALLET_BUTTON}
    Scan For Rekeyed Accounts When Skipped Earlier
