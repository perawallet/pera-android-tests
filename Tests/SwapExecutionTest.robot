*** Settings ***
Documentation       Swap Tier-2 — REAL on-chain swap execution on a funded MAINNET account (Android).
...
...                 Extends the Tier-1 pre-execution suite (SwapTest.robot) with the actual on-chain
...                 journey: funded account -> ALGO->USDC quote -> Confirm Swap -> slide-to-confirm ->
...                 a real mainnet swap -> success. Runs on mainnet because Pera's dex-swap backend has
...                 no testnet liquidity (testnet "Swap To" list is empty). The swap trades ALGO->USDC
...                 WITHIN the one funded account (KQB4) via the DEX — it is NOT a send to another account.
...
...                 COST: S-G-01 executes a real swap (~0.1 ALGO, a few cents of fees) every run, so the
...                 whole suite is tagged `mainnet-exec` and MUST be EXCLUDED from the default/CI run
...                 (run it explicitly: `--include mainnet-exec`). Amounts are the bare minimum so the
...                 funded balance lasts many runs.
...
...                 One fresh launch + one import (Suite Setup), then all cases run on that session —
...                 the real-user journey (no re-import per case).

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/swap.resource
Resource            ../Resources/keywords/swap_execution.resource

Suite Setup         Reach Funded Mainnet Account For Swap
Suite Teardown      Close App
Test Teardown       Return To Clean Swap Form

Force Tags          Swap    Tier2    mainnet-exec    ExcludeFromCI


*** Test Cases ***
S-G-02 Confirmation Sheet Shows Quote Details
    [Documentation]    Funded confirm-sheet coverage WITHOUT executing: open Confirm Swap on the funded
    ...                account and assert the quote breakdown renders (Confirm header, Rate, Minimum
    ...                Received, Pera Fee, slide control), then back out — no on-chain spend. Runs first
    ...                so the sheet is verified before any real swap is executed.
    [Tags]    regression    p0    severity:blocker    reliability:stable
    Navigate To Swap
    Ensure USDC Receive Asset
    Enter Swap Pay Amount And Get Quote    ${SWAP_EXEC_AMOUNT}
    Open Swap Confirmation
    Verify Swap Confirmation Details
    [Teardown]    Close Swap Confirmation Without Executing

S-G-01 Execute Real ALGO To USDC Swap On Mainnet
    [Documentation]    THE funded end-to-end journey: ALGO->USDC bare-minimum quote -> Confirm Swap ->
    ...                slide-to-confirm -> a REAL on-chain mainnet swap -> success (slide check icon +
    ...                confirmation sheet dismisses). Spends the minimum (~0.1 ALGO into USDC; only fees
    ...                + spread are actually lost).
    [Tags]    critical    p0    severity:blocker    reliability:stable
    Navigate To Swap
    Ensure USDC Receive Asset
    Enter Swap Pay Amount And Get Quote    ${SWAP_EXEC_AMOUNT}
    Open Swap Confirmation
    Execute Swap Via Slide
