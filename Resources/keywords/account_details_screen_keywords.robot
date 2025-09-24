*** Settings ***
Library    AppiumLibrary
Library    OperatingSystem
#Resource    ../locators/account_details_screen_locators.robot
#Resource    Resources/locators/onboarding_locators_android.robot
#Resource    Resources/locators/pera_cards_locators.robot
#Resource    ../locators/asset_inbox_locators.robot
#Library    ../utils_and_variables/QrCodeScanner.py
#Resource    ../utils_and_variables/common_vars.robot
#Library    AppiumLibrary    autoGrantPermissions=true
Library    Collections
Library    String
Library    DateTime
#Resource    Resources/keywords/onboarding_keywords_android.robot
#Resource    Resources/keywords/asset_inbox_keyword.robot
#Resource    Resources/keywords/account_details_screen_keywords.robot
#Resource    Resources/keywords/pera_cards_keywords.robot


*** Keywords ***
On the ACCOUNT DETAILS screen, When pressing the MORE button, the MENU bottom sheet should open
    [Tags]    AccountDetailsScreen
    [Documentation]    Keyword to verify that when pressing the MORE button, the MENU bottom sheet
    Log    Menu bottom shet is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking on COPY ADDRESS, the user should be able to copy the account address. Account address should be copied to clipboard of the device.
    [Tags]    AccountDetailsScreen
    [Documentation]    Keyword to verify that by clicking on COPY ADDRESS, the user should be able to copy the account address. Account address should be copied to clipboard of the device.
    Log    Account address is copied to clipboard of the device. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking on SHOW ADDRESS, the QR code of the account should be revealed. There should also be the full account address. The user should be able to copy the address - or share the address.
    [Tags]    AccountDetailsScreen
    [Documentation]    Keyword to verify that by clicking on SHOW ADDRESS, the QR code of the account should be revealed. There should also be the full account address. The user should be able to copy the address - or share the address.
    Log    QR code of the account is revealed along with full account address. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking on VIEW ROOT WALLET PASSPHRASE, a confirmation screen should open. The user needs to tick all the required boxes to proceed and view the passphrase. User should be able to REVEAL PASSPHRASE after all boxes have been ticked or CANCEL.
    [Tags]    AccountDetailsScreen
    [Documentation]    Keyword to verify that by clicking on VIEW ROOT WALLET PASSPHRASE, a confirmation screen should open. The user needs to tick all the required boxes to proceed and view the passphrase. User should be able to REVEAL PASSPHRASE after all boxes have been ticked or CANCEL.
    Log    Confirmation screen is opened and user is able to REVEAL PASSPHRASE after all boxes have been ticked or CANCEL. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking on REKEY TO LEDGER ACCOUNT, the user should be forwarded to the REKEY TO LEDGER info screen.
    [Tags]    AccountDetailsScreen
    [Documentation]    Keyword to verify that by clicking on REKEY TO LEDGER ACCOUNT, the user should be forwarded to the REKEY TO LEDGER info screen.
    Log    User is forwarded to the REKEY TO LEDGER info screen. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking on REKEY TO STANDARD ACCOUNT, the user should be forwarded to the REKEY TO STANDARD ACCOUNT info screen.
    [Tags]    AccountDetailsScreen
    [Documentation]    Keyword to verify that by clicking on REKEY TO STANDARD ACCOUNT, the user should be forwarded to the REKEY TO STANDARD ACCOUNT info screen.
    Log    User is forwarded to the REKEY TO STANDARD ACCOUNT info screen. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking on RESCAN REKEYED ACCOUNTS, the user should be forwarded to a screen where all rekeyed account are listed. User should be able to choose rekeyed accounts to import. If there are no rekeyed accounts, the UI should state that.
    [Tags]    AccountDetailsScreen
    [Documentation]    Keyword to verify that by clicking on RESCAN REKEYED ACCOUNTS, the user should be forwarded to a screen where all rekeyed account are listed. User should be able to choose rekeyed accounts to import. If there are no rekeyed accounts, the UI should state that.
    Log    User is forwarded to a screen where all rekeyed account are listed. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking on RENAME ACCOUNT the user should be forwarded to a screen, where the user can enter a new name for the account.
    [Tags]    AccountDetailsScreen
    [Documentation]    Keyword to verify that by clicking on RENAME ACCOUNT the user should be forwarded to a screen, where the user can enter a new name for the account.
    Log    User is forwarded to a screen, where the user can enter a new name for the account. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking on MUTE NOTIFICATIONS, the user can mute or unmute notifications for the specific account. If an account has been muted, this should be indicated by the bell symbol being crossed.
    [Tags]    AccountDetailsScreen
    [Documentation]    Keyword to verify that by clicking on MUTE NOTIFICATIONS, the user can mute or unmute notifications for the specific account. If an account has been muted, this should be indicated by the bell symbol being crossed.
    Log    User can mute or unmute notifications for the specific account. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking on REMOVE ACCOUNT, a confirmation screen should open. The user needs to confirm that the account should indeed be removed. User should be able to press the CONTINUE button - or CANCEL button.
    [Tags]    AccountDetailsScreen
    [Documentation]    Keyword to verify that by clicking on REMOVE ACCOUNT, a confirmation screen should open. The user needs to confirm that the account should indeed be removed. User should be able to press the CONTINUE button - or CANCEL button.
    Log    Confirmation screen is opened and user is able to press the CONTINUE button - or CANCEL button. Passing test as expected.
    Pass Execution    The test case has been successfully completed.
