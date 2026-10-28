*** Settings ***
Documentation       EVM / multichain Part 2 — Android. Account-state cases that need a non-HD
...                 account: a watch (view-only) account's network behaviour. Fund-free, no mnemonic.
...                 Algo25-account cases are iOS-only (Android's AddAccount has no Algo25-create
...                 option — it would need a 25-word import, which is blocked on BrowserStack), and
...                 the chain kill-switch is remote-config-gated — both deferred.
...
...                 Each case starts from a fresh Welcome (Test Setup) and builds its own account
...                 state. PARKED (ExcludeFromCI + wip + reliability:unverified): dry-run clean but
...                 NOT device-verified — un-park after a green run on a clean multichain build.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/accounts.resource
Resource            ../Resources/keywords/onboarding.resource
Resource            ../Resources/keywords/evm.resource
Resource            ../Resources/locators/evm.resource

Test Setup          Open Application For Onboarding
Test Teardown       Close App

Force Tags          Evm    Multichain    ExcludeFromCI    wip


*** Test Cases ***
EVM-07 Watch Account Offers No Ethereum And No Key Actions
    [Documentation]    A watch (view-only) account lists only Algorand with copy, offers no Ethereum
    ...                to add, and shows no passphrase or rekey actions — it holds no key.
    [Tags]    regression    evm    watch    p1    severity:major    reliability:unverified
    Import Watch Account Via Direct Address
    accounts.Open Account Options Panel
    Page Should Contain Element    ${EVM_NET_ALGO_COPY}
    Page Should Not Contain Element    ${EVM_NET_ETH_ROW}
    Page Should Not Contain Element    ${ACC_OPT_VIEW_PASSPHRASE}
    Page Should Not Contain Element    ${EVM_OPT_REKEY}
