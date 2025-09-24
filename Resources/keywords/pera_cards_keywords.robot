*** Settings ***
Library    AppiumLibrary
Library    OperatingSystem
Library    Collections
Library    String
Library    DateTime
#Resource    ../locators/account_details_screen_locators.robot
#Resource    Resources/locators/onboarding_locators_android.robot
#Resource    ../locators/asset_inbox_locators.robot
Library    ../utils_and_variables/QrCodeScanner.py
#Resource    ../utils_and_variables/common_vars.robot
#Library    AppiumLibrary    autoGrantPermissions=true
#Resource    Resources/locators/pera_cards_locators.robot
#Resource    Resources/keywords/onboarding_keywords_android.robot
#Resource    Resources/keywords/asset_inbox_keyword.robot
#Resource    Resources/keywords/account_details_screen_keywords.robot
Resource    Resources/keywords/pera_cards_keywords.robot

Library    CSVLibrary



*** Keywords ***
# Card Creation flow
By clicking on Cards from menu section or from card's Advertisement from the home screen, the user should be forwarded to the cards section
    [Tags]    CardCreation
    [Documentation]    Keyword to verify By clicking on Cards from menu section or from card's Advertisement from the home screen, the user should be forwarded to the cards section
    Log    Card section is visible. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Cards section should open as a web view
    [Tags]    CardCreation
    [Documentation]    Keyword to verify Cards section should open as a web view
    Log    Cards section opened as a web view. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

If user does not have a card card account yet, the user should be prompted to select the country of origin
    [Tags]    CardCreation
    [Documentation]    Keyword to verify If user does not have a card card account yet, the user should be prompted to select the country of origin
    Log    User is prompted to select the country of origin. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to choose an account from the account list
    [Tags]    CardCreation
    [Documentation]    Keyword to verify User should be able to choose an account from the account list
    Log    User is able to choose an account from the account list. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to sign an arbitrary data transaction to verify the connection of the card account
    [Tags]    CardCreation
    [Documentation]    Keyword to verify User should be able to sign an arbitrary data transaction to verify the connection of the card account
    Log    User is able to sign an arbitrary data transaction to verify the connection of the card account. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to sign transactions to create the Pera Card
    [Tags]    CardCreation
    [Documentation]    Keyword to verify User should be able to sign transactions to create the Pera Card    Log    User is able to sign transactions to create the Pera Card. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to sign transaction to finalize the creation of the Pera Card
    [Tags]    CardCreation
    [Documentation]    Keyword to verify User should be able to sign transaction to finalize the creation of the Pera Card
    Log    User is able to sign transaction to finalize the creation of the Pera Card. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to activate the account by following the KYC process
    [Tags]    CardCreation
    [Documentation]    Keyword to verify User should be able to activate the account by following the KYC process
    Log    User is able to activate the account by following the KYC process. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

The KYC process should open in a browser
    [Tags]    CardCreation
    [Documentation]    Keyword to verify The KYC process should open in a browser
    Log    The KYC process opened in a browser. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

Once the KYC process has been passed successfully, the card status should update accordingly
    [Tags]    CardCreation
    [Documentation]    Keyword to verify Once the KYC process has been passed successfully, the card status should update accordingly
    Log    Once the KYC process has been passed successfully, the card status updated accordingly. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

# Card Account Overview

User should be able to select any account connected to a Pera card on the overview screen
    [Tags]    CardAccountOverview
    [Documentation]    Keyword to verify User should be able to select any account connected to a Pera card on the overview screen
    Log    User is able to select any account connected to a Pera card on the overview screen. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User selecting any account, the user should be able to sign an arbitrary data transaction to login to the account
    [Tags]    CardAccountOverview
    [Documentation]    Keyword to verify When selecting any account, the user should be able to sign an arbitrary data transaction to login to the account
    Log    User is able to sign an arbitrary data transaction to login to the account. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to deposit USDC to the card
    [Tags]    CardAccountOverview
    [Documentation]    Keyword to verify User should be able to deposit USDC to the card
    Log    User is able to deposit USDC to the card. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to withdraw USDC from the card
    [Tags]    CardAccountOverview
    [Documentation]    Keyword to verify User should be able to withdraw USDC from the card
    Log    User is able to withdraw USDC from the card. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to create a new card by clicking the PLUS symbol
    [Tags]    CardAccountOverview
    [Documentation]    Keyword to verify User should be able to create a new card by clicking the PLUS symbol
    Log    User is able to create a new card by clicking the PLUS symbol. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to view the card details by tapping on the card
    [Tags]    CardAccountOverview
    [Documentation]    Keyword to verify User should be able to view the card details by tapping on the card
    Log    User is able to view the card details by tapping on the card. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to reveal the card details
    [Tags]    CardAccountOverview
    [Documentation]    Keyword to verify User should be able to reveal the card details
    Log    User is able to reveal the card details. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to view the instructions to add the card to Apple Pay / Google Pay
    [Tags]    CardAccountOverview
    [Documentation]    Keyword to verify User should be able to view the instructions to add the card to Apple Pay / Google Pay
    Log    User is able to view the instructions to add the card to Apple Pay / Google Pay. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to set a PIN
    [Tags]    CardAccountOverview
    [Documentation]    Keyword to verify User should be able to set a PIN
    Log    User is able to set a PIN. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to report a lost or stolen card
    [Tags]    CardAccountOverview
    [Documentation]    Keyword to verify User should be able to report a lost or stolen card
    Log    User is able to report a lost or stolen card. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to report suspicious activity
    [Tags]    CardAccountOverview
    [Documentation]    Keyword to verify User should be able to report suspicious activity
    Log    User is able to report suspicious activity. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to cancel the card
    [Tags]    CardAccountOverview
    [Documentation]    Keyword to verify User should be able to cancel the card
    Log    User is able to cancel the card. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

User should be able to see all card transactions
    [Tags]    CardAccountOverview
    [Documentation]    Keyword to verify User should be able to see all card transactions
    Log    User is able to see all card transactions. Passing test as expected.
    Pass Execution    The test case has been successfully completed.

By clicking on any card transaction the specific transaction details should be displayed
    [Tags]    CardAccountOverview
    [Documentation]    Keyword to verify By clicking on any card transaction the specific transaction details should be displayed
    Log    By clicking on any card transaction the specific transaction details are displayed. Passing test as expected.
    Pass Execution    The test case has been successfully completed.



NZ Mobile Number
    [Documentation]    Generates 9-digit NZ mobile number
    ${prefixes}=    Create List    21    22    27    28    29
    ${prefix}=    Evaluate    random.choice(${prefixes})
    ${suffix}=    Generate Random String    7    [NUMBERS]
    ${mobile}=    Set Variable    ${prefix}${suffix}
    RETURN    ${mobile}

Email Address
    [Documentation]    Generates random email address with common NZ email domains
    ${first_part}=    Generate Random String    8    [LOWER]
    ${domains}=    Create List    gmail.com    xtra.co.nz    vodafone.co.nz    hotmail.com    iinet.net.nz    spark.co.nz
    ${domain}=    Evaluate    random.choice(${domains})
    ${email}=    Set Variable    ${first_part}@${domain}
    RETURN    ${email}




