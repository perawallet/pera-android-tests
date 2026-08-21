*** Settings ***
Documentation       Multisig Phase 4 — Android: import a shared account via deeplink (Group B + F).
...
...                 ALL CASES ExcludeFromCI (env-limited:deeplink), not because the feature is
...                 broken but because the harness cannot deliver the deeplink on a BrowserStack
...                 device: `mobile: deepLink` fails with
...                 "Error attempting to start URI ... Intent { act=android.intent.action.VIEW
...                 dat=perawallet://app/shared-account-import/... }", retried 5x, every case.
...                 Measured 2026-08-21 on Samsung Galaxy S24 / Android 14, v7.1.0-rc.2. Keeping
...                 them CI-visible reported 7 red tests for an environment limitation and buried
...                 the real signal. Re-include once deeplinks can be fired on the grid (or run
...                 them locally, where the intent starts normally).
...                 Fires perawallet://app/shared-account-import/?address= and exercises the
...                 ImportSharedAccountScreen. B-02 (save) runs before F-04 (duplicate check).

Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/multisig.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App
Test Teardown       Navigate Back To Home Phase4


*** Test Cases ***
B-04 Invalid Shared Account Deeplink Shows Error State
    [Tags]    Multisig    Import    p2    severity:minor    reliability:stable    ExcludeFromCI    env-limited:deeplink
    Invalid Deeplink Import Shows Error Test

B-01 Import Shared Account Screen Loads
    [Tags]    Multisig
    ...       Import
    ...       smoke
    ...       p0
    ...       severity:critical
    ...       reliability:stable
    ...       rc
    ...       ExcludeFromCI
    ...       env-limited:deeplink
    Import Shared Account Screen Loads Test

B-08 Import Screen Lists All Participants
    [Tags]    Multisig    Import    p2    severity:minor    reliability:stable    ExcludeFromCI    env-limited:deeplink
    Import Screen Lists All Participants Test

B-03 Import Ignore Dismisses Without Adding
    [Tags]    Multisig    Import    p1    severity:major    reliability:stable    ExcludeFromCI    env-limited:deeplink
    Import Ignore Dismisses Without Adding Test

F-05 Non Participant Can Import Shared Account
    [Tags]    Multisig    Import    p1    severity:major    reliability:stable    ExcludeFromCI    env-limited:deeplink
    Non Participant Can Import Shared Account Test

B-02 Import Tap Add Saves Account
    [Tags]    Multisig    Import    p1    severity:major    reliability:stable    ExcludeFromCI    env-limited:deeplink
    Import Tap Add Saves Account Test

F-04 Import Duplicate Already In Wallet
    [Tags]    Multisig    Import    p1    severity:major    reliability:stable    ExcludeFromCI    env-limited:deeplink
    Import Duplicate Already In Wallet Test
