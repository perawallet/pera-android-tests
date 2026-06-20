*** Settings ***
Documentation     Multisig Phase 2 — Android: account management (Group E) + creation variants (Group F).
...               Suite Setup creates one shared account (P1+P3+P4) used by the account-management
...               tests; the creation-variant tests build their own accounts.
Resource          ../Resources/keywords/common.resource
Resource          ../Resources/keywords/multisig.resource
Suite Setup       Setup Multisig Phase2 Test Suite
Suite Teardown    Close App
Test Teardown     Navigate Back To Home

*** Test Cases ***
E-01 Shared Account Visible And Selectable In Account Menu
    [Tags]    Multisig    AccountManagement    smoke
    Shared Account Visible And Selectable Test

F-01 Same Participant Address Added Twice Is Accepted
    [Tags]    Multisig    Creation    Validation
    Duplicate Participant Accepted Test

F-02 Create Shared Account With Threshold 1 Of 8 Participants
    [Tags]    Multisig    Creation
    Create Shared Account 1 Of 8 Test
