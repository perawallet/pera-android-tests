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
    Wait Until Page Contains Element    ${EVM_NET_ETH_COPY}    timeout=${SLOW_WAIT_TIMEOUT_MS}

Close Account Options Panel
    [Documentation]    Dismisses the account-options bottom sheet back to Home for the cases that
    ...                assert on the home assets list (the network filter).
    Run Keyword And Ignore Error    common.Click If Present    ${ACC_BOTTOM_SHEET_BACKDROP}
    Run Keyword And Ignore Error    Peel Open Bottom Sheets
