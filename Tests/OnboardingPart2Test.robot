*** Settings ***
Documentation       Onboarding suite - Android (part 2).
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
Import Watch Account Via Direct Address
    [Documentation]    A watch-only account can be added by entering a direct Algorand address.
    [Tags]    Onboarding    regression    p1    severity:blocker    reliability:stable
    Import Watch Account Via Direct Address

Change Node To Testnet Then Restore Mainnet
    [Documentation]    User switches the node to Testnet via Developer Settings, then restores Mainnet.
    [Tags]    Onboarding    regression    p1    severity:blocker    reliability:stable
    Change Node To Testnet And Restore Mainnet

Recover Wallet With 24-Word Universal Passphrase
    [Documentation]    Recovers a Universal (HD) wallet via 24-word passphrase. CI-only (needs the
    ...                MNEMONIC_24_WORD GitHub secret — fails locally without it).
    [Tags]    Onboarding    critical    CI    p0    severity:blocker    reliability:stable
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Click Element    ${IMPORT_WALLET_BUTTON}
    Recover Wallet With 24 Word Universal Passphrase

Import Universal And Algo25 Accounts Via Passphrases
    [Documentation]    Imports a 24-word Universal wallet then a 25-word Algo25 account. CI-only.
    [Tags]    Onboarding    regression    CI    p1    severity:blocker    reliability:stable
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Click Element    ${IMPORT_WALLET_BUTTON}
    Import Universal Then Algo25 Passphrases

Scan For Rekeyed Accounts After Importing An Account
    [Documentation]    Imports a rekeyed account then rescans for new rekeyed addresses. CI-only.
    [Tags]    Onboarding    regression    CI    p1    severity:blocker    reliability:stable
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Click Element    ${IMPORT_WALLET_BUTTON}
    Scan For Rekeyed Accounts After Importing

Scan For Rekeyed Accounts When Skipped Earlier
    [Documentation]    Imports a rekeyed account, skips the rekeyed import, then rescans later. CI-only.
    [Tags]    Onboarding    regression    CI    p1    severity:blocker    reliability:stable
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Click Element    ${IMPORT_WALLET_BUTTON}
    Scan For Rekeyed Accounts When Skipped Earlier
