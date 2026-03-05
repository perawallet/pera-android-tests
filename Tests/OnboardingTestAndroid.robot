*** Settings ***
Resource    ../Resources/keywords/common_keyword.robot
Resource    ../Resources/keywords/onboarding_keywords_android.robot
Test Setup     Open Test Application
Test Teardown  Close app

*** Test Cases ***
# App launch & Account Creation flow for onboarding
Test UI should prompt the user to either create a new wallet or import a wallet
    [Tags]    Onboarding
    [Documentation]    Test case to verify that UI should prompt the user to either create a new wallet or import a wallet
    UI should prompt the user to either create a new wallet or import a wallet

Test User should be able to create a new wallet and name the new wallet
    [Tags]    Onboarding
    [Documentation]    Test case to verify that User should be able to create a new wallet and name the new wallet
    User should be able to create a new wallet and name the new wallet

Test After a successful wallet creation there should be a confetti animation
    [Tags]    Onboarding
    [Documentation]    Test case to verify that after a successful wallet creation there should be a confetti animation
    After a successful wallet creation there should be a confetti animation

Test If the user has an existing wallet, the UI should indicate that and give an option to add a new account to the existing wallet
    [Tags]    Onboarding
    [Documentation]    Test case to verify that if the user has an existing wallet, the UI should indicate that and give an option to add a new account to the existing wallet
    If the user has an existing wallet, the UI should indicate that and give an option to add a new account to the existing wallet

Test User should be able to choose from different ways to import an existing wallet
    [Tags]    Onboarding
    [Documentation]    Test case to verify that user can choose from different ways to import an existing wallet
    User should be able to choose from different ways to import an existing wallet

Test User should be able to recover a Wallet by entering the Passphrase
    [Tags]    Onboarding
    [Documentation]    Test case to verify that user can recover a wallet by entering the passphrase
    User should be able to recover a Wallet by entering the Passphrase

Test If there are any accounts rekeyed to the accounts which is being imported, this should be displayed accordingly and the user should have the chance to import those rekeyed accounts as well
    [Tags]    Onboarding
    [Documentation]    Test case to verify rekeyed account detection and import during onboarding
    If there are any accounts rekeyed to the accounts which is being imported, this should be displayed accordingly and the user should have the chance to import those rekeyed accounts as well

# NOTE: The following test case is commented out as the feature is not yet implemented in the app
# Test Once the account has been imported, the user should have a chance to scan for rekeyed accounts at any time and import those accounts
#     [Tags]    Onboarding
#     [Documentation]    Test case to verify post-import scan for rekeyed accounts
#     Once the account has been imported, the user should have a chance to scan for rekeyed accounts at any time and import those accounts

Test After a successful wallet import there should be a confetti animation
    [Tags]    Onboarding
    [Documentation]    Test case to verify that after a successful wallet import there should be a confetti animation
    After a successful wallet import there should be a confetti animation

# NOTE: The following test cases are commented out as the features are not yet implemented in the React Native app
# Test User should be able to handle notification permissions during onboarding
#     [Tags]    Onboarding
#     [Documentation]    Test case to verify notification permission handling during onboarding
#     User should be able to handle notification permissions during onboarding

# Test User should see error message for invalid recovery passphrase
#     [Tags]    Onboarding
#     [Documentation]    Test case to verify error handling for invalid recovery passphrase
#     User should see error message for invalid recovery passphrase

# Test User should be able to create wallet with special characters in name
#     [Tags]    Onboarding
#     [Documentation]    Test case to verify wallet creation with special characters in account name
#     User should be able to create wallet with special characters in name

# Test User should be able to skip optional features during onboarding
#     [Tags]    Onboarding
#     [Documentation]    Test case to verify user can skip optional features during onboarding
#     User should be able to skip optional features during onboarding

# Test User should be able to handle app backgrounding during wallet creation
#     [Tags]    Onboarding
#     [Documentation]    Test case to verify app backgrounding during wallet creation flow
#     User should be able to handle app backgrounding during wallet creation

# Test User should be able to handle network connectivity issues during onboarding
#     [Tags]    Onboarding
#     [Documentation]    Test case to verify network connectivity handling during onboarding
#     User should be able to handle network connectivity issues during onboarding

# Test User should be able to verify seed phrase backup during onboarding
#     [Tags]    Onboarding
#     [Documentation]    Test case to verify seed phrase backup verification during onboarding
#     User should be able to verify seed phrase backup during onboarding

# Test User should be able to select network type during onboarding
#     [Tags]    Onboarding
#     [Documentation]    Test case to verify network selection (Testnet/Mainnet) during onboarding
#     User should be able to select network type during onboarding

# NOTE: The following test case is commented out as the feature is not yet implemented in the app
# Test User should be able to recover a Wallet by Create Watch Address
#     [Tags]    Onboarding
#     [Documentation]    Test case to verify wallet recovery via watch address
#     User should be able to recover a Wallet by Create Watch Address
