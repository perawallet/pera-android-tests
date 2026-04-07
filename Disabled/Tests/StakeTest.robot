*** Settings ***
#Resource   Resources/keywords/pera_cards_keywords.robot
#Resource   Resources/keywords/onboarding_keywords_android.robot
#Resource    Resources/keywords/account_details_screen_keywords.robot
#Resource   ../Resources/keywords/asset_details_screen_keyword.robot
#Resource   ../Resources/keywords/main_swap_ui_keywords.robot
#Resource   ../Resources/keywords/swap_history_keywords.robot
#Resource   ../Resources/keywords/top_5_swap_keywords.robot

#Resource   ../Resources/keywords/swap_settings_&_provider_settings_keywords.robot
#Resource   ../Resources/keywords/swap_confirmation_&_slide_to_confirm_keywords.robot
Resource    ../Resources/keywords/stake_keywords.robot

Resource    ../Resources/keywords/common_keyword.robot
Test Setup     Open Test Application
Test Teardown  Close app

*** Test Cases ***
#Stake
Test User should be able to open the Staking Web view by clicking on the stake button
    [Tags]    Stake    smoke
    [Documentation]    Test to verify that User should be able to open the Staking Web view by clicking on the stake button
    User should be able to open the Staking Web view by clicking on the stake button

Test Upon opening the stake menu for the first time, a disclaimer should pop up which the user needs to agree to in order to continue 
    [Tags]    Stake
    [Documentation]    Test to verify that Upon opening the stake menu for the first time, a disclaimer should pop up which the user needs to agree to in order to continue
    Upon opening the stake menu for the first time, a disclaimer should pop up which the user needs to agree to in order to continue

Test By clicking on any of the staking providers, the user should be forwarded to the correct provider
    [Tags]    Stake
    [Documentation]    Test to verify that By clicking on any of the staking providers, the user should be forwarded to the correct provider
    By clicking on any of the staking providers, the user should be forwarded to the correct provider

Test The back button should be functional
    [Tags]    Stake
    [Documentation]    Test to verify that The back button should be functional
    The back button should be functional

Test By clicking on the question mark symbol, there should be additional information about the staking types
    [Tags]    Stake
    [Documentation]    Test to verify that By clicking on the question mark symbol, there should be additional information about the staking types
    By clicking on the question mark symbol, there should be additional information about the staking types