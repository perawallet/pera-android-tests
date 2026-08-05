*** Settings ***
Documentation       Accounts Tier-2 — funded TESTNET account-overview assertions (Android). Read-only:
...                 verifies the funded account's portfolio headline renders and shows a NON-ZERO value.
...                 Uses the funded KQB4 account (SEND_TESTNET_MNEMONICS, ~1058 testnet ALGO) imported +
...                 switched to Testnet via the send/receive funded setup. No sends — the
...                 send-only-between-KQB4/46BWX rule is unaffected. Tagged testnet-exec + ExcludeFromCI
...                 (needs the funded secret + a build carrying account_portfolio / portfolio_primary_value).
...                 Run with `--include testnet-exec`.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/send_receive.resource

Suite Setup         Reach Funded Account Overview
Suite Teardown      Close App

Force Tags          Accounts    testnet-exec


*** Variables ***
${ACC_PORTFOLIO}            xpath=//*[@resource-id='account_portfolio' or @content-desc='account_portfolio']
${ACC_PORTFOLIO_VALUE}      xpath=//*[@resource-id='portfolio_primary_value' or @content-desc='portfolio_primary_value']


*** Test Cases ***
PORT-01 Funded Account Shows Portfolio Value
    [Documentation]    On the funded account overview the portfolio headline (account_portfolio) renders
    ...                and its primary value (portfolio_primary_value) shows a NON-ZERO balance (KQB4
    ...                holds ~1058 testnet ALGO). Read-only.
    [Tags]    regression
    ...    testnet-exec
    ...    ExcludeFromCI
    ...    p0
    ...    severity:blocker
    ...    reliability:stable
    ...    needs-funded
    Verify Funded Portfolio Value


*** Keywords ***
Verify Funded Portfolio Value
    Wait Until Page Contains Element    ${ACC_PORTFOLIO}    timeout=40s
    Wait Until Page Contains Element    ${ACC_PORTFOLIO_VALUE}    timeout=15s
    ${val}=    Get Text    ${ACC_PORTFOLIO_VALUE}
    Log    PORTFOLIO-VALUE: ${val}
    Should Match Regexp    ${val}    [1-9]    Portfolio value should be non-zero for the funded account (got '${val}')
    Capture Page Screenshot
