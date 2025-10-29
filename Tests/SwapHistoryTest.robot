*** Settings ***
#Resource   Resources/keywords/pera_cards_keywords.robot
#Resource   Resources/keywords/onboarding_keywords_android.robot
#Resource    Resources/keywords/account_details_screen_keywords.robot
#Resource   ../Resources/keywords/asset_details_screen_keyword.robot
#Resource   ../Resources/keywords/main_swap_ui_keywords.robot
Resource   ../Resources/keywords/swap_history_keywords.robot


Resource    ../Resources/keywords/common_keyword.robot
Test Setup     Open Test Application
Test Teardown  Close app

*** Test Cases ***
#Swap History
Test User When executing a swap, the correct Swap history should be displayed
    [Tags]    SwapHistory    smoke
    [Documentation]    Test to verify that User When executing a swap, the correct Swap history should be displayed
    User When executing a swap, the correct Swap history should be displayed

Test User should be able to swipe the history to the left to view more results
    [Tags]    SwapHistory    smoke
    [Documentation]    Test to verify that User should be able to swipe the history to the left to view more results
    User should be able to swipe the history to the left to view more results

Test By clicking on any of the swaps from the history, the user should see the swap summary screen of that specific swap
    [Tags]    SwapHistory    smoke
    [Documentation]    Test to verify that By clicking on any of the swaps from the history, the user should see the swap summary screen of that specific swap
    By clicking on any of the swaps from the history, the user should see the swap summary screen of that specific swap
    
Test User When clicking on SEE ALL, a separate screen should pop up, displaying all the swaps in a list. There should be a working link to Pera Explorer for each of these swaps
    [Tags]    SwapHistory    smoke
    [Documentation]    Test to verify that User When clicking on SEE ALL, a separate screen should pop up, displaying all the swaps in a list. There should be a working link to Pera Explorer for each of these swaps
    User When clicking on SEE ALL, a separate screen should pop up, displaying all the swaps in a list. There should be a working link to Pera Explorer for each of these swaps

Test User should be able to return the previous screen by clicking the BACK button
    [Tags]    SwapHistory    smoke
    [Documentation]    Test to verify that User should be able to return the previous screen by clicking the BACK button
    User should be able to return the previous screen by clicking the BACK button
    
Test Error State: In case the UI is not possible to load the swap history, this should be displayed on the UI accordingly by the warning “Unable to load swap history”
    [Tags]    SwapHistory    smoke
    [Documentation]    Test to verify that Error State: In case the UI is not possible to load the swap history, this should be displayed on the UI accordingly by the warning “Unable to load swap history”
    Error State: In case the UI is not possible to load the swap history, this should be displayed on the UI accordingly by the warning “Unable to load swap history”




