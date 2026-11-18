*** Settings ***
Documentation       Keywords for the Accounts feature — account detail, account switcher, add-account
...                 entry, account-options sheet, receive QR, and the Menu tab. Fund-independent: a
...                 freshly created wallet is enough for everything here.
...
...                 Android testID exposure: touchable buttons (account_selection_button,
...                 account_menu_add_account_button, more_button, receive_button, menu_*_button) expose
...                 as accessibility_id; ICON/CONTAINER testIDs (account_screen, menu_screen, the
...                 menu search/close icons, add-account close icon) expose as resource-id ONLY — those
...                 are matched via xpath=resource-id in the locators. Each case self-closes what it
...                 opens so the teardown never has to relaunch (a relaunch re-triggers the PIN prompt).

Library             AppiumLibrary
Resource            ../locators/accounts.resource
Resource            ../keywords/common.resource


*** Keywords ***
Leave Receive QR If Open
    [Documentation]    Exit the receive QR view, relaunching if it will not close any other way.
    ...
    ...                The screen's only dismissal is a navigation-header icon that carries no
    ...                testID, so there is nothing to tap for it. driver.back() does not pop the
    ...                screen, and the Home tab is not usable either: the tab bar shows in the page
    ...                source because it sits BEHIND this screen, not because it is reachable.
    ...                Left up, it swallows every later tap and the next cases fail on whatever
    ...                element they wanted.
    ...
    ...                Relaunching is therefore the only guaranteed way out. It is safe here —
    ...                Relaunch App resolves the package and clears the PIN prompt and banners —
    ...                and no state these cases need survives on this screen.
    ${qr}=    Run Keyword And Return Status    Page Should Contain Element    ${ACC_RECEIVE_QR_CODE}
    Return From Keyword If    not ${qr}
    Run Keyword And Ignore Error    common.Robust Back
    Sleep    1s
    ${gone}=    Run Keyword And Return Status    Page Should Not Contain Element    ${ACC_RECEIVE_QR_CODE}
    Return From Keyword If    ${gone}
    common.Relaunch App
    Wait Until Page Does Not Contain Element    ${ACC_RECEIVE_QR_CODE}    timeout=30s

Account Home Is Foreground
    [Documentation]    Whether the account screen is the TOP surface — nothing sheeted or pushed
    ...                over it — rather than merely present.
    ...
    ...                Android keeps whatever is underneath in the page source, so more_button reads
    ...                as present under a bottom sheet, under the receive QR view and under the
    ...                passphrase reveal sheet alike. Asking only whether more_button exists passed
    ...                in every one of those cases and let teardowns return having cleared nothing.
    ${more}=    Run Keyword And Return Status    Page Should Contain Element    ${ACC_MORE_BUTTON}
    ${sheet}=    Run Keyword And Return Status    Page Should Contain Element    ${ACC_BOTTOM_SHEET_BACKDROP}
    ${pushed}=    Run Keyword And Return Status    Page Should Contain Element    ${ACC_RECEIVE_QR_CODE}
    ${passphrase}=    Run Keyword And Return Status    Page Should Contain Element    ${ACC_PASSPHRASE_SHEET}
    # The rekey target sheet is the other surface that sits over Home without always registering as
    # a backdrop, and a case that left it up handed the next one an options panel it could never
    # open — the sheet was covering the row being waited for.
    ${rekey_sheet}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${ACC_REKEY_TARGET_SHEET}
    ${foreground}=    Evaluate
    ...    ${more} and not ${sheet} and not ${pushed} and not ${passphrase} and not ${rekey_sheet}
    RETURN    ${foreground}

Return To Account Home
    [Documentation]    Test teardown — deterministic navigation back to the account detail (Home),
    ...                NO app relaunch (Terminate is unreliable on this device — "still running after
    ...                500ms" — and a relaunch re-triggers the PIN prompt, which cascades). Order:
    ...                clear a stray PIN prompt, dismiss every open bottom sheet, and if not on
    ...                Home yet, pop a pushed screen with Back and/or tap the Home tab. Never taps a
    ...                remove-confirm — dismissal is backdrop/Back only.
    ${pin}=    Run Keyword And Return Status    Page Should Contain Element    ${PIN_DONT_ASK_BUTTON}
    Run Keyword If    ${pin}    common.Click If Present    ${PIN_DONT_ASK_BUTTON}
    # A remove/backup confirm sub-view (from ACC-R1) blocks the backdrop; cancel it first.
    common.Click If Present    ${ACC_REMOVE_CANCEL_LABEL}
    # The passphrase acknowledgement sheet has no backdrop and owns its dismissal, so peeling
    # cannot reach it. Left open by a view-passphrase case it swallows every later sheet-open
    # tap, which is how an entire rekey run failed on a missing option row.
    common.Click If Present    ${ACC_PASSPHRASE_ACK_CANCEL}
    Peel Open Bottom Sheets
    Leave Receive QR If Open
    # The switcher is a drawer: the peel above cannot reach it.
    Run Keyword And Ignore Error    Close Account Switcher
    ${home}=    Account Home Is Foreground
    Return From Keyword If    ${home}
    # Pop more than once: a case can leave a pushed screen over a sheet, and one Back clears only
    # the topmost of them.
    FOR    ${attempt}    IN RANGE    3
        # Back only when we are genuinely on another SCREEN. If more_button is in the page source
        # we are on Home with something over it, and Back there leaves the app for the launcher —
        # taking the rest of the suite with it. Let the relaunch below clear those instead.
        ${on_home_screen}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${ACC_MORE_BUTTON}
        IF    not ${on_home_screen}
            Run Keyword And Ignore Error    common.Robust Back
            Sleep    1s
        END
        ${home}=    Account Home Is Foreground
        IF    ${home}    BREAK
        Run Keyword And Ignore Error    Peel Open Bottom Sheets
        Run Keyword And Ignore Error    Close Account Switcher
    END
    Return From Keyword If    ${home}
    ${home_tab}=    Run Keyword And Return Status    Page Should Contain Element    ${ACC_HOME_TAB}
    Run Keyword If    ${home_tab}    common.Click If Present    ${ACC_HOME_TAB}
    Sleep    1s
    # Last resort. Some sheets own their dismissal and answer to neither the backdrop nor Back —
    # the passphrase reveal sheet is one, and left up it takes every case after it. Relaunching is
    # the only thing that always clears them, and it is safe here: Relaunch App resolves the
    # package and clears the PIN prompt and banners, and a teardown has no state left to lose.
    ${home}=    Account Home Is Foreground
    IF    not ${home}
        Run Keyword And Ignore Error    common.Relaunch App
        Run Keyword And Ignore Error
        ...    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=30s
    END
    Run Keyword And Ignore Error    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=10s

Peel Open Bottom Sheets
    [Documentation]    Dismiss every stacked bottom sheet, keyed on the backdrop being GONE.
    ...
    ...                more_button stays in the a11y tree while a sheet covers it, so presence of
    ...                Home controls does NOT mean the sheet closed — the old single backdrop tap
    ...                plus a more_button check returned "already Home" with a sheet still up, the
    ...                next tap landed on the backdrop instead of the account selector, and both
    ...                ACC-P2-1 and ACC-P2-2 died on account_menu_add_account_button. ACC-R3 stacks
    ...                two layers (options -> passphrase), so one tap can never be enough.
    ...
    ...                multisig.resource has a pan-based `Close Any Open Bottom Sheet` that also
    ...                handles sheets with backdrop-press disabled; consolidating the two into
    ...                common.resource is a follow-up.
    FOR    ${i}    IN RANGE    4
        ${open}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${ACC_BOTTOM_SHEET_BACKDROP}
        IF    not ${open}    BREAK
        common.Click If Present    ${ACC_BOTTOM_SHEET_BACKDROP}
        Sleep    1s
    END

Verify Account Detail Screen
    [Documentation]    ACC-01: the account detail (Home) renders with the account selector + action
    ...                buttons. receive_button + more_button are present even on a no-funds account.
    Wait Until Page Contains Element    ${ACC_SELECTION_BUTTON}    timeout=30s
    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=20s
    Page Should Contain Element    ${ACC_RECEIVE_BUTTON}
    Safe Screenshot

Open Account Switcher
    [Documentation]    Open the account-switcher drawer by tapping the top-left selector until the
    ...                drawer's SLIVER (pw_drawer_gesture_surface) appears — the only honest open
    ...                marker. Mirrors the app's own green e2e suite (Tap Until Switcher Open).
    ...
    ...                Do NOT key "open" on account_menu_add_account_button: the closed panel stays
    ...                MOUNTED, so that button is in the tree whether the drawer is open or shut. The
    ...                old check returned early on a CLOSED drawer, leaving every downstream tap to
    ...                land on Home — the hidden cause of the Quantum/Rekey/Swap drawer cascade.
    ...
    ...                Idempotent: an open drawer covers the selector, so a second tap would hit the
    ...                drawer — the retry returns as soon as the sliver is up. Home also re-renders
    ...                after an add/remove and swallows a tap mid-render, which the retry rides out.
    ...
    ...                v7.2.0's analytics-consent sheet ("Help improve Pera") renders a FEW SECONDS
    ...                after Home, with a full-screen scrim that silently eats the selector tap
    ...                (the selector reports clickable=true above the sheet, so Click Element no-ops
    ...                against the scrim and the drawer never opens). Device-proven 2026-11-10: the
    ...                before/after a11y tree was byte-identical until the sheet was declined, then the
    ...                very same tap opened the drawer and the sliver appeared at [993,0][1080,2109].
    ...                The launch-time sweep races this late sheet, so it is swept again HERE, at the
    ...                interaction point (sweep-and-retap), before the first tap.
    Wait Until Page Contains Element    ${ACC_SELECTION_BUTTON}    timeout=30s
    Run Keyword And Ignore Error    common.Dismiss Analytics Consent If Present
    Run Keyword And Ignore Error    common.Dismiss Blocking Overlays
    Wait Until Keyword Succeeds    20s    0.5s    Tap Selector Until Drawer Open

Tap Selector Until Drawer Open
    [Documentation]    Tap the selector ONCE, then wait patiently (10s) for the sliver. The long
    ...                wait is deliberate: under parallel BrowserStack load the drawer animation and
    ...                a11y-tree refresh can exceed 3s, and a premature retry would re-tap — but an
    ...                open drawer covers the selector, so that second tap lands on the sliver (the
    ...                close affordance) and toggles the drawer SHUT. One patient tap avoids the
    ...                open→close→open thrash. A re-tap only ever happens if the sliver is truly
    ...                absent after 10s, i.e. the drawer never opened, where re-tapping is correct.
    ...
    ...                A cheap one-shot consent-decline runs before each tap: if the v7.2.0 sheet
    ...                appeared between retries it would eat this tap too, so clear it first. Click If
    ...                Present is a single presence check (no long wait), so it costs nothing when the
    ...                sheet is absent, which is every build before v7.2.0 and every retry after the
    ...                sheet is already gone.
    ${open}=    Run Keyword And Return Status    Page Should Contain Element    ${ACC_DRAWER_SLIVER}
    Return From Keyword If    ${open}
    Run Keyword And Ignore Error    common.Click If Present    ${ACC_CONSENT_DECLINE_BUTTON}
    Click Element    ${ACC_SELECTION_BUTTON}
    Wait Until Page Contains Element    ${ACC_DRAWER_SLIVER}    timeout=10s

Verify Account Switcher Controls
    [Documentation]    ACC-02: the open switcher exposes the add-account and search controls.
    ...                Self-closes via the backdrop.
    ...
    ...                No close control is asserted: the switcher became a drawer, which the app
    ...                documents as having none — it is dismissed by swiping it away or tapping the
    ...                content beside it.
    Open Account Switcher
    Page Should Contain Element    ${ACC_MENU_ADD_BUTTON}
    Page Should Contain Element    ${ACC_MENU_SEARCH_BUTTON}
    Safe Screenshot
    common.Click If Present    ${ACC_BOTTOM_SHEET_BACKDROP}

Close Account Switcher Returns Home
    [Documentation]    ACC-03: dismissing the switcher returns to the account detail screen.
    ...
    ...                The switcher became a drawer with no close control — the app states it is
    ...                dismissed by swiping it away or tapping the content beside it — so the
    ...                journey is the swipe, and the assertion is arriving back on the detail
    ...                screen rather than a button that no longer exists.
    Open Account Switcher
    Dismiss Account Switcher Drawer
    # Assert on the SLIVER, the only element that leaves the tree on close. pw_drawer_content and the
    # add button stay MOUNTED when the drawer shuts, so asserting their absence reports a clean
    # dismissal as a failure (that wrong oracle is what made this case — and every drawer case — red).
    Page Should Not Contain Element    ${ACC_DRAWER_SLIVER}
    ...    message=The account switcher drawer sliver was still present after dismissal — the drawer did not close.
    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=20s
    Safe Screenshot

Open Add Account From Switcher
    [Documentation]    ACC-04: the switcher "+" opens the Add Account options (create / import / watch).
    ...                Self-closes: close the Add Account screen, then the switcher.
    # Start from Home, not from whatever the previous case left behind: ACC-05 runs first and a
    # drawer left open swallows this tap - device-proven 2026-11-06, where the + was tapped with
    # pw_drawer_content still present and the Add Account screen never opened.
    Close Account Switcher
    Open Account Switcher
    # Anchor on an always-present main option rather than add_account_see_other_options_button:
    # that toggle only renders while the extra options are COLLAPSED, and the screen can open with
    # them already expanded — the toggle is then absent although the screen is correct.
    Tap Add Account Until Options Open
    Safe Screenshot
    common.Click If Present    ${ACC_ADD_CLOSE_BUTTON}
    Sleep    1s
    Close Account Switcher

Tap Add Account Until Options Open
    [Documentation]    Tap the switcher '+' until the Add Account options render (anchored on the
    ...                always-present import entry). A single tap can land — Click reports success,
    ...                the button is on-screen and enabled — yet the screen simply stays; the app's
    ...                own green e2e suite hits this and taps again. The earlier "the '+' swallows
    ...                taps" reading was the relaunch inside Close Account Switcher firing on every
    ...                call and moving the app between the open and the tap, not a dead button.
    FOR    ${attempt}    IN RANGE    4
        common.Click If Present    ${ACC_MENU_ADD_BUTTON}
        ${open}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${ACC_ADD_IMPORT_BUTTON}    timeout=8s
        Return From Keyword If    ${open}
    END
    Wait Until Page Contains Element    ${ACC_ADD_IMPORT_BUTTON}    timeout=10s

Open Account Options Sheet
    [Documentation]    ACC-05: the account-detail "more" opens the account-options sheet (the
    ...                account-type-info header is a reliable anchor). Self-closes via the backdrop.
    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=30s
    Click Element    ${ACC_MORE_BUTTON}
    Wait Until Page Contains Element    ${ACC_TYPE_INFO_BUTTON}    timeout=15s
    Safe Screenshot
    common.Click If Present    ${ACC_BOTTOM_SHEET_BACKDROP}

Open Receive QR From Panel
    [Documentation]    ACC-06: the Receive action on the button panel opens the receive QR view
    ...                (copy + share address controls). The QR view is a PUSHED screen whose only
    ...                dismissal is an untestIDed navigation-header icon: the back key does not pop
    ...                it, so Leave Receive QR If Open relaunches as the guaranteed exit.
    Wait Until Page Contains Element    ${ACC_RECEIVE_BUTTON}    timeout=30s
    Click Element    ${ACC_RECEIVE_BUTTON}
    # Receive stopped opening straight on the QR view: useReceiveFundsRoutes takes ChainSelection
    # as the INITIAL route when needsChainSelection holds. Tolerant, and it asserts nothing - the
    # copy-address wait below is still what proves the QR view was reached.
    ${chain}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${ACC_RECEIVE_CHAIN_ALGORAND}    timeout=10s
    IF    ${chain}
        common.Tap Element Onscreen    ${ACC_RECEIVE_CHAIN_ALGORAND}
    END
    Wait Until Page Contains Element    ${ACC_RECEIVE_COPY_ADDRESS}    timeout=20s
    Page Should Contain Element    ${ACC_RECEIVE_SHARE_ADDRESS}
    Safe Screenshot
    # Assert the QR view is GONE. Waiting for more_button proves nothing here: it is in the page
    # source behind this screen, so that wait passed even when nothing had been popped, and the
    # next case inherited an untappable Home.
    Leave Receive QR If Open
    Wait Until Page Does Not Contain Element    ${ACC_RECEIVE_QR_CODE}    timeout=15s
    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=15s

Open Menu Tab
    [Documentation]    Tap the Menu bottom tab (tab_menu_button — the label 'Menu' doesn't navigate).
    ...                A lingering bottom-sheet backdrop from a prior test can swallow the tab tap, so
    ...                clear any backdrop and let it settle first. Anchors on menu_settings_button (a
    ...                touchable -> accessibility_id); menu_screen is a container -> resource-id only.
    common.Click If Present    ${ACC_BOTTOM_SHEET_BACKDROP}
    Sleep    1s
    Wait Until Page Contains Element    ${ACC_MENU_TAB}    timeout=30s
    Click Element    ${ACC_MENU_TAB}
    Wait Until Page Contains Element    ${ACC_MENU_SETTINGS_BUTTON}    timeout=30s

Verify Menu Tab Entries
    [Documentation]    ACC-07: the Menu tab renders its core entries (Settings / Staking / Contacts).
    Open Menu Tab
    Page Should Contain Element    ${ACC_MENU_SETTINGS_BUTTON}
    Page Should Contain Element    ${ACC_MENU_STAKING_BUTTON}
    Page Should Contain Element    ${ACC_MENU_CONTACTS_BUTTON}
    Safe Screenshot

Menu Navigates To Settings
    [Documentation]    ACC-08: Menu -> Settings reaches the Settings screen (Security item).
    Open Menu Tab
    Click Element    ${ACC_MENU_SETTINGS_BUTTON}
    Wait Until Page Contains Element    ${ACC_SETTINGS_SECURITY_ITEM}    timeout=20s
    Safe Screenshot

Open Account Options Panel
    [Documentation]    PERA-4686: open the account-options sheet and LEAVE it open (unlike
    ...                'Open Account Options Sheet', which self-closes via the backdrop for ACC-05).
    ...                Anchors on the always-present top option (copy-address).
    # Retry the tap, peeling any sheet left open first. A device probe on a fresh app showed the
    # sheet opening with every option row exposed under both resource-id and content-desc, so
    # neither the locator nor the testIDs were ever the problem: these cases run after the sheet
    # cases, and a backdrop one of those left behind swallows this tap. The sheet then never opens
    # and the failure reads as a missing option row rather than as the missed tap it is.
    # Deliberately no relaunch here — it re-triggers the PIN prompt, which cascades further.
    FOR    ${attempt}    IN RANGE    3
        # The account-switcher DRAWER sits open over Home on landing and after navigation. Its panel
        # covers the whole account screen, more_button included, so the tap lands on the switcher row
        # on top and is a no-op — the sheet never opens. The drawer has no close control and its scrim
        # is pointerEvents=none, so a tap can't dismiss it; the app closes it by swiping it away (Back
        # exits the app on Home). Device-proven on the EVM staging build: Close Account Switcher, then
        # a more_button tap, opens the options sheet with the Networks section exposed.
        Run Keyword And Ignore Error    Close Account Switcher
        Run Keyword And Ignore Error    Peel Open Bottom Sheets
        # A promo banner is a full-screen modal, not a bottom sheet, so peeling backdrops
        # leaves it up and every tap below lands on it instead. Same failure on both
        # platforms; the iOS screenshot at the failure showed the "Pera 7.0" card over an
        # otherwise healthy account screen.
        Run Keyword And Ignore Error    common.Dismiss Banners Carousel Modal If Present
        # v7.2.0's analytics-consent sheet renders a few seconds after Home with a full-screen scrim
        # that eats the more_button tap, so the options sheet never opens and account_options_header
        # never appears — the exact RK-01..RK-14 failure on bs://c433df55. Decline it here too.
        Run Keyword And Ignore Error    common.Dismiss Analytics Consent If Present
        Run Keyword And Ignore Error    common.Dismiss Blocking Overlays
        Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=40s
        common.Click If Present    ${ACC_MORE_BUTTON}
        ${opened}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${ACC_OPT_HEADER}    timeout=10s
        IF    ${opened}    BREAK
        Log    Account-options sheet did not open (attempt ${attempt}); retrying    level=WARN
        Sleep    1s
    END
    Wait Until Page Contains Element    ${ACC_OPT_HEADER}    timeout=15s
    Safe Screenshot

Scroll Options Sheet Until Visible
    [Documentation]    The options sheet is scrollable; management rows (rename/remove) sit below the
    ...                fold and aren't in the a11y tree until scrolled in. Swipe up until the row is
    ...                genuinely ON-SCREEN, not merely present.
    ...
    ...                Presence was the old stopping condition and it is not enough: Appium reports a
    ...                row below the viewport as displayed=true clickable=true, so the caller's
    ...                Click Element taps its centre off-screen, hits the system navigation bar and
    ...                presses HOME. The app lands on the launcher and the NEXT case fails with
    ...                something unrelated - RK-12 waiting 40s for more_button is exactly that.
    [Arguments]    ${locator}    ${max_swipes}=6
    FOR    ${i}    IN RANGE    ${max_swipes}
        ${found}=    Run Keyword And Return Status    Page Should Contain Element    ${locator}
        IF    ${found}
            ${onscreen}=    common.Bring Element Onscreen    ${locator}    2
            IF    ${onscreen}    RETURN
        END
        common.Swipe By Percent    50    75    50    35
        Sleep    1s
    END
    Wait Until Page Contains Element    ${locator}    timeout=10s
    ${onscreen}=    common.Bring Element Onscreen    ${locator}    3
    Should Be True
    ...    ${onscreen}
    ...    msg=${locator} is in the options sheet but could not be scrolled fully on-screen; tapping it would hit the system navigation bar instead

Remove Account Shows Confirmation
    [Documentation]    PERA-4686 activation: open Remove Account via its row testID
    ...                (account_option_remove-account), assert the testID'd remove CONFIRMATION button
    ...                appears, then dismiss WITHOUT executing (removing the only account wipes the
    ...                wallet). Tolerates the optional backup-warning "Continue" step first.
    Open Account Options Panel
    Scroll Options Sheet Until Visible    ${ACC_OPT_REMOVE}
    Click Element    ${ACC_OPT_REMOVE}
    # A not-yet-backed-up account shows a backup-warning sub-view first ("Yes, continue"),
    # then the remove-confirm view with the testID'd confirm button.
    ${confirm}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${ACC_REMOVE_CONFIRM_BUTTON}    timeout=8s
    IF    not ${confirm}
        Wait Until Page Contains Element    ${ACC_REMOVE_CONTINUE_LABEL}    timeout=10s
        Click Element    ${ACC_REMOVE_CONTINUE_LABEL}
        Wait Until Page Contains Element    ${ACC_REMOVE_CONFIRM_BUTTON}    timeout=10s
    END
    Page Should Contain Element    ${ACC_REMOVE_CONFIRM_BUTTON}
    Safe Screenshot
    # Cancel WITHOUT executing (removing the only account wipes the wallet) and leave the sheet clean.
    common.Click If Present    ${ACC_REMOVE_CANCEL_LABEL}
    Sleep    1s
    common.Click If Present    ${ACC_BOTTOM_SHEET_BACKDROP}

Rename Account Updates Name
    [Documentation]    PERA-4686 activation: open Rename via account_option_rename-account, clear the
    ...                input (rename_account_input), type a new name, Save (rename_account_save_button),
    ...                and assert the account selector reflects the new name. Non-destructive (reversible).
    Open Account Options Panel
    Scroll Options Sheet Until Visible    ${ACC_OPT_RENAME}
    Click Element    ${ACC_OPT_RENAME}
    Wait Until Page Contains Element    ${ACC_RENAME_INPUT}    timeout=15s
    Clear Text    ${ACC_RENAME_INPUT}
    Input Text    ${ACC_RENAME_INPUT}    ${ACC_RENAME_NEW_NAME}
    Click Element    ${ACC_RENAME_SAVE}
    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=15s
    Page Should Contain Element
    ...    xpath=//*[contains(@text,'${ACC_RENAME_NEW_NAME}') or contains(@content-desc,'${ACC_RENAME_NEW_NAME}')]
    Safe Screenshot

Add Account To Wallet
    [Documentation]    Phase-2 helper: create a new account inside the current wallet via the
    ...                switcher '+' (fund-free). The new account becomes active on Home.
    ...
    ...                The first entry is one of two, never both: a wallet that already has an HD
    ...                wallet is offered 'add account', one that does not is offered 'create
    ...                universal wallet'. Naming only the first made this helper depend on how the
    ...                suite's wallet happened to be created — it worked for the rekey suite and
    ...                timed out for the accounts suite on the very same screen.
    Open Account Switcher
    Tap Add Account Until Options Open
    ${has_add}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${ACC_ADD_ADD_BUTTON}    timeout=15s
    IF    ${has_add}
        Click Element    ${ACC_ADD_ADD_BUTTON}
        # Tolerant: builds from before the AddAccountOptions step go straight to naming. Nothing is
        # asserted here, and the naming screen is still waited for below, so a tap that does not
        # land fails there rather than passing quietly.
        ${options}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${ACC_ADD_OPTIONS_BUTTON}    timeout=12s
        IF    ${options}
            common.Tap Element Onscreen    ${ACC_ADD_OPTIONS_BUTTON}
        END
    ELSE
        Wait Until Page Contains Element    ${ACC_ADD_CREATE_WALLET_BUTTON}    timeout=20s
        Click Element    ${ACC_ADD_CREATE_WALLET_BUTTON}
    END
    Wait Until Page Contains Element    ${ACCOUNT_NAME_FINISH_BUTTON}    timeout=60s
    # Not a bare Click: the naming form grew a networks section below the input
    # (isChoosingNetworks = networkRows.length > 1, true for any multi-chain wallet), so
    # Finish can sit below the fold. Appium calls a below-viewport element clickable and the
    # tap lands on the system nav bar, pressing HOME.
    common.Tap Element Onscreen    ${ACCOUNT_NAME_FINISH_BUTTON}
    Run Keyword And Ignore Error    Dismiss PIN Prompt If Present
    Wait Until Page Contains Element    ${ACC_SELECTION_BUTTON}    timeout=60s

Dismiss Account Switcher Drawer
    [Documentation]    Dismiss the drawer by TAPPING its gesture-surface sliver, asserting the sliver
    ...                leaves the tree. NO relaunch (that is Close Account Switcher's job): a case
    ...                whose claim is "the drawer dismisses" must see a real dismissal, not a recovery.
    ...
    ...                The switcher is a 92%-width EDGE drawer (app PWDrawer, panel [0,0][993,2109]).
    ...                It has no close control and a pointerEvents=none scrim, so the only dismiss is
    ...                a tap on pw_drawer_gesture_surface — the 87px sliver right of the panel, which
    ...                carries a Gesture.Tap -> onClose while open. The app's own green e2e suite does
    ...                exactly this. A pan on the PANEL cannot close it (react-native-pager-view calls
    ...                requestDisallowInterceptTouchEvent(true) on ACTION_DOWN, starving the panel's
    ...                drag ancestor of the touch stream), and a vertical drag is cancelled by
    ...                failOffsetY([-24,24]) — an earlier "drag-down dismissed it" reading was the
    ...                top-edge drag pulling the notification shade, not a dismissal.
    ...
    ...                Success is the SLIVER leaving the tree, NOT the add button or pw_drawer_content:
    ...                the closed panel stays MOUNTED, so those linger whether open or shut.
    ${open}=    common.Element Is Present    ${ACC_DRAWER_SLIVER}
    Return From Keyword If    not ${open}
    FOR    ${attempt}    IN RANGE    3
        common.Click If Present    ${ACC_DRAWER_SLIVER}
        ${closed}=    Run Keyword And Return Status
        ...    Wait Until Page Does Not Contain Element    ${ACC_DRAWER_SLIVER}    timeout=8s
        Return From Keyword If    ${closed}
    END

Close Account Switcher
    [Documentation]    Dismiss the account-switcher drawer (tap its sliver), with a relaunch only as a
    ...                genuine last resort.
    ...
    ...                It is a 92%-width edge drawer with no close control and a pointerEvents=none
    ...                scrim, so there is no tappable backdrop — the sliver is the only target. Do NOT
    ...                press Back to help: on Home, Back leaves the app entirely and the next case runs
    ...                against the launcher.
    ...
    ...                Everything keys on the SLIVER, the only honest open-marker. The old version
    ...                keyed both the "is it open" guard and the relaunch condition on
    ...                account_menu_add_account_button, which stays MOUNTED when the drawer is closed —
    ...                so the relaunch fired on EVERY call and bounced callers (SwapForm, Quantum,
    ...                Rekey) off their screen between actions. That one wrong oracle, not any gesture,
    ...                was the whole drawer cascade.
    ${open}=    common.Element Is Present    ${ACC_DRAWER_SLIVER}
    Return From Keyword If    not ${open}
    Dismiss Account Switcher Drawer
    ${still_open}=    common.Element Is Present    ${ACC_DRAWER_SLIVER}
    IF    ${still_open}
        common.Relaunch App
        Run Keyword And Ignore Error
        ...    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=30s
    END

Count Switcher Rows
    [Documentation]    Open the switcher and return the count of testID'd per-account rows
    ...                (account_switcher_row_<address>). Closes nothing — caller manages the sheet.
    Open Account Switcher
    ${rows}=    Get WebElements    ${ACC_SWITCHER_ROW_ANY}
    ${n}=    Get Length    ${rows}
    RETURN    ${n}

Switch Account Via Switcher Row
    [Documentation]    ACC-P2-1: add a 2nd account, open the switcher, assert 2+ per-account rows
    ...                (account_switcher_row_<address>), tap one to select it, and confirm the account
    ...                home returns. Fund-free, non-destructive (the switcher row testID is the point).
    ...
    ...                The 2nd account is added by DEEPLINK (Add Watch Account By Deeplink) rather than
    ...                the switcher '+': the account-home overlay scrim (v7.2.0 consent sheet) blocked that tap (PER-3019),
    ...                so the switcher-add path is dead on the redesigned build. The row TAP this case
    ...                actually tests is unaffected by that bypass.
    Add Watch Account By Deeplink
    # After the deeplink add the switcher DRAWER is typically already open (its add control + rows are
    # present), and while it is open the toolbar account_selection_button is covered — so Open Account
    # Switcher (which taps that selector) would time out. Open it only when it is not already open.
    ${switcher_open}=    Run Keyword And Return Status    Page Should Contain Element    ${ACC_MENU_ADD_BUTTON}
    IF    not ${switcher_open}    Open Account Switcher
    ${rows}=    Get WebElements    ${ACC_SWITCHER_ROW_ANY}
    ${n}=    Get Length    ${rows}
    Should Be True    ${n} >= 2    Expected 2+ switcher rows, found ${n}
    Safe Screenshot
    Click Element    ${ACC_SWITCHER_ROW_ANY}
    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=20s
    Safe Screenshot

Remove Account Executes
    [Documentation]    ACC-P2-2: add an account first (so a real removal never wipes the wallet), then
    ...                remove the active account for real: more -> account_option_remove-account ->
    ...                backup-warning Continue (remove_account_backup_continue_button; key accounts hit
    ...                this first) -> remove_account_confirm_button. Verify the switcher row count drops
    ...                by exactly one. Destructive but self-contained (nets to the prior account count).
    ...
    ...                The account to remove is added AND selected by DEEPLINK (the switcher '+' is
    ...                blocked by the account-home overlay scrim, PER-3019). Selecting it is essential: a deeplink-added
    ...                account is not auto-active, so without the select the ACTIVE (and thus removed)
    ...                account would be the keyed HD wallet, not the throwaway watch. Removing a watch
    ...                account skips the backup-warning (no key), which the tolerant ${warn} already
    ...                handles.
    ...
    ...                The add is ignore-error so the case is isolation-safe: an earlier case in the
    ...                suite (ACC-P2-1) may already have added this watch address, and re-adding the
    ...                same address is a duplicate the WatchAccount screen refuses (submit disabled).
    ...                Either way the Select + remove below target the existing watch, and the count
    ...                assertion (counted AFTER ensuring it exists) still proves a real removal.
    Run Keyword And Ignore Error    Add Watch Account By Deeplink
    Select Account By Deeplink    ${WATCH_ACCOUNT_ADDRESS}
    ${before}=    Count Switcher Rows
    Close Account Switcher
    Open Account Options Panel
    Scroll Options Sheet Until Visible    ${ACC_OPT_REMOVE}
    Click Element    ${ACC_OPT_REMOVE}
    ${warn}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${ACC_REMOVE_BACKUP_CONTINUE}    timeout=8s
    IF    ${warn}    Click Element    ${ACC_REMOVE_BACKUP_CONTINUE}
    Wait Until Page Contains Element    ${ACC_REMOVE_CONFIRM_BUTTON}    timeout=15s
    Click Element    ${ACC_REMOVE_CONFIRM_BUTTON}
    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=30s
    ${after}=    Count Switcher Rows
    Close Account Switcher
    Should Be True    ${after} == ${before} - 1    Removal did not drop the account count (${before} -> ${after})
    Safe Screenshot

View Passphrase Reveal
    [Documentation]    PERA-4686 activation: account options → account_option_view-passphrase. On a
    ...                fresh wallet no PIN is set so the PIN gate is skipped. Acknowledge all 4 rows,
    ...                tap reveal, and assert the passphrase grid renders. Read-only — reveals the
    ...                THROWAWAY test wallet's mnemonic only (never a funded/real account); safe.
    Open Account Options Panel
    Scroll Options Sheet Until Visible    ${ACC_OPT_VIEW_PASSPHRASE}
    Click Element    ${ACC_OPT_VIEW_PASSPHRASE}
    Wait Until Page Contains Element    ${ACC_PASSPHRASE_ACK_REVEAL}    timeout=20s
    Click Element    ${ACC_PASSPHRASE_ACK_ROW0}
    Click Element    ${ACC_PASSPHRASE_ACK_ROW1}
    Click Element    ${ACC_PASSPHRASE_ACK_ROW2}
    Click Element    ${ACC_PASSPHRASE_ACK_ROW3}
    Click Element    ${ACC_PASSPHRASE_ACK_REVEAL}
    Wait Until Page Contains Element    ${ACC_PASSPHRASE_GRID}    timeout=20s
    Safe Screenshot
    # Self-close like every other sheet case in this suite; this one stacks two layers, and
    # leaving them up is what sank ACC-P2-1 and ACC-P2-2.
    Peel Open Bottom Sheets
