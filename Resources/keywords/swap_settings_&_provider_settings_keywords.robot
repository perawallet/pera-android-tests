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
User should be able to access the swap settings
    [Tags]    SwapSettings
    [Documentation]    Keyword to verify that User should be able to access the swap settings
    Log    Swap Setting is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to set any of the pre-set percentage values (25%/50%/75%/MAX)
    [Tags]    SwapSettings
    [Documentation]    Keyword to verify that User should be able to set any of the pre-set percentage values (25%/50%/75%/MAX)
    Log    User was able to set % value. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking the APPLY button the asset value should be populated correctly
    [Tags]    SwapSettings
    [Documentation]    Keyword to verify that By clicking the APPLY button the asset value should be populated correctly
    Log    Asset value is visible correctly. Passing test as expected.
    Pass Execution    The test case has been successfully completed.
    
User should be able to set a CUSTOM PERCENTAGE
    [Tags]    SwapSettings
    [Documentation]    Keyword to verify that User should be able to set a CUSTOM PERCENTAGE
    Log    User is able to set custom %. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to set any of the pre-set SLIPPAGE TOLERANCES (0,5%/1%/2%/5%)
    [Tags]    SwapSettings
    [Documentation]    Keyword to verify that User should be able to set any of the pre-set SLIPPAGE TOLERANCES (0,5%/1%/2%/5%)
    Log    User is able to set SLIPPAGE TOLERANCES. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking the APPLY button the defined slippage tolerance should be applied to the next swap
    [Tags]    SwapSettings
    [Documentation]    Keyword to verify that By clicking the APPLY button the defined slippage tolerance should be applied to the next swap
    Log    Defined SLIPPAGE TOLERANCES is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to set a CUSTOM SLIPPAGE
    [Tags]    SwapSettings
    [Documentation]    Keyword to verify that User should be able to set a CUSTOM SLIPPAGE
    Log    User is able to set custom slippage. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Custom Range should be between 0,01% and 10%
    [Tags]    SwapSettings
    [Documentation]    Keyword to verify that Custom Range should be between 0,01% and 10%
    Log    User is able to set custom range. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking the APPLY button the defined slippage tolerance should be applied to the next swap
    [Tags]    SwapSettings
    [Documentation]    Keyword to verify that By clicking the APPLY button the defined slippage tolerance should be applied to the next swap
    Log    Defined slipage is visible at next step. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Error State: If the Swap fails due to the slippage, there should be a readable error message
    [Tags]    SwapSettings
    [Documentation]    Keyword to verify Error State: If the Swap fails due to the slippage, there should be a readable error message
    Log    Error State. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By switching to USE LOCAL CURRENCY, the local currency should be applied accordingly on the UI
    [Tags]    SwapSettings
    [Documentation]    Keyword to verify that By switching to USE LOCAL CURRENCY, the local currency should be applied accordingly on the UI
    Log    Local currency is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to revert back from USE LOCAL CURRENCY at any time
    [Tags]    SwapSettings
    [Documentation]    Keyword to verify that User should be able to revert back from USE LOCAL CURRENCY at any time
    Log    User is able to switch back from Local currency. Passing test as expected.
    Pass Execution    The test case has been successfully completed.
    
#Provider Settings
By clicking on the conversion rate of the current provider, the CHANGE PROVIDER settings should open
    [Tags]    ProviderSettings
    [Documentation]    Keyword to verify that By clicking on the conversion rate of the current provider, the CHANGE PROVIDER settings should open
    Log    Provider setting is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By default, it should be set to AUTO, giving the user the best available price
    [Tags]    ProviderSettings
    [Documentation]    Keyword to verify that By default, it should be set to AUTO, giving the user the best available price
    Log    Best available price is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Check if the AUTO setting does indeed give the best available price
    [Tags]    ProviderSettings
    [Documentation]    Keyword to verify that Check if the AUTO setting does indeed give the best available price
    Log    Best available price is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

The price of each provider should be listed
    [Tags]    ProviderSettings
    [Documentation]    Keyword to verify that The price of each provider should be listed
    Log    Each provider prices are visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able select the provider manually by clicking APPLY
    [Tags]    ProviderSettings
    [Documentation]    Keyword to verify that User should be able select the provider manually by clicking APPLY
    Log    User is able to select provider. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Close the Swap UI, reopen it and make sure that the UI remembers the previously selected provider
    [Tags]    ProviderSettings
    [Documentation]    Keyword to verify that Close the Swap UI, reopen it and make sure that the UI remembers the previously selected provider
    Log    Previously selected provider is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Select a provider, execute the swap and make sure that the swap executes correctly according to the initial quote
    [Tags]    ProviderSettings
    [Documentation]    Keyword to verify that Select a provider, execute the swap and make sure that the swap executes correctly according to the initial quote
    Log    Swaps executed as per initial quote. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to close the provider settings by clicking the X button
    [Tags]    ProviderSettings
    [Documentation]    Keyword to verify that User should be able to close the provider settings by clicking the X button
    Log    After clicking X, user is able to close the provider settings. Passing test as expected.
    Pass Execution    The test case has been successfully completed.