*** Settings ***
Resource    ../Resources/keywords/common_keyword.robot
#Resource    Resources/keywords/account_details_screen_keywords.robot
#Resource    Resources/keywords/onboarding_keywords_android.robot
#Resource    Resources/keywords/asset_inbox_keyword.robot
Resource    ../Resources/keywords/pera_cards_keywords.robot
Test Setup     Open Test Application
Test Teardown  Close app


*** Test Cases ***
# Card Creation flow
Test By clicking on Cards from menu section or from card's Advertisement from the home screen, the user should be forwarded to the cards section
    [Tags]    CardCreation
    [Documentation]    Test case to verify By clicking on Cards from menu section or from card's Advertisement from the home screen, the user should be forwarded to the cards section
    By clicking on Cards from menu section or from card's Advertisement from the home screen, the user should be forwarded to the cards section

Test Cards section should open as a web view
    [Tags]    CardCreation
    [Documentation]    Test case to verify Cards section should open as a web view
    Cards section should open as a web view

Test If user does not have a card card account yet, the user should be prompted to select the country of origin
    [Tags]    CardCreation
    [Documentation]    Test case to verify If user does not have a card card account yet, the user should be prompted to select the country of origin
    If user does not have a card card account yet, the user should be prompted to select the country of origin

Test User should be able to choose an account from the account list
    [Tags]    CardCreation
    [Documentation]    Test case to verify User should be able to choose an account from the account list
    User should be able to choose an account from the account list

Test User should be able to sign an arbitrary data transaction to verify the connection of the card account
    [Tags]    CardCreation
    [Documentation]    Test case to verify User should be able to sign an arbitrary data transaction to verify the connection of the card account
    User should be able to sign an arbitrary data transaction to verify the connection of the card account

Test User should be able to sign transactions to create the Pera Card
    [Tags]    CardCreation
    [Documentation]    Test case to verify User should be able to sign transactions to create the Pera Card
    User should be able to sign transactions to create the Pera Card

Test User should be able to sign transaction to finalize the creation of the Pera Card
    [Tags]    CardCreation
    [Documentation]    Test case to verify User should be able to sign transaction to finalize the creation of the Pera Card
    User should be able to sign transaction to finalize the creation of the Pera Card

Test User should be able to activate the account by following the KYC process
    [Tags]    CardCreation
    [Documentation]    Test case to verify User should be able to activate the account by following the KYC process
    User should be able to activate the account by following the KYC process

Test The KYC process should open in a browser
    [Tags]    CardCreation
    [Documentation]    Test case to verify The KYC process should open in a browser
    The KYC process should open in a browser

Test Once the KYC process has been passed successfully, the card status should update accordingly
    [Tags]    CardCreation
    [Documentation]    Test case to verify Once the KYC process has been passed successfully, the card status should update accordingly
    Once the KYC process has been passed successfully, the card status should update accordingly

# Card Account Overview

Test User should be able to select any account connected to a Pera card on the overview screen
    [Tags]    CardAccountOverview
    [Documentation]    Test case to verify User should be able to select any account connected to a Pera card on the overview screen
    User should be able to select any account connected to a Pera card on the overview screen

Test When selecting any account, the user should be able to sign an arbitrary data transaction to login to the account
    [Tags]    CardAccountOverview
    [Documentation]    Test case to verify When selecting any account, the user should be able to sign an arbitrary data transaction to login to the account
    User selecting any account, the user should be able to sign an arbitrary data transaction to login to the account

Test User should be able to deposit USDC to the card
    [Tags]    CardAccountOverview
    [Documentation]    Test case to verify User should be able to deposit USDC to the card
    User should be able to deposit USDC to the card

Test User should be able to withdraw USDC from the card
    [Tags]    CardAccountOverview
    [Documentation]    Test case to verify User should be able to withdraw USDC from the card
    User should be able to withdraw USDC from the card

Test User should be able to create a new card by clicking the PLUS symbol
    [Tags]    CardAccountOverview
    [Documentation]    Test case to verify User should be able to create a new card by clicking the PLUS symbol
    User should be able to create a new card by clicking the PLUS symbol

Test User should be able to view the card details by tapping on the card
    [Tags]    CardAccountOverview
    [Documentation]    Test case to verify User should be able to view the card details by tapping on the card
    User should be able to view the card details by tapping on the card

Test User should be able to reveal the card details
    [Tags]    CardAccountOverview
    [Documentation]    Test case to verify User should be able to reveal the card details
    User should be able to reveal the card details

Test User should be able to view the instructions to add the card to Apple Pay / Google Pay
    [Tags]    CardAccountOverview
    [Documentation]    Test case to verify User should be able to view the instructions to add the card to Apple Pay / Google Pay
    User should be able to view the instructions to add the card to Apple Pay / Google Pay

Test User should be able to set a PIN
    [Tags]    CardAccountOverview
    [Documentation]    Test case to verify User should be able to set a PIN
    User should be able to set a PIN

Test User should be able to report a lost or stolen card
    [Tags]    CardAccountOverview
    [Documentation]    Test case to verify User should be able to report a lost or stolen card
    User should be able to report a lost or stolen card

Test User should be able to report suspicious activity
    [Tags]    CardAccountOverview
    [Documentation]    Test case to verify User should be able to report suspicious activity
    User should be able to report suspicious activity

Test User should be able to cancel the card
    [Tags]    CardAccountOverview
    [Documentation]    Test case to verify User should be able to cancel the card
    User should be able to cancel the card

Test User should be able to see all card transactions
    [Tags]    CardAccountOverview
    [Documentation]    Test case to verify User should be able to see all card transactions
    User should be able to see all card transactions

Test By clicking on any card transaction the specific transaction details should be displayed
    [Tags]    CardAccountOverview
    [Documentation]    Test case to verify By clicking on any card transaction the specific transaction details should be displayed
    By clicking on any card transaction the specific transaction details should be displayed

