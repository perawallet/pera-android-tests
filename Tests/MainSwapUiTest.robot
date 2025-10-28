*** Settings ***
#Resource   Resources/keywords/pera_cards_keywords.robot
#Resource   Resources/keywords/onboarding_keywords_android.robot
#Resource    Resources/keywords/account_details_screen_keywords.robot
#Resource   ../Resources/keywords/asset_details_screen_keyword.robot
Resource   ../Resources/keywords/main_swap_ui_keywords.robot

Resource    ../Resources/keywords/common_keyword.robot
Test Setup     Open Test Application
Test Teardown  Close app

*** Test Cases ***
#Main swap UI v2
Test Tapping on Swap button correctly opens the swap screen
    [Tags]    MainSwapUI    smoke
    [Documentation]    Test to verify that Tapping on Swap button correctly opens the swap screen
    Tapping on Swap button correctly opens the swap screen

Test While the swap screen is loading, there should be a loading shimmer
    [Tags]    MainSwapUI
    [Documentation]    Test to verify that While the swap screen is loading, there should be a loading shimmer
    While the swap screen is loading, there should be a loading shimmer

Test Clicking on the INFO icon on the top left corner should forward the user to a PERA support article explaining the swap feature
    [Tags]    MainSwapUI
    [Documentation]    Test to verify that Clicking on the INFO icon on the top left corner should forward the user to a PERA support article explaining the swap feature
    Clicking on the INFO icon on the top left corner should forward the user to a PERA support article explaining the swap feature
    
Test By clicking the ACCOUNT DROP DOWN, the user should be able to select an account for executing the swap
    [Tags]    MainSwapUI
    [Documentation]    Test to verify that By clicking the ACCOUNT DROP DOWN, the user should be able to select an account for executing the swap
    By clicking the ACCOUNT DROP DOWN, the user should be able to select an account for executing the swap

Test Accounts should be sorted by account balance from high to low
    [Tags]    MainSwapUI
    [Documentation]    Test to verify that Accounts should be sorted by account balance from high to low
    Accounts should be sorted by account balance from high to low
    
Test The balance of the selected asset should be displayed correctly
    [Tags]    MainSwapUI
    [Documentation]    Test to verify that The balance of the selected asset should be displayed correctly
    The balance of the selected asset should be displayed correctly

Test YOU PAY asset selection only lists owned ASAs with balance > 0
    [Tags]    MainSwapUI
    [Documentation]    Test to verify that YOU PAY asset selection only lists owned ASAs with balance > 0
    YOU PAY asset selection only lists owned ASAs with balance > 0

Test YOU RECEIVE asset selection only lists trusted/verified ASAs in a pool with the selected input ASA
    [Tags]    MainSwapUI
    [Documentation]    Test to verify that YOU RECEIVE asset selection only lists trusted/verified ASAs in a pool with the selected input ASA
    YOU RECEIVE asset selection only lists trusted/verified ASAs in a pool with the selected input ASA

Test Selecting an output ASA triggers opt-in flow correctly, if necessary
    [Tags]    MainSwapUI
    [Documentation]    Test to verify that Selecting an output ASA triggers opt-in flow correctly, if necessary
    Selecting an output ASA triggers opt-in flow correctly, if necessary

Test Invert ASAs works correctly
    [Tags]    MainSwapUI
    [Documentation]    Test to verify that Invert ASAs works correctly
    Invert ASAs works correctly

Test MAX button works correctly
    [Tags]    MainSwapUI
    [Documentation]    Test to verify that MAX button works correctly
    MAX button works correctly

Test In case the input- our output asset has not been selected, the UI should display CHOOSE AN ASSET
    [Tags]    MainSwapUI
    [Documentation]    Test to verify that In case the input- our output asset has not been selected, the UI should display CHOOSE AN ASSET
    In case the input- our output asset has not been selected, the UI should display CHOOSE AN ASSET

Test In case the user opens the swap UI and does not have an account yet, there should be a corresponding message prompting the user to create an account
    [Tags]    MainSwapUI
    [Documentation]    Test to verify that In case the user opens the swap UI and does not have an account yet, there should be a corresponding message prompting the user to create an account
    In case the user opens the swap UI and does not have an account yet, there should be a corresponding message prompting the user to create an account

Test Clicking on CREATE AN ACCOUNT button should start the account creation process
    [Tags]    MainSwapUI
    [Documentation]    Test to verify that Clicking on CREATE AN ACCOUNT button should start the account creation process
    Clicking on CREATE AN ACCOUNT button should start the account creation process




