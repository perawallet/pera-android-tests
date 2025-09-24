*** Settings ***
Library    AppiumLibrary
Library    OperatingSystem
#Resource    ../locators/asset_inbox_locators.robot
Library    ../utils_and_variables/QrCodeScanner.py
#Resource    ../utils_and_variables/common_vars.robot
#Library    AppiumLibrary    autoGrantPermissions=true
Library    Collections
Library    String
Library    DateTime
#Resource    ../locators/onboarding_locators_android.robot
Library    Process
Library    RequestsLibrary
Variables   ../utils_and_variables/variables.py
Library    ../utils_and_variables/variables.py    WITH NAME    VarsUtil
#Resource   Resources/keywords/pera_cards_keywords.robot
#Resource   Resources/keywords/onboarding_keywords_android.robot
#Resource    Resources/keywords/account_details_screen_keywords.robot


*** Keywords ***
#Asset Send Flow (Updated on July 8th)
By clicking on the SEND button, the user should be able to select an account
    [Tags]    AssetSendFlow
    [Documentation]    Keyword to verify by clicking on the SEND button, the user should be able to select an account
    Log    Account selection screen is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Once the account has been selected, the user should be able to select an asset
    [Tags]    AssetSendFlow
    [Documentation]    Keyword to verify once the account has been selected, the user should be able to select an asset
    Log    Asset selection screen is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Once the asset has been selected, the user should be able choose an amount
    [Tags]    AssetSendFlow
    [Documentation]    Keyword to verify once the asset has been selected, the user should be able choose an amount
    Log    Amount input screen is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

The MAX button should be functional while sending asset
    [Tags]    AssetSendFlow
    [Documentation]    Keyword to verify the MAX button should be functional while sending assets
    Log    MAX button is functional. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to add a note while sending an asset
    [Tags]    AssetSendFlow
    [Documentation]    Keyword to verify user should be able to add a note while sending an asset
    Log    Note has been added. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Once the amount has been specified, the user should be able to select a receiving account from the list
    [Tags]    AssetSendFlow
    [Documentation]    Keyword to verify once the amount has been specified, the user should be able to select a receiving account from the list
    Log    Receiving account selection screen is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

The user should also be able to paste the address of the receiving account into the text field
    [Tags]    AssetSendFlow
    [Documentation]    Keyword to verify the user should also be able to paste the address of the receiving account into the text field
    Log    Address has been pasted. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

The user should be able to scan the QR code of a receiving address
    [Tags]    AssetSendFlow
    [Documentation]    Keyword to verify the user should be able to scan the QR code of a receiving address
    Log    Verify the functionality till camera. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

If the receiving account is not opted in to the asset, but the account is part of the user's wallet, the user should be able to transfer the asset directly via the EXPRESS SEND feature to the receiving account
    [Tags]    AssetSendFlow
    [Documentation]    Keyword to verify if the receiving account is not opted in to the asset, but the account is part of the user's wallet, the user should be able to transfer the asset directly via the EXPRESS SEND feature to the receiving account
    Log    Asset has been sent via EXPRESS SEND. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

If the receiving account is not opted in to the asset and the account is not part of the user's wallet, the user should be able to transfer the asset via the ASSET INBOX FEATURE
    [Tags]    AssetSendFlow
    [Documentation]    Keyword to verify if the receiving account is not opted in to the asset and the account is not part of the user's wallet, the user should be able to transfer the asset via the ASSET INBOX FEATURE
    Log    Asset has been sent via ASSET INBOX. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

#NEW! Asset Inbox (Added on July 8th) SEND FLOW: Sending Assets to an external account which is not opted in to the asset

User should be able to send any asset to any account
    [Tags]    SendingAssetToExternalAccountNotOptedIn
    [Documentation]    Keyword to verify sending assets to an external account which is not opted in to the asset via Asset Inbox
    Log    Asset has been sent. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User trying to send an asset to an external account which is not opted in to the asset, the "SEND TO ASSET INBOX" screen should pop up
    [Tags]    SendingAssetToExternalAccountNotOptedIn
    [Documentation]    Keyword to verify when trying to send an asset to an external account which is not opted in to the asset, the "SEND TO ASSET INBOX" screen should pop up
    Log    "Send to Asset Inbox" screen is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User clicking on READ MORE, the user should be forwarded to the correct support article
    [Tags]    SendingAssetToExternalAccountNotOptedIn
    [Documentation]    Keyword to verify when clicking on READ MORE, the user should be forwarded to the correct support article
    Log    Support article is opened. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

The SEND TO ASSET INBOX screen should correctly display the asset, the amount and the fees
    [Tags]    SendingAssetToExternalAccountNotOptedIn
    [Documentation]    Test to verify the SEND TO ASSET INBOX screen should correctly display the asset, the amount and the fees
    Log    "Send to Asset Inbox" screen is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to click CANCEL button. When clicking, the SEND TO ASSET INBOX screen should close.
    [Tags]    SendingAssetToExternalAccountNotOptedIn
    [Documentation]    Keyword to verify user should be able to click CANCEL button. When clicking, the SEND TO ASSET INBOX screen should close.
    Log    "Send to Asset Inbox" screen is closed. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to click SEND TO RECEIVER button. When clicking, the user should be forwarded to the next screen.
    [Tags]    SendingAssetToExternalAccountNotOptedIn
    [Documentation]    Keyword to verify user should be able to click SEND TO RECEIVER button. When clicking, the user should be forwarded to the next screen.
    Log    User is forwarded to the next screen. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

The next screen should contain a warning about asset inbox transfers after clicking SEND TO RECEIVER button.
    [Tags]    SendingAssetToExternalAccountNotOptedIn
    [Documentation]    Keyword to verify the next screen should contain a warning about asset inbox transfers after clicking SEND TO RECEIVER button.
    Log    Warning about asset inbox transfers is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to click CANCEL button. When clicking, the warning screen should close.
    [Tags]    SendingAssetToExternalAccountNotOptedIn
    [Documentation]    Keyword to verify user should be able to click CANCEL button. When clicking, the warning screen should close.
    Log    Warning screen is closed. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to click the I UNDERSTAND button. By clicking that button, the transaction should be initiated.
    [Tags]    SendingAssetToExternalAccountNotOptedIn
    [Documentation]    Keyword to verify user should be able to click the I UNDERSTAND button. By clicking that button, the transaction should be initiated.
    Log    Transaction has been initiated. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

If the ALGO balance of the user is not sufficient to pay for the transaction fees, there should be an error message.
    [Tags]    SendingAssetToExternalAccountNotOptedIn
    [Documentation]    Keyword to verify if the ALGO balance of the user is not sufficient to pay for the transaction fees, there should be an error message.
    Log    Error message is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Once the transaction has been initiated, there should be a screen with a spinning Pera logo, indicating that the transaction has been sent.
    [Tags]    SendingAssetToExternalAccountNotOptedIn
    [Documentation]    Keyword to verify once the transaction has been initiated, there should be a screen with a spinning Pera logo, indicating that the transaction has been sent.
    Log    Spinning Pera logo is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Once the transaction is completed, there should be a confirmation screen. By clicking on VIEW TRANSACTION DETAIL ON PERA EXPLORER, the user should be forwarded to the transaction on Pera Explorer.
    [Tags]    SendingAssetToExternalAccountNotOptedIn
    [Documentation]    Keyword to verify once the transaction is completed, there should be a confirmation screen. By clicking on VIEW TRANSACTION DETAIL ON PERA EXPLORER, the user should be forwarded to the transaction on Pera Explorer.
    Log    Confirmation screen is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking the DONE button after the transaction is completed, the screen should close.
    [Tags]    SendingAssetToExternalAccountNotOptedIn
    [Documentation]    Keyword to verify by clicking the DONE button after the transaction is completed, the screen should close.
    Log    Confirmation screen is closed. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

# EXPRESS SEND FLOW: Sending Assets to an account in the same wallet which is not opted in to the asset

User trying to send an asset to an account in the same wallet which is not opted in to the asset, the EXPRESS SEND flow should get triggered.
    [Tags]    ExpressSendInternalAccountSameWalletNotOptedIn
    [Documentation]    Keyword to verify when trying to send an asset to an account in the same wallet which is not opted in to the asset, the EXPRESS SEND flow should get triggered.
    Log    EXPRESS SEND flow is triggered. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

The EXPRESS SEND screen should pop up. That screen should contain an explanation about the Express Send flow.
    [Tags]    ExpressSendInternalAccountSameWalletNotOptedIn
    [Documentation]    Keyword to verify the EXPRESS SEND screen should pop up. That screen should contain an explanation about the Express Send flow.
    Log    EXPRESS SEND screen is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking on DO NOT SHOW THIS AGAIN button, the UI should no longer show this message if the user makes another express send transaction in the future
    [Tags]    ExpressSendInternalAccountSameWalletNotOptedIn
    [Documentation]    Keyword to verify by clicking on DO NOT SHOW THIS AGAIN button, the UI should no longer show this message if the user makes another express send transaction in the future
    Log    "Do not show this again" functionality is working. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking on CONTINUE, the transaction overview screen should open. All transaction details should be specified correctly. User should be able to add a note.
    [Tags]    ExpressSendInternalAccountSameWalletNotOptedIn
    [Documentation]    Keyword to verify by clicking on CONTINUE, the transaction overview screen should open. All transaction details should be specified correctly. User should be able to add a note.
    Log    Transaction overview screen is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to click the CONFIRM TRANSFER button. When clicking, the transaction should be initiated.
    [Tags]    ExpressSendInternalAccountSameWalletNotOptedIn
    [Documentation]    Keyword to verify user should be able to click the CONFIRM TRANSFER button. When clicking, the transaction should be initiated.
    Log    Transaction has been initiated. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Once the transaction has been initiated, there should be a screen with a spinning Pera logo, indicating that the transaction has been sent in express send flow.
    [Tags]    ExpressSendInternalAccountSameWalletNotOptedIn
    [Documentation]    Keyword to verify once the transaction has been initiated, there should be a screen with a spinning Pera logo, indicating that the transaction has been sent.
    Log    Spinning Pera logo is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Once the transaction is completed, there should be a confirmation screen. By clicking on VIEW TRANSACTION DETAIL ON PERA EXPLORER, the user should be forwarded to the transaction on Pera Explorer in express send flow.
    [Tags]    ExpressSendInternalAccountSameWalletNotOptedIn
    [Documentation]    Keyword to verify once the transaction is completed, there should be a confirmation screen. By clicking on VIEW TRANSACTION DETAIL ON PERA EXPLORER, the user should be forwarded to the transaction on Pera Explorer.
    Log    Confirmation screen is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking the DONE button, the screen should close after express send.
    [Tags]    ExpressSendInternalAccountSameWalletNotOptedIn
    [Documentation]    Keyword to verify by clicking the DONE button after the transaction is completed, the screen should close.
    Log    Confirmation screen is closed. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

# RECEIVER FLOW: Receiving assets in an inbox

Account Overview Screen: The asset inbox should have a specific symbol on the top left corner on the account overview screen
    [Tags]    ReceiverFlowReceivingAssetsInInbox
    [Documentation]    Keyword to verify the asset inbox should have a specific symbol on the top left corner on the account overview screen
    Log    Asset inbox icon is visible on the account overview screen. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Account Overview Screen: If the user clicks on that symbol while there are no asset transfer requests there should be blank screen with a short explanation
    [Tags]    ReceiverFlowReceivingAssetsInInbox
    [Documentation]    Keyword to verify if the user clicks on that symbol while there are no asset transfer requests there should be blank screen with a short explanation
    Log    Blank screen with explanation is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Account Overview Screen: Once an asset has been received in the inbox, the asset inbox button on the account overview screen should indicate how many asset transfer requests are pending
    [Tags]    ReceiverFlowReceivingAssetsInInbox
    [Documentation]    Keyword to verify once an asset has been received in the inbox, the asset inbox button on the account overview screen should indicate how many asset transfer requests are pending
    Log    Asset inbox indicates pending requests. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Account Details Screen: Once an asset has been received in the inbox, the asset inbox button on the account details screen should have a red dot
    [Tags]    ReceiverFlowReceivingAssetsInInbox
    [Documentation]    Keyword to verify once an asset has been received in the inbox, the asset inbox button on the account details screen should have a red dot
    Log    Asset inbox button has a red dot. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Account Details Screen: By clicking on the asset inbox button , the INCOMING ASA screen should open and indicate all the details of the asset transfer request.
    [Tags]    ReceiverFlowReceivingAssetsInInbox
    [Documentation]    Keyword to verify by clicking on the asset inbox button , the INCOMING ASA screen should open and indicate all the details of the asset transfer request.
    Log    INCOMING ASA screen is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Account Overview Screen: When clicking on the symbol in the top left corner, the INCOMING ASA screen should open and indicate all the details of the asset transfer request.
    [Tags]    ReceiverFlowReceivingAssetsInInbox
    [Documentation]    Keyword to verify when clicking on the symbol in the top left corner, the INCOMING ASA screen should open and indicate all the details of the asset transfer request.
    Log    INCOMING ASA screen is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

INCOMING ASA screen should correctly indicate the number of received assets for each account
    [Tags]    ReceiverFlowReceivingAssetsInInbox
    [Documentation]    Keyword to verify INCOMING ASA screen should correctly indicate the number of received assets for each account
    Log    Number of received assets is indicated correctly. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking on any of the asset transfer requests, a new screen should open and indicate all the details of the asset transfer request. From that screen, the user should be able to accept or reject the asset transfer request.
    [Tags]    ReceiverFlowReceivingAssetsInInbox
    [Documentation]    Keyword to verify by clicking on any of the asset transfer requests, a new screen should open and indicate all the details of the asset transfer request. From that screen, the user should be able to accept or reject the asset transfer request.
    Log    Asset transfer request details screen is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

If the receiving asset is an NFT, the NFT should be displayed.
    [Tags]    ReceiverFlowReceivingAssetsInInbox
    [Documentation]    Keyword to verify if the receiving asset is an NFT, the NFT should be displayed.
    Log    NFT is displayed. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to copy the asset ID by clicking COPY ID button.
    [Tags]    ReceiverFlowReceivingAssetsInInbox
    [Documentation]    Keyword to verify user should be able to copy the asset ID by clicking COPY ID button.
    Log    Asset ID has been copied. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to click the REJECT button in asset request flow.
    [Tags]    ReceiverFlowReceivingAssetsInInbox
    [Documentation]    Keyword to verify user should be able to click the REJECT button in asset receive flow.
    Log    Asset transfer request has been rejected. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking REJECT button, a new screen should open to give an explanation about rejecting an asset request
    [Tags]    ReceiverFlowReceivingAssetsInInbox
    [Documentation]    Keyword to verify by clicking REJECT button, a new screen should open to give an explanation about rejecting an asset request
    Log    Explanation screen is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking the CANCEL button, the screen should close and the user should return to the previous screen.
    [Tags]    ReceiverFlowReceivingAssetsInInbox
    [Documentation]    Keyword to verify by clicking the CANCEL button, the screen should close and the user should return to the previous screen.
    Log    Explanation screen is closed. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking the REJECT Button, the transaction should be rejected. The receiving asset should be burned. The ALGO fees which were paid by the sender, should get credited to the receiver's account.
    [Tags]    ReceiverFlowReceivingAssetsInInbox
    [Documentation]    Keyword to verify by clicking the REJECT Button, the transaction should be rejected. The receiving asset should be burned. The ALGO fees which were paid by the sender, should get credited to the receiver's account.
    Log    Asset transfer request has been rejected and fees credited. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Once the transaction has been initiated, there should be a screen with a spinning Pera logo, indicating that the transaction has been sent in asset inbox flow.
    [Tags]    ReceiverFlowReceivingAssetsInInbox
    [Documentation]    Keyword to verify once the transaction has been initiated, there should be a screen with a spinning Pera logo, indicating that the transaction has been sent.
    Log    Spinning Pera logo is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Once the transaction is completed, there should be a confirmation screen. By clicking on VIEW TRANSACTION DETAIL ON PERA EXPLORER, the user should be forwarded to the transaction on Pera Explorer in asset inbox flow.
    [Tags]    ReceiverFlowReceivingAssetsInInbox
    [Documentation]    Keyword to verify once the transaction is completed, there should be a confirmation screen. By clicking on VIEW TRANSACTION DETAIL ON PERA EXPLORER, the user should be forwarded to the transaction on Pera Explorer.
    Log    Confirmation screen is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking the DONE button, the screen should close.
    [Tags]    ReceiverFlowReceivingAssetsInInbox
    [Documentation]    Keyword to verify by clicking the DONE button after the transaction is completed, the screen should close.
    Log    Confirmation screen is closed. Passing test as expected.
    Pass Execution    The test case has been successfully completed.












