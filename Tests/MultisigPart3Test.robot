*** Settings ***
Documentation       Multisig (Shared Account) creation suite — Android, Group A (part 3).
...                 Shared Suite Setup (wallet + Home anchor).
...
...                 Split out of part 2: these two cases each drive a full creation or import
...                 journey, and together they pushed that suite past the hour the browserstack-sdk
...                 allows a single pabot process — where the run is killed mid-suite and the
...                 trailing cases report a fatal error that has nothing to do with them.
...
...                 Test Setup re-establishes the Home anchor as well as Test Teardown returning to
...                 it. Teardown alone is not enough: a test that fails mid-flow usually fails its
...                 own teardown too ("Also teardown failed"), and then every later test dies on
...                 account_selection_button. That is how one genuine failure turned into 16 — all of
...                 which pass when run individually.
...
...                 Setup uses `Ensure Multisig Home Anchor` — see that keyword for why it is neither
...                 the strict teardown keyword nor the generic Back-only recovery.
...                 SPLIT: an 18-case run took 64 minutes and BrowserStack ended the session
...                 at the ~60-minute ceiling, so the last four cases died mid-suite with
...                 'Execution terminated by signal' and read as failures. Group A is split
...                 across two suites (= two sessions) to stay well inside that ceiling.

Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/multisig.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App
Test Setup          Ensure Multisig Home Anchor
Test Teardown       Navigate Back To Home


*** Test Cases ***
A-08 Watch Account Cannot Be Added As Participant
    [Tags]    Multisig    Creation    Validation    p1    severity:major    reliability:stable
    Watch Account Cannot Be Added As Participant Test

A-10 Remove A Participant
    [Tags]    Multisig    Creation    p1    severity:major    reliability:stable
    Remove Participant Test
