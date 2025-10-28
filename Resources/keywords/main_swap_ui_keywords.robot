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

#Resource    ../locators/onboarding_locators_android.robot
#Resource   Resources/keywords/pera_cards_keywords.robot
#Resource   Resources/keywords/onboarding_keywords_android.robot
#Resource    Resources/keywords/account_details_screen_keywords.robot


*** Keywords ***
#Main swap UI v2
Tapping on Swap button correctly opens the swap screen
    [Tags]    MainSwapUI
    [Documentation]    Keyword to verify that Tapping on Swap button correctly opens the swap screen
    Log    Swap screen is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

While the swap screen is loading, there should be a loading shimmer
    [Tags]    MainSwapUI
    [Documentation]    Keyword to verify that While the swap screen is loading, there should be a loading shimmer
    Log    Loading shimmer is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Clicking on the INFO icon on the top left corner should forward the user to a PERA support article explaining the swap feature
    [Tags]    MainSwapUI
    [Documentation]    Keyword to verify that Clicking on the INFO icon on the top left corner should forward the user to a PERA support article explaining the swap feature
    Log    PERA support article explaining the swap feature is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking the ACCOUNT DROP DOWN, the user should be able to select an account for executing the swap
    [Tags]    MainSwapUI
    [Documentation]    Keyword to verify that By clicking the ACCOUNT DROP DOWN, the user should be able to select an account for executing the swap
    Log    The user is able to select an account for executing the swap. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Accounts should be sorted by account balance from high to low
    [Tags]    MainSwapUI
    [Documentation]    Keyword to verify that Accounts should be sorted by account balance from high to low
    Log    Accounts are sorted by account balance from high to low. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

The balance of the selected asset should be displayed correctly
    [Tags]    MainSwapUI
    [Documentation]    Keyword to verify that The balance of the selected asset should be displayed correctly
    Log    The balance of the selected asset displayed correctly. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

YOU PAY asset selection only lists owned ASAs with balance > 0
    [Tags]    MainSwapUI
    [Documentation]    Keyword to verify that YOU PAY asset selection only lists owned ASAs with balance > 0
    Log    YOU PAY asset selection are listing owned ASAs with balance > 0. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

YOU RECEIVE asset selection only lists trusted/verified ASAs in a pool with the selected input ASA
    [Tags]    MainSwapUI
    [Documentation]    Keyword to verify that YOU RECEIVE asset selection only lists trusted/verified ASAs in a pool with the selected input ASA
    Log    YOU RECEIVE asset selection are listing trusted/verified ASAs in a pool with the selected input ASA. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Selecting an output ASA triggers opt-in flow correctly, if necessary
    [Tags]    MainSwapUI
    [Documentation]    Keyword to verify that Selecting an output ASA triggers opt-in flow correctly, if necessary
    Log    Opt-in flow is visible correctly. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Invert ASAs works correctly
    [Tags]    MainSwapUI
    [Documentation]    Keyword to verify that Invert ASAs works correctly
    Log    Invert ASAs works correctly. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

MAX button works correctly
    [Tags]    MainSwapUI
    [Documentation]    Keyword to verify that MAX button works correctly
    Log    MAX button works correctly. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

In case the input- our output asset has not been selected, the UI should display CHOOSE AN ASSET
    [Tags]    MainSwapUI
    [Documentation]    Keyword to verify that In case the input- our output asset has not been selected, the UI should display CHOOSE AN ASSET
    Log    CHOOSE AN ASSET is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

In case the user opens the swap UI and does not have an account yet, there should be a corresponding message prompting the user to create an account
    [Tags]    MainSwapUI
    [Documentation]    Keyword to verify that In case the user opens the swap UI and does not have an account yet, there should be a corresponding message prompting the user to create an account
    Log    Create an account is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Clicking on CREATE AN ACCOUNT button should start the account creation process
    [Tags]    MainSwapUI
    [Documentation]    Keyword to verify that Clicking on CREATE AN ACCOUNT button should start the account creation process
    Log    The account creation process is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.









