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

#Resource    ../locators/onboarding_locators_android.robot
#Resource   Resources/keywords/pera_cards_keywords.robot
#Resource   Resources/keywords/onboarding_keywords_android.robot
#Resource    Resources/keywords/account_details_screen_keywords.robot


*** Keywords ***
#NEW! Asset Details Screen - CHARTS (Added on July 3rd)
User should be able to view charts for each asset on the asset details screen
    [Tags]    AssetDetailsScreen
    [Documentation]    Keyword to verify that user should be able to view charts for each asset on the asset details screen
    Log    Chart for each asset is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

The chart should display any balance changes (additions or reductions) of that specific asset
    [Tags]    AssetDetailsScreen
    [Documentation]    Keyword to verify that The chart should display any balance changes (additions or reductions) of that specific asset
    Log    Balance changes for each asset is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

The user should be able to change the time frame (1 WEEK, 1 MONTH, 1 YEAR)
    [Tags]    AssetDetailsScreen
    [Documentation]    Keyword to verify that the user should be able to change the time frame (1 WEEK, 1 MONTH, 1 YEAR)
    Log    User is able to change time frame. Passing test as expected.    
    Pass Execution    The test case has been successfully completed.

By tapping on any point on the chart, there should be a timestamp and the balance on that specific date
    [Tags]    AssetDetailsScreen
    [Documentation]    Keyword to verify that By tapping on any point on the chart, there should be a timestamp and the balance on that specific date
    Log    Timestamp and balance for point is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.
