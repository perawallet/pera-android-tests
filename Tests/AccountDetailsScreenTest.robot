*** Settings ***
Resource    ../Resources/keywords/account_details_screen_keywords.robot
#Resource    Resources/keywords/onboarding_keywords_android.robot
#Resource    Resources/keywords/asset_inbox_keyword.robot
#Resource   Resources/keywords/pera_cards_keywords.robot
Resource    ../Resources/keywords/common_keyword.robot
Test Setup     Open Test Application
Test Teardown  Close app

*** Test Cases ***
Test When pressing the MORE button, the MENU bottom sheet should open on the ACCOUNT DETAILS screen
    [Tags]    AccountDetailsScreen
    [Documentation]    Test case to verify that when pressing the MORE button, the MENU bottom sheet should open on the ACCOUNT DETAILS screen
    On the ACCOUNT DETAILS screen, When pressing the MORE button, the MENU bottom sheet should open


Test By clicking on COPY ADDRESS, the user should be able to copy the account address. Account address should be copied to clipboard of the device.
    [Tags]    AccountDetailsScreen
    [Documentation]    Test case to verify that by clicking on COPY ADDRESS, the user should be able to copy the account address. Account address should be copied to clipboard of the device.
    By clicking on COPY ADDRESS, the user should be able to copy the account address. Account address should be copied to clipboard of the device.

Test By clicking on SHOW ADDRESS, the QR code of the account should be revealed. There should also be the full account address. The user should be able to copy the address - or share the address.
    [Tags]    AccountDetailsScreen
    [Documentation]    Test case to verify that by clicking on SHOW ADDRESS, the QR code of the account should be revealed. There should also be the full account address. The user should be able to copy the address - or share the address.
    By clicking on SHOW ADDRESS, the QR code of the account should be revealed. There should also be the full account address. The user should be able to copy the address - or share the address.

Test By clicking on VIEW ROOT WALLET PASSPHRASE, a confirmation screen should open. The user needs to tick all the required boxes to proceed and view the passphrase. User should be able to REVEAL PASSPHRASE after all boxes have been ticked or CANCEL.
    [Tags]    AccountDetailsScreen
    [Documentation]    Test case to verify that by clicking on VIEW ROOT WALLET PASSPHRASE, a confirmation screen should open. The user needs to tick all the required boxes to proceed and view the passphrase. User should be able to REVEAL PASSPHRASE after all boxes have been ticked or CANCEL.
    By clicking on VIEW ROOT WALLET PASSPHRASE, a confirmation screen should open. The user needs to tick all the required boxes to proceed and view the passphrase. User should be able to REVEAL PASSPHRASE after all boxes have been ticked or CANCEL.

Test By clicking on REKEY TO LEDGER ACCOUNT, the user should be forwarded to the REKEY TO LEDGER info screen.
    [Tags]    AccountDetailsScreen
    [Documentation]    Test case to verify that by clicking on REKEY TO LEDGER ACCOUNT, the user should be forwarded to the REKEY TO LEDGER info screen.
    By clicking on REKEY TO LEDGER ACCOUNT, the user should be forwarded to the REKEY TO LEDGER info screen.

Test By clicking on REKEY TO STANDARD ACCOUNT, the user should be forwarded to the REKEY TO STANDARD ACCOUNT info screen.
    [Tags]    AccountDetailsScreen
    [Documentation]    Test case to verify that by clicking on REKEY TO STANDARD ACCOUNT, the user should be forwarded to the REKEY TO STANDARD ACCOUNT info screen.
    By clicking on REKEY TO STANDARD ACCOUNT, the user should be forwarded to the REKEY TO STANDARD ACCOUNT info screen.

Test By clicking on RESCAN REKEYED ACCOUNTS, the user should be forwarded to a screen where all rekeyed account are listed. User should be able to choose rekeyed accounts to import. If there are no rekeyed accounts, the UI should state that.
    [Tags]    AccountDetailsScreen
    [Documentation]    Test case to verify that by clicking on RESCAN REKEYED ACCOUNTS, the user should be forwarded to a screen where all rekeyed account are listed. User should be able to choose rekeyed accounts to import. If there are no rekeyed accounts, the UI should state that.
    By clicking on RESCAN REKEYED ACCOUNTS, the user should be forwarded to a screen where all rekeyed account are listed. User should be able to choose rekeyed accounts to import. If there are no rekeyed accounts, the UI should state that.

Test By clicking on RENAME ACCOUNT the user should be forwarded to a screen, where the user can enter a new name for the account.
    [Tags]    AccountDetailsScreen
    [Documentation]    Test case to verify that by clicking on RENAME ACCOUNT the user should be forwarded to a screen, where the user can enter a new name for the account.
    By clicking on RENAME ACCOUNT the user should be forwarded to a screen, where the user can enter a new name for the account.

Test By clicking on MUTE NOTIFICATIONS, the user can mute or unmute notifications for the specific account. If an account has been muted, this should be indicated by the bell symbol being crossed.
    [Tags]    AccountDetailsScreen
    [Documentation]    Test case to verify that by clicking on MUTE NOTIFICATIONS, the user can mute or unmute notifications for the specific account. If an account has been muted, this should be indicated by the bell symbol being crossed.
    By clicking on MUTE NOTIFICATIONS, the user can mute or unmute notifications for the specific account. If an account has been muted, this should be indicated by the bell symbol being crossed.

Test By clicking on REMOVE ACCOUNT, a confirmation screen should open. The user needs to confirm that the account should indeed be removed. User should be able to press the CONTINUE button - or CANCEL button.
    [Tags]    AccountDetailsScreen
    [Documentation]    Test case to verify that by clicking on REMOVE ACCOUNT, a confirmation screen should open. The user needs to confirm that the account should indeed be removed. User should be able to press the CONTINUE button - or CANCEL button.
    By clicking on REMOVE ACCOUNT, a confirmation screen should open. The user needs to confirm that the account should indeed be removed. User should be able to press the CONTINUE button - or CANCEL button.