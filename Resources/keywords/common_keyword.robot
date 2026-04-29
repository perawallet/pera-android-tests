*** Settings ***
Library    AppiumLibrary
#Resource    ../utils_and_variables/common_vars.robot
Variables    ../utils_and_variables/variables.py

*** Keywords ***
Close app
    [Documentation]    Closes the current application session.
    Close Application

Open Test Application
    [Arguments]    ${platform}=android
    [Documentation]    Opens the application with BrowserStack capabilities.
    Log To Console    Attempting to open app for platform: ${platform}
    Open Application    ${BROWSERSTACK_URL}
    Sleep    3s    # Wait for app to fully load
    Setup Test Account    # Create/import test account and navigate to account screen

Setup Test Account
    [Arguments]    ${account_type}=create    # Options: create, import
    [Documentation]    Creates or imports a test account and navigates to account screen
    Log To Console    Setting up test account with type: ${account_type}...
    # Check if we're on welcome screen or already have an account
    ${welcome_visible}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${CREATE_WALLET_BUTTON}    timeout=10s
    Run Keyword If    ${welcome_visible} and '${account_type}' == 'create'    Create New Test Account
    Run Keyword If    ${welcome_visible} and '${account_type}' == 'import'    Import Test Account
    Run Keyword If    not ${welcome_visible}    Navigate To Account Screen
    Log To Console    Test account setup completed.

Create New Test Account
    [Documentation]    Creates a new test wallet account
    Wait Until Page Contains Element    ${CREATE_WALLET_BUTTON}    timeout=30s
    Click Element    ${CREATE_WALLET_BUTTON}
    Wait Until Page Contains Element    ${ACCOUNT_NAME_FIELD}    timeout=30s
    Input Text    ${ACCOUNT_NAME_FIELD}    Test Account
    Wait Until Page Contains Element    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    Wait Until Page Contains Element    ${ACCOUNT_SCREEN}    timeout=30s
    Log To Console    New test account created successfully.

Navigate To Account Screen
    [Documentation]    Navigates to the main account screen
    Wait Until Page Contains Element    ${ACCOUNT_SCREEN}    timeout=30s
    Log To Console    Already on account screen or navigated successfully.

Open Test Application For Onboarding
    [Arguments]    ${platform}=android
    [Documentation]    Opens the application for onboarding tests (without account setup).
    Log To Console    Attempting to open app for onboarding tests: ${platform}
    Open Application    ${BROWSERSTACK_URL}
    Sleep    3s    # Wait for app to fully load
    Log To Console    App opened for onboarding tests - no account setup performed.

Import Test Account
    [Documentation]    Imports a test account using mnemonic from .env file
    Log To Console    Importing test account using mnemonic...
    Wait Until Page Contains Element    ${IMPORT_A_WALLET_BUTTON_ANDROID}    timeout=30s
    Click Element    ${IMPORT_A_WALLET_BUTTON_ANDROID}
    Wait Until Page Contains Element    ${Recover_Wallet_Android}    timeout=30s
    Click Element    ${Recover_Wallet_Android}
    Wait Until Page Contains Element    ${Recover_ALGO25_Android}    timeout=30s
    Click Element    ${Recover_ALGO25_Android}
    Wait Until Page Contains Element    ${Enter_Recovery_Passphrase1_Android}    timeout=30s
    Input Text    ${Enter_Recovery_Passphrase1_Android}    ${25RECOVERY_ANDROID}
    Wait Until Page Contains Element    ${Recover_Button_After_Passphrase_Android}    timeout=30s
    Click Element    ${Recover_Button_After_Passphrase_Android}
    Wait Until Page Contains Element    ${FINISH_BUTTON}    timeout=30s
    Click Element    ${FINISH_BUTTON}
    Wait Until Page Contains Element    ${ACCOUNT_SCREEN}    timeout=30s
    Log To Console    Test account imported successfully.
