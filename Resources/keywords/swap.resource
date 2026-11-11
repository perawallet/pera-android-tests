*** Settings ***
Library     AppiumLibrary
Library     Collections
Resource    ../locators/swap.resource
Resource    ../keywords/common.resource
# For Close Account Switcher: the account-switcher drawer sits open over Home and swallows the
# tap on the Swap tab, so it must be dismissed before navigating (no import cycle - accounts
# does not import swap, and the keyword names do not collide).
Resource    ../keywords/accounts.resource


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
    # Home can be slow to render or still covered by a residual sheet after a prior
    # case; a bare wait here fails the case for the app's timing rather than for the
    # behaviour under test. Recover once, the same way the teardown does.
    ${home}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_ACCOUNT_SELECTION_BUTTON}    timeout=30s
    IF    not ${home}
        Run Keyword And Ignore Error    Reset Swap App By Relaunch
        Wait Until Page Contains Element    ${SWAP_ACCOUNT_SELECTION_BUTTON}    timeout=40s
    END
    # A device probe on this build shows the tab bar present both after launch and after a
    # relaunch, so a missing Swap tab means the app is wedged on some other screen rather than
    # the tab being gone. Recover the same way the account-selector wait above does — without
    # this, one wedged case took 13 of 15 down with it.
    ${tab}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_TAB}    timeout=20s
    IF    not ${tab}
        Run Keyword And Ignore Error    Reset Swap App By Relaunch
        Wait Until Page Contains Element    ${SWAP_TAB}    timeout=30s
    END
    # The account-switcher drawer can be left open over Home (pw_drawer_content); close it first so the
    # Swap-tab tap is not aimed at a covered tab. The real first-tap blocker is the consent scrim handled
    # just below (PER-3019) — a device probe on 2026-11-06 saw Swap tapped with account_screen unchanged.
    Run Keyword And Ignore Error    Close Account Switcher
    # v7.2.0's analytics-consent sheet renders a few seconds after Home with a full-screen scrim
    # that eats the Swap-tab tap (the tab is present behind it, so the wait above passes, then the
    # tap no-ops and swap-pay-input never loads). The consent handler's own history: this sheet cost
    # 154 failures naming swap-pay-input. Decline it here, at the tap point, before tapping the tab.
    Run Keyword And Ignore Error    Dismiss Analytics Consent If Present
    Run Keyword And Ignore Error    Dismiss Blocking Overlays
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
    # Assert the VALUE, not just the element. "Populates the receive amount" was previously proven by
    # the element existing, so a quote of 0, an empty field or a spinner stuck mid-fetch all passed —
    # which is the whole class of bug this case exists to catch.
    ${raw}=    Get Text    ${SWAP_RECEIVE_AMOUNT}
    ${num}=    Extract First Number    ${raw}
    Run Keyword If    $num is None    Fail
    ...    Receive amount is not a readable number: "${raw}" — the quote did not populate.
    Should Be True
    ...    ${num} > 0
    ...    Quote returned a receive amount of ${num} for a pay amount of 1 — a populated quote must be greater than zero.
    Safe Screenshot

Swap Button Appears With Valid Quote
    [Documentation]    S-B-07: once a quote is present, the Swap CTA renders/enables.
    ...
    ...                "A quote is present" has to mean a quote with a NUMBER in it. Ensure Quote Or
    ...                Skip only waits for the receive-amount ELEMENT to exist, so a spinner stuck
    ...                mid-fetch, an empty field or a quote of 0 all satisfied the precondition —
    ...                and this case then proved the CTA appears with no valid quote behind it,
    ...                which is the opposite of what it claims.
    Navigate To Swap
    Ensure Quote Or Skip    1
    ${raw}=    Get Text    ${SWAP_RECEIVE_AMOUNT}
    ${num}=    Extract First Number    ${raw}
    Run Keyword If    $num is None    Fail
    ...    Receive amount is not a readable number: "${raw}" — there is no valid quote for this case to test against.
    Should Be True
    ...    $num > 0
    ...    Receive amount is ${num} — a valid quote must be greater than zero, so the CTA assertion would prove nothing.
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
    # A pushed WebView (S-A-02's support article) sits OVER the form while the native form stays
    # mounted behind it, so account_selection_button is still in the page source and the health
    # check below reads "clean" — then the next case taps into the WebView. Full-suite rc.3 caught
    # exactly that: S-A-03 opened the account drawer fine, and S-A-06 later could not, because
    # S-A-02 ran in between and left its overlay up. Presence is not foreground; dismiss it first.
    ${webview}=    Run Keyword And Return Status
    ...    Page Should Contain Element    xpath=//android.webkit.WebView
    IF    ${webview}
        FOR    ${i}    IN RANGE    3
            Run Keyword And Ignore Error    common.Robust Back
            Sleep    1s
            ${still}=    Run Keyword And Return Status
            ...    Page Should Contain Element    xpath=//android.webkit.WebView
            IF    not ${still}    BREAK
        END
    END
    ${ok}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_ACCOUNT_SELECTION_BUTTON}    timeout=8s
    # Still-present WebView means Back did not clear it; force the relaunch path rather than
    # handing the next case a screen it cannot tap.
    ${webview_left}=    Run Keyword And Return Status
    ...    Page Should Contain Element    xpath=//android.webkit.WebView
    ${ok}=    Evaluate    ${ok} and not ${webview_left}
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
    ...
    ...                An absent CTA is also what an untouched form shows, so the CTA alone never
    ...                separated "0 produced no quote" from "the 0 never reached the field". Two
    ...                checks make it a real case: the field carries no non-zero digit, and — the
    ...                money half — no live receive amount is left on the form.
    Navigate To Swap
    Clear Text    ${SWAP_PAY_INPUT}
    Input Text    ${SWAP_PAY_INPUT}    0
    Sleep    3s
    ${typed}=    Get Text    ${SWAP_PAY_INPUT}
    Should Match Regexp    ${typed}    ^[^1-9]*$
    ...    msg=The pay input reads "${typed}" after typing 0 — it holds an amount this case never entered.
    Page Should Not Contain Element    ${SWAP_BUTTON}
    ...    message=A Swap CTA is offered for a pay amount of 0.
    Assert No Live Quote Value    a pay amount of 0
    Safe Screenshot

Clearing Amount Clears Quote
    [Documentation]    S-B-05: after a quote, clearing the pay amount removes the quote/Swap CTA.
    ...
    ...                Both halves need a value. Before: the quote has to be a real number, or
    ...                "cleared" is measured against nothing. After: the receive amount has to be
    ...                gone or zero — a CTA that disappears while a stale quote stays on screen is
    ...                exactly the defect this case exists to catch, and the CTA check alone could
    ...                not see it.
    Navigate To Swap
    Ensure Quote Or Skip    1
    Wait Until Page Contains Element    ${SWAP_BUTTON}    timeout=30s
    ${before_raw}=    Get Text    ${SWAP_RECEIVE_AMOUNT}
    ${before}=    Extract First Number    ${before_raw}
    Run Keyword If
    ...    $before is None or $before <= 0
    ...    Skip
    ...    No readable quote to clear on this run (receive amount read "${before_raw}") — backend / liquidity, not an app defect.
    Clear Text    ${SWAP_PAY_INPUT}
    Sleep    2s
    ${typed}=    Get Text    ${SWAP_PAY_INPUT}
    Should Match Regexp
    ...    ${typed}
    ...    ^[^1-9]*$
    ...    msg=The pay input still reads "${typed}" after Clear Text — the amount was never cleared, so everything below tests nothing.
    Page Should Not Contain Element    ${SWAP_BUTTON}
    ...    message=The Swap CTA is still offered after the pay amount was cleared.
    Assert No Live Quote Value    a cleared pay amount (the quote was ${before_raw})
    Safe Screenshot

Invalid Amount Shows No Swap CTA
    [Documentation]    S-B-02: a non-numeric / malformed pay amount produces no quote, so the Swap CTA
    ...                is not shown (the input is numeric-only; garbage is filtered/ignored).
    ...
    ...                An absent CTA is also what an untouched form shows, so the case has to prove the
    ...                garbage was actually DELIVERED before the absence means anything.
    ...
    ...                It used to prove that by asserting the field FILTERED "abc" — and that assertion
    ...                was false. The app does not filter, on purpose: normalizeDecimalInput's own
    ...                comment says "non-numeric input is left untouched so it still fails Decimal
    ...                parsing downstream", and the field is guarded by keyboardType='decimal-pad', a
    ...                keyboard with no letters on it. Appium's Input Text bypasses that keyboard, so
    ...                the suite was typing something no user can type and then calling the result an
    ...                app defect. Reported as written it would have sent the app team after nothing.
    ...
    ...                So the assertion is inverted: the text being RETAINED is what proves it was
    ...                delivered, and the CTA's absence after that is the real guarantee.
    Navigate To Swap
    Clear Text    ${SWAP_PAY_INPUT}
    Input Text    ${SWAP_PAY_INPUT}    abc
    Sleep    3s
    ${typed}=    Get Text    ${SWAP_PAY_INPUT}
    Should Contain
    ...    ${typed}
    ...    abc
    ...    The pay input never received "abc" (it reads "${typed}"), so an absent Swap CTA proves nothing — the form was simply never given a bad amount.
    Page Should Not Contain Element    ${SWAP_BUTTON}
    ...    message=A Swap CTA is offered for a pay amount of "${typed}".
    Assert No Live Quote Value    a non-numeric pay amount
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
    [Documentation]    Close the asset-selection bottom sheet and return to the swap form.
    Dismiss Open Bottom Sheet

Dismiss Open Bottom Sheet
    [Documentation]    Pan any open @gorhom sheet down off-screen (asset picker, provider, config)
    ...                and return to the form; the suite teardown is the safety net.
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
    # No rows is ambiguous on its own: an empty DEX response and a stale row locator look
    # identical, and the list renders no empty state until a search filter is applied. So force
    # one. With a filter the app MUST render either matching rows or "No Matching Assets"; a
    # picker that renders neither is broken, and skipping there hid that for good.
    IF    not ${rows}
        Input Text    ${SWAP_ASSET_SEARCH}    USD
        Sleep    2s
        ${filtered}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_ROW_ANY}    timeout=15s
        ${empty_state}=    Run Keyword And Return Status
        ...    Page Should Contain Text    No Matching Assets
        Dismiss Asset Picker
        Run Keyword If    not ${filtered} and not ${empty_state}    Fail
        ...    Asset picker rendered neither rows nor the "No Matching Assets" empty state — the list is broken.
        Skip    Receive (DEX) asset list is genuinely empty for this search on this run (backend-driven).
    END
    Dismiss Asset Picker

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
    Wait Until Page Contains Element
    ...    xpath=//*[@resource-id='swap-config-slippage-chip-1' or @content-desc='swap-config-slippage-chip-1']
    ...    timeout=10s
    Click Element
    ...    xpath=//*[@resource-id='swap-config-slippage-chip-1' or @content-desc='swap-config-slippage-chip-1']
    Sleep    1s
    Click Element    ${SWAP_CONFIG_APPLY}
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Safe Screenshot

Configuration Balance Preset Applies
    [Documentation]    S-D-04: the 50% balance preset chip puts 50 in the balance-percentage field,
    ...                and Apply closes the sheet.
    ...
    ...                It used to tap the chip and assert only that the sheet closed, which a chip
    ...                wired to nothing passes. The chip is not a separate control from the field:
    ...                BalancePercentageSection gives each preset
    ...                onPress={() => onTextChange(String(preset))}, so pressing 50% IS a write of
    ...                "50" into swap-config-balance-input — the same field S-D-07 reads back after
    ...                typing into it. Reading it here asserts the press actually carried its
    ...                percentage.
    ...
    ...                The resulting pay amount is balance-dependent (0 on an unfunded account), so
    ...                as in S-D-07 the value asserted is the one the field holds, not the one it
    ...                computes.
    Open Swap Configuration Sheet
    Wait Until Page Contains Element
    ...    xpath=//*[@resource-id='swap-config-balance-chip-50' or @content-desc='swap-config-balance-chip-50']
    ...    timeout=10s
    Click Element
    ...    xpath=//*[@resource-id='swap-config-balance-chip-50' or @content-desc='swap-config-balance-chip-50']
    Sleep    1s
    ${held}=    Get Text    ${SWAP_CONFIG_BALANCE_INPUT}
    ${pct}=    Extract First Number    ${held}
    Should Be True    $pct is not None
    ...    The balance field shows no readable percentage after the 50% chip was pressed: "${held}".
    Should Be True    $pct == 50
    ...    The 50% chip left the balance percentage at ${pct} — the chip did not apply its own value.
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
    Expect Element    ${SWAP_CONFIG_APPLY}    disabled
    Safe Screenshot

Configuration Shows Slippage Presets
    [Documentation]    S-D-01: the configuration sheet opens in a valid default state — the slippage
    ...                preset chips and the custom option are present and Apply is available.
    Open Swap Configuration Sheet
    Wait Until Page Contains Element
    ...    xpath=//*[@resource-id='swap-config-slippage-chip-1' or @content-desc='swap-config-slippage-chip-1']
    ...    timeout=10s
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
    Expect Element    ${SWAP_CONFIG_APPLY}    enabled
    Click Element    ${SWAP_CONFIG_APPLY}
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Safe Screenshot
# ─── S-E Provider selection ──────────────────────────────────────────────────

Provider Row Shown With Quote
    [Documentation]    S-E-01: after a quote, the provider row (auto-selected best) is shown.
    ...
    ...                "Shown" has to mean shown WITH A RATE — see Assert Provider Row Quotes A
    ...                Price for why the element alone proved nothing.
    Navigate To Swap
    Ensure Quote Or Skip    1
    Wait Until Page Contains Element    ${SWAP_PROVIDER_ROW}    timeout=30s
    Assert Provider Row Quotes A Price    on the auto-selected provider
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
    # Applying a provider has to leave a usable quote behind. Ending on the pay input existing was
    # true even when the apply wiped the quote off the form.
    Assert Provider Row Quotes A Price    after applying Auto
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
    ${enabled}=    Run Keyword And Return Status    Element State Is    ${SWAP_BUTTON}    enabled
    Run Keyword If
    ...    not ${enabled}
    ...    Skip
    ...    Swap CTA disabled (no funds) — confirmation/price-impact needs a funded account (Tier-2).
    Click Element    ${SWAP_BUTTON}
    ${opened}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    ${SWAP_CONFIRM_SLIDE}
    ...    timeout=20s
    # A tap on an ENABLED Swap CTA must produce something: the confirmation, or a visible quote
    # error when the backend rejects the amount. Neither means the tap silently did nothing,
    # which is a defect - and skipping on it reported that silence as a healthy run.
    ${rejected}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_QUOTE_ERROR}    timeout=8s
    Run Keyword If    not ${opened} and not ${rejected}    Fail
    ...    Enabled Swap CTA opened neither the confirmation nor a quote error — the tap did nothing.
    Run Keyword If    not ${opened}    Skip    Backend rejected the large amount with a quote error.
    ${warn}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    ${SWAP_CONFIRM_WARNING}
    ...    timeout=8s
    Run Keyword If    not ${warn}    Skip    Price impact below the warning threshold for this pair/amount.
    # Read the warning. The element existing only proved a warning SLOT rendered — a blank one
    # tells the user nothing about their money while this case reported the protection as working.
    ${warn_text}=    Get Text    ${SWAP_CONFIRM_WARNING}
    Should Not Be Empty    ${warn_text}
    ...    The price-impact warning rendered with nothing in it — the user is shown a blank warning.
    Should Match Regexp    ${warn_text}    [A-Za-z]
    ...    msg=The price-impact warning reads "${warn_text}" — a readable warning has words in it.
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

Swap History Pair Strip Is Absent Without Swap History
    [Documentation]    S-H-03: the pair strip above the swap form shows the pairs THIS account has
    ...                already swapped on the selected chain, and renders nothing when there are
    ...                none. A fund-free wallet has swapped nothing, so the assertion is that the
    ...                strip is absent and the form is still usable without it.
    ...
    ...                This used to assert a global "Top 5 Swaps" section and skip when it was
    ...                missing. PERA-5921 replaced that with per-account history, so the old case
    ...                skipped on every run - green, and testing nothing.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_PAY_ASSET_SELECTOR}    timeout=20s
    Page Should Not Contain Element    ${SWAP_PAIR_HISTORY_WIDGET}
    ...    message=The pair strip rendered on an account with no swap history.
    Page Should Contain Element    ${SWAP_RECEIVE_ASSET_SELECTOR}
    Safe Screenshot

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
    # The locator matches any element whose text contains "Balance", so the old existence check was
    # satisfied by the LABEL alone — the row could show "Balance" with no figure at all and still
    # pass. Read the text and require an actual number in it.
    # Read the label AND its sibling: the figure lives in a separate text node, so reading the
    # label alone returns "Balance: " and nothing else.
    ${label}=    Get Text    ${SWAP_BALANCE_LABEL}
    ${sibling}=    Run Keyword And Ignore Error    Get Text    ${SWAP_BALANCE_VALUE}
    ${sibling_text}=    Set Variable If    '${sibling}[0]' == 'PASS'    ${sibling}[1]    ${EMPTY}
    ${raw}=    Set Variable    ${label}${sibling_text}
    ${num}=    Extract First Number    ${raw}
    Run Keyword If    $num is None    Fail
    ...    Swap balance shows no numeric value — label="${label}" value="${sibling_text}".
    Should Be True    ${num} >= 0
    ...    Swap balance parsed as ${num}; a displayed balance can never be negative.
    Safe Screenshot
# ─── Swap-V2 gaps: provider manual-select + Top-5 tap (existing testIDs) ──────

Select Provider Manually
    [Documentation]    Provider-Settings: open Change Provider, pick a NON-auto provider, Apply.
    ...                Needs a live quote (provider list) — skip if the backend returns none.
    Navigate To Swap
    Ensure Quote Or Skip    1
    ${row}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${SWAP_PROVIDER_ROW}    timeout=20s
    Run Keyword If    not ${row}    Skip    No provider row (no quote) — provider selection needs a live quote.
    # Hold the row's text so the selection can be proven to have CHANGED something. Two providers
    # quoting a byte-identical row would read as a failure here; that is rare enough to be worth
    # knowing about, and the message says so.
    ${before}=    Get Text    ${SWAP_PROVIDER_ROW}
    Click Element    ${SWAP_PROVIDER_ROW}
    ${opened}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    ${SWAP_PROVIDER_APPLY}
    ...    timeout=15s
    # Fail, not Skip: the precondition (a live quote) was established above, so the sheet is
    # required to open. Skipping here reported a broken flow as a healthy run.
    Run Keyword If
    ...    not ${opened}
    ...    Fail
    ...    Provider sheet did not open after the tap, with the live quote its precondition needs already confirmed above — that is a product defect, not a missing precondition.
    ${alt}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    ${SWAP_PROVIDER_OPTION_NONAUTO}
    ...    timeout=8s
    Run Keyword If    ${alt}    Click Element    ${SWAP_PROVIDER_OPTION_NONAUTO}
    Click Element    ${SWAP_PROVIDER_APPLY}
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=15s
    Assert Provider Row Quotes A Price    after applying a manually chosen provider
    IF    ${alt}
        ${after}=    Get Text    ${SWAP_PROVIDER_ROW}
        Should Not Be Equal
        ...    ${before}
        ...    ${after}
        ...    msg=The provider row still reads "${after}" after a NON-auto provider was applied — either the selection did not take, or both providers quote an identical row.
    END
    Safe Screenshot

Tap Swap History Pair Populates Form
    [Documentation]    S-T-01: tapping a pair the account has swapped before refills both legs of
    ...                the form. Needs an account with at least one settled swap on the selected
    ...                chain - the strip is that account's own history, so a fund-free wallet never
    ...                renders it. Parked on needs-swap-history until a funded run provides one.
    Navigate To Swap
    ${has_history}=    common.Element Is Present    ${SWAP_PAIR_CHIP_FIRST}    20
    Run Keyword If
    ...    not ${has_history}
    ...    Skip
    ...    No pair chips on this account — the recent-pairs strip needs prior swap history, and nothing in this suite creates one. Measured absent on two consecutive runs; the sibling S-H cases already skip on exactly this condition, so failing here was noise, not a finding.
    Click Element    ${SWAP_PAIR_CHIP_FIRST}
    Wait Until Page Contains Element    ${SWAP_PAY_ASSET_SELECTOR}    timeout=15s
    Page Should Contain Element    ${SWAP_RECEIVE_ASSET_SELECTOR}
    Safe Screenshot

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

Read Quote Error Message
    [Documentation]    Returns the quote-error text, or an empty string when it cannot be read.
    ...
    ...                Tries the widest readable surfaces rather than one guessed shape: any
    ...                descendant carrying @text, any descendant carrying @content-desc, then the
    ...                container's own two attributes. Never raises — the caller decides what an
    ...                unreadable value means, which keeps "cannot read it" from being reported as
    ...                "the app rendered nothing".
    ${by_text}=    common.Element Is Present    ${SWAP_QUOTE_ERROR_TEXT}    2
    IF    ${by_text}
        ${t}=    Get Text    ${SWAP_QUOTE_ERROR_TEXT}
        RETURN    ${t}
    END
    ${by_desc}=    common.Element Is Present    ${SWAP_QUOTE_ERROR_DESC}    2
    IF    ${by_desc}
        ${d}=    Get Element Attribute    ${SWAP_QUOTE_ERROR_DESC}    content-desc
        RETURN    ${d}
    END
    ${own}=    Run Keyword And Return Status    Get Text    ${SWAP_QUOTE_ERROR}
    IF    ${own}
        ${o}=    Get Text    ${SWAP_QUOTE_ERROR}
        RETURN    ${o}
    END
    RETURN    ${EMPTY}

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
    # HOW THIS VALUE IS READ, and why the case no longer accuses the app of a blank error.
    #
    # It used to fail with "the user is shown a blank error". That was false. Every branch of
    # useSwapQuoteError returns a t(...) translation — there is no code path that yields an empty
    # message — so the app cannot render a blank error here. What is actually true is that we do
    # not yet know how to READ it on Android:
    #    * Get Text on swap_quote_error itself returns ""    (the testID is on a PWView container,
    #    the message is in a PWText inside it)    — device-measured;
    #    * //android.widget.TextView[@text!=''] under it matched NOTHING — device-measured, and
    #    that was my second guess at the tree shape rather than a measurement. Settling it needs
    #    a page-source dump taken while a quote error is on screen, which needs the backend to
    #    return one.
    #
    # So: assert what is verifiable (the error surfaced), try to read the text as widely as
    # possible, and SKIP the content half when it cannot be read. A skip here is honest and the
    # stable-claim gate keeps it visible — a skip is never recorded as a device PASS, so this case
    # stays in the debt baseline until someone can actually read the message. Failing instead
    # would keep reporting a defect that the app's own source rules out.
    ${err_text}=    Read Quote Error Message
    Run Keyword If
    ...    '${err_text}' == '${EMPTY}'
    ...    Skip
    ...    The quote error surfaced but its text could not be read on Android (container read is empty, descendant read matches nothing). Every useSwapQuoteError branch returns a translated string, so this is a read problem, not a blank error — see the comment above.
    Should Match Regexp    ${err_text}    [A-Za-z]
    ...    msg=The quote error reads "${err_text}" — a readable message has words in it.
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
# ─── Swap-V2 gap coverage (PERA-2795) ────────────────────────────────────────

Verify Account List Sorted By Balance
    [Documentation]    S-A-06: the account list in the swap account picker is ordered by balance,
    ...                highest first. Ordering is only observable with two or more accounts, so a
    ...                single-account wallet skips rather than asserting a vacuous truth.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_ACCOUNT_SELECTION_BUTTON}    timeout=20s
    # Retry the open rather than tapping once. Verified on device: in isolation the picker opens
    # first time and both locators match, but inside the full suite a leftover sheet from an
    # earlier case swallows the tap — the cascade this suite is prone to.
    FOR    ${attempt}    IN RANGE    3
        # Tap Element Onscreen, not Click Element: Appium reports an element below the viewport as
        # displayed=true clickable=true, and tapping its centre then lands on the system navigation
        # bar. On AddAccount that pressed HOME and dropped the app to the launcher, which is the
        # same signature this case shows - three taps that never open the picker.
        Run Keyword And Ignore Error
        ...    common.Tap Element Onscreen    ${SWAP_ACCOUNT_SELECTION_BUTTON}
        ${opened}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${SWAP_ACCOUNT_MENU_OPEN}    timeout=12s
        IF    ${opened}    BREAK
        Log    Account picker did not open (attempt ${attempt}); clearing state and retrying    level=WARN
        Run Keyword And Ignore Error    common.Robust Back
        Run Keyword And Ignore Error    Navigate To Swap
    END
    # Confirm the picker is open before counting: SWAP_ACCOUNT_SELECT_TITLE matches any element
    # whose text contains 'Account', which the swap screen satisfies on its own.
    Wait Until Page Contains Element    ${SWAP_ACCOUNT_MENU_OPEN}    timeout=15s
    # Get Webelements raises when nothing matches rather than returning an empty
    # list, so an unguarded call turns "one account, nothing to order" into a hard
    # failure. Absent rows means the ordering is unobservable, not wrong.
    ${found}    ${rows}=    Run Keyword And Ignore Error    Get Webelements    ${SWAP_ACCOUNT_ROW_ANY}
    ${row_count}=    Run Keyword If    '${found}' == 'PASS'    Get Length    ${rows}
    ...    ELSE    Set Variable    ${0}
    # ZERO rows is impossible on an open picker - the wallet always holds the account being
    # swapped from - so it means the row locator no longer matches what the app renders. Fail
    # on it. Skipping there is what let this case no-op on every run while looking healthy:
    # a skip that cannot tell "precondition genuinely absent" from "this test is broken" is
    # worth nothing. Only ONE row is a real single-account wallet, where ordering is vacuous.
    Run Keyword If    ${row_count} == 0    Fail
    ...    Account picker is open but no rows matched ${SWAP_ACCOUNT_ROW_ANY} — the row testID changed.
    Run Keyword If    ${row_count} < 2    Skip
    ...    Wallet has ${row_count} account row(s) in the picker — ordering needs at least two.
    ${balances}=    Collect Account Balances
    ${count}=    Get Length    ${balances}
    Run Keyword If    ${count} < ${row_count}    Fail
    ...    Read ${count} balance(s) from ${row_count} account rows — the row locator or balance text changed.
    Should Be Sorted Descending    ${balances}
    Safe Screenshot

Collect Account Balances
    [Documentation]    Read the numeric balance from each account row, in list order. Rows that
    ...                expose no parseable number are dropped rather than defaulting to 0, which
    ...                would fabricate an ordering that the screen never showed.
    ${texts}=    Create List
    ${status}    ${els}=    Run Keyword And Ignore Error    Get Webelements    ${SWAP_ACCOUNT_ROW_ANY}
    Run Keyword If    '${status}' != 'PASS'    Return From Keyword    ${texts}
    FOR    ${el}    IN    @{els}
        ${ok}    ${raw}=    Run Keyword And Ignore Error    Get Text    ${el}
        IF    '${ok}' != 'PASS'    CONTINUE
        ${num}=    Extract First Number    ${raw}
        Run Keyword If    $num is not None    Append To List    ${texts}    ${num}
    END
    RETURN    ${texts}

Assert Provider Row Quotes A Price
    [Documentation]    Assert the provider row carries a readable, positive rate.
    ...
    ...                The S-E cases all used to end on the row ELEMENT existing. A row that
    ...                rendered blank, mid-fetch, or quoting zero passed every one of them, which
    ...                is the whole thing a provider row is for. Extract Price rather than Extract
    ...                First Number: a row reads "Vestige V4 0.092281 USDC" and a plain first-number
    ...                scan returns the 4 of "V4".
    [Arguments]    ${context}
    ${raw}=    Get Text    ${SWAP_PROVIDER_ROW}
    ${price}=    Extract Price    ${raw}
    Run Keyword If    $price is None    Fail
    ...    The provider row shows no readable rate ${context}: "${raw}".
    Should Be True    $price > 0
    ...    The provider row quotes a rate of ${price} ${context} — a usable provider must quote more than zero.

Assert No Live Quote Value
    [Documentation]    Assert the form is showing no spendable receive amount.
    ...
    ...                The negative amount cases (S-B-02 / S-B-04 / S-B-05) all used to assert only
    ...                that the Swap CTA was absent. That misses the half that costs money: the CTA
    ...                gone while a stale quote stays on screen. The receive element is allowed to be
    ...                absent OR to hold a zero/unreadable value — what it may not hold is a positive
    ...                number the user could act on.
    [Arguments]    ${context}
    ${absent}=    common.Element Is Absent    ${SWAP_RECEIVE_AMOUNT}
    IF    not ${absent}
        ${raw}=    Get Text    ${SWAP_RECEIVE_AMOUNT}
        ${num}=    Extract First Number    ${raw}
        Should Be True    $num is None or $num == 0
        ...    The form still shows a live receive amount of "${raw}" for ${context}.
    END

Extract Price
    [Documentation]    Pull a DECIMAL amount out of a display string. Prices always carry a
    ...                fractional part, so requiring one skips digits embedded in names — a
    ...                provider row reads "Vestige V4 0.092281 USDC", where a plain
    ...                first-number scan returns the 4 of "V4" rather than the price.
    [Arguments]    ${raw}
    ${num}=    Evaluate
    ...    (lambda m: float(m.group(0).replace(',', '')) if m else None)(__import__('re').search(r'[0-9][0-9,]*[.][0-9]+', r'''${raw}'''))
    RETURN    ${num}

Should Be Sorted Descending
    [Documentation]    Assert a numeric list is non-increasing.
    [Arguments]    ${values}
    ${sorted}=    Evaluate    ${values} == sorted(${values}, reverse=True)
    Should Be True    ${sorted}    Account balances are not in descending order: ${values}

Verify Swap Empty State For Unfunded Asset
    [Documentation]    S-A-07: an account holding none of the pay asset shows the swap empty state
    ...                ("Nothing to swap" / "Balance too low") instead of a quote. On a funded
    ...                account neither renders, so that case skips.
    Navigate To Swap
    ${empty}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_EMPTY_STATE_ANY}    timeout=20s
    Run Keyword If    not ${empty}    Skip
    ...    Pay asset has a balance on this account — no empty state to assert.
    Page Should Contain Element    ${SWAP_EMPTY_STATE_ANY}
    Safe Screenshot

Pay Picker Excludes Unheld Asset
    [Documentation]    S-C-07: the PAY picker lists only assets the account holds, while the RECEIVE
    ...                picker lists the whole tradable set. Asserted differentially against USDC:
    ...                a hit in receive plus a miss in pay is what proves the pay list is filtered.
    ...                A miss in BOTH means the search itself failed, so that skips instead of
    ...                passing on a false negative.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_SELECTOR}    timeout=20s
    Click Element    ${SWAP_RECEIVE_ASSET_SELECTOR}
    Wait Until Page Contains Element    ${SWAP_ASSET_SEARCH}    timeout=15s
    Input Text    ${SWAP_ASSET_SEARCH}    USDC
    ${in_receive}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_ROW_ANY}    timeout=30s
    Dismiss Asset Picker
    Run Keyword If    not ${in_receive}    Skip
    ...    USDC not returned by the receive picker on this run — no baseline to compare the pay list against.
    Wait Until Page Contains Element    ${SWAP_PAY_ASSET_SELECTOR}    timeout=20s
    Click Element    ${SWAP_PAY_ASSET_SELECTOR}
    Wait Until Page Contains Element    ${SWAP_ASSET_SEARCH}    timeout=15s
    Input Text    ${SWAP_ASSET_SEARCH}    USDC
    Sleep    3s
    ${in_pay}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${SWAP_PAY_ASSET_ROW_ANY}
    Safe Screenshot
    Dismiss Asset Picker
    Run Keyword If
    ...    ${in_pay}
    ...    Skip
    ...    This account holds USDC, so its presence in the pay list is correct — pick an unheld asset to assert the filter.
    Log    Pay picker correctly omits USDC, which the receive picker offers.

Asset Search Shows No Matching Assets Empty State
    [Documentation]    S-C-08: a search term that matches nothing shows the "No Matching Assets"
    ...                empty state, not merely an empty list. S-C-03 already covers the rows
    ...                disappearing; this asserts the user-visible copy that replaces them.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_SELECTOR}    timeout=20s
    Click Element    ${SWAP_RECEIVE_ASSET_SELECTOR}
    Wait Until Page Contains Element    ${SWAP_ASSET_SEARCH}    timeout=15s
    Input Text    ${SWAP_ASSET_SEARCH}    ZZQXNOMATCH9999
    ${shown}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_NO_MATCHING_ASSETS}    timeout=20s
    Safe Screenshot
    Dismiss Asset Picker
    Should Be True    ${shown}    Search with no matches did not show the "No Matching Assets" empty state.

Configuration Custom Balance Percentage Applies
    [Documentation]    S-D-07: the balance-percentage field accepts an in-range custom value, keeps
    ...                it, raises no range error, and Apply closes the sheet back to the form.
    ...
    ...                There is no custom CHIP to press first. BALANCE_PRESETS is [25,50,75,100] and
    ...                anything else is typed straight into the input; only slippage has a custom
    ...                chip. This case used to probe swap-config-balance-chip-custom for 10s and
    ...                carry on when it was not there - a testID that has never existed on main, so
    ...                the probe was dead weight on every run and the case only looked thorough.
    ...
    ...                The pay amount it produces is balance-dependent (0 on an unfunded account),
    ...                so the value asserted is the one the field holds, not the one it computes.
    Open Swap Configuration Sheet
    Wait Until Page Contains Element    ${SWAP_CONFIG_BALANCE_INPUT}    timeout=10s
    Clear Text    ${SWAP_CONFIG_BALANCE_INPUT}
    Input Text    ${SWAP_CONFIG_BALANCE_INPUT}    40
    Sleep    1s
    ${held}=    Get Text    ${SWAP_CONFIG_BALANCE_INPUT}
    Should Contain    ${held}    40
    ...    The balance field did not keep the custom percentage that was typed: ${held}
    Page Should Not Contain Element    ${SWAP_CONFIG_BALANCE_ERROR}
    Expect Element    ${SWAP_CONFIG_APPLY}    enabled
    Click Element    ${SWAP_CONFIG_APPLY}
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Safe Screenshot

Dismissing Provider Sheet Discards Selection
    [Documentation]    S-E-04 (PERA-2795 6.8): leaving the provider sheet without Apply must not
    ...                change the provider on the form. The sheet has no close control carrying a
    ...                testID, so it is dismissed by pan-down — the user-visible outcome is the
    ...                same and it is the assertion that matters.
    Navigate To Swap
    Ensure Quote Or Skip    1
    ${row}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PROVIDER_ROW}    timeout=20s
    Run Keyword If    not ${row}    Skip    No provider row (no quote) — nothing to dismiss.
    ${before}=    Get Text    ${SWAP_PROVIDER_ROW}
    Click Element    ${SWAP_PROVIDER_ROW}
    ${opened}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PROVIDER_APPLY}    timeout=15s
    # Fail, not Skip: the precondition (a live quote) was established above, so the sheet is
    # required to open. Skipping here reported a broken flow as a healthy run.
    Run Keyword If
    ...    not ${opened}
    ...    Fail
    ...    Provider sheet did not open after the tap, with the live quote its precondition needs already confirmed above — that is a product defect, not a missing precondition.
    ${alt}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PROVIDER_OPTION_NONAUTO}    timeout=8s
    Run Keyword If    ${alt}    Click Element    ${SWAP_PROVIDER_OPTION_NONAUTO}
    Dismiss Open Bottom Sheet
    Wait Until Page Contains Element    ${SWAP_PROVIDER_ROW}    timeout=20s
    ${after}=    Get Text    ${SWAP_PROVIDER_ROW}
    Should Be Equal    ${before}    ${after}
    ...    Provider changed to "${after}" after dismissing the sheet without Apply (was "${before}").
    Safe Screenshot

Selected Provider Persists Across Reopen
    [Documentation]    S-E-05 (PERA-2795 6.6): a provider chosen and applied is still the one shown
    ...                on the form after the sheet is reopened and dismissed. Skips when the backend
    ...                offers only Auto, since there is then no alternative to select.
    Navigate To Swap
    Ensure Quote Or Skip    1
    ${row}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PROVIDER_ROW}    timeout=20s
    Run Keyword If    not ${row}    Skip    No provider row (no quote).
    Click Element    ${SWAP_PROVIDER_ROW}
    ${opened}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PROVIDER_APPLY}    timeout=15s
    # Fail, not Skip: the precondition (a live quote) was established above, so the sheet is
    # required to open. Skipping here reported a broken flow as a healthy run.
    Run Keyword If
    ...    not ${opened}
    ...    Fail
    ...    Provider sheet did not open after the tap, with the live quote its precondition needs already confirmed above — that is a product defect, not a missing precondition.
    ${alt}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PROVIDER_OPTION_NONAUTO}    timeout=8s
    Run Keyword If    not ${alt}    Run Keywords
    ...    Dismiss Open Bottom Sheet
    ...    AND    Skip    Only the Auto provider was offered — no alternative to persist.
    Click Element    ${SWAP_PROVIDER_OPTION_NONAUTO}
    Click Element    ${SWAP_PROVIDER_APPLY}
    Wait Until Page Contains Element    ${SWAP_PROVIDER_ROW}    timeout=20s
    ${applied}=    Get Text    ${SWAP_PROVIDER_ROW}
    Click Element    ${SWAP_PROVIDER_ROW}
    Wait Until Page Contains Element    ${SWAP_PROVIDER_APPLY}    timeout=15s
    Dismiss Open Bottom Sheet
    Wait Until Page Contains Element    ${SWAP_PROVIDER_ROW}    timeout=20s
    ${reopened}=    Get Text    ${SWAP_PROVIDER_ROW}
    Should Be Equal    ${applied}    ${reopened}
    ...    Applied provider "${applied}" was not retained across a sheet reopen (now "${reopened}").
    Safe Screenshot

Swap History Back Returns To Form
    [Documentation]    S-H-04 (PERA-2795 2.5): the swap-history screen's back control returns to the
    ...                swap form. Also asserts the history screen itself rendered — either the list
    ...                or its "No swaps yet" empty state, both of which are valid destinations.
    Navigate To Swap
    ${seeall}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PAIR_HISTORY_SEE_ALL}    timeout=15s
    Run Keyword If    not ${seeall}    Skip    "See All" absent (no swap history on this account).
    Click Element    ${SWAP_PAIR_HISTORY_SEE_ALL}
    ${landed}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_HISTORY_LIST}    timeout=15s
    ${empty}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${SWAP_HISTORY_EMPTY_TITLE}
    Should Be True    ${landed} or ${empty}    Swap history screen showed neither the list nor its empty state.
    Robust Back
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Safe Screenshot

Swap History Pair Chip Shows Its Pair Label
    [Documentation]    S-T-02: a pair chip carries the "<in> to <out>" label built from the two unit
    ...                names. Needs an account with swap history, as above.
    ...
    ...                This case used to assert a rank and a 24h volume figure as well. Neither
    ...                exists any more: SwapPairChip renders a pair icon and that label and nothing
    ...                else, so those assertions could not pass on any build and are gone rather
    ...                than carried forward.
    Navigate To Swap
    ${has_history}=    common.Element Is Present    ${SWAP_PAIR_CHIP_FIRST}    20
    Run Keyword If
    ...    not ${has_history}
    ...    Skip
    ...    No pair chips on this account — the recent-pairs strip needs prior swap history, and nothing in this suite creates one. Measured absent on two consecutive runs; the sibling S-H cases already skip on exactly this condition, so failing here was noise, not a finding.
    Page Should Contain Element    ${SWAP_PAIR_HISTORY_TITLE}
    ${chips}=    Get Webelements    ${SWAP_PAIR_CHIP_ANY}
    ${n}=    Get Length    ${chips}
    Should Be True    ${n} > 0    The pair strip rendered no chips.
    ${text}=    Get Swap History Chip Text
    Should Contain    ${text}    to    The pair chip shows no "<in> to <out>" label: ${text}
    Safe Screenshot

Get Swap History Chip Text
    [Documentation]    Concatenate the visible text of the first pair chip. The row's own
    ...                content-desc is the testID, so the label has to be read from
    ...                its descendant text nodes.
    ${parts}=    Create List
    ${els}=    Get Webelements    xpath=(//*[starts-with(@content-desc,'swap-pair-chip-')])[1]//android.widget.TextView
    FOR    ${el}    IN    @{els}
        ${ok}    ${t}=    Run Keyword And Ignore Error    Get Text    ${el}
        Run Keyword If    '${ok}' == 'PASS'    Append To List    ${parts}    ${t}
    END
    ${joined}=    Evaluate    ' '.join(${parts})
    RETURN    ${joined}
# ─── Swap-V2 confirmation values (need the swap-confirm-* testIDs) ───────────
# These read the confirmation sheet's VALUE nodes. They stay parked until a build
# carrying those testIDs is available; asserting them against an older build would
# fail for the build, not the behaviour.

Open Confirmation Or Skip
    [Documentation]    Drive the form to an open confirmation sheet. Opening it is funds-gated, so a
    ...                no-funds account skips — that is the Tier-2 boundary, not a defect.
    [Arguments]    ${amount}=1
    Navigate To Swap
    Run Keyword And Ignore Error    Clear Text    ${SWAP_PAY_INPUT}
    Input Text    ${SWAP_PAY_INPUT}    ${amount}
    ${q}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_BUTTON}    timeout=30s
    Run Keyword If    not ${q}    Skip    No quote for ${amount} on this run (backend / liquidity).
    Click Element    ${SWAP_BUTTON}
    ${opened}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_CONFIRM_SLIDE}    timeout=20s
    Run Keyword If    not ${opened}    Skip
    ...    Confirmation did not open — it requires a funded account (Tier-2).

Confirmation Value Should Be Present
    [Documentation]    Assert one confirmation detail value is rendered AND carries visible text.
    ...                Presence alone is not enough: an empty value node is exactly the defect
    ...                these cases exist to catch.
    [Arguments]    ${locator}    ${name}
    Wait Until Page Contains Element    ${locator}    timeout=15s
    ${text}=    Get Text    ${locator}
    Should Not Be Empty    ${text}    ${name} is rendered but empty on the confirmation sheet.
    Log    ${name} = ${text}
    RETURN    ${text}

Confirmation Shows Rate Provider And Slippage
    [Documentation]    S-F-03 (PERA-2795 7.4/7.5/7.6): the confirmation sheet states the rate, the
    ...                executing provider and the slippage tolerance, each with a value.
    Open Confirmation Or Skip    1
    Confirmation Value Should Be Present    ${SWAP_CONFIRM_RATE_VALUE}    Rate
    Confirmation Value Should Be Present    ${SWAP_CONFIRM_PROVIDER_VALUE}    Provider
    Confirmation Value Should Be Present    ${SWAP_CONFIRM_SLIPPAGE_VALUE}    Slippage tolerance
    Safe Screenshot

Confirmation Shows Price Impact And Minimum Received
    [Documentation]    S-F-04 (PERA-2795 7.7/7.8): price impact and minimum received are both shown
    ...                with values, and minimum received is a real number — it is the figure the
    ...                user is protected by, so an unparseable one is a failure.
    Open Confirmation Or Skip    1
    Confirmation Value Should Be Present    ${SWAP_CONFIRM_PRICE_IMPACT_VALUE}    Price impact
    ${min}=    Confirmation Value Should Be Present    ${SWAP_CONFIRM_MIN_RECEIVED_VALUE}    Minimum received
    ${num}=    Extract First Number    ${min}
    Should Not Be Equal    ${num}    ${None}    Minimum received is not a readable number: ${min}
    Safe Screenshot

Confirmation Shows Pera Fee
    [Documentation]    S-F-05 (PERA-2795 7.10): the Pera fee is shown with a numeric value.
    ...                PERA-2795 calls this row "Exchange fee"; the app renders "Pera Fee" and has
    ...                no separate exchange-fee row, which is raised on the ticket.
    Open Confirmation Or Skip    1
    ${fee}=    Confirmation Value Should Be Present    ${SWAP_CONFIRM_PERA_FEE_VALUE}    Pera fee
    ${num}=    Extract First Number    ${fee}
    Should Not Be Equal    ${num}    ${None}    Pera fee is not a readable number: ${fee}
    Safe Screenshot

Confirmation Minimum Received Respects Slippage
    [Documentation]    S-F-06 (PERA-2795 7.3/7.8): minimum received must not exceed the quoted
    ...                receive amount — it is that amount less slippage. Catches a sign or
    ...                percentage error that a presence-only check would pass straight through.
    Navigate To Swap
    Run Keyword And Ignore Error    Clear Text    ${SWAP_PAY_INPUT}
    Input Text    ${SWAP_PAY_INPUT}    1
    ${q}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_RECEIVE_AMOUNT}    timeout=45s
    Run Keyword If    not ${q}    Skip    No quote on this run (backend / liquidity).
    ${quoted_raw}=    Get Text    ${SWAP_RECEIVE_AMOUNT}
    ${quoted}=    Extract First Number    ${quoted_raw}
    Run Keyword If    $quoted is None    Skip    Quoted receive amount is not readable: ${quoted_raw}
    Click Element    ${SWAP_BUTTON}
    ${opened}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_CONFIRM_SLIDE}    timeout=20s
    # Fail, not Skip: the precondition (a live quote) was established above, so the sheet is
    # required to open. Skipping here reported a broken flow as a healthy run.
    Run Keyword If
    ...    not ${opened}
    ...    Fail
    ...    Confirmation did not open after the tap, with the live quote its precondition needs already confirmed above — that is a product defect, not a missing precondition.
    ${min_raw}=    Confirmation Value Should Be Present    ${SWAP_CONFIRM_MIN_RECEIVED_VALUE}    Minimum received
    ${min}=    Extract First Number    ${min_raw}
    Run Keyword If    $min is None    Fail    Minimum received is not a readable number: ${min_raw}
    Should Be True    ${min} <= ${quoted}
    ...    Minimum received (${min}) exceeds the quoted receive amount (${quoted}) — slippage applied the wrong way.
    Safe Screenshot

Open Swap History Row Summary
    [Documentation]    S-H-05 (PERA-2795 2.3): tapping a swap-history row opens its summary. Rows
    ...                are swap-history-item-<id> with a server-side id, so they are matched by
    ...                prefix. Needs prior history — skips on a never-swapped account.
    Navigate To Swap
    ${seeall}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PAIR_HISTORY_SEE_ALL}    timeout=15s
    Run Keyword If    not ${seeall}    Skip    "See All" absent (no swap history on this account).
    Click Element    ${SWAP_PAIR_HISTORY_SEE_ALL}
    ${has_row}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_HISTORY_ROW_ANY}    timeout=20s
    Run Keyword If    not ${has_row}    Skip    Swap history is empty on this account — no row to open.
    Click Element    ${SWAP_HISTORY_ROW_ANY}
    # PERA-2795 asks for "a working link to Pera Explorer for each of these swaps": the row press
    # pushes a WebView at <explorerUrl>/tx-group/<id>/, so the WebView appearing IS that link
    # working. Asserting only that the row list went away would pass on any navigation at all.
    ${web}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    xpath=//android.webkit.WebView    timeout=30s
    Run Keyword If    not ${web}
    ...    Wait Until Page Does Not Contain Element    ${SWAP_HISTORY_ROW_ANY}    timeout=15s
    Should Be True    ${web}
    ...    Tapping a swap-history row did not open the Pera Explorer WebView.
    Safe Screenshot
    Robust Back
# ─── PERA-2795 remaining checklist coverage ─────────────────────────────────

Receive Amount Renders Decimal Precision
    [Documentation]    S-B-09 (PERA-2795, Entering Amounts): assets are quoted to several decimal
    ...                places, so the receive amount must render a fractional part rather than a
    ...                rounded integer. A small pay amount guarantees a fractional result on any
    ...                pair worth quoting.
    Navigate To Swap
    Ensure Quote Or Skip    0.1
    ${raw}=    Get Text    ${SWAP_RECEIVE_AMOUNT}
    ${num}=    Extract First Number    ${raw}
    Run Keyword If    $num is None    Fail    Receive amount is not a readable number: ${raw}
    Should Contain    ${raw}    .
    ...    Receive amount "${raw}" shows no fractional part — decimals are being dropped.
    Safe Screenshot

Receive Picker Lists A Verified Pool Asset
    [Documentation]    S-C-09 (PERA-2795, Main Swap UI): the RECEIVE picker lists trusted assets that
    ...                are in a pool with the pay asset. Asserted against USDC, which is verified and
    ...                pooled against ALGO on mainnet, so a miss is a real regression in the list
    ...                rather than a thin-liquidity accident.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_SELECTOR}    timeout=20s
    Click Element    ${SWAP_RECEIVE_ASSET_SELECTOR}
    Wait Until Page Contains Element    ${SWAP_ASSET_SEARCH}    timeout=15s
    Input Text    ${SWAP_ASSET_SEARCH}    USDC
    ${populated}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_ROW_ANY}    timeout=30s
    ${found}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_USDC_RECEIVE_ROW}    timeout=20s
    Safe Screenshot
    Dismiss Open Bottom Sheet
    # An empty list is the DEX backend, not the listing rule: only a populated list that
    # omits a verified pooled asset is evidence of a regression.
    Run Keyword If    not ${populated}    Skip
    ...    Receive (DEX) asset list did not populate on this run — nothing to assert the listing rule against.
    Should Be True    ${found}
    ...    Receive picker returned rows but not USDC, which is verified and pooled against ALGO.

Local Currency Toggle Reverts
    [Documentation]    S-D-08 (PERA-2795, Swap Settings): the user can switch to local currency and
    ...                back again. Asserts the displayed value actually changes and then returns —
    ...                toggling twice and finding the original display is what proves the revert,
    ...                where a state-free tap-twice check would pass even if the toggle did nothing.
    Navigate To Swap
    Ensure Quote Or Skip    1
    ${before}=    Get Text    ${SWAP_RECEIVE_AMOUNT}
    Open Local Currency Toggle And Tap
    ${toggled}=    Get Text    ${SWAP_RECEIVE_AMOUNT}
    Run Keyword If    '${before}' == '${toggled}'    Skip
    ...    Display did not change on the first toggle (no fiat rate on this run) — a revert cannot be asserted.
    Open Local Currency Toggle And Tap
    ${after}=    Get Text    ${SWAP_RECEIVE_AMOUNT}
    Should Be Equal    ${before}    ${after}
    ...    Display did not revert: started "${before}", now "${after}".
    Safe Screenshot

Open Local Currency Toggle And Tap
    [Documentation]    Open the configuration sheet, scroll the USE LOCAL CURRENCY toggle into view,
    ...                tap it and apply. The toggle sits below the presets, so the reveal scroll is
    ...                what keeps the wait from timing out.
    Wait Until Page Contains Element    ${SWAP_CONFIGURE_BUTTON}    timeout=20s
    Click Element    ${SWAP_CONFIGURE_BUTTON}
    Sleep    1s
    FOR    ${i}    IN RANGE    6
        ${seen}=    Run Keyword And Return Status    Page Should Contain Element    ${SWAP_LOCAL_CURRENCY_TOGGLE}
        IF    ${seen}    BREAK
        Run Keyword And Ignore Error    Swipe By Percent    50    70    50    30
        Sleep    0.5s
    END
    Wait Until Page Contains Element    ${SWAP_LOCAL_CURRENCY_TOGGLE}    timeout=15s
    Click Element    ${SWAP_LOCAL_CURRENCY_TOGGLE}
    Sleep    1s
    common.Click If Present    ${SWAP_CONFIG_APPLY}
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Sleep    2s

Provider Sheet Lists A Price Per Provider
    [Documentation]    S-E-06 (PERA-2795, Provider Settings): every provider row states the amount it
    ...                would return, which is what the user compares. Asserts a readable number on
    ...                the row itself, not merely that the row exists.
    Navigate To Swap
    Ensure Quote Or Skip    1
    ${row}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PROVIDER_ROW}    timeout=20s
    Run Keyword If    not ${row}    Skip    No provider row (no quote) — provider prices need a live quote.
    Click Element    ${SWAP_PROVIDER_ROW}
    ${opened}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PROVIDER_APPLY}    timeout=15s
    # Fail, not Skip: the precondition (a live quote) was established above, so the sheet is
    # required to open. Skipping here reported a broken flow as a healthy run.
    Run Keyword If
    ...    not ${opened}
    ...    Fail
    ...    Provider sheet did not open after the tap, with the live quote its precondition needs already confirmed above — that is a product defect, not a missing precondition.
    ${alt}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_PROVIDER_OPTION_NONAUTO}    timeout=8s
    Run Keyword If    not ${alt}    Run Keywords
    ...    Dismiss Open Bottom Sheet
    ...    AND    Skip    Only the Auto row was offered — no priced provider row to read.
    ${text}=    Get Provider Row Text
    Dismiss Open Bottom Sheet
    ${num}=    Extract Price    ${text}
    Should Not Be Equal    ${num}    ${None}
    ...    Provider row states no price: ${text}
    Safe Screenshot

Get Provider Row Text
    [Documentation]    Concatenate the visible text of the first non-auto provider row; the row's own
    ...                content-desc is its testID, so the amount lives in a descendant text node.
    ${parts}=    Create List
    # Get Webelements raises on no match rather than returning an empty list, so an
    # absent chip crashed the case instead of reporting nothing to read.
    ${ok}    ${els}=    Run Keyword And Ignore Error
    ...    Get Webelements
    ...    xpath=(//*[starts-with(@content-desc,'swap-provider-option-') and @content-desc!='swap-provider-option-auto'])[1]//android.widget.TextView
    Run Keyword If    '${ok}' != 'PASS'    Return From Keyword    ${EMPTY}
    FOR    ${el}    IN    @{els}
        ${ok}    ${t}=    Run Keyword And Ignore Error    Get Text    ${el}
        Run Keyword If    '${ok}' == 'PASS'    Append To List    ${parts}    ${t}
    END
    ${joined}=    Evaluate    ' '.join(${parts})
    RETURN    ${joined}

# ─── Multichain swap (PERA-5921..5924) ───────────────────────────────────────
# The chain filter only exists with two or more chains to choose between
# (toChainFilterOptions returns [] below that), and the confirmation detail rows only exist once a
# quote has been priced. On a single-network, fund-free run the honest assertion is that the filter
# is absent; everything else here is parked on the build or the funds it needs, rather than written
# as a probe that Skips and reports green.

Pay Asset Picker Offers No Chain Filter On A Single Network
    [Documentation]    SW-CF-01: with one network enabled there is nothing to filter
    ...                between, so the pay picker shows its list with no chain accessory.
    ...                toChainFilterOptions returns [] below two chains, so the accessory is absent by
    ...                design here and this fails if it ever renders unprompted.
    ...
    ...                The picker is opened inline rather than through Open Pay Asset Selector,
    ...                because that keyword ends by dismissing the sheet - the assertion has to run
    ...                while it is still open.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_PAY_ASSET_SELECTOR}    timeout=20s
    Click Element    ${SWAP_PAY_ASSET_SELECTOR}
    Wait Until Page Contains Element    ${SWAP_ASSET_SEARCH}    timeout=20s
    Page Should Not Contain Element    ${SWAP_FROM_CHAIN_FILTER}
    ...    message=The pay picker rendered a chain filter on a single-network build.
    Safe Screenshot
    Dismiss Asset Picker

Receive Asset Picker Offers No Chain Filter On A Single Network
    [Documentation]    SW-CF-02: with one network enabled there is nothing to filter
    ...                between, so the receive picker shows its list with no chain accessory.
    ...                toChainFilterOptions returns [] below two chains, so the accessory is absent by
    ...                design here and this fails if it ever renders unprompted.
    ...
    ...                The picker is opened inline rather than through Open Receive Asset Selector,
    ...                because that keyword ends by dismissing the sheet - the assertion has to run
    ...                while it is still open.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_RECEIVE_ASSET_SELECTOR}    timeout=20s
    Click Element    ${SWAP_RECEIVE_ASSET_SELECTOR}
    Wait Until Page Contains Element    ${SWAP_ASSET_SEARCH}    timeout=20s
    Page Should Not Contain Element    ${SWAP_TO_CHAIN_FILTER}
    ...    message=The receive picker rendered a chain filter on a single-network build.
    Safe Screenshot
    Dismiss Asset Picker

Pay Asset Picker Chain Filter Lists All And Each Network
    [Documentation]    SW-CF-03: with more than one network the pay picker carries the filter, an
    ...                All chip and one chip per network. Needs a current multichain CI build.
    Open Pay Asset Selector
    Wait Until Page Contains Element    ${SWAP_FROM_CHAIN_FILTER}    timeout=20s
    Page Should Contain Element    ${SWAP_FROM_CHAIN_CHIP_ALL}
    ${chips}=    Get Webelements    ${SWAP_FROM_CHAIN_CHIP_ANY}
    ${n}=    Get Length    ${chips}
    Should Be True    ${n} > 2
    ...    The chain filter rendered ${n} chip(s); All plus two networks is the minimum that makes it appear.
    Safe Screenshot

Receive Asset Picker Chain Filter Lists All And Each Network
    [Documentation]    SW-CF-04: the same for the receive picker. Needs a multichain build.
    Open Receive Asset Selector
    Wait Until Page Contains Element    ${SWAP_TO_CHAIN_FILTER}    timeout=20s
    Page Should Contain Element    ${SWAP_TO_CHAIN_CHIP_ALL}
    ${chips}=    Get Webelements    ${SWAP_TO_CHAIN_CHIP_ANY}
    ${n}=    Get Length    ${chips}
    Should Be True    ${n} > 2    The receive chain filter rendered only ${n} chip(s).
    Safe Screenshot

Confirmation Shows Route And Both Fee Lines
    [Documentation]    SW-CF-05: a priced quote's confirmation names the route it will take and
    ...                breaks the cost into a network fee and a provider fee, each carrying a
    ...                number rather than a placeholder. Needs a funded account to get a quote.
    Open Swap Confirmation For Quote
    Wait Until Page Contains Element    ${SWAP_CONFIRM_ROUTE}    timeout=30s
    Page Should Contain Element    ${SWAP_CONFIRM_NETWORK_FEE}
    Page Should Contain Element    ${SWAP_CONFIRM_PROVIDER_FEE}
    ${net}=    Get Text    ${SWAP_CONFIRM_NETWORK_FEE}
    ${num}=    Extract First Number    ${net}
    Should Not Be Equal    ${num}    ${None}    The network fee row carries no figure: ${net}
    Safe Screenshot

Cross Chain Confirmation Names The Receiving Account
    [Documentation]    SW-CF-06: a cross-chain quote settles into the user's own account on the
    ...                other chain, so the confirmation names that account and carries the
    ...                cross-chain note. Needs a funded account on both chains.
    Open Swap Confirmation For Cross Chain Quote
    Wait Until Page Contains Element    ${SWAP_CONFIRM_RECEIVE_ACCOUNT}    timeout=30s
    Page Should Contain Element    ${SWAP_CONFIRM_CROSS_CHAIN_NOTE}
    ${acct}=    Get Text    ${SWAP_CONFIRM_RECEIVE_ACCOUNT}
    Should Not Be Empty    ${acct}    The cross-chain confirmation names no receiving account.
    Safe Screenshot

Ethereum Swap Confirmation Warns About The Spend Approval
    [Documentation]    SW-CF-07: swapping an ERC-20 needs an allowance first, and the confirmation
    ...                says so before signing. Needs a funded Ethereum account on a multichain build.
    Open Swap Confirmation For Ethereum Quote
    Wait Until Page Contains Element    ${SWAP_CONFIRM_SPEND_APPROVAL_NOTE}    timeout=30s
    ${note}=    Get Text    ${SWAP_CONFIRM_SPEND_APPROVAL_NOTE}
    Should Not Be Empty    ${note}    The spend-approval note rendered with no text.
    Safe Screenshot

Open Swap Confirmation For Quote
    [Documentation]    Precondition for SW-CF-05. A confirmation sheet only exists once a provider
    ...                has priced a quote, which needs a funded account on a chain with a live swap
    ...                market. Android already has that flow in swap_execution.resource (Reach
    ...                Funded Mainnet Account For Swap -> Ensure USDC Receive Asset -> Enter Swap
    ...                Pay Amount And Get Quote -> Open Swap Confirmation); wire this to it when the
    ...                case is un-parked. It fails here rather than probing and skipping, so running
    ...                it deliberately says what is missing instead of reporting a false green.
    Fail    SW-CF-05 needs a funded account and a priced quote; wire this to the funded swap flow before un-parking.

Open Swap Confirmation For Cross Chain Quote
    [Documentation]    Precondition for SW-CF-06. Needs funded accounts on BOTH chains of the pair
    ...                and a multichain build, so the router can quote a cross-chain route.
    Fail    SW-CF-06 needs a multichain build and funds on both chains of the pair.

Open Swap Confirmation For Ethereum Quote
    [Documentation]    Precondition for SW-CF-07. Needs a funded Ethereum account on a multichain
    ...                build, holding an ERC-20 whose allowance is not yet granted.
    Fail    SW-CF-07 needs a multichain build and a funded Ethereum account holding an un-approved ERC-20.
