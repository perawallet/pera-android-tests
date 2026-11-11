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
...                 The watch account is added by DEEPLINK, not through the switcher drawer. Device
...                 runs (2026-11-04) saw the drawer's own add control (account_menu_add_account_
...                 button) fail to open the Add Account screen — later diagnosed as the account-home
...                 overlay scrim covering it (PER-3019), not a drawer gesture bug, and a swipe-close
...                 cannot help (the control is IN the drawer). The way through came from the app source: it registers
...                 perawallet://app/add-watch-account/?address= (DeeplinkType.ADD_WATCH_ACCOUNT,
...                 useDeepLink.ts) which navigates straight to the WatchAccount screen with the
...                 address prefilled, then perawallet://app/account-detail/?address= selects the new
...                 watch account (selectAccountByAddress) so its options are what the test reads —
...                 both bypassing the drawer entirely (same deeplink mechanism the shared-account
...                 import uses). DEVICE-VERIFIED 1/1 (Samsung Galaxy S24, Android 14, multichain
...                 staging APK). Kept ExcludeFromCI only because the shared CI gate build is
...                 Algorand-only (needs-evm-ci-build) — the test itself is green.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/accounts.resource
Resource            ../Resources/keywords/onboarding.resource
Resource            ../Resources/keywords/evm.resource
Resource            ../Resources/locators/evm.resource

Test Setup          Open Application For Tests
Test Teardown       Close App

Force Tags          Evm    Multichain    ExcludeFromCI    needs-evm-ci-build


*** Test Cases ***
EVM-07 Watch Account Offers No Ethereum And No Key Actions
    [Documentation]    A watch (view-only) account lists only Algorand with copy, offers no Ethereum
    ...                to add, and shows no passphrase or rekey actions — it holds no key. The watch
    ...                account is added by deeplink (perawallet://app/add-watch-account/?address=),
    ...                which bypasses the switcher drawer and the account-home overlay scrim that blocked the '+' (PER-3019).
    [Tags]    regression    evm    watch    p1    severity:major    reliability:verified
    Import Watch Account Via Deeplink
    accounts.Open Account Options Panel
    Page Should Contain Element    ${EVM_NET_ALGO_COPY}
    Page Should Not Contain Element    ${EVM_NET_ETH_ROW}
    Page Should Not Contain Element    ${ACC_OPT_VIEW_PASSPHRASE}
    Page Should Not Contain Element    ${EVM_OPT_REKEY}
