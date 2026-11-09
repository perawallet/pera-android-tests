*** Settings ***
Documentation       Quantum (post-quantum / Falcon-1024) accounts — Android.
...
...                 ┌─ BLOCKED ON CI (ExcludeFromCI, whole suite) ─────────────────────────────┐
...                 Every case reaches its subject through Open Add Account Screen → the account-
...                 switcher drawer. ROOT CAUSE (2026-11-09): the shared drawer open/closed oracle
...                 keyed on account_menu_add_account_button / pw_drawer_content, which the app keeps
...                 MOUNTED when the 92%-width edge drawer (PWDrawer) closes — so "is it open" was
...                 always true and Close Account Switcher's relaunch fired on every call, bouncing
...                 callers off-screen. The real dismiss is a tap on pw_drawer_gesture_surface (the
...                 sliver), as the app's own green e2e suite does. A correct sliver-based fix is
...                 written on branch fix/drawer-sliver-oracle-pending-build.
...                 WHY STILL PARKED: the CI build bs://1688d7ed is STALE and has NO
...                 pw_drawer_gesture_surface in its a11y tree (AccountsTest ACC-04/05/06 time out in
...                 Tap Selector Until Drawer Open; a drawer-open source dump lacks it). It predates
...                 the dismiss affordance the current app ships, so the fix cannot be verified here
...                 and would break drawer-dependent CI if landed on this build. NOT a testID-scope
...                 issue. UN-PARK: merge the branch + drop ExcludeFromCI once a CURRENT staging build
...                 is available to verify against. Tracking: PERA-6321.
...                 └──────────────────────────────────────────────────────────────────────────┘
...
...                 Numbering follows QUANTUM-COVERAGE-PLAN.md. Rekey-to-quantum is NOT repeated
...                 here: RekeyTest owns that journey (RK-12/13/14), and a second copy would be
...                 coverage counted twice rather than coverage gained.
...
...                 Quantum Accounts ship dark. useIsQuantumAccountsEnabled falls back to true on
...                 dev and staging builds and false otherwise, and Remote Config overrides either
...                 way. That flag gates every way to OBTAIN a quantum account, so with it off the
...                 later cases have no subject and skip. Each gate fails rather than skips when the
...                 surrounding screen is missing too, so a broken navigation is never reported as a
...                 disabled feature.
...
...                 Fund-free: creating an account and reading its own properties need no balance.
...
...                 Not covered here, with reasons:
...                 Q-06/Q-07 (dApp warning) and Q-08 (arbitrary-data refusal) need a WalletConnect
...                 peer AND a quantum signer; they live with the WalletConnect suite, whose sign
...                 sheets render only intermittently on BrowserStack.
...                 Q-09 (ARC-60 refusal) is blocked by the same harness payload defect that
...                 deferred WC-08 — the request fails before the wallet can refuse it, so a test
...                 would assert the harness, not the wallet.
...                 Q-10 (ed25519 rekeyed to a quantum auth) needs a COMPLETED on-chain rekey, which
...                 costs a fee and is out of the fund-free tier.
...                 Q-11 (legacy-derivation notice) needs a wallet holding legacy quantum material,
...                 which cannot be created on demand.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/accounts.resource
Resource            ../Resources/keywords/quantum.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App
Test Teardown       Return To Account Home

Force Tags          Quantum    ExcludeFromCI


*** Test Cases ***
Q-01 Add Account Offers The Quantum Option
    [Documentation]    The Add Account screen offers the quantum create entry alongside the standard
    ...                ones when the feature is enabled for this build.
    [Tags]    smoke    p0    severity:critical    reliability:stable
    Verify Quantum Create Option Renders

Q-02 Quantum Account Can Be Created
    [Documentation]    Creates a quantum account end to end and returns to Home with it active.
    ...                Falcon-1024 key generation is slower than Ed25519, which the waits allow for.
    [Tags]    smoke    p0    severity:blocker    reliability:stable
    Create Quantum Account

Q-03 Quantum Account Identifies As Quantum
    [Documentation]    The account created by Q-02 reports its type as a Quantum Account. Runs after
    ...                Q-02 so there is one to read.
    [Tags]    regression    p1    severity:major    reliability:stable
    Verify Quantum Account Type Reads As Quantum

Q-04 Import Options Offer The Quantum Entry
    [Documentation]    The import options expose the quantum import entry and its explanatory note.
    [Tags]    regression    p1    severity:major    reliability:stable
    Verify Quantum Import Option Renders

Q-05 Quantum Passphrase Is 25 Words
    [Documentation]    A quantum recovery passphrase is 25 words where an ed25519 one is 24 — the
    ...                user-visible difference between the two key types. Reveals the throwaway test
    ...                wallet's mnemonic only.
    [Tags]    regression    p1    severity:major    reliability:stable
    Verify Quantum Passphrase Is 25 Words
