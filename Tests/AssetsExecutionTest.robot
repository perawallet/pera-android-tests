*** Settings ***
Documentation       Assets Tier-2 — REAL on-chain asset execution on a funded TESTNET account (Android).
...                 Funded KQB4 (SEND_TESTNET_MNEMONICS, ~1058 testnet ALGO) imported + switched to
...                 Testnet. Covers the funded execution the fund-free AssetsTest cannot: a REAL opt-in
...                 and a REAL opt-out (self-clean, so each run re-executes on-chain). TESTNET ALGO is
...                 free, so this costs only ~0.001 ALGO fees/run. Opt-in/opt-out are WITHIN the one
...                 account (not sends) — the send-only-between-KQB4/46BWX rule is unaffected.
...
...                 One import + testnet switch (Suite Setup), then: opt-in -> opt-out (opt-out returns
...                 the account to a clean, not-opted-in state for the next run).
...                 Tagged testnet-exec + ExcludeFromCI (needs the funded secret + does on-chain txns) —
...                 run explicitly with `--include testnet-exec`.
...
...                 AF-03 also closes the fund-gated AST-03: on the funded account the ALGO row
...                 (asset_row_0) is tappable and opens the asset-detail screen. Validated on device
...                 (BrowserStack, KQB4 testnet) — the earlier "ALGO row has no testID" note was stale.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/assets.resource
Resource            ../Resources/keywords/assets_execution.resource

Suite Setup         Reach Funded Testnet Account For Assets
Suite Teardown      Close App

Force Tags          Assets    Tier2    testnet-exec    ExcludeFromCI    needs-funded


*** Test Cases ***
AF-01 Opt In Testnet Asset Executes On Chain
    [Tags]    critical    p0    severity:blocker    reliability:stable
    Opt In Testnet Asset Executes

AF-02 Opt Out Testnet Asset Executes On Chain
    [Tags]    critical    p0    severity:blocker    reliability:stable
    Opt Out Testnet Asset Executes

AF-03 Funded ALGO Asset Detail Opens
    [Documentation]    Closes the fund-gated AST-03: on the funded account the ALGO row is tappable
    ...                (balance > 0) and opens the asset-detail screen. Read-only. Runs last (opt-out
    ...                leaves a clean overview); Suite Teardown closes the app after.
    [Tags]    regression    p0    severity:blocker    reliability:stable
    Verify Funded ALGO Asset Detail

AF-P2 Funded Asset Detail Action Buttons Render
    [Documentation]    PERA-4686 Phase-2: on the funded signable account the asset-detail action buttons
    ...                (asset_detail_swap/send/receive_button) render. Assert-only (no send). Needs the
    ...                Phase-2 testID build. Inherits testnet-exec + ExcludeFromCI from the suite tags.
    [Tags]    regression    p0    severity:blocker    reliability:stable
    Verify Funded Asset Detail Actions

AF-P2b Funded Remove Assets Select All Renders
    [Documentation]    PERA-4686 Phase-2: on the funded account, Remove Assets shows the Select-all
    ...                header (remove_assets_select_all_button) when a removable ASA exists; SKIP-guarded
    ...                otherwise. Needs the Phase-2 build. Inherits testnet-exec + ExcludeFromCI.
    [Tags]    regression    p0    severity:blocker    reliability:stable
    Verify Funded Remove Assets Select All

NFT-D1 Funded Collectible Detail Opens
    [Documentation]    Funded KQB4 (opted into 3 testnet NFTs): NFTs tab -> tap a collectible_row_* ->
    ...                collectible_detail_screen. Read-only. Needs a build carrying the collectible_* testIDs.
    [Tags]    regression    ExcludeFromCI    p0    severity:blocker    reliability:stable    needs-funded
    Verify Funded Collectible Detail

# AF-04 (funded ASA asset detail) intentionally NOT included: KQB4's opted-in ASAs are all 0-balance
# and only one row renders (asset_row_10458941); it is clickable=true but tapping it does NOT navigate
# to asset_details_screen (verified via source dump — screen unchanged), unlike the funded ALGO row.
# ASA detail needs a HELD (non-zero) ASA, which can't be funded under the KQB4<->46BWX-only send rule.
