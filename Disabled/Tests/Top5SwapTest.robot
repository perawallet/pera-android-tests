*** Settings ***
#Resource   Resources/keywords/pera_cards_keywords.robot
#Resource   Resources/keywords/onboarding_keywords_android.robot
#Resource    Resources/keywords/account_details_screen_keywords.robot
#Resource   ../Resources/keywords/asset_details_screen_keyword.robot
#Resource   ../Resources/keywords/main_swap_ui_keywords.robot
#Resource   ../Resources/keywords/swap_history_keywords.robot
Resource   ../Resources/keywords/top_5_swap_keywords.robot


Resource    ../Resources/keywords/common_keyword.robot
Test Setup     Open Test Application
Test Teardown  Close app

*** Test Cases ***
#Swap History
Test The top 5 swaps pairs measured by 24 hour volume should be displayed correctly
    [Tags]    Top5Swap    smoke
    [Documentation]    Test to verify that The top 5 swaps pairs measured by 24 hour volume should be displayed correctly
    The top 5 swaps pairs measured by 24 hour volume should be displayed correctly

Test Volumes and asset icons should be displayed correctly
    [Tags]    Top5Swap
    [Documentation]    Test to verify that Volumes and asset icons should be displayed correctly
    Volumes and asset icons should be displayed correctly

Test By clicking on any of these pairs, the swap pair should populate into the swap form
    [Tags]    Top5Swap
    [Documentation]    Test to verify that By clicking on any of these pairs, the swap pair should populate into the swap form
    By clicking on any of these pairs, the swap pair should populate into the swap form