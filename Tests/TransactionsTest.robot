*** Settings ***
Documentation       Transactions/Activity + Notifications — Android. Fund-free surface: the account
...                 History tab empty-state, Overview<->History tab switching, and the notifications
...                 center (bell -> Messages screen). One freshly created wallet covers everything here.
...
...                 Real transaction rows + transaction detail need a funded account with history —
...                 those live in TransactionsExecutionTest (testnet, Android). Tx rows / tab buttons /
...                 notification rows have no testID in the app (tapped by label / asserted by text) —
...                 tracked as needs-tx-testids for an app PR.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/transactions.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App
Test Teardown       Return To Account Home From Tx

Force Tags          Transactions


*** Test Cases ***
TX-01 History Tab Shows Empty State
    [Tags]    smoke    p0    severity:critical    reliability:stable    rc
    Verify History Empty State

TX-02 Account Tabs Switch Overview And History
    [Tags]    regression    p1    severity:major    reliability:stable
    Verify Account Tabs Switch

TX-03 Notifications Center Opens
    [Tags]    smoke    p0    severity:critical    reliability:stable    rc
    Verify Notifications Center Opens

TX-04 NFTs Tab Shows Empty State
    [Tags]    regression    p1    severity:major    reliability:stable
    Verify NFTs Empty State
