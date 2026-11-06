*** Settings ***
Documentation       Keywords for the Assets feature — Android. Fund-independent: add-asset search + the
...                 opt-in CONFIRMATION sheet (asserted, never slid — a real opt-in needs ~0.1 ALGO MBR)
...                 + asset detail for ALGO. A freshly created (ALGO-only) wallet is enough.

Library             AppiumLibrary
Resource            ../locators/assets.resource
Resource            ../keywords/common.resource
# For Close Account Switcher: the add-asset button sits on the account overview, which the open
# account-switcher drawer covers, so it must be dismissed before the tap (no import cycle — accounts
# does not import assets, and the keyword names do not collide).
Resource            ../keywords/accounts.resource


*** Keywords ***
Return To Account Home From Assets
    [Documentation]    Test teardown — dismiss any sheet (backdrop) / pop the asset-detail screen
    ...                (Back), and confirm the account detail (more_button) is back. No relaunch.
    ...                The filter case (AST-M3) stacks manage -> filter sheets; a single backdrop
    ...                click leaves a layer open and cascades into AST-M4, so loop until Home.
    FOR    ${i}    IN RANGE    4
        ${home}=    Run Keyword And Return Status    Page Should Contain Element    ${AST_MORE_BUTTON}
        Return From Keyword If    ${home}
        common.Click If Present    ${AST_BOTTOM_SHEET_BACKDROP}
        Sleep    0.5s
        Run Keyword And Ignore Error    common.Robust Back
        Sleep    0.5s
    END
    # Back is how the asset-detail screen is popped, but on the account screen it leaves the app —
    # and the anchor above can be missing for a moment while we ARE on Home, which is exactly when
    # this loop keeps pressing. Relaunch rather than let the next case run against the launcher.
    ${home}=    Run Keyword And Return Status    Page Should Contain Element    ${AST_MORE_BUTTON}
    IF    not ${home}    Run Keyword And Ignore Error    common.Relaunch App
    Run Keyword And Ignore Error    Wait Until Page Contains Element    ${AST_MORE_BUTTON}    timeout=30s

Open Add Asset Search
    [Documentation]    Tap the "Add Asset" button on the account overview to open the add-asset
    ...                search sheet, and wait for the search input.
    ...
    ...                Re-taps rather than tapping once. A single blind Click Element here lost
    ...                AST-01 and AST-02 on v7.2.0-alpha.2 with "searchable-list-search-input did
    ...                not appear in 20 seconds", on a screen where Add Asset was plainly present:
    ...                a late first-run prompt swallowed the tap, so the sheet never opened and the
    ...                wait had nothing to wait for. Dismissing the prompt afterwards is not enough
    ...                on its own - the tap that happened while it was up did nothing, so it has to
    ...                be repeated once the way is clear.
    # The add-asset button is on the account overview, which the open account-switcher drawer covers;
    # when the drawer is open the tap is swallowed and the sheet never opens (device-proven: EVM-09
    # failed exactly this way on a run where the drawer was left open). Close it first.
    Run Keyword And Ignore Error    Close Account Switcher
    Wait Until Page Contains Element    ${AST_ADD_ASSET_BUTTON}    timeout=30s
    common.Tap Until Screen Changes    ${AST_ADD_ASSET_BUTTON}    ${AST_SEARCH_INPUT}
    Wait Until Page Contains Element    ${AST_SEARCH_INPUT}    timeout=20s

Search Add Asset For USDC
    [Documentation]    Open the add-asset search and type USDC, retrying the type+wait a few times so
    ...                a slow/empty REMOTE asset-search response (backend latency) can't flake the
    ...                test — the result appears once the remote lookup returns.
    Open Add Asset Search
    FOR    ${i}    IN RANGE    4
        Run Keyword And Ignore Error    Clear Text    ${AST_SEARCH_INPUT}
        Input Text    ${AST_SEARCH_INPUT}    USDC
        ${found}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${AST_USDC_RESULT}    timeout=15s
        IF    ${found}    BREAK
        Sleep    2s
    END
    Wait Until Page Contains Element    ${AST_USDC_RESULT}    timeout=15s

Add Asset Search Finds USDC
    [Documentation]    AST-01: the add-asset global search returns a result for a well-known ASA
    ...                (USDC). Fund-independent — the search is a remote asset lookup, not balance-based.
    ...                Retries the remote search so backend latency can't flake it.
    Search Add Asset For USDC
    Safe Screenshot
    common.Click If Present    ${AST_BOTTOM_SHEET_BACKDROP}

Opt In Confirmation Sheet Shows
    [Documentation]    AST-02: selecting a searched ASA opens the opt-in CONFIRMATION sheet (fee +
    ...                slide-to-confirm). Asserts the sheet only — never slides opt_in_confirm (a real
    ...                opt-in costs the MBR and needs funds). Backs out clean.
    Search Add Asset For USDC
    Click Element    ${AST_USDC_RESULT}
    Wait Until Page Contains Element    ${AST_OPT_IN_CONFIRM}    timeout=20s
    Page Should Contain Element    ${AST_OPT_IN_FEE}
    Safe Screenshot
    common.Click If Present    ${AST_BOTTOM_SHEET_BACKDROP}

Open ALGO Asset Detail
    [Documentation]    AST-03: tapping the ALGO row on the account overview opens the asset-detail
    ...                screen (viewable on a 0-balance account — balance renders as 0).
    Wait Until Page Contains Element    ${AST_ALGO_ROW}    timeout=30s
    Click Element    ${AST_ALGO_ROW}
    Wait Until Page Contains Element    ${AST_ASSET_DETAILS_SCREEN}    timeout=20s
    Safe Screenshot

Open Manage Assets Sheet
    [Documentation]    PERA-4686: tap the manage (sliders) button -> the manage-assets sheet with
    ...                sort / filter / remove entries. Leaves the sheet OPEN: every caller needs it
    ...                open, and the relaunch at the top of this keyword is what clears a stale one.
    # Relaunch first. A device probe showed the manage control opens first time on a FRESH app,
    # so the locator and the tap were never the problem: the add-asset cases that run before these
    # leave a sheet the backdrop tap and Back could not clear, and it swallowed every attempt.
    # Relaunching is the only deterministic way back to a clean account screen, and it costs
    # nothing here — no state these cases need survives in the sheet anyway.
    Relaunch App
    # Relaunch lands on Home with the account-switcher DRAWER open, covering the account overview
    # (manage_assets_button is behind it), so the tap is swallowed. Close it first (device-proven,
    # same drawer blocker as the account/EVM suites).
    Run Keyword And Ignore Error    Close Account Switcher
    Wait Until Page Contains Element    ${AST_MANAGE_BUTTON}    timeout=30s
    # Retry through Click Element Center: the manage control is an icon-only button whose touch
    # target a plain Click Element can miss entirely — the sheet then never opens and the failure
    # reads as a missing sort row rather than a missed tap, which is how it presented on device.
    FOR    ${attempt}    IN RANGE    3
        Run Keyword And Ignore Error    Click Element Center    ${AST_MANAGE_BUTTON}
        ${opened}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${AST_MANAGE_SORT}    timeout=10s
        IF    ${opened}    BREAK
        Log    Manage-assets sheet did not open (attempt ${attempt}); retrying    level=WARN
        Sleep    1s
    END
    Wait Until Page Contains Element    ${AST_MANAGE_SORT}    timeout=15s
    Page Should Contain Element    ${AST_MANAGE_FILTER}
    Safe Screenshot

Verify Asset Sort Options
    [Documentation]    PERA-4686: manage -> sort -> the asset-sort options render.
    Open Manage Assets Sheet
    Wait Until Page Contains Element    ${AST_MANAGE_SORT}    timeout=15s
    Click Element    ${AST_MANAGE_SORT}
    Wait Until Page Contains Element    ${AST_SORT_OPTION_ANY}    timeout=15s
    Safe Screenshot
    common.Click If Present    ${AST_BOTTOM_SHEET_BACKDROP}

Verify Asset Filter Options
    [Documentation]    PERA-4686: manage -> filter -> the asset-filter toggles render.
    Open Manage Assets Sheet
    Wait Until Page Contains Element    ${AST_MANAGE_FILTER}    timeout=15s
    Click Element    ${AST_MANAGE_FILTER}
    Wait Until Page Contains Element    ${AST_FILTER_HIDE_ZERO}    timeout=15s
    Safe Screenshot
    common.Click If Present    ${AST_BOTTOM_SHEET_BACKDROP}

Apply Asset Sort
    [Documentation]    AST-P2-1: manage -> sort -> pick an option -> Apply (asset_sort_apply_button);
    ...                the sheet closes and the account overview (ALGO asset_row_0) is back.
    Open Manage Assets Sheet
    Wait Until Page Contains Element    ${AST_MANAGE_SORT}    timeout=15s
    Click Element    ${AST_MANAGE_SORT}
    Wait Until Page Contains Element    ${AST_SORT_OPTION_ANY}    timeout=15s
    Click Element    ${AST_SORT_OPTION_ANY}
    Wait Until Page Contains Element    ${AST_SORT_APPLY_BUTTON}    timeout=10s
    Click Element    ${AST_SORT_APPLY_BUTTON}
    Wait Until Page Contains Element    ${AST_ALGO_ROW}    timeout=20s
    Safe Screenshot

Apply Asset Filter
    [Documentation]    AST-P2-2: manage -> filter -> toggle 'display NFTs' -> Apply
    ...                (asset_filter_apply_button); the sheet closes and the overview is back. Uses the
    ...                display-NFTs toggle (NOT hide-zero) because a fresh 0-ALGO wallet would hide the
    ...                only row under hide-zero and there'd be nothing left to assert.
    Open Manage Assets Sheet
    Wait Until Page Contains Element    ${AST_MANAGE_FILTER}    timeout=15s
    Click Element    ${AST_MANAGE_FILTER}
    Wait Until Page Contains Element    ${AST_FILTER_DISPLAY_NFTS}    timeout=15s
    Click Element    ${AST_FILTER_DISPLAY_NFTS}
    Wait Until Page Contains Element    ${AST_FILTER_APPLY_BUTTON}    timeout=10s
    Click Element    ${AST_FILTER_APPLY_BUTTON}
    Wait Until Page Contains Element    ${AST_ALGO_ROW}    timeout=20s
    Safe Screenshot

Scroll Manage Sheet Until Visible
    [Documentation]    The manage-assets sheet can place the destructive 'remove' row below the fold;
    ...                off-screen rows aren't in the a11y tree until scrolled in. Swipe up until present.
    [Arguments]    ${locator}    ${max_swipes}=5
    FOR    ${i}    IN RANGE    ${max_swipes}
        ${found}=    Run Keyword And Return Status    Page Should Contain Element    ${locator}
        Return From Keyword If    ${found}
        common.Swipe By Percent    50    70    50    40
        Sleep    1s
    END
    Wait Until Page Contains Element    ${locator}    timeout=10s

Open Remove Assets Screen
    [Documentation]    PERA-4686: manage -> remove -> the Remove Assets screen (empty state on a
    ...                fresh ALGO-only wallet). Self-closes via Back.
    # Clear any residual sub-sheet from the prior filter case so the manage button is tappable.
    common.Click If Present    ${AST_BOTTOM_SHEET_BACKDROP}
    Sleep    1s
    Open Manage Assets Sheet
    Wait Until Page Contains Element    ${AST_MANAGE_SORT}    timeout=15s
    Scroll Manage Sheet Until Visible    ${AST_MANAGE_REMOVE}
    Click Element    ${AST_MANAGE_REMOVE}
    Wait Until Page Contains Element    ${AST_REMOVE_ASSETS_SCREEN}    timeout=15s
    Safe Screenshot
    Run Keyword And Ignore Error    common.Robust Back
