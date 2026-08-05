*** Settings ***
Documentation       Multisig Phase 2 — Android: account management (Group E) + creation variants (Group F).
...                 Suite Setup creates one shared account (P1+P3+P4) used by the account-management
...                 tests; the creation-variant tests build their own accounts.

Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/multisig.resource

Suite Setup         Setup Multisig Phase2 Test Suite
Suite Teardown      Close App
Test Teardown       Navigate Back To Home


*** Test Cases ***
E-01 Shared Account Visible And Selectable In Account Menu
    [Tags]    Multisig    AccountManagement    smoke    p0    severity:critical    reliability:stable    rc
    Shared Account Visible And Selectable Test

E-02 Shared Account Detail Shows Correct M Of N Values
    [Tags]    Multisig    AccountManagement    p2    severity:minor    reliability:stable
    Shared Account Detail Shows M Of N Test

E-03 Shared Account Detail Lists Participant Addresses
    [Tags]    Multisig    AccountManagement    p2    severity:minor    reliability:stable
    Shared Account Detail Lists Participants Test

E-04 Export Share Account Opens Export Sheet
    [Tags]    Multisig    AccountManagement    p2    severity:minor    reliability:stable
    Export Share Account Opens Export Sheet Test

D-01 Unsignable Shared Account Shows No Auth In Account Info
    [Tags]    Multisig    Constraints    p2    severity:minor    reliability:stable
    No Auth Shown For Unsignable Shared Account Test

D-04 Shared Account Exposes Only Rekey-To-Shared Not Standard Rekey
    [Tags]    Multisig    Constraints    p1    severity:blocker    reliability:stable
    No Standard Rekey Options For Shared Account Test

F-01 Same Participant Address Added Twice Is Accepted
    [Tags]    Multisig    Creation    Validation    p1    severity:major    reliability:stable
    Duplicate Participant Accepted Test

F-02 Create Shared Account With Threshold 1 Of 8 Participants
    [Tags]    Multisig    Creation    p1    severity:major    reliability:stable
    Create Shared Account 1 Of 8 Test

F-03 Create Shared Account With All Own Accounts
    [Tags]    Multisig    Creation    p1    severity:major    reliability:stable
    Create Shared Account All Own Accounts Test

E-05 Remove Shared Account Removes It From Wallet
    [Tags]    Multisig    AccountManagement    p1    severity:major    reliability:stable
    Remove Shared Account Test
