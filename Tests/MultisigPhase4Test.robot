*** Settings ***
Documentation       Multisig Phase 4 — Android: import a shared account via deeplink (Group B + F).
...                 Fires perawallet://app/shared-account-import/?address= and exercises the
...                 ImportSharedAccountScreen. B-02 (save) runs before F-04 (duplicate check).

Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/multisig.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App
Test Teardown       Navigate Back To Home Phase4


*** Test Cases ***
B-04 Invalid Shared Account Deeplink Shows Error State
    [Tags]    Multisig    Import
    Invalid Deeplink Import Shows Error Test

B-01 Import Shared Account Screen Loads
    [Tags]    Multisig    Import    smoke
    Import Shared Account Screen Loads Test

B-08 Import Screen Lists All Participants
    [Tags]    Multisig    Import
    Import Screen Lists All Participants Test

B-03 Import Ignore Dismisses Without Adding
    [Tags]    Multisig    Import
    Import Ignore Dismisses Without Adding Test

F-05 Non Participant Can Import Shared Account
    [Tags]    Multisig    Import
    Non Participant Can Import Shared Account Test

B-02 Import Tap Add Saves Account
    [Tags]    Multisig    Import
    Import Tap Add Saves Account Test

F-04 Import Duplicate Already In Wallet
    [Tags]    Multisig    Import
    Import Duplicate Already In Wallet Test
