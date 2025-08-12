*** Settings ***
Resource    ../Resources/keywords/common_keyword.robot
Resource    ../Resources/keywords/onboarding_keywords_android.robot
Test Setup     Open Test Application
Test Teardown  Close app

*** Test Cases ***
Test app launch & Validate splash screen with Welcome to Pera Wallet & Create a new account
    Validate splash screen with Welcome to Pera Wallet & Create a new account texts
Test validate the creation of a new account in the Pera app
    Validate the creation of a new account in the Pera app
Test Add Another Account with Predefined/random account name
    Add Another Account with Predefined/random account name
Test for importing options & Recovery Account via Passphrase Android
    Recover an account via passphrase
Test Changing Node Settings & Import rekeyed account Android
    Import Rekeyed Account
Test for Rescan Rekeyed Account & Rescan Account Android
    Scan for rekeyed account
Test recover wallet through watch an Address Android
    Recover account through watch an Address
Test wallet import via Algorand Secure Backup Android
    Import Wallet via Algorand Secure Backup


