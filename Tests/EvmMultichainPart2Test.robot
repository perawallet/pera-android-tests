*** Settings ***
Documentation       EVM / multichain Part 2 — Android. Account-state cases that need a non-HD
...                 account: a watch (view-only) account's network behaviour. Fund-free, no mnemonic.
...                 Algo25-account cases are iOS-only (Android's AddAccount has no Algo25-create
...                 option — it would need a 25-word import, which is blocked on BrowserStack), and
...                 the chain kill-switch is remote-config-gated — both deferred.
...
...                 Setup is Open Application For Tests (lands Home with one account — the tolerant
...                 setup Phase 1 is verified on), then the case adds its own extra account from the
...                 existing Home. It deliberately does NOT use Open Application For Onboarding: that
...                 forces a wipe to Welcome, but BrowserStack does not wipe between runs, so the app
...                 opens on Home and the fresh-onboarding create-wallet tap fails (device-proven).
...
...                 BLOCKED (ExcludeFromCI + reliability:unverified) on PERA-6321, NOT on a build:
...                 device runs (2026-11-04) drove the setup down to the real wall — adding the watch
...                 account needs a tap on account_menu_add_account_button, which lives INSIDE the open
...                 account-switcher drawer, and that drawer swallows synthetic taps (the Add Account
...                 screen never opens; Tap Until Screen Changes retried and the view stayed on the
...                 switcher). This is the same gesture issue as PERA-6321 and is what parked the
...                 Accounts Phase-2 cases (ACC-P2). The swipe-close workaround cannot help here — the
...                 control is in the drawer, so closing it removes the button. There is no add-account
...                 / watch deeplink to bypass it. Un-blocks when the app fixes the drawer gesture
...                 handling (PERA-6321); the keyword below is otherwise correct and drawer-aware.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/accounts.resource
Resource            ../Resources/keywords/onboarding.resource
Resource            ../Resources/keywords/evm.resource
Resource            ../Resources/locators/evm.resource

Test Setup          Open Application For Tests
Test Teardown       Close App

Force Tags          Evm    Multichain    ExcludeFromCI    blocked-pera-6321


*** Test Cases ***
EVM-07 Watch Account Offers No Ethereum And No Key Actions
    [Documentation]    A watch (view-only) account lists only Algorand with copy, offers no Ethereum
    ...                to add, and shows no passphrase or rekey actions — it holds no key.
    ...                BLOCKED on PERA-6321: the watch account cannot be added because the add control
    ...                sits inside the switcher drawer, which swallows synthetic taps (see suite doc).
    [Tags]    regression    evm    watch    p1    severity:major    reliability:unverified    blocked-pera-6321
    Import Watch Account From Existing Home
    accounts.Open Account Options Panel
    Page Should Contain Element    ${EVM_NET_ALGO_COPY}
    Page Should Not Contain Element    ${EVM_NET_ETH_ROW}
    Page Should Not Contain Element    ${ACC_OPT_VIEW_PASSPHRASE}
    Page Should Not Contain Element    ${EVM_OPT_REKEY}
