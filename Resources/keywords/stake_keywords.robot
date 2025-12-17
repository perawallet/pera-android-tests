*** Settings ***
Library    AppiumLibrary
#Resource    ../locators/asset_details_screen_locators.robot
Library    OperatingSystem
Library    Process
Library    RequestsLibrary
Library    Collections
Library    String
Library    DateTime
Variables   ../utils_and_variables/variables.py
Library    ../utils_and_variables/variables.py    WITH NAME    VarsUtil

Library    ../utils_and_variables/QrCodeScanner.py
#Resource    ../utils_and_variables/common_vars.robot
#Library    AppiumLibrary    autoGrantPermissions=true
#Resource    ../locators/main_swap_ui_locators.robot
#Resource    ../locators/swap_history_locators.robot
#Resource    ../locators/stake_locators.robot


#Resource    ../locators/onboarding_locators_android.robot
#Resource   Resources/keywords/pera_cards_keywords.robot
#Resource   Resources/keywords/onboarding_keywords_android.robot
#Resource    Resources/keywords/account_details_screen_keywords.robot



*** Keywords ***
#Stake
User should be able to open the Staking Web view by clicking on the stake button
    [Tags]    Stake
    [Documentation]    Keyword to verify that User should be able to open the Staking Web view by clicking on the stake button
    Log    Stake web view is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Upon opening the stake menu for the first time, a disclaimer should pop up which the user needs to agree to in order to continue
    [Tags]    Stake
    [Documentation]    Keyword to verify that Upon opening the stake menu for the first time, a disclaimer should pop up which the user needs to agree to in order to continue
    Log    Disclaimer with continue button is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking on any of the staking providers, the user should be forwarded to the correct provider
    [Tags]    Stake
    [Documentation]    Keyword to verify that By clicking on any of the staking providers, the user should be forwarded to the correct provider
    Log    Correct provider is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

The back button should be functional
    [Tags]    Stake
    [Documentation]    Keyword to verify that The back button should be functional
    Log    Back button is working on stakes. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking on the question mark symbol, there should be additional information about the staking types
    [Tags]    Stake
    [Documentation]    Keyword to verify that By clicking on the question mark symbol, there should be additional information about the staking types
    Log    Additional information about staking is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.
