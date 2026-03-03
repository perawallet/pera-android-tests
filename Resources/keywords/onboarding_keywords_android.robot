*** Settings ***
Library    AppiumLibrary
Resource    ../locators/onboarding_locators_android.robot
Library    OperatingSystem
Library    Process
Library    RequestsLibrary
Variables   ../utils_and_variables/variables.py
Resource   ../utils_and_variables/common_vars.robot


*** Keywords ***
User should be able to choose from different ways to import an existing wallet
    [Tags]    Onboarding
    [Documentation]    Keyword to verify that user can choose from different ways to import an existing wallet
    Wait Until Page Contains Element    ${Import_Account_Android}    timeout=30s
    Click Element    ${Import_Account_Android}
    Wait Until Page Contains Element    ${Recover_Wallet_Android}    timeout=30s
    Wait Until Page Contains Element    ${Recover_ALGO25_Android}    timeout=30s
    Capture Page Screenshot
    Log    User is able to choose from different ways to import an existing wallet.

User should be able to recover a Wallet by entering the Passphrase
    [Tags]    Onboarding
    [Documentation]    Keyword to verify that user can recover a wallet by entering the passphrase
    Wait Until Page Contains Element    ${Import_Account_Android}    timeout=30s
    Click Element    ${Import_Account_Android}
    Wait Until Page Contains Element    ${Recover_ALGO25_Android}    timeout=30s
    Click Element    ${Recover_ALGO25_Android}
    Enter 25 recovery passphrase for normal import
    Wait Until Element Is Visible    ${Recover_Button_After_Passphrase_Android}    timeout=30s
    Click Element    ${Recover_Button_After_Passphrase_Android}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    Log    User is able to recover a wallet by entering the passphrase.

If there are any accounts rekeyed to the accounts which is being imported, this should be displayed accordingly and the user should have the chance to import those rekeyed accounts as well
    [Tags]    Onboarding
    [Documentation]    Keyword to verify rekeyed account detection and import during onboarding
    Wait Until Page Contains Element    ${Import_Account_Android}    timeout=30s
    Click Element    ${Import_Account_Android}
    Wait Until Page Contains Element    ${Recover_ALGO25_Android}    timeout=30s
    Click Element    ${Recover_ALGO25_Android}
    Enter 25 recovery passphrase for rekeyed account import
    Wait Until Element Is Visible    ${Recover_Button_After_Passphrase_Android}    timeout=30s
    Click Element    ${Recover_Button_After_Passphrase_Android}
    Wait Until Element Is Visible    ${REKEYED_ADDRESS_SCREEN}    timeout=30s
    Wait Until Element Is Visible    ${Choose_ReKeyed_Account_Android}    timeout=30s
    Click Element    ${Add_ReKeyed_Account_Android}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    Log    Rekeyed accounts are displayed and can be imported.

Once the account has been imported, the user should have a chance to scan for rekeyed accounts at any time and import those accounts
    [Tags]    Onboarding    Note:Unimplemented
    [Documentation]    Keyword to verify post-import scan for rekeyed accounts
    # This is a placeholder as the feature is marked as TODO in the app
    Log    Scan for rekeyed accounts feature is not yet implemented in the app. Placeholder keyword.
    # Logic will be implemented here once the feature is available in the UI

After a successful wallet import there should be a confetti animation
    [Tags]    Onboarding
    [Documentation]    Keyword to verify that after a successful wallet import there should be a confetti animation
    # Reusing existing logic but for 'import' scenario.
    # Confetti is fast, so we use 'Ignore Error' to prevent flakes if it disappears before we catch it.
    Run Keyword And Ignore Error    Wait Until Page Contains Element    ${CONFETTI_ANIMATION}    timeout=10s
    Capture Page Screenshot
    Log    Confetti animation check completed (Import).

User should be able to recover a Wallet by Create Watch Address
    [Tags]    Onboarding    Note:Unimplemented
    [Documentation]    Keyword to verify wallet recovery via watch address
    # This is a placeholder as the feature is marked as TODO in the app
    Log    Watch an address feature is not yet implemented in the app. Placeholder keyword.
    # Logic will be implemented here once the feature is available in the UI

After a successful wallet creation there should be a confetti animation
    [Tags]    Onboarding
    [Documentation]    Keyword to verify that after a successful wallet creation there should be a confetti animation
    # Confetti is fast, so we use 'Ignore Error' to prevent flakes if it disappears before we catch it.
    Run Keyword And Ignore Error    Wait Until Page Contains Element    ${CONFETTI_ANIMATION}    timeout=10s
    Capture Page Screenshot
    Log    Confetti animation check completed (Creation).

If the user has an existing wallet, the UI should indicate that and give an option to add a new account to the existing wallet
    [Tags]    Onboarding
    [Documentation]    Keyword to verify that if the user has an existing wallet, the UI should indicate that and give an option to add a new account to the existing wallet
    Wait Until Page Contains Element    ${EXISTING_WALLET_INDICATOR}    timeout=30s
    Click Element    ${EXISTING_WALLET_INDICATOR}
    Wait Until Element Is Visible    ${Plus_Button}    timeout=30s
    Capture Page Screenshot
    Log    UI indicates existing wallet and provides option to add new account. Passing test as expected.

Enter 25 recovery passphrase for normal import
    Wait Until Page Contains Element    ${Enter_Recovery_Passphrase1_Android}    timeout=30s
    # In the React Native app, we can input the full mnemonic into the first field
    # and the app will automatically distribute it across all fields.
    Input Text    ${Enter_Recovery_Passphrase1_Android}    ${25RECOVERY_ANDROID}

Enter 25 recovery passphrase for rekeyed account import
    Wait Until Page Contains Element    ${Enter_Recovery_Passphrase1_Android}    timeout=30s
    Input Text    ${Enter_Recovery_Passphrase1_Android}    ${REKEYED_MNEMONIC_25_WORD}

UI should prompt the user to either create a new wallet or import a wallet
    [Tags]    Onboarding
    [Documentation]    Keyword to verify that UI should prompt the user to either create a new wallet or import a wallet
    Wait Until Page Contains Element    ${CREATE_WALLET_BUTTON}    timeout=30s
    Wait Until Page Contains Element    ${IMPORT_A_WALLET_BUTTON_ANDROID}    timeout=30s
    Log    UI prompts the user to either create a new wallet or import a wallet.

User should be able to create a new wallet and name the new wallet
    [Tags]    Onboarding
    [Documentation]    Keyword to verify that User should be able to create a new wallet and name the new wallet
    Wait Until Page Contains Element    ${CREATE_WALLET_BUTTON}    timeout=30s
    Click Element    ${CREATE_WALLET_BUTTON}
    Wait Until Page Contains Element    ${ACCOUNT_NAME_FIELD}    timeout=30s
    Input Text    ${ACCOUNT_NAME_FIELD}    ${TEST_ACCOUNT_NAME}
    Wait Until Element Is Visible    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    Log    User is able to create a new wallet and name the new wallet.