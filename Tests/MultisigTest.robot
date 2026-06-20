*** Settings ***
Documentation     Multisig (Shared Account) creation suite — Android, Group A.
...               Pilot: validates the Android multisig creation flow before the full port.
Resource          ../Resources/keywords/common.resource
Resource          ../Resources/keywords/multisig.resource
Suite Setup       Open Application For Tests
Suite Teardown    Close App
Test Teardown     Navigate Back To Home

*** Test Cases ***
A-01 Happy Path Create 2 Of 2 Shared Account
    [Tags]    Multisig    Creation    smoke
    Create Shared Account 2 Of 2 Happy Path

A-02 Happy Path Create 2 Of 3 Shared Account
    [Tags]    Multisig    Creation
    Create Shared Account 2 Of 3 Happy Path
