*** Settings ***
Documentation       Rekey — Android. Fund-free slice of the rekey module (previously ZERO coverage): the
...                 rekey-to-standard flow reaches the confirm screen and correctly shows the
...                 underfunded/blocked state on a zero-balance source (executing a rekey needs an
...                 on-chain fee → funded, out of scope), and the rescan-rekeyed screen opens. One fresh
...                 wallet; REK-01 adds a 2nd account as the rekey target. No app change (testIDs exist).
...
...                 ┌─ BLOCKED ON CI (ExcludeFromCI, whole suite) ─────────────────────────────┐
...                 Every running case reaches the rekey entry through Open Account Options Panel /
...                 Open Rescan Rekeyed Flow (the account 'more' control) or, for REK-01, the add '+' —
...                 all behind the account-switcher drawer. SAME ROOT CAUSE as QuantumTest
...                 (device-proven 2026-11-11, CORRECTED): NOT a drawer oracle bug. The v7.2.0
...                 "Help improve Pera" analytics-consent sheet renders a few seconds after Home with a
...                 full-screen scrim that eats the first tap on the selector / 'more' / '+'; declining
...                 it makes the SAME tap work and pw_drawer_gesture_surface appears, so the sliver
...                 oracle was right all along. FIX (on main 9ba7ae4): decline-sweep the consent/overlay
...                 family at every entry point, tolerant and no-op on older builds. Device-verified:
...                 Rekey RK-01/02/11/12 pass and AccountsTest ACC-04/05/06/07 4/4.
...                 WHY STILL PARKED: the CI build bs://1688d7ed PREDATES the consent sheet, so the
...                 sweep cannot prove green there. NOT a testID-scope issue, and no app change is
...                 needed. UN-PARK: drop ExcludeFromCI (the per-case needs-funded/needs-ledger/
...                 needs-rekeyed-account exclusions then still stand) once CI runs a CURRENT staging
...                 build. Tracking: PER-3019.
...                 └──────────────────────────────────────────────────────────────────────────┘

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/accounts.resource
Resource            ../Resources/keywords/rekey.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App
Test Teardown       Return To Account Home From Rekey

Force Tags          Rekey    ExcludeFromCI


*** Test Cases ***
# ─── Rekey to standard ────────────────────────────────────────────────────────
RK-01 Rekey To Standard Intro Opens From Account Options
    [Documentation]    The rekey-to-standard entry in the account options sheet opens the intro
    ...                screen explaining the operation, with a start CTA.
    [Tags]    Rekey    rekey_standard    smoke
    Open Rekey Option    ${RK_OPT_TO_STANDARD}    ${RK_TYPE_STANDARD}
    Verify Rekey Intro Screen    ${RK_STD_INTRO_SCREEN}    ${RK_STD_INTRO_START}

RK-02 Rekey To Standard Intro Reaches Target Selection
    [Documentation]    Starting from the intro advances to the account picker that lists the
    ...                accounts this one may be rekeyed to.
    [Tags]    Rekey    rekey_standard    regression
    Open Rekey Option    ${RK_OPT_TO_STANDARD}    ${RK_TYPE_STANDARD}
    Verify Rekey Intro Screen    ${RK_STD_INTRO_SCREEN}    ${RK_STD_INTRO_START}
    Start Rekey From Intro    ${RK_STD_INTRO_START}    ${RK_STD_SELECT_TARGET_SCREEN}
    Verify Rekey Select Target Screen    ${RK_STD_SELECT_TARGET_SCREEN}

# ─── Rekey to shared (multisig) ───────────────────────────────────────────────

RK-03 Rekey To Shared Intro Opens From Account Options
    [Documentation]    The rekey-to-shared entry opens its own intro screen. Only offered when the
    ...                wallet has at least one shared (multisig) account.
    ...                ExcludeFromCI: the CI wallet has no shared/multisig account, so the entry is
    ...                never offered and the case can only Skip. Skipping mid-flow (after the options
    ...                sheet is open) is fragile and can cascade into the next case, so exclude it
    ...                until a fixture with a multisig account exists — same tier as RK-08/09/10.
    [Tags]    Rekey    rekey_shared    regression    ExcludeFromCI    needs-funded
    Open Rekey Option    ${RK_OPT_TO_SHARED}
    Verify Rekey Intro Screen    ${RK_SHR_INTRO_SCREEN}    ${RK_SHR_INTRO_START}

RK-04 Rekey To Shared Intro Reaches Target Selection
    [Documentation]    Starting the shared rekey advances to the shared-account picker.
    ...                ExcludeFromCI: needs a shared/multisig account (see RK-03).
    [Tags]    Rekey    rekey_shared    regression    ExcludeFromCI    needs-funded
    Open Rekey Option    ${RK_OPT_TO_SHARED}
    Verify Rekey Intro Screen    ${RK_SHR_INTRO_SCREEN}    ${RK_SHR_INTRO_START}
    Start Rekey From Intro    ${RK_SHR_INTRO_START}    ${RK_SHR_SELECT_TARGET_SCREEN}
    Verify Rekey Select Target Screen    ${RK_SHR_SELECT_TARGET_SCREEN}

# ─── Rescan rekeyed accounts ──────────────────────────────────────────────────

RK-05 Rescan Rekeyed Opens From Account Options
    [Documentation]    "Scan for rekeyed accounts" queries the chain for accounts rekeyed to this
    ...                one. On a fresh wallet the empty state is the correct outcome, so the
    ...                keyword accepts select-list / empty / error rather than asserting one.
    [Tags]    Rekey    rescan    smoke
    Open Rescan Rekeyed Flow

# ─── PERMANENTLY INERT ON A FRESH WALLET ──────────────────────────────────────
# RK-06 and RK-07 exercise the rescan-rekeyed flow, which needs an account that something is
# already rekeyed TO. A rekey is an on-chain transaction, so no fund-free setup can produce one,
# and this suite's setup creates a single fresh account. Both cases therefore report SKIP on every
# run with the honest reason "No rekeyed accounts discovered for this wallet".
#
# That is correct behaviour, not a bug -- but a case that can never run is zero coverage wearing a
# green badge. They carry `needs-rekeyed-account` so the gap is countable instead of invisible:
#    grep -rc needs-rekeyed-account Tests/
# Un-tag them the day a funded rekey fixture exists (TOP RULE: sends only between the two known
# accounts, so that fixture has to be built deliberately, not improvised).
#
# RK-14 had the same disease and was curable: it needed only a SECOND account, which is a local
# keypair and costs nothing, so it now has its own [Setup]. See `Ensure Wallet Has A Rekey Target`.

RK-06 Rescan Select List Offers Select All Add And Skip
    [Documentation]    When discovery returns accounts, the select list must offer select-all plus
    ...                the add and skip actions. Needs an account that something is rekeyed to.
    [Tags]    Rekey    rescan    regression    mnemonic    needs-rekeyed-account
    Open Rescan Rekeyed Flow
    Verify Rescan Select Controls

RK-07 Rescan Can Be Skipped
    [Documentation]    Skip dismisses the rescan flow without adding anything and returns Home.
    [Tags]    Rekey    rescan    regression    mnemonic    needs-rekeyed-account
    Open Rescan Rekeyed Flow
    Skip Rescan Rekeyed

# ─── Rekey to ledger (hardware) ───────────────────────────────────────────────

RK-08 Rekey To Ledger Intro Opens From Account Options
    [Documentation]    The ledger destination opens its intro screen. Advancing past it needs a
    ...                paired Ledger over BLE, so this stops at the intro and the rest is excluded.
    [Tags]    Rekey    rekey_ledger    ExcludeFromCI    needs-ledger
    Open Rekey Option    ${RK_OPT_TO_LEDGER}    ${RK_TYPE_LEDGER}
    Verify Rekey Intro Screen    ${RK_LDG_INTRO_SCREEN}    ${RK_LDG_INTRO_START}

# ─── Funded: confirm + success ────────────────────────────────────────────────

RK-09 Rekey To Standard Reaches Confirmation
    [Documentation]    Selecting a target reaches the confirmation screen with its CTA. Needs a
    ...                funded account (the rekey pays a fee) and a second account to rekey to.
    ...                ExcludeFromCI: the CI wallet is a single unfunded account, so the target
    ...                picker is empty and the fee-bearing confirm can't be reached — this belongs to
    ...                the funded execution tier (cf. REK-01, which asserts the underfunded guard
    ...                instead). Run it once a funded 2-account fixture exists.
    [Tags]    Rekey    rekey_standard    critical    mnemonic    ExcludeFromCI    needs-funded
    Open Rekey Option    ${RK_OPT_TO_STANDARD}    ${RK_TYPE_STANDARD}
    Start Rekey From Intro    ${RK_STD_INTRO_START}    ${RK_STD_SELECT_TARGET_SCREEN}
    Click Element    ${RK_TARGET_ROW_ANY}
    Wait Until Page Contains Element    ${RK_STD_CONFIRM_SCREEN}    timeout=20s
    Page Should Contain Element    ${RK_STD_CONFIRM_CTA}
    Safe Screenshot

RK-10 Undo Rekey Confirmation Opens For A Rekeyed Account
    [Documentation]    A rekeyed account offers undo-rekey from its info card; the confirmation
    ...                screen carries the CTA. Needs an account that is already rekeyed.
    ...                ExcludeFromCI: this needs a pre-rekeyed account in the wallet (import via
    ...                MNEMONIC_24_REKEYED_ACCOUNT) AND still needs its own navigation authored — the
    ...                body only waits for the undo-confirm screen without opening it. Excluded until
    ...                the fixture + the navigation to the account info card → undo-rekey are added.
    [Tags]    Rekey    undo_rekey    critical    mnemonic    ExcludeFromCI    wip
    Wait Until Page Contains Element    ${RK_UNDO_CONFIRM_SCREEN}    timeout=20s
    Page Should Contain Element    ${RK_UNDO_CONFIRM_CTA}
    Safe Screenshot
# ─── Upstream fund-free slice ─────────────────────────────────────────────────

REK-01 Rekey To Standard Reaches Underfunded Confirm
    [Tags]    regression    rekey    p1    severity:blocker    reliability:stable
    Rekey To Standard Reaches Underfunded Confirm

REK-02 Rescan Rekeyed Screen Opens
    [Tags]    regression    rekey    p1    severity:blocker    reliability:stable
    Rescan Rekeyed Screen Opens

RK-11 Rekey Target Sheet Offers The Available Targets
    [Documentation]    The unified rekey entry (PERA-4971, app 2026-08-25) opens a target-type
    ...                sheet. Standard and Ledger are always offered; Quantum only when
    ...                enable_quantum_accounts is on. Skips on a build that still shows the old
    ...                per-target rows, naming that as the reason.
    [Tags]    rekey    regression    p1    severity:major    reliability:stable
    Open Rekey Target Sheet
    Page Should Contain Element    ${RK_TYPE_STANDARD}
    Page Should Contain Element    ${RK_TYPE_LEDGER}
    Leave Rekey Flow

RK-12 Rekey To Quantum Intro Opens From The Target Sheet
    [Documentation]    Choosing Quantum on the target sheet opens its intro. Quantum rekey landed
    ...                2026-09-01 and is gated on enable_quantum_accounts, so this skips —
    ...                explicitly — on an older build or with the flag off.
    [Tags]    rekey    quantum    regression    p1    severity:major    reliability:stable
    Open Quantum Rekey Or Skip
    Wait Until Page Contains Element    ${RK_QTM_INTRO_START}    timeout=20s
    Leave Rekey Flow

RK-13 Rekey To Quantum Reaches Target Selection
    [Documentation]    Starting from the quantum intro reaches its target-selection screen.
    [Tags]    rekey    quantum    regression    p1    severity:major    reliability:stable
    Open Quantum Rekey Or Skip
    Wait Until Page Contains Element    ${RK_QTM_INTRO_START}    timeout=20s
    Click Element    ${RK_QTM_INTRO_START}
    Wait Until Page Contains Element    ${RK_QTM_SELECT_TARGET_SCREEN}    timeout=20s
    Leave Rekey Flow

RK-14 Rekey To Quantum Is Blocked On An Underfunded Source
    [Documentation]    The source pays the rekey fee, so a zero-balance source must be stopped at
    ...                the confirm screen — the same guard as rekey-to-standard, asserted on the
    ...                quantum flow because it is the newest and least exercised path.
    [Tags]    rekey    quantum    regression    p1    severity:blocker    reliability:stable
    [Setup]    Ensure Wallet Has A Quantum Rekey Target
    Open Quantum Rekey Or Skip
    Wait Until Page Contains Element    ${RK_QTM_INTRO_START}    timeout=20s
    Click Element    ${RK_QTM_INTRO_START}
    # The target list is built from eligible accounts only, and AccountPicker renders an untagged
    # EmptyView when there are none. A single-account test wallet therefore has nothing to rekey
    # TO, which is correct app behaviour - not a regression. Anchor on the screen so the two are
    # told apart: screen present with no rows is a skip, screen absent is a real failure.
    Wait Until Page Contains Element    ${RK_QTM_SELECT_TARGET_SCREEN}    timeout=20s
    ${has_target}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${RK_TARGET_ROW_ANY}    timeout=15s
    Skip If
    ...    not ${has_target}
    ...    msg=The quantum select-target screen offers no eligible target accounts for this wallet — a rekey needs a second account to rekey to.
    Click Element    ${RK_TARGET_ROW_ANY}
    Wait Until Page Contains Element    ${RK_QTM_CONFIRM_CTA}    timeout=20s
    Wait Until Page Contains Element    ${RK_QTM_UNDERFUNDED_NOTICE}    timeout=15s
    ${enabled}=    Get Element Attribute    ${RK_QTM_CONFIRM_CTA}    enabled
    Should Be Equal    ${enabled}    false
    ...    msg=Quantum confirm CTA must be disabled on a zero-balance source — the source pays the fee.
    Leave Rekey Flow
