*** Settings ***
Documentation       Quantum (post-quantum / Falcon-1024) accounts — Android.
...
...                 Fund-independent: creating a quantum account, and reading the entries that
...                 expose the feature, need no balance. The rekey cases stop at target selection
...                 because choosing a target submits an on-chain rekey.
...
...                 Quantum Accounts ship dark. useIsQuantumAccountsEnabled falls back to true on
...                 dev and staging builds and false elsewhere, with Firebase Remote Config able to
...                 override either way, so each case gates on the entry being present. The gate
...                 fails rather than skips when the surrounding screen is missing too, so a broken
...                 navigation can never be reported as a disabled feature.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/accounts.resource
Resource            ../Resources/keywords/quantum.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App
Test Teardown       Return To Account Home

Force Tags          Quantum


*** Test Cases ***
Q-01 Quantum Create Option Renders On Add Account
    [Documentation]    The Add Account screen offers the quantum create entry next to the standard
    ...                ones when the feature is enabled for the build.
    [Tags]    smoke    p0    severity:critical    reliability:stable
    Verify Quantum Create Option Renders

Q-02 Quantum Account Can Be Created
    [Documentation]    Creates a quantum account end to end and returns to Home with it active.
    ...                Falcon-1024 key generation is slower than Ed25519, which the waits allow for.
    [Tags]    smoke    p0    severity:blocker    reliability:stable
    Create Quantum Account

Q-03 Quantum Import Option Renders
    [Documentation]    The import options expose the quantum import entry.
    [Tags]    regression    p1    severity:major    reliability:stable
    Verify Quantum Import Option Renders

Q-04 Rekey Options Expose The Quantum Target
    [Documentation]    The rekey options sheet offers the quantum target alongside standard.
    [Tags]    regression    p1    severity:major    reliability:stable
    Verify Quantum Rekey Option Renders

Q-05 Quantum Rekey Intro Advances To Target Selection
    [Documentation]    The quantum rekey intro opens and its start control reaches target selection.
    ...                Stops there: selecting a target would submit an on-chain rekey.
    [Tags]    regression    p1    severity:major    reliability:stable
    Quantum Rekey Intro Advances To Target Selection
