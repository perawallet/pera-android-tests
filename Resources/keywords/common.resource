*** Settings ***
Library       AppiumLibrary
Resource      ../locators/onboarding.resource
Resource      ../locators/send_receive.resource
Resource      ../variables/common.resource

*** Keywords ***
Open Application For Tests
    [Documentation]    Opens the app and sets up a test account (create or import).
    [Arguments]    ${account_type}=create
    Open Application    ${BROWSERSTACK_URL}
    Setup Test Account    ${account_type}

Open Application For Onboarding
    [Documentation]    Opens the app without account setup — for onboarding tests.
    Open Application    ${BROWSERSTACK_URL}

Setup Test Account
    [Documentation]    Creates or imports a test account and lands on the account screen.
    [Arguments]    ${account_type}=create
    ${on_welcome}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${CREATE_WALLET_BUTTON}    timeout=10s
    IF    ${on_welcome} and '${account_type}' == 'create'
        Create New Test Account
    ELSE IF    ${on_welcome} and '${account_type}' == 'import'
        Import Test Account
    ELSE
        Dismiss PIN Prompt If Present
        Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s
    END

Create New Test Account
    [Documentation]    Creates a new wallet and lands on Home. account_screen is a PWScreen
    ...                (accessible:false) — invisible to the Android accessibility tree — so we
    ...                dismiss the PIN prompt (it covers Home ~3s after creation) and confirm
    ...                Home via account_selection_button (accessible:true) instead.
    Wait Until Page Contains Element    ${CREATE_WALLET_BUTTON}    timeout=30s
    Click Element    ${CREATE_WALLET_BUTTON}
    Wait Until Page Contains Element    ${ACCOUNT_NAME_INPUT}    timeout=30s
    Input Text    ${ACCOUNT_NAME_INPUT}    Test Account
    Wait Until Page Contains Element    ${ACCOUNT_NAME_FINISH_BUTTON}    timeout=30s
    Click Element    ${ACCOUNT_NAME_FINISH_BUTTON}
    Dismiss PIN Prompt If Present
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s

Import Test Account
    [Documentation]    Imports an account using the 25-word mnemonic from environment.
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Click Element    ${IMPORT_WALLET_BUTTON}
    Wait Until Page Contains Element    ${IMPORT_OPTIONS_ALGO25_BUTTON}    timeout=30s
    Click Element    ${IMPORT_OPTIONS_ALGO25_BUTTON}
    Wait Until Page Contains Element    ${PASSPHRASE_INPUT_0}    timeout=30s
    Input Text    ${PASSPHRASE_INPUT_0}    ${MNEMONIC_25_WORD}
    Wait Until Page Contains Element    ${IMPORT_BUTTON}    timeout=30s
    Click Element    ${IMPORT_BUTTON}
    Wait Until Page Contains Element    ${ACCOUNT_NAME_FINISH_BUTTON}    timeout=30s
    Click Element    ${ACCOUNT_NAME_FINISH_BUTTON}
    Dismiss PIN Prompt If Present
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s

Dismiss PIN Prompt If Present
    [Documentation]    Dismisses the "Increase your security with a PIN" prompt that appears
    ...                ~3s after wallet creation/import. Taps "Don't ask again" (persists
    ...                suppression). No-op if not shown.
    ${shown}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${PIN_DONT_ASK_BUTTON}    timeout=20s
    IF    ${shown}
        Click Element    ${PIN_DONT_ASK_BUTTON}
        Sleep    1s
    END

Close App
    [Documentation]    Closes the current application session.
    Close Application
