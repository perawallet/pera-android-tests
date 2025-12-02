*** Settings ***
#Resource   Resources/keywords/pera_cards_keywords.robot
#Resource   Resources/keywords/onboarding_keywords_android.robot
#Resource    Resources/keywords/account_details_screen_keywords.robot
#Resource   ../Resources/keywords/asset_details_screen_keyword.robot
#Resource   ../Resources/keywords/main_swap_ui_keywords.robot
#Resource   ../Resources/keywords/swap_history_keywords.robot
#Resource   ../Resources/keywords/top_5_swap_keywords.robot

#Resource   ../Resources/keywords/swap_settings_&_provider_settings_keywords.robot
Resource   ../Resources/keywords/swap_confirmation_&_slide_to_confirm_keywords.robot

Resource    ../Resources/keywords/common_keyword.robot
Test Setup     Open Test Application
Test Teardown  Close app

*** Test Cases ***
#Swap Confirmation
Test Once the user has clicked the SWAP button on the swap screen, the user user should be forwarded to the swap confirmation screen
    [Tags]    SwapConfirmation    smoke
    [Documentation]    Test to verify that Once the user has clicked the SWAP button on the swap screen, the user user should be forwarded to the swap confirmation screen
    Once the user has clicked the SWAP button on the swap screen, the user user should be forwarded to the swap confirmation screen

Test All the swap details should be displayed correctly
    [Tags]    SwapConfirmation
    [Documentation]    Test to verify that All the swap details should be displayed correctly
    All the swap details should be displayed correctly
    
Test Make sure the input and output amount is correct
    [Tags]    SwapConfirmation
    [Documentation]    Test to verify that Make sure the input and output amount is correct
    Make sure the input and output amount is correct

Test Check price
    [Tags]    SwapConfirmation
    [Documentation]    Test to verify Check price
    Check price
    
Test Check provider
    [Tags]    SwapConfirmation
    [Documentation]    Test to verify Check provider
    Check provider
    
Test Check slippage tolerance
    [Tags]    SwapConfirmation
    [Documentation]    Test to verify Check slippage tolerance
    Check slippage tolerance

Test Check price impact
    [Tags]    SwapConfirmation
    [Documentation]    Test to verify Check price impact
    Check price impact

Test Check minimum received (also confirm the amount displayed here with the final amount received once the swap has been executed)
    [Tags]    SwapConfirmation
    [Documentation]    Test to verify that Check minimum received (also confirm the amount displayed here with the final amount received once the swap has been executed)
    Check minimum received (also confirm the amount displayed here with the final amount received once the swap has been executed)
    
Test Check Exchange fee
    [Tags]    SwapConfirmation
    [Documentation]    Test to verify Check Exchange fee
    Check Exchange fee
    
Test Check Pera fee
    [Tags]    SwapConfirmation
    [Documentation]    Test to verify Check Pera fee
    Check Pera fee
    
#Slide To Confirm
Test There should be a SLIDE TO CONFIRM button at the bottom of the screen
    [Tags]    SlideToConfirm
    [Documentation]    Test to verify that There should be a SLIDE TO CONFIRM button at the bottom of the screen
    There should be a SLIDE TO CONFIRM button at the bottom of the screen

Test User should be able to slide to the right
    [Tags]    SlideToConfirm
    [Documentation]    Test to verify that User should be able to slide to the right
    User should be able to slide to the right
    
Test Once the user starts sliding, the button should change its color to yellow, indicating the progress
    [Tags]    SlideToConfirm
    [Documentation]    Test to verify that Once the user starts sliding, the button should change its color to yellow, indicating the progress
    Once the user starts sliding, the button should change its color to yellow, indicating the progress

Test Once sliding has been fully completed, the system should display a spinning Pera logo, indicating that the swap is being executed
    [Tags]    SwapExecution
    [Documentation]    Test to verify that once sliding has been fully completed, a spinning Pera logo appears to indicate that the swap is being executed
    Once sliding has been fully completed, the system should display a spinning Pera logo, indicating that the swap is being executed

Test Once the swap has been completed, the button should change its color to green
    [Tags]    SwapSuccess
    [Documentation]    Test to verify that once the swap has been completed, the button changes its color to green
    Once the swap has been completed, the button should change its color to green

Test In case the swap failed, the button should change its color to red, Check the behavior on the UI in case the swap fails
    [Tags]    SwapFailure
    [Documentation]    Test to verify that in case the swap fails, the button changes its color to red
    In case the swap failed, the button should change its color to red, Check the behavior on the UI in case the swap fails

Test There should also be a toast message to indicate that the swap has been completed
    [Tags]    SwapToast
    [Documentation]    Test to verify that a toast message appears to indicate that the swap has been completed
    There should also be a toast message to indicate that the swap has been completed







    







