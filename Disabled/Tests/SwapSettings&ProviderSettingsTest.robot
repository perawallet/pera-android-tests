*** Settings ***
#Resource   Resources/keywords/pera_cards_keywords.robot
#Resource   Resources/keywords/onboarding_keywords_android.robot
#Resource    Resources/keywords/account_details_screen_keywords.robot
#Resource   ../Resources/keywords/asset_details_screen_keyword.robot
#Resource   ../Resources/keywords/main_swap_ui_keywords.robot
#Resource   ../Resources/keywords/swap_history_keywords.robot
#Resource   ../Resources/keywords/top_5_swap_keywords.robot

Resource   ../Resources/keywords/swap_settings_&_provider_settings_keywords.robot

Resource    ../Resources/keywords/common_keyword.robot
Test Setup     Open Test Application
Test Teardown  Close app

*** Test Cases ***
#Swap Setting
Test User should be able to access the swap settings
    [Tags]    SwapSettings    smoke
    [Documentation]    Test to verify that User should be able to access the swap settings
    User should be able to access the swap settings

Test User should be able to set any of the pre-set percentage values (25%/50%/75%/MAX)
    [Tags]    SwapSettings
    [Documentation]    Test to verify that User should be able to set any of the pre-set percentage values (25%/50%/75%/MAX)
    User should be able to set any of the pre-set percentage values (25%/50%/75%/MAX)

Test By clicking the APPLY button the asset value should be populated correctly
    [Tags]    SwapSettings
    [Documentation]    Test to verify that By clicking the APPLY button the asset value should be populated correctly
    By clicking the APPLY button the asset value should be populated correctly

Test User should be able to set a CUSTOM PERCENTAGE
    [Tags]    SwapSettings
    [Documentation]    Test to verify that User should be able to set a CUSTOM PERCENTAGE
    User should be able to set a CUSTOM PERCENTAGE

Test User should be able to set any of the pre-set SLIPPAGE TOLERANCES (0,5%/1%/2%/5%)
    [Tags]    SwapSettings
    [Documentation]    Test to verify that User should be able to set any of the pre-set SLIPPAGE TOLERANCES (0,5%/1%/2%/5%)
    User should be able to set any of the pre-set SLIPPAGE TOLERANCES (0,5%/1%/2%/5%)

Test By clicking the APPLY button the defined slippage tolerance should be applied to the next swap
    [Tags]    SwapSettings
    [Documentation]    Test to verify that By clicking the APPLY button the defined slippage tolerance should be applied to the next swap
    By clicking the APPLY button the defined slippage tolerance should be applied to the next swap

Test User should be able to set a CUSTOM SLIPPAGE
    [Tags]    SwapSettings
    [Documentation]    Test to verify that User should be able to set a CUSTOM SLIPPAGE
    User should be able to set a CUSTOM SLIPPAGE

Test Custom Range should be between 0,01% and 10%
    [Tags]    SwapSettings
    [Documentation]    Test to verify that Custom Range should be between 0,01% and 10%
    Custom Range should be between 0,01% and 10%
    
# Test By clicking the APPLY button the defined slippage tolerance should be applied to the next swap
#     [Tags]    SwapSettings
#     [Documentation]    Test to verify that By clicking the APPLY button the defined slippage tolerance should be applied to the next swap
#     By clicking the APPLY button the defined slippage tolerance should be applied to the next swap

Test Error State: If the Swap fails due to the slippage, there should be a readable error message
    [Tags]    SwapSettings
    [Documentation]    Test to verify Error State: If the Swap fails due to the slippage, there should be a readable error message
    Error State: If the Swap fails due to the slippage, there should be a readable error message

Test By switching to USE LOCAL CURRENCY, the local currency should be applied accordingly on the UI
    [Tags]    SwapSettings
    [Documentation]    Test to verify that By switching to USE LOCAL CURRENCY, the local currency should be applied accordingly on the UI
    By switching to USE LOCAL CURRENCY, the local currency should be applied accordingly on the UI

Test User should be able to revert back from USE LOCAL CURRENCY at any time
    [Tags]    SwapSettings
    [Documentation]    Test to verify that User should be able to revert back from USE LOCAL CURRENCY at any time
    User should be able to revert back from USE LOCAL CURRENCY at any time

#Provider Settings
Test By clicking on the conversion rate of the current provider, the CHANGE PROVIDER settings should open
    [Tags]    ProviderSettings
    [Documentation]    Test to verify that By clicking on the conversion rate of the current provider, the CHANGE PROVIDER settings should open
    By clicking on the conversion rate of the current provider, the CHANGE PROVIDER settings should open

Test By default, it should be set to AUTO, giving the user the best available price
    [Tags]    ProviderSettings
    [Documentation]    Test to verify that By default, it should be set to AUTO, giving the user the best available price
    By default, it should be set to AUTO, giving the user the best available price

Test Check if the AUTO setting does indeed give the best available price
    [Tags]    ProviderSettings
    [Documentation]    Test to verify that Check if the AUTO setting does indeed give the best available price
    Check if the AUTO setting does indeed give the best available price

Test The price of each provider should be listed
    [Tags]    ProviderSettings
    [Documentation]    Test to verify that The price of each provider should be listed
    The price of each provider should be listed

Test User should be able select the provider manually by clicking APPLY
    [Tags]    ProviderSettings
    [Documentation]    Test to verify that User should be able select the provider manually by clicking APPLY
    User should be able select the provider manually by clicking APPLY

Test Close the Swap UI, reopen it and make sure that the UI remembers the previously selected provider
    [Tags]    ProviderSettings
    [Documentation]    Test to verify that Close the Swap UI, reopen it and make sure that the UI remembers the previously selected provider
    Close the Swap UI, reopen it and make sure that the UI remembers the previously selected provider

Test Select a provider, execute the swap and make sure that the swap executes correctly according to the initial quote
    [Tags]    ProviderSettings
    [Documentation]    Test to verify that Select a provider, execute the swap and make sure that the swap executes correctly according to the initial quote
    Select a provider, execute the swap and make sure that the swap executes correctly according to the initial quote

Test User should be able to close the provider settings by clicking the X button
    [Tags]    ProviderSettings
    [Documentation]    Test to verify that User should be able to close the provider settings by clicking the X button
    User should be able to close the provider settings by clicking the X button