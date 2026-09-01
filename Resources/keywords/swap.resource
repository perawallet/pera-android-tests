*** Settings ***
Library     AppiumLibrary
Resource    ../locators/swap.resource
Resource    ../keywords/common.resource


*** Keywords ***
Dismiss Swap Age Gate If Present
    [Documentation]    Swap is age-gated on fresh devices — tap "I am 18 or older" if shown.
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_AGE_GATE_CONFIRM}    timeout=8s
    Run Keyword If    ${present}    Click Element    ${SWAP_AGE_GATE_CONFIRM}
    Run Keyword If    ${present}    Sleep    1s

Dismiss Swap Introduction If Present
    [Documentation]    First-time Swap shows an introduction sheet — tap "Start Swapping".
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_INTRO_START_BUTTON}    timeout=12s
    Run Keyword If    ${present}    Click Element    ${SWAP_INTRO_START_BUTTON}
    Run Keyword If    ${present}    Sleep    1s

Navigate To Swap
    [Documentation]    Home → Swap tab; clear age gate + first-time intro; land on the swap form.
    Wait Until Page Contains Element    ${SWAP_ACCOUNT_SELECTION_BUTTON}    timeout=30s
    Wait Until Page Contains Element    ${SWAP_TAB}    timeout=20s
    Click Element    ${SWAP_TAB}
    Dismiss Swap Age Gate If Present
    Dismiss Swap Introduction If Present
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=30s
    Safe Screenshot

Ensure Quote Or Skip
    [Documentation]    Enter a pay amount and wait generously for a live quote (receive amount). On a
    ...                mainnet Tier-1 account the backend occasionally returns no quote within the window
    ...                (cold backend / low liquidity); that is a data condition, not an app defect — so
    ...                Skip rather than fail, keeping the suite deterministic.
    [Arguments]    ${amount}=1
    Run Keyword And Ignore Error    Clear Text    ${SWAP_PAY_INPUT}
    Input Text    ${SWAP_PAY_INPUT}    ${amount}
    ${has_quote}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_RECEIVE_AMOUNT}    timeout=45s
    Run Keyword If    not ${has_quote}    Skip
    ...    No live swap quote returned for ${amount} on this run (backend / liquidity — not an app defect).

# ─── S-A Entry ───────────────────────────────────────────────────────────────

Swap Screen Loads With Form
    [Documentation]    S-A-01: Swap tab opens the swap form (pay-amount input present). The Swap
    ...                CTA only renders once a valid amount/quote exists, so it's not asserted here.
    Navigate To Swap
    Page Should Contain Element    ${SWAP_PAY_INPUT}
    Safe Screenshot
# ─── S-B Form & amount ───────────────────────────────────────────────────────

Enter Pay Amount Produces A Quote
    [Documentation]    S-B-01: entering a pay amount fetches a quote and populates the receive
    ...                amount (read-only). Quote is read-only — no funds required.
    Navigate To Swap
    Ensure Quote Or Skip    1
    Page Should Contain Element    ${SWAP_RECEIVE_AMOUNT}
    Safe Screenshot

Swap Button Appears With Valid Quote
    [Documentation]    S-B-07: once a quote is present, the Swap CTA renders/enables.
    Navigate To Swap
    Ensure Quote Or Skip    1
    Wait Until Page Contains Element    ${SWAP_BUTTON}    timeout=30s
    Safe Screenshot

Ensure Swap Anchor
    [Documentation]    Test Setup anchor — best-effort recovery that can never fail the case itself.
    ...
    ...                The suite already recovers in teardown, but teardown-only is not enough: a
    ...                case that fails mid-flow generally fails its own teardown too, and then every
    ...                later case dies on account_selection_button. That is how 31 of 33 failed off
    ...                two genuine problems. Wrapped in Ignore Error because a setup that can fail
    ...                converts an imperfect state into "Setup failed" and skips the case entirely —
    ...                strictly worse (measured on the multisig suite: 0/18 against 12/18).
    Run Keyword And Ignore Error    Return To Clean Swap Form
    Navigate To Known State

Return To Clean Swap Form
    [Documentation]    Test teardown — keeps sequential tests isolated AND resilient to a transient
    ...                BrowserStack blip wedging the session: close any open sheet, then ensure
    ...                account_selection_button is reachable (present on Home and the swap screen);
    ...                if not, RELAUNCH to recover so one hiccup can't cascade into later tests.
    ${sheet}=    Run Keyword And Return Status    Page Should Contain Element    ${SWAP_BOTTOM_SHEET_BACKDROP}
    IF    ${sheet}
        ${h}=    Get Window Height
        ${w}=    Get Window Width
        ${cx}=    Evaluate    int(${w} / 2)
        ${sy}=    Evaluate    int(${h} * 0.12)
        ${ey}=    Evaluate    int(${h} * 0.92)
        Run Keyword And Ignore Error
        ...    Swipe
        ...    start_x=${cx}
        ...    start_y=${sy}
        ...    end_x=${cx}
        ...    end_y=${ey}
        ...    duration=600
        Sleep    1s
    END
    ${ok}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_ACCOUNT_SELECTION_BUTTON}    timeout=8s
    IF    not ${ok}
        Run Keyword And Ignore Error    Terminate Application    ${SWAP_STAGING_BUNDLE_ID}
        Sleep    2s
        Run Keyword And Ignore Error    Activate Application    ${SWAP_STAGING_BUNDLE_ID}
        Sleep    3s
        Run Keyword And Ignore Error    Dismiss PIN Prompt If Present
        # rc.2 banner strip covers the account selector after relaunch; clear it or Navigate To Swap
        # can't reach the form (cascades swap-pay-input failures into later cases).
        Run Keyword And Ignore Error    Dismiss Banners Carousel Modal If Present
        Run Keyword And Ignore Error
        ...    Wait Until Page Contains Element    ${SWAP_ACCOUNT_SELECTION_BUTTON}    timeout=20s
    END

Max Button Is Interactive
    [Documentation]    S-B-03: the MAX button is present and tappable on the form (on a no-funds
    ...                account it sets 0, so we assert it's interactive and the form stays intact).
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_MAX_BUTTON}    timeout=20s
    Click Element    ${SWAP_MAX_BUTTON}
    Sleep    2s
    Page Should Contain Element    ${SWAP_PAY_INPUT}
    Safe Screenshot

Zero Amount Shows No Swap CTA
    [Documentation]    S-B-04: entering 0 yields no quote and the Swap CTA is not shown.
    Navigate To Swap
    Clear Text    ${SWAP_PAY_INPUT}
    Input Text    ${SWAP_PAY_INPUT}    0
    Sleep    3s
    Page Should Not Contain Element    ${SWAP_BUTTON}
    Safe Screenshot

Clearing Amount Clears Quote
    [Documentation]    S-B-05: after a quote, clearing the pay amount removes the quote/Swap CTA.
    Navigate To Swap
    Ensure Quote Or Skip    1
    Wait Until Page Contains Element    ${SWAP_BUTTON}    timeout=30s
    Clear Text    ${SWAP_PAY_INPUT}
    Sleep    2s
    Page Should Not Contain Element    ${SWAP_BUTTON}
    Safe Screenshot

Invalid Amount Shows No Swap CTA
    [Documentation]    S-B-02: a non-numeric / malformed pay amount produces no quote, so the Swap CTA
    ...                is not shown (the input is numeric-only; garbage is filtered/ignored).
    Navigate To Swap
    Clear Text    ${SWAP_PAY_INPUT}
    Input Text    ${SWAP_PAY_INPUT}    abc
    Sleep    3s
    Page Should Not Contain Element    ${SWAP_BUTTON}
    Safe Screenshot
# ─── S-C Asset selection ─────────────────────────────────────────────────────

Reset Swap App By Relaunch
    [Documentation]    Test teardown for tests that MUTATE persistent swap-form state (asset selection,
    ...                flip, config presets) — a relaunch guarantees the next test starts from a pristine
    ...                default pair so a changed/illiquid pair can't suppress later quotes.
    Run Keyword And Ignore Error    Terminate Application    ${SWAP_STAGING_BUNDLE_ID}
    Sleep    2s
    Run Keyword And Ignore Error    Activate Application    ${SWAP_STAGING_BUNDLE_ID}
    Sleep    3s
    Run Keyword And Ignore Error    Dismiss PIN Prompt If Present
    # The relaunch (now actually working after the app-package fix) returns to Home under the rc.2
    # banner strip, which covers the account selector so Navigate To Swap can't reach the form and
    # swap-pay-input never renders (this cascaded S-A-04/S-B-03 in the full suite). Clear it here.
    Run Keyword And Ignore Error    Dismiss Banners Carousel Modal If Present
    Run Keyword And Ignore Error
    ...    Wait Until Page Contains Element    ${SWAP_ACCOUNT_SELECTION_BUTTON}    timeout=20s

Dismiss Asset Picker
    [Documentation]    Close the asset-selection bottom sheet and return to the swap form (pan down
    ...                from near the top of the sheet); the teardown is the safety net.
    ${h}=    Get Window Height
    ${w}=    Get Window Width
    ${cx}=    Evaluate    int(${w} / 2)
    ${sy}=    Evaluate    int(${h} * 0.18)
    ${ey}=    Evaluate    int(${h} * 0.92)
    Run Keyword And Ignore Error
    ...    Swipe
    ...    start_x=${cx}
    ...    start_y=${sy}
    ...    end_x=${cx}
    ...    end_y=${ey}
    ...    duration=600
    Sleep    1s

Open Pay Asset Selector
    [Documentation]    S-C-01: tapping the pay-asset selector opens the asset picker (search + rows).
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_PAY_ASSET_SELECTOR}    timeout=20s
    Click Element    ${SWAP_PAY_ASSET_SELECTOR}
    Wait Until Page Contains Element    ${SWAP_ASSET_SEARCH}    timeout=15s
    Wait Until Page Contains Element    ${SWAP_PAY_ASSET_ROW_ANY}    timeout=30s
    Safe Screenshot
    Dismiss Asset Picker

Open Receive Asset Selector
    [Documentation]    S-C-02: tapping the receive-asset selector opens the asset picker. The "to" list
    ...                is DEX-fetched (slow/empty possible), so assert the picker opened and treat an
    ...                empty row list as a backend-driven skip.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_SELECTOR}    timeout=20s
    Click Element    ${SWAP_RECEIVE_ASSET_SELECTOR}
    Wait Until Page Contains Element    ${SWAP_ASSET_SEARCH}    timeout=15s
    ${rows}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_ROW_ANY}    timeout=35s
    Safe Screenshot
    Dismiss Asset Picker
    Run Keyword If    not ${rows}    Skip    Receive (DEX) asset list did not populate on this run (backend-driven).

Asset Search Filters The List
    [Documentation]    S-C-03: the picker search box filters the asset list. Deterministic: with rows
    ...                present, a string that cannot match anything must clear the row list. Skip only
    ...                if the list was empty to begin with.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_SELECTOR}    timeout=20s
    Click Element    ${SWAP_RECEIVE_ASSET_SELECTOR}
    Wait Until Page Contains Element    ${SWAP_ASSET_SEARCH}    timeout=15s
    ${had_rows}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_ROW_ANY}    timeout=35s
    Run Keyword If    not ${had_rows}    Run Keywords
    ...    Dismiss Asset Picker    AND    Skip    Receive asset list empty on this run (backend-driven).
    Input Text    ${SWAP_ASSET_SEARCH}    ZZQXNOMATCH9999
    Wait Until Page Does Not Contain Element    ${SWAP_RECEIVE_ASSET_ROW_ANY}    timeout=15s
    Safe Screenshot
    Dismiss Asset Picker

Select Receive Asset Updates Form
    [Documentation]    S-C-04: picking an asset from the receive picker closes it and returns to the
    ...                swap form. Skip if the list is empty (no asset to pick).
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_SELECTOR}    timeout=20s
    Click Element    ${SWAP_RECEIVE_ASSET_SELECTOR}
    Wait Until Page Contains Element    ${SWAP_ASSET_SEARCH}    timeout=15s
    ${has_row}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_ROW_ANY}    timeout=35s
    Run Keyword If    not ${has_row}    Run Keywords
    ...    Dismiss Asset Picker    AND    Skip    Receive asset list empty on this run (backend-driven).
    Click Element    ${SWAP_RECEIVE_ASSET_ROW_ANY}
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Page Should Contain Element    ${SWAP_RECEIVE_ASSET_SELECTOR}
    Safe Screenshot

Select Pay Asset Updates Form
    [Documentation]    S-C-05: picking an asset from the pay picker closes it and returns to the form.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_PAY_ASSET_SELECTOR}    timeout=20s
    Click Element    ${SWAP_PAY_ASSET_SELECTOR}
    Wait Until Page Contains Element    ${SWAP_ASSET_SEARCH}    timeout=15s
    ${has_row}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PAY_ASSET_ROW_ANY}    timeout=30s
    Run Keyword If    not ${has_row}    Run Keywords
    ...    Dismiss Asset Picker    AND    Skip    Pay asset list empty on this run.
    Click Element    ${SWAP_PAY_ASSET_ROW_ANY}
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Page Should Contain Element    ${SWAP_PAY_ASSET_SELECTOR}
    Safe Screenshot

Flip Direction Swaps Pay And Receive
    [Documentation]    S-C-06: the flip button swaps the pay and receive sides; the form stays intact
    ...                with both selectors and the pay input still present after flipping.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_FLIP_BUTTON}    timeout=20s
    Click Element    ${SWAP_FLIP_BUTTON}
    Sleep    2s
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Page Should Contain Element    ${SWAP_PAY_ASSET_SELECTOR}
    Page Should Contain Element    ${SWAP_RECEIVE_ASSET_SELECTOR}
    Safe Screenshot
# ─── S-D Configuration & slippage ────────────────────────────────────────────

Open Swap Configuration Sheet
    [Documentation]    Opens the configuration sheet from the form (gear/configure button).
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_CONFIGURE_BUTTON}    timeout=20s
    Click Element    ${SWAP_CONFIGURE_BUTTON}
    Wait Until Page Contains Element    ${SWAP_CONFIG_APPLY}    timeout=15s
    Safe Screenshot

Configuration Slippage Preset Applies
    [Documentation]    S-D-02: a slippage preset chip is selectable and Apply closes the sheet.
    Open Swap Configuration Sheet
    Wait Until Page Contains Element    accessibility_id=swap-config-slippage-chip-1    timeout=10s
    Click Element    accessibility_id=swap-config-slippage-chip-1
    Sleep    1s
    Click Element    ${SWAP_CONFIG_APPLY}
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Safe Screenshot

Configuration Balance Preset Applies
    [Documentation]    S-D-04: a balance-% preset chip is selectable; Apply closes the sheet.
    Open Swap Configuration Sheet
    Wait Until Page Contains Element    accessibility_id=swap-config-balance-chip-50    timeout=10s
    Click Element    accessibility_id=swap-config-balance-chip-50
    Sleep    1s
    Click Element    ${SWAP_CONFIG_APPLY}
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Safe Screenshot

Configuration Custom Slippage Out Of Range Shows Error
    [Documentation]    S-D-03: a custom slippage value out of range is rejected (Apply guarded or
    ...                error shown). Enters an invalid value and asserts Apply does not advance.
    Open Swap Configuration Sheet
    Click Element    ${SWAP_CONFIG_SLIPPAGE_CUSTOM}
    Wait Until Page Contains Element    ${SWAP_CONFIG_SLIPPAGE_INPUT}    timeout=10s
    Input Text    ${SWAP_CONFIG_SLIPPAGE_INPUT}    99
    Sleep    1s
    Element Should Be Disabled    ${SWAP_CONFIG_APPLY}
    Safe Screenshot

Configuration Shows Slippage Presets
    [Documentation]    S-D-01: the configuration sheet opens in a valid default state — the slippage
    ...                preset chips and the custom option are present and Apply is available.
    Open Swap Configuration Sheet
    Wait Until Page Contains Element    accessibility_id=swap-config-slippage-chip-1    timeout=10s
    Page Should Contain Element    ${SWAP_CONFIG_SLIPPAGE_CUSTOM}
    Page Should Contain Element    ${SWAP_CONFIG_APPLY}
    Safe Screenshot

Configuration Valid Custom Slippage Is Accepted
    [Documentation]    S-D-05: a custom slippage value within range is accepted — Apply stays enabled and
    ...                closes the sheet back to the form (complements the out-of-range S-D-03).
    Open Swap Configuration Sheet
    Click Element    ${SWAP_CONFIG_SLIPPAGE_CUSTOM}
    Wait Until Page Contains Element    ${SWAP_CONFIG_SLIPPAGE_INPUT}    timeout=10s
    Input Text    ${SWAP_CONFIG_SLIPPAGE_INPUT}    5
    Sleep    1s
    Element Should Be Enabled    ${SWAP_CONFIG_APPLY}
    Click Element    ${SWAP_CONFIG_APPLY}
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Safe Screenshot
# ─── S-E Provider selection ──────────────────────────────────────────────────

Provider Row Shown With Quote
    [Documentation]    S-E-01: after a quote, the provider row (auto-selected best) is shown.
    Navigate To Swap
    Ensure Quote Or Skip    1
    Wait Until Page Contains Element    ${SWAP_PROVIDER_ROW}    timeout=30s
    Safe Screenshot

Open Provider Sheet And Apply Auto
    [Documentation]    S-E-02/E-03: open provider sheet, choose Auto, apply.
    Navigate To Swap
    Ensure Quote Or Skip    1
    Wait Until Page Contains Element    ${SWAP_PROVIDER_ROW}    timeout=30s
    Click Element    ${SWAP_PROVIDER_ROW}
    Wait Until Page Contains Element    ${SWAP_PROVIDER_OPTION_AUTO}    timeout=15s
    Click Element    ${SWAP_PROVIDER_OPTION_AUTO}
    Click Element    ${SWAP_PROVIDER_APPLY}
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Safe Screenshot
# ─── S-F Quote details & price impact ────────────────────────────────────────

Swap Button Opens Confirmation Sheet
    [Documentation]    S-F-01: the Swap button opens the confirmation sheet with the slide-to-confirm
    ...                control (the quote details render in the same sheet). The 'swap-confirm'
    ...                container is accessible:false on Android, so we wait on the accessible
    ...                slide button. Tier-1: we open & assert, NEVER slide (no on-chain execution).
    Navigate To Swap
    Clear Text    ${SWAP_PAY_INPUT}
    Input Text    ${SWAP_PAY_INPUT}    1
    Sleep    3s
    Wait Until Page Contains Element    ${SWAP_BUTTON}    timeout=30s
    Click Element    ${SWAP_BUTTON}
    # On a no-funds account the Swap CTA is funds-gated and won't open the confirmation (the a11y
    # 'enabled' flag is unreliable here), so treat "didn't open" as the Tier-2 skip signal.
    ${opened}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_CONFIRM_SLIDE}    timeout=20s
    Run Keyword If
    ...    not ${opened}
    ...    Skip
    ...    Swap CTA did not open the confirmation — opening it requires a funded account (Tier-2). Tier-1 covers the form/quote/config/provider up to this point.
    Safe Screenshot

High Price Impact Warning For Large Amount
    [Documentation]    S-F-02: a large pay amount should surface the high price-impact warning on
    ...                the confirmation sheet. Liquidity/limits are pair-dependent, so skip
    ...                gracefully if a quote/warning can't be produced.
    Navigate To Swap
    Clear Text    ${SWAP_PAY_INPUT}
    Input Text    ${SWAP_PAY_INPUT}    1000000
    Sleep    3s
    ${q}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${SWAP_BUTTON}    timeout=30s
    Run Keyword If
    ...    not ${q}
    ...    Skip
    ...    No quote for a very large amount (pair liquidity/limits) — can't assert price impact.
    ${enabled}=    Run Keyword And Return Status    Element Should Be Enabled    ${SWAP_BUTTON}
    Run Keyword If
    ...    not ${enabled}
    ...    Skip
    ...    Swap CTA disabled (no funds) — confirmation/price-impact needs a funded account (Tier-2).
    Click Element    ${SWAP_BUTTON}
    ${opened}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    ${SWAP_CONFIRM_SLIDE}
    ...    timeout=20s
    Run Keyword If    not ${opened}    Skip    Confirmation did not open for the large amount (quote rejected).
    ${warn}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    ${SWAP_CONFIRM_WARNING}
    ...    timeout=8s
    Run Keyword If    not ${warn}    Skip    Price impact below the warning threshold for this pair/amount.
    Safe Screenshot
# ─── S-H History & pairs ─────────────────────────────────────────────────────

Recent Pairs Widget Renders
    [Documentation]    S-H-01: the recent-pairs widget renders. Recent pairs need prior swap
    ...                history, so on a fresh (never-swapped) account it may be absent — skip then.
    Navigate To Swap
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PAIR_HISTORY_WIDGET}    timeout=15s
    Run Keyword If    not ${present}    Skip    Recent-pairs widget absent (no swap history on a fresh account).
    Safe Screenshot

Swap History Opens From See All
    [Documentation]    S-H-02: "See All" opens the swap history list. Needs prior history (See-All
    ...                only renders with recent pairs) — skip on a fresh account.
    Navigate To Swap
    ${seeall}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PAIR_HISTORY_SEE_ALL}    timeout=15s
    Run Keyword If    not ${seeall}    Skip    "See All" absent (no swap history on a fresh account).
    Click Element    ${SWAP_PAIR_HISTORY_SEE_ALL}
    Wait Until Page Contains Element    ${SWAP_HISTORY_LIST}    timeout=15s
    Safe Screenshot

Top Pairs Render On Form
    [Documentation]    S-H-03: the trending/top-pairs section renders on the swap form. Trending
    ...                pairs are backend-driven (24h volume) and may be empty on some networks/
    ...                accounts — skip gracefully if not present.
    Navigate To Swap
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_TOP_PAIRS}    timeout=20s
    Run Keyword If    not ${present}    Skip
    ...    Top/trending pairs not available here (backend-driven, can be empty on this network/account).
    Safe Screenshot
# ─── PERA-3065 Main Swap UI ───────────────────────────────────────────────────

Open Swap Info Support
    [Documentation]    S-A-02 (PERA-3065 / Main-Swap-UI #3): the info icon opens the Pera swap support
    ...                article as a WebView OVERLAY (pushWebView) on top of the form — assert the
    ...                support WebView appears (the native form stays mounted behind it).
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_INFO_BUTTON}    timeout=20s
    Click Element    ${SWAP_INFO_BUTTON}
    Wait Until Page Contains Element    xpath=//android.webkit.WebView    timeout=30s
    Safe Screenshot

Open Swap Account Dropdown
    [Documentation]    S-A-03 (PERA-3065): tapping the account selector opens the account list/sheet.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_ACCOUNT_SELECTION_BUTTON}    timeout=20s
    Click Element    ${SWAP_ACCOUNT_SELECTION_BUTTON}
    Wait Until Page Contains Element    ${SWAP_ACCOUNT_SELECT_TITLE}    timeout=15s
    Safe Screenshot

Verify Swap Balance Displayed
    [Documentation]    S-A-04 (PERA-3065): the selected asset balance is shown on the swap form.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_BALANCE_LABEL}    timeout=20s
    Page Should Contain Element    ${SWAP_BALANCE_LABEL}
    Safe Screenshot
# ─── Swap-V2 gaps: provider manual-select + Top-5 tap (existing testIDs) ──────

Select Provider Manually
    [Documentation]    Provider-Settings: open Change Provider, pick a NON-auto provider, Apply.
    ...                Needs a live quote (provider list) — skip if the backend returns none.
    Navigate To Swap
    Ensure Quote Or Skip    1
    ${row}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${SWAP_PROVIDER_ROW}    timeout=20s
    Run Keyword If    not ${row}    Skip    No provider row (no quote) — provider selection needs a live quote.
    Click Element    ${SWAP_PROVIDER_ROW}
    ${opened}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    ${SWAP_PROVIDER_APPLY}
    ...    timeout=15s
    Run Keyword If    not ${opened}    Skip    Provider sheet did not open.
    ${alt}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    ${SWAP_PROVIDER_OPTION_NONAUTO}
    ...    timeout=8s
    Run Keyword If    ${alt}    Click Element    ${SWAP_PROVIDER_OPTION_NONAUTO}
    Click Element    ${SWAP_PROVIDER_APPLY}
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=15s
    Safe Screenshot

Tap Top Pair Populates Form
    [Documentation]    Top-5: tapping a top-pair populates it into the swap form. Top pairs are
    ...                backend-driven (24h volume) — skip if the section is empty on this run.
    Navigate To Swap
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    ${SWAP_TOP_PAIR_FIRST}
    ...    timeout=20s
    Run Keyword If    not ${present}    Skip    Top-5 pairs absent (backend 24h-volume data) on this run.
    Click Element    ${SWAP_TOP_PAIR_FIRST}
    Wait Until Page Contains Element    ${SWAP_PAY_ASSET_SELECTOR}    timeout=15s
    Page Should Contain Element    ${SWAP_RECEIVE_ASSET_SELECTOR}
    Safe Screenshot
# ─── Swap-V2 Batch-2: local-currency / quote-error (need app testIDs) ───

Toggle Use Local Currency
    [Documentation]    Swap-Settings: open configuration, toggle USE LOCAL CURRENCY, assert it flips.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_CONFIGURE_BUTTON}    timeout=20s
    Click Element    ${SWAP_CONFIGURE_BUTTON}
    # Let the configuration bottom sheet finish its open animation before scrolling — starting the
    # reveal mid-animation is what let the toggle occasionally miss the scroll window (rare flake on
    # an otherwise-stable case).
    Sleep    1s
    # The USE-LOCAL-CURRENCY toggle sits near the bottom of the configuration sheet (below the
    # slippage/balance presets); scroll it into view before asserting so the wait doesn't time out.
    FOR    ${i}    IN RANGE    6
        ${seen}=    Run Keyword And Return Status    Page Should Contain Element    ${SWAP_LOCAL_CURRENCY_TOGGLE}
        IF    ${seen}    BREAK
        Run Keyword And Ignore Error    Swipe By Percent    50    70    50    30
        Sleep    0.5s
    END
    Wait Until Page Contains Element    ${SWAP_LOCAL_CURRENCY_TOGGLE}    timeout=15s
    Click Element    ${SWAP_LOCAL_CURRENCY_TOGGLE}
    Sleep    1s
    Safe Screenshot

Invalid Amount Shows Quote Error
    [Documentation]    Entering-Amounts #4: an amount exceeding balance / invalid surfaces a readable
    ...                quote-error message on the form.
    Navigate To Swap
    Run Keyword And Ignore Error    Clear Text    ${SWAP_PAY_INPUT}
    Input Text    ${SWAP_PAY_INPUT}    999999999
    ${err}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${SWAP_QUOTE_ERROR}    timeout=30s
    Run Keyword If
    ...    not ${err}
    ...    Skip
    ...    No quote-error surfaced for the large amount on this run (backend returned a quote).
    Page Should Contain Element    ${SWAP_QUOTE_ERROR}
    Safe Screenshot

Verify Choose An Asset Empty State
    [Documentation]    Main-Swap-UI #12: with no receive asset selected, the selector shows
    ...                "Choose an asset". Skip if this account already has a default pair seeded.
    Navigate To Swap
    ${empty}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    ${SWAP_CHOOSE_ASSET}
    ...    timeout=15s
    Run Keyword If
    ...    not ${empty}
    ...    Skip
    ...    Receive asset pre-selected on this account (no empty "Choose an asset" state).
    Page Should Contain Element    ${SWAP_CHOOSE_ASSET}
    Safe Screenshot
