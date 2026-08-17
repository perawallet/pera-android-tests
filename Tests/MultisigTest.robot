*** Settings ***
Documentation       Multisig (Shared Account) creation suite — Android, Group A.
...                 Shared Suite Setup (wallet + Home anchor).
...
...                 Test Setup re-establishes the Home anchor as well as Test Teardown returning to
...                 it. Teardown alone is not enough: a test that fails mid-flow usually fails its
...                 own teardown too ("Also teardown failed"), and then every later test dies on
...                 account_selection_button. That is how one genuine failure turned into 16 — all of
...                 which pass when run individually.
...
...                 Setup uses `Ensure Multisig Home Anchor` — see that keyword for why it is neither
...                 the strict teardown keyword nor the generic Back-only recovery.

Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/multisig.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App
Test Setup          Ensure Multisig Home Anchor
Test Teardown       Navigate Back To Home


*** Test Cases ***
A-01 Happy Path Create 2 Of 2 Shared Account
    [Tags]    Multisig    Creation    smoke    p0    severity:critical    reliability:stable    rc
    Create Shared Account 2 Of 2 Happy Path

A-02 Happy Path Create 2 Of 3 Shared Account
    [Tags]    Multisig    Creation    p1    severity:major    reliability:stable
    Create Shared Account 2 Of 3 Happy Path

A-03 Introduction Dialog Is Shown Every Time
    [Tags]    Multisig    Creation    p1    severity:major    reliability:stable
    Verify Introduction Dialog Appears And Return

A-04 Introduction Dialog Dismissed By Backdrop
    [Tags]    Multisig    Creation    p1    severity:major    reliability:stable
    Dismiss Introduction Dialog Via Backdrop And Return

A-05 Before You Create Go Back Returns To SetThreshold
    [Tags]    Multisig    Creation    p1    severity:major    reliability:stable
    Before You Create Go Back Test

A-06 Before You Create Proceed Advances To Name
    [Tags]    Multisig    Creation    p1    severity:major    reliability:stable
    Before You Create Proceed Test

A-07 Invalid Address Shows No Add Icon
    [Tags]    Multisig    Creation    Validation    p2    severity:minor    reliability:stable
    Invalid Address Shows No Add Icon

A-09 Shared Account Cannot Be Added As Participant
    [Tags]    Multisig    Creation    Validation    p1    severity:major    reliability:stable
    Shared Account Cannot Be Added As Participant

A-11 Edit Participant Opens Edit Name Screen
    [Tags]    Multisig    Creation    p2    severity:minor    reliability:stable
    Edit Participant Name Test

A-12 Continue Disabled With One Participant
    [Tags]    Multisig    Creation    p1    severity:major    reliability:stable
    Continue Disabled With One Participant Test

A-13 Maximum 16 Participants Enforced
    [Tags]    Multisig    Creation    Validation    p1    severity:major    reliability:stable
    Max 16 Participants Enforced Test

A-14 Default Threshold Equals Participant Count
    [Tags]    Multisig    Creation    p1    severity:major    reliability:stable
    Default Threshold Equals Participant Count Test

A-15 Threshold Increment Disabled At Max
    [Tags]    Multisig    Creation    Validation    p1    severity:major    reliability:stable
    Threshold Increment Disabled At Max Test

A-16 Threshold Decrement Disabled At One
    [Tags]    Multisig    Creation    p1    severity:major    reliability:stable
    Threshold Decrement Disabled At One Test

A-17 Custom Account Name Persists
    [Tags]    Multisig    Creation    p1    severity:major    reliability:stable
    Custom Name Persists On Home Screen Test

A-18 Default Account Name Is Shared Account
    [Tags]    Multisig    Creation    p1    severity:major    reliability:stable
    Default Name Is Shared Account Test

A-08 Watch Account Cannot Be Added As Participant
    [Tags]    Multisig    Creation    Validation    p1    severity:major    reliability:stable
    Watch Account Cannot Be Added As Participant Test

A-10 Remove A Participant
    [Tags]    Multisig    Creation    p1    severity:major    reliability:stable
    Remove Participant Test
