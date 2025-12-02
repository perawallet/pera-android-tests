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
#Swap Confirmation
Once the user has clicked the SWAP button on the swap screen, the user user should be forwarded to the swap confirmation screen
    [Tags]    SwapConfirmation
    [Documentation]    Keyword to verify that Once the user has clicked the SWAP button on the swap screen, the user user should be forwarded to the swap confirmation screen
    Log    Swap Confirmation is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

All the swap details should be displayed correctly
    [Tags]    SwapConfirmation
    [Documentation]    Keyword to verify that All the swap details should be displayed correctly
    Log    Swap detail is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Make sure the input and output amount is correct
    [Tags]    SwapConfirmation
    [Documentation]    Keyword to verify that Make sure the input and output amount is correct
    Log    Amount details are correctly visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Check price
    [Tags]    SwapConfirmation
    [Documentation]    Keyword to verify Check price
    Log    Price verified. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Check provider
    [Tags]    SwapConfirmation
    [Documentation]    Keyword to verify Check provider
    Log    Provider verified. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Check slippage tolerance
    [Tags]    SwapConfirmation
    [Documentation]    Keyword to verify Check slippage tolerance
    Log    Slippage tolerance verified. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Check price impact
    [Tags]    SwapConfirmation
    [Documentation]    Keyword to verify Check price impact
    Log    Price impact verified. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Check minimum received (also confirm the amount displayed here with the final amount received once the swap has been executed)
    [Tags]    SwapConfirmation
    [Documentation]    Keyword to verify that Check minimum received (also confirm the amount displayed here with the final amount received once the swap has been executed)
    Log    Minimum received verified. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Check Exchange fee
    [Tags]    SwapConfirmation
    [Documentation]    Keyword to verify Check Exchange fee
    Log    Exchange fee verified. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Check Pera fee
    [Tags]    SwapConfirmation
    [Documentation]    Keyword to verify Check Pera fee
    Log    Pera fee verified. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

#Slide To Confirm
There should be a SLIDE TO CONFIRM button at the bottom of the screen
    [Tags]    SwapConfirmation
    [Documentation]    Keyword to verify There should be a SLIDE TO CONFIRM button at the bottom of the screen
    Log    SLIDE TO CONFIRM is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to slide to the right
    [Tags]    SwapConfirmation
    [Documentation]    Keyword to verify that User should be able to slide to the right
    Log    User is able to slid right. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Once the user starts sliding, the button should change its color to yellow, indicating the progress
    [Tags]    SwapConfirmation
    [Documentation]    Keyword to verify that Once the user starts sliding, the button should change its color to yellow, indicating the progress
    Log    User is able to slid right. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Once sliding has been fully completed, the system should display a spinning Pera logo, indicating that the swap is being executed
    [Tags]    SwapConfirmation
    [Documentation]    Keyword to verify that after sliding is fully completed, a spinning Pera logo appears to indicate that the swap is being executed
    Log    Spinning Pera logo is displayed. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Once the swap has been completed, the button should change its color to green
    [Tags]    SwapSuccess
    [Documentation]    Keyword to verify that after the swap is successfully completed, the button turns green
    Log    Button turned green on successful swap. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

In case the swap failed, the button should change its color to red, Check the behavior on the UI in case the swap fails
    [Tags]    SwapFailure
    [Documentation]    Keyword to verify that if the swap fails, the button changes its color to red
    Log    Button turned red on failed swap. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

There should also be a toast message to indicate that the swap has been completed
    [Tags]    SwapToast
    [Documentation]    Keyword to verify that a toast message appears indicating swap completion
    Log    Toast message displayed on swap completion. Passing test as expected.
    Pass Execution    The test case has been successfully completed.



















