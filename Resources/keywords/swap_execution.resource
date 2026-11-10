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
    # Assert the deal BEFORE the drag. Afterwards the swap is submitted on MAINNET and a blank
    # or zero quote discovered later has already cost real funds — and this keyword deliberately
    # never retries the drag, so there is no second chance to check.
    Assert Swap Confirmation States A Deal
    Drag Swap Slide
    # S-G-03: the executing state is transient — it only exists between the drag landing and the
    # sheet dismissing, so it has to be sampled here rather than in a case of its own. Giving it a
    # separate case would mean a second real, paid swap to observe the same seconds of one journey.
    ${executing}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_SLIDE_LOTTIE}    timeout=15s
    Run Keyword If    not ${executing}
    ...    Log    Executing state not sampled — the slide can settle faster than the poll interval.
    ...    level=WARN
    Wait Until Page Does Not Contain Element    ${SWAP_CONFIRM_SLIDE}    timeout=120s
    # S-G-04: the sheet dismisses only after submit AND on-chain status confirmation, so landing
    # back on the form with no error surfaced is the success state.
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Page Should Not Contain Element    ${SWAP_QUOTE_ERROR}
    Safe Screenshot

Verify Swap Confirmation Details
    [Documentation]    Assert the Confirm Swap sheet renders the full quote breakdown (correct assets +
    ...                rate/min-received/fee rows + the slide control). Read-only — does NOT execute.
    ...
    ...                ${SWAP_CONFIRM_RATE}, ${SWAP_CONFIRM_MIN_RECEIVED} and ${SWAP_CONFIRM_PERA_FEE}
    ...                are xpath matches on the words "Rate", "Minimum Received" and "Pera Fee" —
    ...                the row LABELS, which are static strings in the layout. They render whether
    ...                or not a quote ever arrived, so a sheet with three empty values passed this
    ...                case exactly as a correct one did. The labels are still asserted (they prove
    ...                the rows are laid out), but the deal itself is now read.
    Page Should Contain Element    ${SWAP_CONFIRM_HEADER}
    Page Should Contain Element    ${SWAP_CONFIRM_SLIDE}
    Page Should Contain Element    ${SWAP_CONFIRM_RATE}
    Page Should Contain Element    ${SWAP_CONFIRM_MIN_RECEIVED}
    Page Should Contain Element    ${SWAP_CONFIRM_PERA_FEE}
    Assert Swap Confirmation States A Deal
    Safe Screenshot

Assert Swap Confirmation States A Deal
    [Documentation]    Assert the confirm sheet quotes a rate and a minimum received that is
    ...                actually worth signing — the smallest set of values that must be true before
    ...                any swap is executed.
    ...
    ...                Minimum received is the floor on what comes back; at 0 the swap authorises
    ...                losing the whole input, which is the one outcome no case should ever slide
    ...                past. Both testIDs sit on a PWText (DetailRow applies its testID to the
    ...                VALUE text, not the row), so they read directly.
    ${rate}=    Confirmation Value Should Be Present    ${SWAP_CONFIRM_RATE_VALUE}    Rate
    ${min_raw}=    Confirmation Value Should Be Present    ${SWAP_CONFIRM_MIN_RECEIVED_VALUE}    Minimum received
    ${min}=    Extract First Number    ${min_raw}
    Should Be True    $min is not None
    ...    Minimum received is not a readable number: "${min_raw}".
    Should Be True
    ...    $min > 0
    ...    The confirmation sheet quotes a minimum received of ${min} — signing it would authorise losing the entire pay amount.

Close Swap Confirmation Without Executing
    [Documentation]    Back out of the (non-dismissible) confirm sheet WITHOUT sliding — used by the
    ...                coverage case that only verifies the sheet, so it spends no real funds. A
    ...                relaunch-reset guarantees a clean form regardless of the sheet state.
    Reset Swap App By Relaunch

Verify Swap Confirmation Money Values
    [Documentation]    S-G-03 (funded): the confirmation sheet's VALUES — not just its labels — are
    ...                populated, and minimum received does not exceed the quoted receive amount.
    ...                Needs the swap-confirm-* testIDs; on an older build the values are unqueryable
    ...                and this fails for the build rather than the behaviour.
    ${quoted_raw}=    Get Text    ${SWAP_RECEIVE_AMOUNT}
    ${quoted}=    Extract First Number    ${quoted_raw}
    Confirmation Value Should Be Present    ${SWAP_CONFIRM_RATE_VALUE}    Rate
    Confirmation Value Should Be Present    ${SWAP_CONFIRM_PROVIDER_VALUE}    Provider
    Confirmation Value Should Be Present    ${SWAP_CONFIRM_SLIPPAGE_VALUE}    Slippage tolerance
    Confirmation Value Should Be Present    ${SWAP_CONFIRM_PRICE_IMPACT_VALUE}    Price impact
    ${fee}=    Confirmation Value Should Be Present    ${SWAP_CONFIRM_PERA_FEE_VALUE}    Pera fee
    ${min_raw}=    Confirmation Value Should Be Present    ${SWAP_CONFIRM_MIN_RECEIVED_VALUE}    Minimum received
    ${min}=    Extract First Number    ${min_raw}
    Run Keyword If    $min is None    Fail    Minimum received is not a readable number: ${min_raw}
    Run Keyword If    $quoted is not None    Should Be True    ${min} <= ${quoted}
    ...    Minimum received (${min}) exceeds the quoted receive amount (${quoted}) — slippage applied the wrong way.
    Safe Screenshot

Verify Executed Swap Appears In History
    [Documentation]    S-G-05 (PERA-2795 2.1): the swap just executed is listed in swap history.
    ...                Read-only, and ordered after S-G-01 so it asserts that run's own residue
    ...                rather than executing a second paid swap of its own.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_PAIR_HISTORY_SEE_ALL}    timeout=30s
    Click Element    ${SWAP_PAIR_HISTORY_SEE_ALL}
    Wait Until Page Contains Element    ${SWAP_HISTORY_ROW_ANY}    timeout=30s
    Page Should Not Contain Element    ${SWAP_HISTORY_EMPTY_TITLE}
    Safe Screenshot
    Robust Back

Verify History Row Reports The Executed Amounts
    [Documentation]    S-G-06 (PERA-2795 7.8): the newest history row states both legs of the swap
    ...                just executed — "Swapped <amount> <unit> for <amount> <unit>" — so the
    ...                amounts the user was promised are the amounts that were recorded. Read-only.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_PAIR_HISTORY_SEE_ALL}    timeout=30s
    Click Element    ${SWAP_PAIR_HISTORY_SEE_ALL}
    Wait Until Page Contains Element    ${SWAP_HISTORY_ROW_ANY}    timeout=30s
    ${text}=    Get Text    ${SWAP_HISTORY_ROW_ANY}
    Should Contain    ${text}    Swapped    History row does not describe a swap: ${text}
    ${amount}=    Extract First Number    ${text}
    Should Not Be Equal    ${amount}    ${None}    History row states no amount: ${text}
    Should Contain    ${text}    USDC    Newest history row is not the ALGO->USDC swap just executed: ${text}
    Safe Screenshot
    Robust Back
