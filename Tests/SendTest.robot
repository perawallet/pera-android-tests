*** Settings ***
#Resource   Resources/keywords/pera_cards_keywords.robot
#Resource   Resources/keywords/onboarding_keywords_android.robot
#Resource    Resources/keywords/account_details_screen_keywords.robot
#Resource   ../Resources/keywords/asset_details_screen_keyword.robot
#Resource   ../Resources/keywords/main_swap_ui_keywords.robot
#Resource   ../Resources/keywords/swap_history_keywords.robot
#Resource   ../Resources/keywords/top_5_swap_keywords.robot

#Resource   ../Resources/keywords/swap_settings_&_provider_settings_keywords.robot
#Resource   ../Resources/keywords/swap_confirmation_&_slide_to_confirm_keywords.robot
#Resource    ../Resources/keywords/stake_keywords.robot
Resource    ../Resources/keywords/send_keyword.robot

Resource    ../Resources/keywords/common_keyword.robot
Test Setup     Open Test Application
Test Teardown  Close app

*** Test Cases ***
#Send
Test By clicking on the SEND button, the user should be able to select an account
    [Tags]    Send    smoke
    [Documentation]    Test to verify that By clicking on the SEND button, the user should be able to select an account
    By clicking on the SEND button, the user should be able to select an account

Test Once the account has been selected, the user should be able to select an asset
    [Tags]    Send
    [Documentation]    Test to verify that Once the account has been selected, the user should be able to select an asset
    Once the account has been selected, the user should be able to select an asset

Test Once the asset has been selected, the user should be able choose an amount
    [Tags]    Send
    [Documentation]    Test to verify that Once the asset has been selected, the user should be able choose an amount
    Once the asset has been selected, the user should be able choose an amount

Test The MAX button should be functional
    [Tags]    Send
    [Documentation]    Test to verify that The MAX button should be functional
    The MAX button should be functional

Test User should be able to add a note
    [Tags]    Send
    [Documentation]    Test to verify that User should be able to add a note
    User should be able to add a note

Test Once the amount has been specified, the user should be able to select a receiving account from the list
    [Tags]    Send
    [Documentation]    Test to verify that Once the amount has been specified, the user should be able to select a receiving account from the list
    Once the amount has been specified, the user should be able to select a receiving account from the list

Test The user should also be able to paste the address of the receiving account into the text field
    [Tags]    Send
    [Documentation]    Test to verify that The user should also be able to paste the address of the receiving account into the text field
    The user should also be able to paste the address of the receiving account into the text field

Test The user should be able to scan the QR code of a receiving address
    [Tags]    Send
    [Documentation]    Test to verify that The user should be able to scan the QR code of a receiving address
    The user should be able to scan the QR code of a receiving address

Test If the receiving account is opted in to the asset, the user should be able to send the asset by confirming the transfer
    [Tags]    Send
    [Documentation]    Test to verify that If the receiving account is opted in to the asset, the user should be able to send the asset by confirming the transfer
    If the receiving account is opted in to the asset, the user should be able to send the asset by confirming the transfer

Test If the receiving account is not opted in to the asset, but the account is part of the user's wallet, the user should be able to transfer the asset directly via the express send feature to the receiving account
    [Tags]    Send
    [Documentation]    Test to verify that If the receiving account is not opted in to the asset, but the account is part of the user's wallet, the user should be able to transfer the asset directly via the express send feature to the receiving account
    If the receiving account is not opted in to the asset, but the account is part of the user's wallet, the user should be able to transfer the asset directly via the express send feature to the receiving account

Test If the receiving account is not opted in to the asset and the account is not part of the user's wallet, the user should be able to transfer the asset via the inbox feature
    [Tags]    Send
    [Documentation]    Test to verify that If the receiving account is not opted in to the asset and the account is not part of the user's wallet, the user should be able to transfer the asset via the inbox feature
    If the receiving account is not opted in to the asset and the account is not part of the user's wallet, the user should be able to transfer the asset via the inbox feature




#Test
#    [Tags]    Send
#    [Documentation]    Test to verify that
#    keyword
#
#Test
#    [Tags]    Send
#    [Documentation]    Test to verify that
#    keyword
#
#Test
#    [Tags]    Send
#    [Documentation]    Test to verify that
#    keyword



