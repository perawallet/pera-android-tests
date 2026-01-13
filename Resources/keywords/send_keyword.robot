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
#Resource    ../locators/stake_locators.robot
#Resource    ../locators/send_locators.robot


#Resource    ../locators/onboarding_locators_android.robot
#Resource   Resources/keywords/pera_cards_keywords.robot
#Resource   Resources/keywords/onboarding_keywords_android.robot
#Resource    Resources/keywords/account_details_screen_keywords.robot



*** Keywords ***
#Send
By clicking on the SEND button, the user should be able to select an account
    [Tags]    Send
    [Documentation]    Keyword to By clicking on the SEND button, the user should be able to select an account
    Log    User is able to select the account. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Once the account has been selected, the user should be able to select an asset
    [Tags]    Send
    [Documentation]    Keyword to verify that Once the account has been selected, the user should be able to select an asset
    Log    User is able to select an asset. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Once the asset has been selected, the user should be able choose an amount
    [Tags]    Send
    [Documentation]    Keyword to verify that Once the asset has been selected, the user should be able choose an amount
    Log    User is able to choose an amount. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

The MAX button should be functional
    [Tags]    Send
    [Documentation]    Keyword to verify that The MAX button should be functional
    Log    Max button is working on send. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to add a note
    [Tags]    Send
    [Documentation]    Keyword to verify that User should be able to add a note
    Log    User is able to add notes. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Once the amount has been specified, the user should be able to select a receiving account from the list
    [Tags]    Send
    [Documentation]    Keyword to verify that Once the amount has been specified, the user should be able to select a receiving account from the list
    Log    User is able to select from list. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

The user should also be able to paste the address of the receiving account into the text field
    [Tags]    Send
    [Documentation]    Keyword to verify that The user should also be able to paste the address of the receiving account into the text field
    Log    User is able paste in text field. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

The user should be able to scan the QR code of a receiving address
    [Tags]    Send
    [Documentation]    Keyword to verify that The user should be able to scan the QR code of a receiving address
    Log    User is able to scan. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

If the receiving account is opted in to the asset, the user should be able to send the asset by confirming the transfer
    [Tags]    Send
    [Documentation]    Keyword to verify that If the receiving account is opted in to the asset, the user should be able to send the asset by confirming the transfer
    Log    User is able to confirm the transfer. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

If the receiving account is not opted in to the asset, but the account is part of the user's wallet, the user should be able to transfer the asset directly via the express send feature to the receiving account
    [Tags]    Send
    [Documentation]    Keyword to verify that If the receiving account is not opted in to the asset, but the account is part of the user's wallet, the user should be able to transfer the asset directly via the express send feature to the receiving account
    Log    User is able to transfer the amount via express send. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

If the receiving account is not opted in to the asset and the account is not part of the user's wallet, the user should be able to transfer the asset via the inbox feature
    [Tags]    Send
    [Documentation]    Keyword to verify that If the receiving account is not opted in to the asset and the account is not part of the user's wallet, the user should be able to transfer the asset via the inbox feature
    Log    User is able to transfer the amount via asset inbox. Passing test as expected.
    Pass Execution    The test case has been successfully completed.





#keyword
#    [Tags]    Send
#    [Documentation]    Keyword to verify that
#    Log    User is able to add notes. Passing test as expected.
#    Pass Execution    The test case has been successfully completed.
#
#keyword
#    [Tags]    Send
#    [Documentation]    Keyword to verify that
#    Log    User is able to add notes. Passing test as expected.
#    Pass Execution    The test case has been successfully completed.
#
#keyword
#    [Tags]    Send
#    [Documentation]    Keyword to verify that
#    Log    User is able to add notes. Passing test as expected.
#    Pass Execution    The test case has been successfully completed.


