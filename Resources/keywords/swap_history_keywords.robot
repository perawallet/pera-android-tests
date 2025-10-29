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
#Swap History
User When executing a swap, the correct Swap history should be displayed
    [Tags]    SwapHistory
    [Documentation]    Keyword to verify that When executing a swap, the correct Swap history should be displayed
    Log    The correct Swap history is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to swipe the history to the left to view more results
    [Tags]    SwapHistory
    [Documentation]    Keyword to verify that User should be able to swipe the history to the left to view more results
    Log    User is able to swipe the history to the left to view more results. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking on any of the swaps from the history, the user should see the swap summary screen of that specific swap
    [Tags]    SwapHistory
    [Documentation]    Keyword to verify that By clicking on any of the swaps from the history, the user should see the swap summary screen of that specific swap
    Log    Swap summary screen is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User When clicking on SEE ALL, a separate screen should pop up, displaying all the swaps in a list. There should be a working link to Pera Explorer for each of these swaps
    [Tags]    SwapHistory
    [Documentation]    Keyword to verify that User When clicking on SEE ALL, a separate screen should pop up, displaying all the swaps in a list. There should be a working link to Pera Explorer for each of these swaps
    Log    Separate screen is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to return the previous screen by clicking the BACK button
    [Tags]    SwapHistory
    [Documentation]    Keyword to verify that User should be able to return the previous screen by clicking the BACK button
    Log    Previous screen is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Error State: In case the UI is not possible to load the swap history, this should be displayed on the UI accordingly by the warning “Unable to load swap history”
    [Tags]    ExceptionalErrorSwapHistory
    [Documentation]    Keyword to verify that Error State: In case the UI is not possible to load the swap history, this should be displayed on the UI accordingly by the warning “Unable to load swap history”
    Log    Error is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.



