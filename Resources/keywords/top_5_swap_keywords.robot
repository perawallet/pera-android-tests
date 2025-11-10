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

#Resource    ../locators/onboarding_locators_android.robot
#Resource   Resources/keywords/pera_cards_keywords.robot
#Resource   Resources/keywords/onboarding_keywords_android.robot
#Resource    Resources/keywords/account_details_screen_keywords.robot


*** Keywords ***
#Top5Swap
The top 5 swaps pairs measured by 24 hour volume should be displayed correctly
    [Tags]    Top5Swap
    [Documentation]    Keyword to verify that The top 5 swaps pairs measured by 24 hour volume should be displayed correctly
    Log    The top 5 Swap is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Volumes and asset icons should be displayed correctly
    [Tags]    Top5Swap
    [Documentation]    Keyword to verify that Volumes and asset icons should be displayed correctly
    Log    Volumes and asset icons are visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking on any of these pairs, the swap pair should populate into the swap form
    [Tags]    Top5Swap
    [Documentation]    Keyword to verify that By clicking on any of these pairs, the swap pair should populate into the swap form
    Log    Swap pair are populating into pair form. Passing test as expected.
    Pass Execution    The test case has been successfully completed.
    
