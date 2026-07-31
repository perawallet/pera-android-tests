*** Settings ***
Documentation     Assets Tier-2 — REAL on-chain asset execution on a funded TESTNET account (Android).
...               Funded KQB4 (SEND_TESTNET_MNEMONICS, ~1058 testnet ALGO) imported + switched to
...               Testnet. Covers the funded execution the fund-free AssetsTest cannot: a REAL opt-in
...               and a REAL opt-out (self-clean, so each run re-executes on-chain). TESTNET ALGO is
...               free, so this costs only ~0.001 ALGO fees/run. Opt-in/opt-out are WITHIN the one
...               account (not sends) — the send-only-between-KQB4/46BWX rule is unaffected.
...
...               One import + testnet switch (Suite Setup), then: opt-in -> opt-out (opt-out returns
...               the account to a clean, not-opted-in state for the next run).
...               Tagged testnet-exec + ExcludeFromCI (needs the funded secret + does on-chain txns) —
...               run explicitly with `--include testnet-exec`.
...
...               AF-03 also closes the fund-gated AST-03: on the funded account the ALGO row
...               (asset_row_0) is tappable and opens the asset-detail screen. Validated on device
...               (BrowserStack, KQB4 testnet) — the earlier "ALGO row has no testID" note was stale.
Library           AppiumLibrary
Resource          ../Resources/keywords/common.resource
Resource          ../Resources/keywords/assets.resource
Resource          ../Resources/keywords/assets_execution.resource
Suite Setup       Reach Funded Testnet Account For Assets
Suite Teardown    Close App
Force Tags        Assets    Tier2    testnet-exec    ExcludeFromCI

*** Test Cases ***
AF-01 Opt In Testnet Asset Executes On Chain
    [Tags]    critical
    Opt In Testnet Asset Executes

AF-02 Opt Out Testnet Asset Executes On Chain
    [Tags]    critical
    Opt Out Testnet Asset Executes

AF-03 Funded ALGO Asset Detail Opens
    [Tags]    regression
    [Documentation]    Closes the fund-gated AST-03: on the funded account the ALGO row is tappable
    ...                (balance > 0) and opens the asset-detail screen. Read-only. Runs last (opt-out
    ...                leaves a clean overview); Suite Teardown closes the app after.
    Verify Funded ALGO Asset Detail
