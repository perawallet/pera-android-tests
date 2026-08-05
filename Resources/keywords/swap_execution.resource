*** Settings ***
Documentation       Swap Tier-2 — REAL on-chain execution keywords (funded MAINNET account).
...                 A swap trades ALGO -> USDC WITHIN the one funded account via the DEX (Hay Router et al.),
...                 so it is NOT a send to another account. It runs on MAINNET because Pera's dex-swap
...                 backend serves no assets/liquidity on testnet (verified: empty available-assets).
...                 Account = KQB4 (SEND_TESTNET_MNEMONICS — same mnemonic controls the same address on
...                 mainnet); it is topped up with a few real ALGO and already opted into USDC (31566704).
...                 Amounts are the bare minimum (0.1 ALGO) so the funds last many runs.

Library             AppiumLibrary
Library             String
Resource            ../locators/swap.resource
Resource            ../keywords/common.resource
Resource            ../keywords/swap.resource
Resource            ../keywords/send_receive.resource


*** Variables ***
# Bare-minimum pay amount that still returns a quote (probed: 0.1 ALGO quotes via Hay Router).
${SWAP_EXEC_AMOUNT}     0.1


*** Keywords ***
Reach Funded Mainnet Account For Swap
    [Documentation]    Import KQB4 (SEND_TESTNET_MNEMONICS) once and STAY on mainnet (the app default —
    ...                no node switch). Mainnet is where the swap market exists; the account shows its
    ...                real ALGO balance and USDC is already opted in. Retries the import once (the HD
    ...                import's post-import screens are occasionally slow on BrowserStack).
    Open Application For Onboarding
    Wait Until Keyword Succeeds    4x    5s    Import Funded Account And Reach Home
    Wait Until Page Contains Element    ${SWAP_ACCOUNT_SELECTION_BUTTON}    timeout=30s

Ensure USDC Receive Asset
    [Documentation]    On mainnet the swap form defaults to ALGO -> USDC. If USDC is not the receive
    ...                asset, open the receive picker, search the USDC asset id, and select it.
    ${usdc}=    Run Keyword And Return Status    Page Should Contain Element    ${SWAP_RECEIVE_IS_USDC}
    Return From Keyword If    ${usdc}
    Click Element    ${SWAP_RECEIVE_ASSET_SELECTOR}
    Wait Until Page Contains Element    ${SWAP_ASSET_SEARCH}    timeout=15s
    Input Text    ${SWAP_ASSET_SEARCH}    ${SWAP_USDC_MAINNET_ID}
    Wait Until Page Contains Element    ${SWAP_USDC_RECEIVE_ROW}    timeout=15s
    Click Element    ${SWAP_USDC_RECEIVE_ROW}
    Sleep    2s

Enter Swap Pay Amount And Get Quote
    [Documentation]    Enter the pay amount and wait for a live quote — the Swap CTA (swap-button) only
    ...                renders once a valid quote exists.
    [Arguments]    ${amount}=${SWAP_EXEC_AMOUNT}
    Run Keyword And Ignore Error    Clear Text    ${SWAP_PAY_INPUT}
    Input Text    ${SWAP_PAY_INPUT}    ${amount}
    Wait Until Page Contains Element    ${SWAP_BUTTON}    timeout=45s

Open Swap Confirmation
    [Documentation]    Tap the Swap CTA and wait for the Confirm Swap sheet. The sheet HEADER testID
    ...                (swap-confirm) is a raw testID -> Android resource-id only (not accessibility_id),
    ...                so the reliable "sheet is open" signal is the slide control (swap-confirm-slide),
    ...                which uses getTestProps and DOES expose as accessibility_id.
    Click Element    ${SWAP_BUTTON}
    Wait Until Page Contains Element    ${SWAP_CONFIRM_SLIDE}    timeout=25s

Drag Swap Slide
    [Documentation]    Drag the slide-to-confirm thumb left -> right across the slide track (a
    ...                gesture-handler pan — a tap does nothing).
    ${loc}=    Get Element Location    ${SWAP_CONFIRM_SLIDE}
    ${size}=    Get Element Size    ${SWAP_CONFIRM_SLIDE}
    ${y}=    Evaluate    int(${loc}[y] + ${size}[height] / 2)
    ${x1}=    Evaluate    int(${loc}[x] + ${size}[width] * 0.10)
    ${x2}=    Evaluate    int(${loc}[x] + ${size}[width] * 0.95)
    Swipe    start_x=${x1}    start_y=${y}    end_x=${x2}    end_y=${y}    duration=1500

Execute Swap Via Slide
    [Documentation]    Slide to confirm -> a REAL on-chain swap. The confirmation sheet auto-dismisses
    ...                ONLY after the app has submitted the swap AND confirmed its on-chain status
    ...                (useSwapExecution: submitting -> updating-status -> success -> dismiss), so the
    ...                slide/sheet disappearing is a genuine end-to-end success signal. Returning to the
    ...                swap form (pay input) confirms the app settled back cleanly.
    ...                SINGLE drag, NO retry — a retry could trigger a second real (paid) swap, so we
    ...                prefer a clean failure over any risk of double-spend.
    ...                (The in-slide check/lottie icons are raw testIDs -> Android resource-id only, so
    ...                they are NOT used as the signal.)
    Drag Swap Slide
    Wait Until Page Does Not Contain Element    ${SWAP_CONFIRM_SLIDE}    timeout=120s
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Capture Page Screenshot

Verify Swap Confirmation Details
    [Documentation]    Assert the Confirm Swap sheet renders the full quote breakdown (correct assets +
    ...                rate/min-received/fee rows + the slide control). Read-only — does NOT execute.
    Page Should Contain Element    ${SWAP_CONFIRM_HEADER}
    Page Should Contain Element    ${SWAP_CONFIRM_SLIDE}
    Page Should Contain Element    ${SWAP_CONFIRM_RATE}
    Page Should Contain Element    ${SWAP_CONFIRM_MIN_RECEIVED}
    Page Should Contain Element    ${SWAP_CONFIRM_PERA_FEE}
    Capture Page Screenshot

Close Swap Confirmation Without Executing
    [Documentation]    Back out of the (non-dismissible) confirm sheet WITHOUT sliding — used by the
    ...                coverage case that only verifies the sheet, so it spends no real funds. A
    ...                relaunch-reset guarantees a clean form regardless of the sheet state.
    Reset Swap App By Relaunch
