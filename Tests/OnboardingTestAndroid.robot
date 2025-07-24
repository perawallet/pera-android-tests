*** Settings ***
Resource    ../../Resources/keywords/common_keyword.robot
Resource    ../../Resources/keywords/android/onboarding_keywords_android.robot
Test Setup     Open Test Application    platform=android
Test Teardown  Close app

*** Test Cases ***
Test app launch & account creation test on Pera Android app
    Validate splash screen with Welcome to Pera Wallet & Create a new account texts
    Validate Create a new account in pera app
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

