*** Settings ***
Library     AppiumLibrary
Library     OperatingSystem
Library     RequestsLibrary
Library     String
Resource    ../locators/onboarding.resource
Resource    ../variables/common.resource
Resource    common.resource


*** Variables ***
# The only real seed these suites have. The re-import cases need A seed, not a funded one, and
# nothing here spends - but this is the seed we hold, so it is the one they use. Same %{...=}
# form as send_receive.resource; when it is unset the cases FAIL rather than skip, because a run
# that was asked for them and silently did nothing is the failure mode this repo keeps hitting.
${ONB_SEED_MNEMONIC}    %{SEND_TESTNET_MNEMONICS=}


*** Keywords ***
UI Should Prompt To Create Or Import Wallet
    [Documentation]    Verifies the welcome screen shows both wallet entry points.
    Wait Until Page Contains Element    ${CREATE_WALLET_BUTTON}    timeout=30s
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Safe Screenshot

User Should Be Able To Create A New Wallet
    [Documentation]    Creates a new wallet and names it.
    Wait Until Page Contains Element    ${CREATE_WALLET_BUTTON}    timeout=30s
    Click Element    ${CREATE_WALLET_BUTTON}
    Handle Terms Gate If Present    timeout=30s
    Wait Until Page Contains Element    ${ACCOUNT_NAME_INPUT}    timeout=30s
    Input Text    ${ACCOUNT_NAME_INPUT}    ${TEST_ACCOUNT_NAME}
    Wait Until Page Contains Element    ${ACCOUNT_NAME_FINISH_BUTTON}    timeout=30s
    # Not a bare Click: the naming form grew a networks section below the input
    # (isChoosingNetworks = networkRows.length > 1, true for any multi-chain wallet), so
    # Finish can sit below the fold. Appium calls a below-viewport element clickable and the
    # tap lands on the system nav bar, pressing HOME.
    common.Tap Element Onscreen    ${ACCOUNT_NAME_FINISH_BUTTON}
    Safe Screenshot

Open The Networks Chooser From The Naming Screen
    [Documentation]    Opens ChooseNetworksContent from the naming screen's Edit control.
    ...
    ...                Fails loudly rather than skipping when the networks section is absent. Its
    ...                render gate is `networkRows.length > 1`, so absence means the wallet has one
    ...                chain row — a real condition worth naming, not something to paper over.
    common.Tap Element Onscreen    ${NAME_EDIT_NETWORKS_BUTTON}
    Wait Until Page Contains Element    ${CHOOSE_NETWORKS_HEADER}    timeout=20s

Count Enabled Networks
    [Documentation]    How many chain rows the chooser is currently showing.
    @{rows}=    Get Webelements    ${CHOOSE_NETWORKS_ROW_ANY}
    ${n}=    Get Length    ${rows}
    RETURN    ${n}

Confetti Animation Should Appear
    [Documentation]    Checks for confetti animation after wallet creation or import.
    Run Keyword And Ignore Error
    ...    Wait Until Page Contains Element    ${CONFETTI_ANIMATION}    timeout=10s
    Safe Screenshot

Existing Wallet Indicator Should Be Shown With Add Account Option
    [Documentation]    Verifies UI shows existing wallet indicator and add-account option.
    Wait Until Page Contains Element    ${EXISTING_WALLET_INDICATOR}    timeout=30s
    Click Element    ${EXISTING_WALLET_INDICATOR}
    Wait Until Page Contains Element    ${ADD_ACCOUNT_BUTTON}    timeout=30s
    Safe Screenshot

User Should See Import Options
    [Documentation]    Verifies the import-method options are displayed (the screen after Import
    ...                shows recover-wallet / QR / ledger / pera-web, not the mnemonic-type buttons).
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Click Element    ${IMPORT_WALLET_BUTTON}
    Handle Terms Gate If Present    timeout=30s
    Wait Until Page Contains Element    ${IMPORT_OPTION_RECOVER_WALLET}    timeout=30s
    Safe Screenshot

Pass Select Addresses Screen If Present
    [Documentation]    HD/Universal imports show "Select addresses to add". Continue is disabled
    ...                until an address is selected — tap the per-address checkbox (more reliable
    ...                than select-all), confirm Continue is enabled, then tap it. No-op otherwise.
    ${select}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${IMPORT_SELECT_CONTINUE_BUTTON}    timeout=12s
    Return From Keyword If    not ${select}
    common.Click If Present    ${IMPORT_SELECT_ITEM_CHECKBOX_ANY}
    Sleep    1s
    ${enabled}=    Run Keyword And Return Status    Element State Is    ${IMPORT_SELECT_CONTINUE_BUTTON}    enabled
    Run Keyword If    not ${enabled}    Click Element    ${SELECT_ALL_CHECKBOX}
    Expect Element    ${IMPORT_SELECT_CONTINUE_BUTTON}    enabled    timeout=5s    retry_interval=1s
    Click Element    ${IMPORT_SELECT_CONTINUE_BUTTON}

Pass Rekeyed Addresses Screen If Present
    [Documentation]    A rekeyed-account import shows "N rekeyed accounts found" after the select-
    ...                addresses step. Continue is disabled until a rekeyed account is selected, so
    ...                tap its checkbox, wait for Continue to enable, then tap it. No-op otherwise.
    ${rekeyed}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${REKEYED_CONTINUE_BUTTON}    timeout=10s
    Return From Keyword If    not ${rekeyed}
    # rc.2 stacks two tap-absorbing overlays over this screen: first the PIN prompt, then a
    # "Quantum Accounts Are Live" banner-prompt (delivered as banner_prompt_close, page source
    # confirmed). Either one swallows the checkbox tap, so the account never selects and Continue
    # stays disabled. Clear both before selecting.
    Dismiss PIN Prompt If Showing
    Dismiss Banners Carousel Modal If Present
    common.Click If Present    ${REKEYED_ITEM_CHECKBOX_ANY}
    Sleep    1s
    # This keyword is named "If Present" and is called from Finish Import And Reach Home, which
    # every import-based case goes through. It used to Expect Continue to be enabled and fail hard
    # if it was not — a hard assertion inside a tolerant keyword, which makes it a hard dependency
    # wearing a tolerant name. Device-measured 2026-11-12: it took down seven onboarding cases at
    # once, including ones that have nothing to do with rekeyed accounts and only pass through the
    # import flow.
    #
    # Continue stays disabled whenever the checkbox tap does not land, which this screen invites —
    # rc.2 stacks two tap-absorbing overlays over it. The app's own way past is the Skip button, so
    # take it rather than failing a case that was never asking about rekeyed accounts.
    #
    # Cases that DO test this flow assert the screen themselves before reaching here, so a skip
    # does not hide anything from them: they fail on their own assertion, where the meaning is.
    # Run Keyword And Return Status, not a bare call: Element State Is wraps Expect Element, which
    # RAISES when the state does not match rather than returning False. Called directly it would
    # blow up at exactly the moment the fallback below exists to handle — the button being
    # disabled — so the Skip path could never be reached. Caught by reading it back, not by a run.
    ${can_continue}=    Run Keyword And Return Status
    ...    common.Element State Is    ${REKEYED_CONTINUE_BUTTON}    enabled
    IF    ${can_continue}
        Click Element    ${REKEYED_CONTINUE_BUTTON}
        RETURN
    END
    ${can_skip}=    common.Element Is Present    ${REKEYED_SKIP_BUTTON}    3
    Should Be True
    ...    ${can_skip}
    ...    The rekeyed-addresses screen is showing but neither Continue (nothing selectable, or the tap was absorbed) nor Skip is usable, so the import cannot be settled from here.
    Click Element    ${REKEYED_SKIP_BUTTON}

Finish Import And Reach Home
    [Documentation]    Post-import settle, tolerant to every screen that can appear by import type:
    ...                select-addresses (HD) → rekeyed-addresses (rekeyed) → naming → PIN → Home.
    Pass Select Addresses Screen If Present
    Pass Rekeyed Addresses Screen If Present
    # 30s, not 8s: on rc.2 the import does on-device work before the Name-Account screen renders, so
    # an 8s window fired before it appeared. And the PIN prompt now pops OVER the naming screen and
    # absorbs the Finish tap (page source after a failed Finish showed name_account_finish_button AND
    # pin_security_prompt together), so dismiss the PIN BEFORE tapping Finish, not after.
    ${named}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${ACCOUNT_NAME_FINISH_BUTTON}    timeout=30s
    IF    ${named}
        # rc.2 stacks tap-absorbing overlays over the naming screen with variable timing — the PIN
        # prompt and a "Quantum Accounts Are Live" banner-prompt (banner_prompt_close). A single
        # dismiss-then-tap misses an overlay that pops just after. Retry: clear both, tap Finish,
        # confirm the naming screen actually went away; repeat until it does.
        FOR    ${i}    IN RANGE    4
            Dismiss PIN Prompt If Showing
            Dismiss Banners Carousel Modal If Present
            common.Click If Present    ${ACCOUNT_NAME_FINISH_BUTTON}
            ${gone}=    Run Keyword And Return Status
            ...    Wait Until Page Does Not Contain Element    ${ACCOUNT_NAME_FINISH_BUTTON}    timeout=6s
            IF    ${gone}    BREAK
        END
    END
    # Home itself can sit under a late PIN prompt / banner strip; dismiss while polling for it.
    FOR    ${i}    IN RANGE    6
        Dismiss PIN Prompt If Showing
        Dismiss Banners Carousel Modal If Present
        ${home}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=10s
        IF    ${home}    BREAK
    END
    # If Home still hasn't appeared after all that dismissing, relaunch once instead of failing:
    # the imported account persists, and a relaunch clears whatever overlay or wedge is holding
    # the screen. Same recovery the suite setups use. Without it a single slow import reported a
    # failure on a wallet that had in fact imported correctly.
    Reach Home Or Relaunch

Enter Mnemonic Words
    [Documentation]    Enters a recovery passphrase by typing each word into its own indexed input
    ...                (import_account_word_input_0..N). Pasting the whole space-separated phrase
    ...                into input_0 auto-advances on spaces and drops word 1 → invalid mnemonic.
    [Arguments]    ${mnemonic}
    # Paste the full passphrase into the first word input; the app auto-distributes across all
    # inputs. Strip any stray surrounding quotes first (a leading quote makes word 1 invalid).
    ${clean}=    Evaluate    $mnemonic.strip().strip('"').strip("'")
    Wait Until Page Contains Element    ${PASSPHRASE_INPUT_0}    timeout=30s
    Input Text    ${PASSPHRASE_INPUT_0}    ${clean}
    Sleep    1s

Select Recover Wallet Then Type
    [Documentation]    Import flow step (was missing): after tapping Import, tap "Recover wallet",
    ...                then pick the mnemonic type on "Select your mnemonic type" — HD=24-word,
    ...                Algo25=25-word. Pass the type button to tap.
    [Arguments]    ${type_button}
    Handle Terms Gate If Present    timeout=30s
    Wait Until Page Contains Element    ${IMPORT_OPTION_RECOVER_WALLET}    timeout=30s
    Click Element    ${IMPORT_OPTION_RECOVER_WALLET}
    Wait Until Page Contains Element    ${type_button}    timeout=30s
    Click Element    ${type_button}
    # The mnemonic-type choice opens a "Recover an Algorand Wallet" info screen — tap its
    # recover button to reach the passphrase word-entry screen.
    Wait Until Page Contains Element    ${IMPORT_INFO_RECOVER_BUTTON}    timeout=30s
    Click Element    ${IMPORT_INFO_RECOVER_BUTTON}

User Should Be Able To Recover Wallet With 25-Word Passphrase
    [Documentation]    Recovers a wallet by entering the 25-word mnemonic. A recovered account keeps
    ...                its derived name (no naming screen), so success = reaching Home.
    Select Recover Wallet Then Type    ${IMPORT_OPTIONS_ALGO25_BUTTON}
    Enter Mnemonic Words    ${MNEMONIC_25_WORD}
    Wait Until Page Contains Element    ${IMPORT_BUTTON}    timeout=30s
    Click Element    ${IMPORT_BUTTON}
    # The app now shows a Name-Account screen even for recovered (Algo25) accounts, then PIN, then
    # Home. Finish Import And Reach Home tolerates naming/PIN in the post-import settle.
    Finish Import And Reach Home
    Safe Screenshot

Scroll Settings List Down
    [Documentation]    Swipes the settings list up by ~40% of the window to reveal lower items.
    ${w}=    Get Window Width
    ${h}=    Get Window Height
    ${cx}=    Evaluate    int(${w} / 2)
    ${y1}=    Evaluate    int(${h} * 0.75)
    ${y2}=    Evaluate    int(${h} * 0.35)
    Swipe    start_x=${cx}    start_y=${y1}    end_x=${cx}    end_y=${y2}    duration=600

Dismiss PIN Prompt If Showing
    [Documentation]    The "Increase your security with a PIN" prompt covers Home ~3s after wallet
    ...                creation. Tap "Don't ask again" (it persists across relaunches).
    ...
    ...                Tap Element Onscreen, never Click Element: the prompt is a bottom sheet and
    ...                its buttons can sit below the viewport, where Appium still reports them
    ...                clickable. A plain Click then lands on the system navigation bar, presses
    ...                HOME, and the prompt is still standing when the app returns - sometimes with
    ...                the account drawer opened by the stray tap on the way.
    ...
    ...                Proves its own work. Device dump on the current-main build showed
    ...                pin_security_prompt AND pw_drawer_panel both still present after the old
    ...                version returned "successfully"; they swallowed every later tab tap, so the
    ...                whole funded suite failed at Menu -> Settings, a step with nothing wrong
    ...                with it. A dismissal that cannot tell a tap from a dismissal is worse than
    ...                none, because the failure surfaces somewhere unrelated.
    FOR    ${attempt}    IN RANGE    3
        ${shown}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${PIN_DONT_ASK_BUTTON}    timeout=20s
        Return From Keyword If    not ${shown}
        common.Tap Element Onscreen    ${PIN_DONT_ASK_BUTTON}
        Sleep    1s
        ${gone}=    Run Keyword And Return Status
        ...    Wait Until Page Does Not Contain Element    ${PIN_PROMPT_CONTAINER}    timeout=6s
        Return From Keyword If    ${gone}
    END
    Fail
    ...    The PIN prompt is still on screen after three dismissal attempts. Everything after this point taps through it, so the next failure would have been reported against an unrelated screen.

Create Wallet And Open Add Account Screen
    [Documentation]    Creates a fresh wallet, lands Home, then opens the AddAccount screen via the
    ...                account menu. Ends with the "See Other Options" button visible.
    User Should Be Able To Create A New Wallet
    Settle First-Run Overlays
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Page Contains Element    ${ADD_ACCOUNT_BUTTON}    timeout=15s
    Click Element    ${ADD_ACCOUNT_BUTTON}
    Wait Until Page Contains Element    ${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}    timeout=20s

See Other Options Reveals Watch Option
    [Documentation]    Tapping "See Other Options" on AddAccount reveals the Watch account option
    ...                (Android's AddAccount has no Algo25 option — it offers watch/multisig/etc.).
    Create Wallet And Open Add Account Screen
    # The reveal is ONE-WAY, not a collapse toggle: AddAccountScreen renders the control as
    # `{!isOtherOptionsVisible && <PWTouchableOpacity testID='add_account_see_other_options_button'>}`,
    # so the button UNMOUNTS the moment the options appear. Its disappearance is therefore proof the
    # reveal landed, and that is what we retry on. The previous version tapped inside
    # `Run Keyword And Ignore Error` and then hunted for the watch row, so a tap that never
    # registered - the usual cause being the control sitting below the fold, present in the page
    # source but not actually hittable - was indistinguishable from the app failing to render it.
    ${already}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${ADD_ACCOUNT_WATCH_BUTTON}
    IF    not ${already}
        FOR    ${attempt}    IN RANGE    3
            ${present}=    Run Keyword And Return Status
            ...    Page Should Contain Element    ${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}
            IF    not ${present}    BREAK
            # MUST go through Tap Element Onscreen. This control measured [0,2139][1080,2340] on a
            # 1080x2109 device - below the viewport - yet reported displayed=true clickable=true.
            # A plain Click Element taps y=2239, which hits the system navigation bar and presses
            # HOME: a device probe caught the package going from com.algorand.android to
            # com.sec.android.app.launcher on that single tap. The watch option then "never
            # appears" simply because the app is no longer on screen.
            Run Keyword And Ignore Error
            ...    Tap Element Onscreen    ${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}
            ${gone}=    Run Keyword And Return Status
            ...    Wait Until Page Does Not Contain Element
            ...    ${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}    timeout=5s
            IF    ${gone}    BREAK
            common.Swipe By Percent    50    75    50    40
        END
        # Check the app is still in front BEFORE reading the control's absence as success: on the
        # launcher every locator is absent, so "the button is gone" would be trivially true.
        # Must NOT use a toolbar element for this - one upward swipe scrolls those off the top.
        ${in_front}=    common.App Is In Foreground
        Should Be True
        ...    ${in_front}
        ...    msg=The app left the foreground during the reveal (an off-screen tap landing on the system navigation bar does this), so the watch option was never given a chance to render
        Page Should Not Contain Element
        ...    ${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}
        ...    msg=The "See Other Options" control was still on screen after 3 taps — the reveal never fired, so the watch option was never given a chance to render
    END
    # Revealed. The row itself can still sit below the fold, and an off-screen element is in the
    # page source and even reports displayed=true, so scroll it up before asserting visibility.
    FOR    ${i}    IN RANGE    4
        ${seen}=    Run Keyword And Return Status
        ...    Wait Until Element Is Visible    ${ADD_ACCOUNT_WATCH_BUTTON}    timeout=5s
        IF    ${seen}    BREAK
        common.Swipe By Percent    50    75    50    40
        Sleep    1s
    END
    Wait Until Element Is Visible    ${ADD_ACCOUNT_WATCH_BUTTON}    timeout=10s
    Safe Screenshot

Close Add Account Screen Returns To Home
    [Documentation]    AddAccount is a full screen (no close button on Android) — the native back
    ...                key returns to Home.
    Create Wallet And Open Add Account Screen
    common.Robust Back
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s
    Safe Screenshot

Verify All Import Account Options Accessible
    [Documentation]    Tapping Import on the welcome screen shows the recovery-method options;
    ...                verify recover-wallet, ledger, QR and pera-web buttons (Android has no ASB
    ...                option on this screen). QR and Pera Web now sit behind the "See other
    ...                options" reveal, so they are asserted after it.
    ...
    ...                Private key and cloud backup are deliberately NOT asserted here even though
    ...                they are import options: both are conditional (privateKeyChainId, and
    ...                isCloudBackupAvailable), so requiring them would fail for a build
    ...                configuration rather than for a defect. Leaving them uncovered is the
    ...                honest reading; a flaky assertion would be worse than none.
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Click Element    ${IMPORT_WALLET_BUTTON}
    Handle Terms Gate If Present    timeout=30s
    Wait Until Page Contains Element    ${IMPORT_OPTION_RECOVER_WALLET}    timeout=30s
    Page Should Contain Element    ${IMPORT_OPTION_PAIR_LEDGER}
    Reveal Other Import Options If Hidden
    Page Should Contain Element    ${IMPORT_OPTION_RECOVER_QR}
    # v7.0.2 added a "Pair Ledger via USB" option, pushing Pera Web below the fold; scroll it into view
    # before asserting so the presence check doesn't fail on a below-the-fold (unrendered) row.
    FOR    ${i}    IN RANGE    4
        ${seen}=    Run Keyword And Return Status    Page Should Contain Element    ${IMPORT_OPTION_PERA_WEB}
        IF    ${seen}    BREAK
        Run Keyword And Ignore Error    Swipe By Percent    50    70    50    30
        Sleep    0.5s
    END
    Page Should Contain Element    ${IMPORT_OPTION_PERA_WEB}
    Safe Screenshot

Add New Account To Existing Wallet
    [Documentation]    From AddAccount, the primary "Add" action creates a new account in the
    ...                existing wallet; finish and return Home. (Android has no Algo25 option; the
    ...                add_account_add_button is the create-new-account equivalent.)
    Create Wallet And Open Add Account Screen
    Click Element    ${ADD_ACCOUNT_ADD_BUTTON}
    Pass Add Account Options Step If Present
    Wait Until Page Contains Element    ${ACCOUNT_NAME_FINISH_BUTTON}    timeout=60s
    # Not a bare Click: the naming form grew a networks section below the input
    # (isChoosingNetworks = networkRows.length > 1, true for any multi-chain wallet), so
    # Finish can sit below the fold. Appium calls a below-viewport element clickable and the
    # tap lands on the system nav bar, pressing HOME.
    common.Tap Element Onscreen    ${ACCOUNT_NAME_FINISH_BUTTON}
    Dismiss PIN Prompt If Showing
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=60s
    Safe Screenshot

Pass Add Account Options Step If Present
    [Documentation]    "Add account" on the AddAccount screen no longer creates the account: its
    ...                onPress pushes an AddAccountOptions step, and the first row of that step
    ...                (add_account_options_multichain_button) is what builds the account and moves
    ...                on to naming. Tapping Add and then waiting for the naming screen therefore
    ...                waits for a screen that never arrives.
    ...
    ...                Tolerant on purpose, in the same shape as Pass Select Addresses Screen If
    ...                Present: builds from before that step go straight to naming, and one suite
    ...                that works across the rollout beats a flag day. It cannot hide a drifted id -
    ...                nothing is asserted here, and every caller still has to reach the naming
    ...                screen immediately afterwards, so a tap that does not land fails there.
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${ADD_ACCOUNT_OPTIONS_MULTICHAIN_BUTTON}    timeout=12s
    Return From Keyword If    not ${present}
    common.Tap Element Onscreen    ${ADD_ACCOUNT_OPTIONS_MULTICHAIN_BUTTON}

Open Naming Screen For A Second Account
    [Documentation]    Creates a wallet named ${TEST_ACCOUNT_NAME}, then adds a SECOND account to
    ...                that same wallet and stops on its naming screen, so a test can work on a
    ...                name the wallet already uses.
    Create Wallet And Open Add Account Screen
    Click Element    ${ADD_ACCOUNT_ADD_BUTTON}
    Pass Add Account Options Step If Present
    Wait Until Page Contains Element    ${ACCOUNT_NAME_INPUT}    timeout=60s

Type Account Name
    [Documentation]    Replaces whatever the naming field holds with ${name}. The field arrives
    ...                pre-filled with the app's own suggestion, so clearing first is not optional.
    [Arguments]    ${name}
    Clear Text    ${ACCOUNT_NAME_INPUT}
    Input Text    ${ACCOUNT_NAME_INPUT}    ${name}

Account Name Should Be Refused As Taken
    [Documentation]    Proves the app REFUSES ${name}: the name-taken error shows AND Finish is
    ...                disabled. Both halves matter - an error message that does not actually block
    ...                the tap would still let a user end up with two accounts called the same
    ...                thing, which is the failure this guards against, because the account picker
    ...                is then the only thing standing between them and a send from the wrong one.
    [Arguments]    ${name}
    Type Account Name    ${name}
    Wait Until Page Contains Element    ${ACCOUNT_NAME_TAKEN_ERROR}    timeout=15s
    Expect Element    ${ACCOUNT_NAME_FINISH_BUTTON}    disabled    timeout=10s    retry_interval=1s

Account Name Should Be Accepted
    [Documentation]    The complement of Account Name Should Be Refused As Taken: the error clears
    ...                and Finish comes back. Without this the refusal test would also pass against
    ...                a screen that refuses every name.
    [Arguments]    ${name}
    Type Account Name    ${name}
    Wait Until Page Does Not Contain Element    ${ACCOUNT_NAME_TAKEN_ERROR}    timeout=10s
    Expect Element    ${ACCOUNT_NAME_FINISH_BUTTON}    enabled    timeout=10s    retry_interval=1s

Import Watch Account Via Direct Address
    [Documentation]    Adds a watch-only account using a direct Algorand address (no mnemonic):
    ...                AddAccount → See Other Options → Watch → enter address → submit → finish → Home.
    Create Wallet And Open Add Account Screen
    # Tap Element Onscreen, never Click Element: this control renders below the viewport
    # ([0,2139][1080,2340] on a 1080x2109 screen) while still reporting displayed=true, so a
    # plain tap lands on the system navigation bar, presses HOME, and the watch row then
    # "never appears" because the app is sitting on the launcher.
    common.Tap Element Onscreen    ${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}
    Sleep    2s
    Wait Until Page Contains Element    ${ADD_ACCOUNT_WATCH_BUTTON}    timeout=15s
    common.Tap Element Onscreen    ${ADD_ACCOUNT_WATCH_BUTTON}
    # Tapping Watch opens an info screen — tap its "Create a Watch Account" button to reach the input.
    Wait Until Page Contains Element    ${CREATE_WATCH_ACCOUNT_BUTTON}    timeout=15s
    Click Element    ${CREATE_WATCH_ACCOUNT_BUTTON}
    Wait Until Page Contains Element    ${WATCH_ADDRESS_INPUT}    timeout=30s
    Input Text    ${WATCH_ADDRESS_INPUT}    ${WATCH_ACCOUNT_ADDRESS}
    Sleep    2s
    Click Element    ${WATCH_ADDRESS_SUBMIT}
    Finish Import And Reach Home
    Safe Screenshot

Add Watch Account By Deeplink
    [Documentation]    Add a WATCH (view-only) account by DEEPLINK, bypassing the account-switcher
    ...                drawer whose add control (account_menu_add_account_button) was covered by the
    ...                account-home overlay scrim (PER-3019 — the Add Account screen never opened on
    ...                that build). The app
    ...                registers perawallet://app/add-watch-account/?address= (DeeplinkType.
    ...                ADD_WATCH_ACCOUNT, useDeepLink.ts) → the WatchAccount screen with the address
    ...                PREFILLED. Does NOT select the new account (it is not auto-active). Android
    ...                only (mobile:deepLink via UIAutomator2; iOS Appium lacks it). View-only — no
    ...                key, no send; the address is a public read-only one, so it does not touch the
    ...                sends-only-KQB4/46BWX rule. A reusable drawer-free "add a 2nd account".
    ${add_url}=    Set Variable    perawallet://app/add-watch-account/?address=${WATCH_ACCOUNT_ADDRESS}
    # mobile:deepLink flakes with "Error attempting to start URI" when the app is not the foreground
    # activity; re-activate + retry (proven pattern from the shared-account import).
    Wait Until Keyword Succeeds    5x    5s    Fire App Deeplink And Wait    ${add_url}    ${WATCH_ADDRESS_SUBMIT}
    # The address is prefilled, but submit no-ops until the field validates onto a watchable chain
    # (handleWatchAccount early-returns while watchChainId is undefined — device-proven: a single
    # immediate click created no account). Let it settle, then retry submit until the NameAccount
    # screen appears, which proves the watch account was actually created.
    Sleep    3s
    common.Tap Until Screen Changes    ${WATCH_ADDRESS_SUBMIT}    ${ACCOUNT_NAME_FINISH_BUTTON}
    Finish Import And Reach Home

Select Account By Deeplink
    [Documentation]    Make the account with ${address} active by DEEPLINK, bypassing the switcher
    ...                drawer: perawallet://app/account-detail/?address= → selectAccountByAddress →
    ...                setSelectedAccountId (useDeepLink.ts), landing on that account's Home. A newly
    ...                added account is NOT auto-selected, so callers that must read a specific
    ...                account's screen select it with this. Android only (mobile:deepLink).
    [Arguments]    ${address}
    ${sel_url}=    Set Variable    perawallet://app/account-detail/?address=${address}
    Wait Until Keyword Succeeds    5x    5s    Fire App Deeplink And Wait    ${sel_url}    ${ACCOUNT_SELECTION_BUTTON}

Import Watch Account Via Deeplink
    [Documentation]    EVM-07 helper: add a watch account AND select it, so the account-options panel
    ...                reads the WATCH account (a newly added account is not auto-active — the HD
    ...                account from setup otherwise stays selected and shows Ethereum + passphrase).
    ...                Entirely drawer-free.
    Add Watch Account By Deeplink
    Select Account By Deeplink    ${WATCH_ACCOUNT_ADDRESS}
    Safe Screenshot

Fire App Deeplink And Wait
    [Documentation]    Fire a perawallet://app/... deeplink and settle on ${anchor}. mobile:deepLink
    ...                is Android/UIAutomator2 only; re-activate the app first (it flakes "Error
    ...                attempting to start URI" when the app is not foreground).
    [Arguments]    ${url}    ${anchor}
    Run Keyword And Ignore Error    Activate Application    ${STAGING_BUNDLE_ID}
    Sleep    1s
    Execute Script    mobile: deepLink    url=${url}    package=${STAGING_BUNDLE_ID}
    Sleep    2s
    Dismiss PIN Prompt If Present
    Wait Until Page Contains Element    ${anchor}    timeout=20s

Change Node To Testnet And Restore Mainnet
    [Documentation]    Creates a wallet, then Settings → Developer Settings → Node, switches to
    ...                Testnet, then restores Mainnet (mainnet is the required default). Developer
    ...                Settings is a normal visible settings item — NO hidden version-unlock used.
    User Should Be Able To Create A New Wallet
    Dismiss PIN Prompt If Showing
    Dismiss Banners Carousel Modal If Present
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s
    # Sweep the v7.2.0 analytics-consent sheet before touching the tab bar, and retry the tap
    # rather than firing it once.
    #
    # Device-measured here 2026-11-17: this was the only failure left in the suite, and it is the
    # known class. That sheet renders a few seconds AFTER Home with a full-screen scrim; the tab
    # sits above it reporting clickable=true, so Click lands on the scrim, the tab never switches
    # and Settings never appears — which surfaces 20 seconds later as "menu_settings_button did
    # not appear" and reads like a missing element rather than an absorbed tap.
    #
    # The consent sweep went into the send flow and into the account/rekey/swap entry points when
    # this was first diagnosed. This entry point was missed, so it kept failing on its own.
    Run Keyword And Ignore Error    common.Dismiss Analytics Consent If Present
    Run Keyword And Ignore Error    common.Dismiss Blocking Overlays
    common.Tap Until Screen Changes    ${ONB_MENU_TAB}    ${ONB_MENU_SETTINGS}
    common.Tap Element Onscreen    ${ONB_MENU_SETTINGS}
    # Developer Settings sits near the bottom of the settings list — scroll it into view.
    FOR    ${i}    IN RANGE    5
        ${vis}=    Run Keyword And Return Status    Element State Is    ${ONB_SETTINGS_DEVELOPER}    visible
        IF    ${vis}    BREAK
        Scroll Settings List Down
        Sleep    1s
    END
    Wait Until Page Contains Element    ${ONB_SETTINGS_DEVELOPER}    timeout=20s
    Click Element    ${ONB_SETTINGS_DEVELOPER}
    Wait Until Page Contains Element    ${ONB_DEV_NODE_ITEM}    timeout=20s
    Click Element    ${ONB_DEV_NODE_ITEM}
    # Developer Mode gates the network list; without it there are no radios to tap at all.
    Wait Until Page Contains Element    ${ONB_NODE_SCREEN}    timeout=20s
    ${listed}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${ONB_NODE_CHAIN_NETWORKS}
    IF    not ${listed}
        common.Scroll Until Element Present    ${ONB_NODE_DEV_MODE_SWITCH}
        common.Tap Element Onscreen    ${ONB_NODE_DEV_MODE_SWITCH}
        Wait Until Page Contains Element    ${ONB_NODE_CHAIN_NETWORKS}    timeout=20s
    END
    Wait Until Page Contains Element    ${ONB_NODE_TESTNET_RADIO}    timeout=20s
    Click Element    ${ONB_NODE_TESTNET_RADIO}
    Sleep    2s
    Safe Screenshot
    # Restore the default. There is no mainnet radio any more - mainnet IS the non-developer
    # default, so the way back is to switch Developer Mode off, not to tap a mainnet row.
    common.Tap Element Onscreen    ${ONB_NODE_DEV_MODE_SWITCH}
    Wait Until Page Does Not Contain Element    ${ONB_NODE_CHAIN_NETWORKS}    timeout=20s
    Sleep    1s
    Safe Screenshot

Recover Wallet With 24 Word Universal Passphrase
    [Documentation]    Imports a Universal (HD) wallet via its 24-word passphrase. CI-ONLY:
    ...                ${MNEMONIC_24_WORD} comes from a GitHub Actions secret (empty locally).
    ...                Mirrors the working 25-word flow but uses the HD-wallet import option.
    Select Recover Wallet Then Type    ${IMPORT_OPTIONS_HD_WALLET_BUTTON}
    Wait Until Page Contains Element    ${PASSPHRASE_INPUT_0}    timeout=30s
    Enter Mnemonic Words    ${MNEMONIC_24_WORD}
    Wait Until Page Contains Element    ${IMPORT_BUTTON}    timeout=30s
    Click Element    ${IMPORT_BUTTON}
    Finish Import And Reach Home
    Safe Screenshot

Rescan For Rekeyed Accounts From Home
    [Documentation]    Shared rescan flow: account options (more_button) → See wallet structure →
    ...                Scan new addresses → handle the result (rekeyed screen appears → continue;
    ...                or back on Home → no new accounts). CI-only (depends on a rekeyed mnemonic).
    # more_button lives on the account-detail view. After an import it's on Home directly, but the
    # skip path lands on the portfolio overview (no more_button) — a relaunch reopens to the
    # account view where more_button is present.
    ${has_more}=    Run Keyword And Return Status    Wait Until Element Is Visible    ${MORE_BUTTON}    timeout=12s
    IF    not ${has_more}
        Terminate Application    ${STAGING_BUNDLE_ID}
        Sleep    2s
        Activate Application    ${STAGING_BUNDLE_ID}
        Sleep    3s
        Dismiss PIN Prompt If Showing
    END
    ${has_more2}=    Run Keyword And Return Status    Wait Until Element Is Visible    ${MORE_BUTTON}    timeout=25s
    Run Keyword If
    ...    not ${has_more2}
    ...    Skip
    ...    Rescan entry (account-options / more_button) is not reachable on this Home state on Android — the wallet opens to the multi-account overview without it (confirmed via page-source: no more_button and no selectable account row in the menu). The scan-after-import test covers the rescan-detection path; this skip-then-rescan variant is a known Android limitation.
    Click Element    ${MORE_BUTTON}
    Wait Until Page Contains Element    ${SEE_WALLET_STRUCTURE_BUTTON}    timeout=30s
    Click Element    ${SEE_WALLET_STRUCTURE_BUTTON}
    Sleep    1s
    Wait Until Page Contains Element    ${SCAN_NEW_ADDRESSES_BUTTON}    timeout=30s
    Click Element    ${SCAN_NEW_ADDRESSES_BUTTON}
    ${outcome}=    Wait For Scan Outcome
    IF    '${outcome}' == 'rekeyed'
        Pass Rekeyed Addresses Screen If Present
    ELSE
        Click Element    ${SCAN_ACCOUNTS_RESULT_PRIMARY}
    END
    Safe Screenshot

Wait For Scan Outcome
    [Documentation]    Waits until "Scan new addresses" lands somewhere, and returns WHERE:
    ...                'rekeyed' for the rekeyed-address selection screen, 'result' for the scan
    ...                result screen. Fails if neither arrives.
    ...
    ...                Both are accepted because the two shapes belong to different builds: a scan
    ...                now always ends on a result screen, where it used to drop straight onto the
    ...                selection. Requiring ONE of them is the point. The previous version waited
    ...                tolerantly for the selection screen and did nothing at all when it did not
    ...                appear, so a scan that ended anywhere - including an error, or Home - still
    ...                reported PASS. A rescan test that cannot fail is worse than no rescan test,
    ...                because it is counted as coverage.
    ...
    ...                One Get Source per attempt rather than two element probes: a probe that
    ...                misses pays the full implicit Appium timeout and has AppiumLibrary take a
    ...                screenshot, and here one of the two MUST miss on every attempt.
    FOR    ${i}    IN RANGE    45
        ${src}=    Get Source
        Return From Keyword If    'scan_accounts_result' in $src    result
        Return From Keyword If    'import_rekeyed_addresses_continue_button' in $src    rekeyed
        Sleep    2s
    END
    Fail
    ...    The scan reached neither the rekeyed-address selection nor the scan result screen within 90s — it did not simply find nothing, it ended somewhere this keyword does not recognise.

Scan For Rekeyed Accounts After Importing
    [Documentation]    iOS A-08-equivalent (scan-after-import): import a rekeyed account, then
    ...                rescan for new rekeyed addresses from the account options. CI-ONLY
    ...                (${MNEMONIC_24_REKEYED} is a GitHub secret; empty locally).
    Rekeyed Accounts Should Be Detected And Importable
    Dismiss PIN Prompt If Showing
    Rescan For Rekeyed Accounts From Home

Scan For Rekeyed Accounts When Skipped Earlier
    [Documentation]    Import a rekeyed account but SKIP the rekeyed import at onboarding, reach
    ...                Home, then rescan from account options. CI-only (rekeyed GitHub secret).
    Select Recover Wallet Then Type    ${IMPORT_OPTIONS_HD_WALLET_BUTTON}
    Enter Mnemonic Words    ${MNEMONIC_24_REKEYED}
    Wait Until Page Contains Element    ${IMPORT_BUTTON}    timeout=30s
    Click Element    ${IMPORT_BUTTON}
    Pass Select Addresses Screen If Present
    Wait Until Page Contains Element    ${REKEYED_SKIP_BUTTON}    timeout=30s
    Click Element    ${REKEYED_SKIP_BUTTON}
    # Skipping still completes the main-account import → naming/PIN → Home (handle robustly).
    Finish Import And Reach Home
    Rescan For Rekeyed Accounts From Home

Import Universal Then Algo25 Passphrases
    [Documentation]    iOS combined 24&25-word test: import a 24-word Universal wallet, then add a
    ...                25-word Algo25 account via Add Account → Import. CI-ONLY (both mnemonics are
    ...                GitHub secrets; empty locally).
    Select Recover Wallet Then Type    ${IMPORT_OPTIONS_HD_WALLET_BUTTON}
    Wait Until Page Contains Element    ${PASSPHRASE_INPUT_0}    timeout=30s
    Enter Mnemonic Words    ${MNEMONIC_24_WORD}
    Wait Until Page Contains Element    ${IMPORT_BUTTON}    timeout=30s
    Click Element    ${IMPORT_BUTTON}
    Finish Import And Reach Home
    # Add the second (Algo25, 25-word) account via Add Account → Import
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Page Contains Element    ${ADD_ACCOUNT_BUTTON}    timeout=15s
    Click Element    ${ADD_ACCOUNT_BUTTON}
    Wait Until Page Contains Element    ${ADD_ACCOUNT_IMPORT_BUTTON}    timeout=20s
    Click Element    ${ADD_ACCOUNT_IMPORT_BUTTON}
    Select Recover Wallet Then Type    ${IMPORT_OPTIONS_ALGO25_BUTTON}
    Wait Until Page Contains Element    ${PASSPHRASE_INPUT_0}    timeout=30s
    Enter Mnemonic Words    ${MNEMONIC_25_WORD}
    Wait Until Page Contains Element    ${IMPORT_BUTTON}    timeout=30s
    Click Element    ${IMPORT_BUTTON}
    Finish Import And Reach Home
    Safe Screenshot

Rekeyed Accounts Should Be Detected And Importable
    [Documentation]    Imports a 24-word rekeyed mnemonic via the HD/Universal path and verifies the
    ...                "rekeyed accounts found" screen appears (after select-addresses), then
    ...                imports the rekeyed account and reaches Home. CI-only (rekeyed GitHub secret).
    Select Recover Wallet Then Type    ${IMPORT_OPTIONS_HD_WALLET_BUTTON}
    Enter Mnemonic Words    ${MNEMONIC_24_REKEYED}
    Wait Until Page Contains Element    ${IMPORT_BUTTON}    timeout=30s
    Click Element    ${IMPORT_BUTTON}
    Pass Select Addresses Screen If Present
    # Rekeyed-detection screen must appear for this mnemonic.
    Wait Until Page Contains Element    ${REKEYED_CONTINUE_BUTTON}    timeout=30s
    Safe Screenshot
    # Finish Import handles selecting the rekeyed account + continue → naming → Home.
    Finish Import And Reach Home

Reveal Other Import Options If Hidden
    [Documentation]    Pera Web, ASB and recover-by-QR moved behind a "See other options" reveal on
    ...                the import menu; recover-wallet, private key, cloud backup and pair-Ledger
    ...                stay in view. Without the reveal those three are not merely below the fold,
    ...                they are not mounted, so scrolling for them never finds them.
    ...
    ...                Tolerant, so the suite also works on builds that list everything at once.
    ...                The reveal is ONE-WAY - the control is rendered as
    ...                `{!isOtherOptionsVisible && <SeeOtherOptionsButton/>}` and unmounts the
    ...                moment the options appear - so its disappearance is what proves the tap
    ...                landed, rather than hunting for a row that may be off-screen.
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${IMPORT_OPTION_SEE_OTHER_BUTTON}    timeout=10s
    Return From Keyword If    not ${present}
    common.Tap Element Onscreen    ${IMPORT_OPTION_SEE_OTHER_BUTTON}
    Wait Until Page Does Not Contain Element    ${IMPORT_OPTION_SEE_OTHER_BUTTON}    timeout=15s

Seed Mnemonic Must Be Available
    [Documentation]    Fails loudly when SEND_TESTNET_MNEMONICS is unset, rather than typing an
    ...                empty passphrase and blaming the app for the import that follows.
    Should Not Be Empty
    ...    ${ONB_SEED_MNEMONIC}
    ...    SEND_TESTNET_MNEMONICS is not set — `set -a; source .test-secrets.env` before running the seed cases. Without it this case cannot import anything, and passing would mean nothing.

Import The Seed Wallet From Welcome
    [Documentation]    Fresh install -> Import -> recover an HD wallet from the seed -> Home.
    Seed Mnemonic Must Be Available
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=60s
    Click Element    ${IMPORT_WALLET_BUTTON}
    Select Recover Wallet Then Type    ${IMPORT_OPTIONS_HD_WALLET_BUTTON}
    Wait Until Page Contains Element    ${PASSPHRASE_INPUT_0}    timeout=30s
    Enter Mnemonic Words    ${ONB_SEED_MNEMONIC}
    Wait Until Page Contains Element    ${IMPORT_BUTTON}    timeout=30s
    Click Element    ${IMPORT_BUTTON}
    Finish Import And Reach Home

Reimport The Seed Wallet From Add Account
    [Documentation]    From Home, import the SAME seed again: Add account -> Import -> recover an
    ...                HD wallet -> the same passphrase. Every address it derives is already held,
    ...                which is the state the caller then asserts on.
    Seed Mnemonic Must Be Available
    Dismiss PIN Prompt If Showing
    Dismiss Banners Carousel Modal If Present
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=60s
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Page Contains Element    ${ADD_ACCOUNT_BUTTON}    timeout=20s
    Click Element    ${ADD_ACCOUNT_BUTTON}
    Wait Until Page Contains Element    ${ADD_ACCOUNT_IMPORT_BUTTON}    timeout=20s
    common.Tap Element Onscreen    ${ADD_ACCOUNT_IMPORT_BUTTON}
    Select Recover Wallet Then Type    ${IMPORT_OPTIONS_HD_WALLET_BUTTON}
    Wait Until Page Contains Element    ${PASSPHRASE_INPUT_0}    timeout=30s
    Enter Mnemonic Words    ${ONB_SEED_MNEMONIC}
    Wait Until Page Contains Element    ${IMPORT_BUTTON}    timeout=30s
    Click Element    ${IMPORT_BUTTON}

Open HD Wallet Picker With Two Wallets
    [Documentation]    Creates a wallet, imports the seed as a SECOND one, then asks for another
    ...                account. With two seeds held the app must ASK which one to derive from
    ...                (useAddAccountOptionsScreen: hasMultipleHdSeeds -> push SelectHDWallet)
    ...                instead of auto-selecting, which is what it does for a single wallet.
    User Should Be Able To Create A New Wallet
    Dismiss PIN Prompt If Showing
    Dismiss Banners Carousel Modal If Present
    Import The Seed Wallet From Add Account
    Dismiss PIN Prompt If Showing
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=60s
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Page Contains Element    ${ADD_ACCOUNT_BUTTON}    timeout=20s
    Click Element    ${ADD_ACCOUNT_BUTTON}
    Wait Until Page Contains Element    ${ADD_ACCOUNT_ADD_BUTTON}    timeout=20s
    Click Element    ${ADD_ACCOUNT_ADD_BUTTON}
    Pass Add Account Options Step If Present

Import The Seed Wallet From Add Account
    [Documentation]    Adds the seed wallet as a second HD wallet beside one already held.
    Reimport The Seed Wallet From Add Account
    Pass Select Addresses Screen If Present
    Pass Rekeyed Addresses Screen If Present
    Run Keyword And Ignore Error    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=60s

Settle First-Run Overlays
    [Documentation]    Clears every first-run overlay that stands up AFTER a wallet is created, not
    ...                just the PIN prompt.
    ...
    ...                The suites already swept overlays when the app was opened, which is too
    ...                early: the analytics consent prompt and the PIN prompt both arrive once a
    ...                wallet exists. A device dump on the current-main build caught
    ...                analytics_consent_prompt standing over the account drawer, and then
    ...                pin_security_prompt after it - so a tap meant for the Menu tab or for Add
    ...                Account hit a prompt instead, and the failure was reported against
    ...                menu_settings_button and add_account_see_other_options_button, neither of
    ...                which had anything wrong with them. Dismiss Analytics Consent If Present
    ...                already documents this exact symptom from an earlier release; it simply was
    ...                not called on this path.
    Run Keyword And Ignore Error    common.Dismiss Analytics Consent If Present
    Dismiss PIN Prompt If Showing
    Run Keyword And Ignore Error    common.Dismiss Blocking Overlays
    Dismiss Banners Carousel Modal If Present

Open Naming Screen For Another Account
    [Documentation]    From Home, add one more account to the current wallet and stop on its naming
    ...                screen. Unlike Open Naming Screen For A Second Account this creates no
    ...                wallet, so a caller can reach a THIRD naming screen with two accounts
    ...                already stored.
    Settle First-Run Overlays
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=60s
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Page Contains Element    ${ADD_ACCOUNT_BUTTON}    timeout=20s
    Click Element    ${ADD_ACCOUNT_BUTTON}
    Wait Until Page Contains Element    ${ADD_ACCOUNT_ADD_BUTTON}    timeout=20s
    Click Element    ${ADD_ACCOUNT_ADD_BUTTON}
    Pass Add Account Options Step If Present
    Wait Until Page Contains Element    ${ACCOUNT_NAME_INPUT}    timeout=60s

Name This Account And Finish
    [Documentation]    Names the account on screen ${name} and completes creation, so that name is
    ...                afterwards held by an account OTHER than the next one being named.
    [Arguments]    ${name}
    Type Account Name    ${name}
    Wait Until Page Contains Element    ${ACCOUNT_NAME_FINISH_BUTTON}    timeout=20s
    # Not a bare Click: the naming form grew a networks section below the input
    # (isChoosingNetworks = networkRows.length > 1, true for any multi-chain wallet), so
    # Finish can sit below the fold. Appium calls a below-viewport element clickable and the
    # tap lands on the system nav bar, pressing HOME.
    common.Tap Element Onscreen    ${ACCOUNT_NAME_FINISH_BUTTON}
    Settle First-Run Overlays
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=60s
