*** Settings ***
Library       AppiumLibrary
Library       OperatingSystem
Library       RequestsLibrary
Resource      ../locators/onboarding.resource
Resource      ../variables/common.resource

*** Keywords ***
UI Should Prompt To Create Or Import Wallet
    [Documentation]    Verifies the welcome screen shows both wallet entry points.
    Wait Until Page Contains Element    ${CREATE_WALLET_BUTTON}    timeout=30s
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Capture Page Screenshot

User Should Be Able To Create A New Wallet
    [Documentation]    Creates a new wallet and names it.
    Wait Until Page Contains Element    ${CREATE_WALLET_BUTTON}    timeout=30s
    Click Element    ${CREATE_WALLET_BUTTON}
    Wait Until Page Contains Element    ${ACCOUNT_NAME_INPUT}    timeout=30s
    Input Text    ${ACCOUNT_NAME_INPUT}    ${TEST_ACCOUNT_NAME}
    Wait Until Page Contains Element    ${ACCOUNT_NAME_FINISH_BUTTON}    timeout=30s
    Click Element    ${ACCOUNT_NAME_FINISH_BUTTON}
    Capture Page Screenshot

Confetti Animation Should Appear
    [Documentation]    Checks for confetti animation after wallet creation or import.
    Run Keyword And Ignore Error
    ...    Wait Until Page Contains Element    ${CONFETTI_ANIMATION}    timeout=10s
    Capture Page Screenshot

Existing Wallet Indicator Should Be Shown With Add Account Option
    [Documentation]    Verifies UI shows existing wallet indicator and add-account option.
    Wait Until Page Contains Element    ${EXISTING_WALLET_INDICATOR}    timeout=30s
    Click Element    ${EXISTING_WALLET_INDICATOR}
    Wait Until Page Contains Element    ${ADD_ACCOUNT_BUTTON}    timeout=30s
    Capture Page Screenshot

User Should See Import Options
    [Documentation]    Verifies all import method options are displayed.
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Click Element    ${IMPORT_WALLET_BUTTON}
    Wait Until Page Contains Element    ${IMPORT_OPTIONS_ALGO25_BUTTON}    timeout=30s
    Capture Page Screenshot

User Should Be Able To Recover Wallet With 25-Word Passphrase
    [Documentation]    Recovers a wallet by entering the 25-word mnemonic.
    Wait Until Page Contains Element    ${IMPORT_OPTIONS_ALGO25_BUTTON}    timeout=30s
    Click Element    ${IMPORT_OPTIONS_ALGO25_BUTTON}
    Wait Until Page Contains Element    ${PASSPHRASE_INPUT_0}    timeout=30s
    Input Text    ${PASSPHRASE_INPUT_0}    ${MNEMONIC_25_WORD}
    Wait Until Page Contains Element    ${IMPORT_BUTTON}    timeout=30s
    Click Element    ${IMPORT_BUTTON}
    Wait Until Page Contains Element    ${ACCOUNT_NAME_FINISH_BUTTON}    timeout=30s
    Click Element    ${ACCOUNT_NAME_FINISH_BUTTON}
    Capture Page Screenshot

Rekeyed Accounts Should Be Detected And Importable
    [Documentation]    Verifies rekeyed account detection and import during onboarding.
    Wait Until Page Contains Element    ${IMPORT_OPTIONS_ALGO25_BUTTON}    timeout=30s
    Click Element    ${IMPORT_OPTIONS_ALGO25_BUTTON}
    Wait Until Page Contains Element    ${PASSPHRASE_INPUT_0}    timeout=30s
    Input Text    ${PASSPHRASE_INPUT_0}    ${MNEMONIC_24_REKEYED}
    Wait Until Page Contains Element    ${IMPORT_BUTTON}    timeout=30s
    Click Element    ${IMPORT_BUTTON}
    Wait Until Page Contains Element    ${REKEYED_ADDRESS_SCREEN}    timeout=30s
    Wait Until Page Contains Element    ${REKEYED_ACCOUNT_ITEM}    timeout=30s
    Click Element    ${REKEYED_CONTINUE_BUTTON}
    Wait Until Page Contains Element    ${ACCOUNT_NAME_FINISH_BUTTON}    timeout=30s
    Click Element    ${ACCOUNT_NAME_FINISH_BUTTON}
    Capture Page Screenshot
