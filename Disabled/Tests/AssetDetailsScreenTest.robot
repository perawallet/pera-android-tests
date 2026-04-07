*** Settings ***
#Resource   Resources/keywords/pera_cards_keywords.robot
#Resource   Resources/keywords/onboarding_keywords_android.robot
#Resource    Resources/keywords/account_details_screen_keywords.robot
Resource   ../Resources/keywords/asset_details_screen_keyword.robot
Resource    ../Resources/keywords/common_keyword.robot
Test Setup     Open Test Application
Test Teardown  Close app

*** Test Cases ***
#NEW! Asset Details Screen - CHARTS (Added on July 3rd)
Test User should be able to view charts for each asset on the asset details screen
    [Tags]    AssetDetailsScreen    smoke
    [Documentation]    Test to verify that user should be able to view charts for each asset on the asset details screen
    User should be able to view charts for each asset on the asset details screen

Test The chart should display any balance changes (additions or reductions) of that specific asset
    [Tags]    AssetDetailsScreen
    [Documentation]    Test to verify that The chart should display any balance changes (additions or reductions) of that specific asset
    The chart should display any balance changes (additions or reductions) of that specific asset

Test The user should be able to change the time frame (1 WEEK, 1 MONTH, 1 YEAR)
    [Tags]    AssetDetailsScreen
    [Documentation]    Test to verify that the user should be able to change the time frame (1 WEEK, 1 MONTH, 1 YEAR)
    The user should be able to change the time frame (1 WEEK, 1 MONTH, 1 YEAR)
    
Test By tapping on any point on the chart, there should be a timestamp and the balance on that specific date
    [Tags]    AssetDetailsScreen
    [Documentation]    Test to verify that By tapping on any point on the chart, there should be a timestamp and the balance on that specific date
    By tapping on any point on the chart, there should be a timestamp and the balance on that specific date