*** Settings ***
Documentation       EVM / multichain keywords (Android). Fund-free: enabling Ethereum on an account
...                 is client-side key derivation, so these run on a freshly created HD wallet with
...                 no funds and no backend.

Library             AppiumLibrary
Resource            common.resource
Resource            accounts.resource
Resource            ../locators/evm.resource


*** Keywords ***
Ensure Ethereum Network Added
    [Documentation]    Opens the account-options sheet and adds Ethereum if it isn't already on the
    ...                account. Idempotent: adding Ethereum is a one-way, per-session change (the Add
    ...                row is gone once added), so later cases call this to guarantee the 2-chain
    ...                state regardless of run order. Leaves the sheet open.
    accounts.Open Account Options Panel
    ${add_present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${EVM_NET_ETH_ADD}    timeout=8s
    Return From Keyword If    not ${add_present}
    Tap Element Onscreen    ${EVM_NET_ETH_ADD}
    Wait Until Page Contains Element    ${EVM_NET_ETH_COPY}    timeout=60s

Close Account Options Panel
    [Documentation]    Dismisses the account-options bottom sheet back to Home for the cases that
    ...                assert on the home assets list (the network filter).
    Run Keyword And Ignore Error    common.Click If Present    ${ACC_BOTTOM_SHEET_BACKDROP}
    Run Keyword And Ignore Error    Peel Open Bottom Sheets

Reach EVM Transaction Review
    [Documentation]    Phase 3 precondition: a connected dApp must send an EVM transaction over
    ...                WalletConnect for the review sheet to appear — that needs the wc-harness AND a
    ...                funded EVM account. Without them this SKIPS rather than fails, so the suite is
    ...                honest about its precondition until the environment exists.
    ${reachable}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${EVM_REVIEW_AMOUNT}    timeout=8s
    Skip If    not ${reachable}
    ...    EVM transaction review not reachable — needs the wc-harness and a funded EVM account (Phase 3).
