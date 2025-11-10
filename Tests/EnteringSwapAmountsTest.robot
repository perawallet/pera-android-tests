*** Settings ***
#Resource   Resources/keywords/pera_cards_keywords.robot
#Resource   Resources/keywords/onboarding_keywords_android.robot
#Resource    Resources/keywords/account_details_screen_keywords.robot
#Resource   ../Resources/keywords/asset_details_screen_keyword.robot
#Resource   ../Resources/keywords/main_swap_ui_keywords.robot
#Resource   ../Resources/keywords/swap_history_keywords.robot
#Resource   ../Resources/keywords/top_5_swap_keywords.robot
Resource   ../Resources/keywords/entering_swap_amounts_keywords.robot



Resource    ../Resources/keywords/common_keyword.robot
Test Setup     Open Test Application
Test Teardown  Close app

*** Test Cases ***
#Entering Swap Amount
Test When entering the input swap amount, the UI should display the corresponding output amount
    [Tags]    EnteringSwapAmount    smoke
    [Documentation]    Test to verify that When entering the input swap amount, the UI should display the corresponding output amount
    User When entering the input swap amount, the UI should display the corresponding output amount

Test Make sure assets with several digits and decimals are displayed correctly (e.g. Ballsack, goBTC)
    [Tags]    EnteringSwapAmount
    [Documentation]    Test to verify that Make sure assets with several digits and decimals are displayed correctly (e.g. Ballsack, goBTC)
    Make sure assets with several digits and decimals are displayed correctly (e.g. Ballsack, goBTC)

Test The UI should display the provider which offers the best available price
    [Tags]    EnteringSwapAmount
    [Documentation]    Test to verify that The UI should display the provider which offers the best available price
    The UI should display the provider which offers the best available price

Test If the user enters an invalid amount (e.g. amount higher than balance), the UI should display a readable error message
    [Tags]    EnteringSwapAmount    smoke
    [Documentation]    Test to verify that If the user enters an invalid amount (e.g. amount higher than balance), the UI should display a readable error message
    If the user enters an invalid amount (e.g. amount higher than balance), the UI should display a readable error message

Test If the user wants to execute a large swap which exceeds the pools liquidity, there should be high impact warning
    [Tags]    EnteringSwapAmount
    [Documentation]    Test to verify that If the user wants to execute a large swap which exceeds the pools liquidity, there should be high impact warning
    If the user wants to execute a large swap which exceeds the pools liquidity, there should be high impact warning

Test The UI should prevent accidental conformation unless the user acknowledges
    [Tags]    EnteringSwapAmount
    [Documentation]    Test to verify that The UI should prevent accidental conformation unless the user acknowledges
    The UI should prevent accidental conformation unless the user acknowledges