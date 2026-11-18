*** Settings ***
Library     AppiumLibrary
Library     String
Resource    ../locators/send_receive.resource
Resource    ../locators/onboarding.resource
Resource    ../keywords/common.resource
Resource    ../keywords/onboarding.resource


*** Variables ***
# Funded testnet account for send/receive. SEND_TESTNET_MNEMONICS is a 24-word Universal (HD) wallet
# secret (GitHub Actions secret + local .test-secrets.env); its primary address is SR_SELF_ADDRESS
# (~1058 testnet ALGO). Send flows self-send the bare-minimum amount to this same address (already
# funded, so no recipient-below-MBR block, only the ~0.001 ALGO fee is spent). Testnet only.
${SR_SEND_AMOUNT}               0.001
${SR_SELF_ADDRESS}              KQB4IQTGUEICQYGBTUGCROPYEG5JPK25ACFUJUKWFPWFS3FUUZGCVHACII
# The recipient. The app EXCLUDES the sender from its own destination list
# (SelectDestinationScreen passes excludeAddress={senderAddress}, and
# useAddressSearchView drops that address), so a self-send cannot be driven through this
# screen at all - the list is empty by design, which the app itself comments on. The send
# rule allows exactly one other address, and this is it: the 25-word account the suite
# already imports elsewhere (MNEMONIC_25_WORD). Never a third address.
${SR_RECIPIENT_ADDRESS}         46BWXLZFDED36XGUVVYMIOREQ7XINWTKRZNGUT3MDDB2BEWKCPFJCKPHB4
${SEND_TESTNET_MNEMONICS}       %{SEND_TESTNET_MNEMONICS=}


*** Keywords ***
# ─── Entry (account overview ButtonPanel — account is funded so send_button shows) ──
Reach Funded Account Overview
    [Documentation]    Imports the funded SEND_TESTNET_MNEMONICS account (24-word Universal/HD wallet,
    ...                primary address KQB4…), switches the node to Testnet (the app defaults to
    ...                mainnet where the account reads as 0 -> NoFundsButtonPanel has no send_button),
    ...                and waits for the funded ButtonPanel (send_button present). Retries the import
    ...                once — the HD import's post-import screens are occasionally slow on BrowserStack.
    Open Application For Onboarding
    Wait Until Keyword Succeeds    4x    5s    Import Funded Account And Reach Home
    Switch To Testnet Node
    # send_button only exists on the funded ButtonPanel -> definitive "funded view loaded" signal.
    Wait Until Page Contains Element    ${SR_SEND_BUTTON}    timeout=60s

Reach Funded Overview With Recipient Account
    [Documentation]    Setup for the send cases: the funded sender AND the recipient account in one
    ...                wallet, with the funded account active.
    ...
    ...                The recipient has to be a real account in this wallet, not just an address:
    ...                AddressSearchRow only gives a row a testID in its 'account' case, which the
    ...                app reaches through findAddressHolder - i.e. only for an address the wallet
    ...                holds. A bare address renders through 'address', whose touchable has no
    ...                testID, and the add-icon beside it is NOT rendered here (showAddIcon defaults
    ...                to false and SelectDestinationScreen does not pass it), so such a row cannot
    ...                be tapped safely at all.
    ...
    ...                Importing a second account leaves it active, and it is NOT the funded one, so
    ...                the send would start from an empty account. Select Account By Deeplink puts
    ...                the funded account back in front without touching the account-switcher
    ...                drawer, whose add control was covered by the account-home overlay scrim on this build (PER-3019).
    Reach Funded Account Overview
    Add Recipient Account To Wallet
    onboarding.Select Account By Deeplink    ${SR_SELF_ADDRESS}
    Wait Until Page Contains Element    ${SR_SEND_BUTTON}    timeout=60s

Add Recipient Account To Wallet
    [Documentation]    Adds the recipient (25-word Algo25, MNEMONIC_25_WORD) as a second account via
    ...                Add Account -> Import. Fails fast when the mnemonic is unset rather than
    ...                typing an empty passphrase and reporting a navigation error.
    Should Not Be Empty
    ...    ${MNEMONIC_25_WORD}
    ...    MNEMONIC_25_WORD is not set — `set -a; source .test-secrets.env` before running the send cases. Without the recipient account in the wallet the destination row has no testID and must not be tapped.
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Page Contains Element    ${ADD_ACCOUNT_BUTTON}    timeout=15s
    Click Element    ${ADD_ACCOUNT_BUTTON}
    onboarding.Pass Add Account Options Step If Present
    Wait Until Page Contains Element    ${ADD_ACCOUNT_IMPORT_BUTTON}    timeout=20s
    Click Element    ${ADD_ACCOUNT_IMPORT_BUTTON}
    onboarding.Select Recover Wallet Then Type    ${IMPORT_OPTIONS_ALGO25_BUTTON}
    Wait Until Page Contains Element    ${PASSPHRASE_INPUT_0}    timeout=30s
    onboarding.Enter Mnemonic Words    ${MNEMONIC_25_WORD}
    Wait Until Page Contains Element    ${IMPORT_BUTTON}    timeout=30s
    Click Element    ${IMPORT_BUTTON}
    onboarding.Finish Import And Reach Home

Import Funded Account And Reach Home
    [Documentation]    One import attempt, tolerant of a prior failed attempt: if already Home
    ...                (import actually succeeded, only its navigation flaked), return; else make sure
    ...                we're at the welcome screen (relaunch if wedged), then import via the Universal
    ...                (24-word) recovery path and settle to Home.
    ${home}=    Run Keyword And Return Status    Page Should Contain Element    ${ACCOUNT_SELECTION_BUTTON}
    Return From Keyword If    ${home}
    ${welcome}=    Run Keyword And Return Status    Page Should Contain Element    ${IMPORT_WALLET_BUTTON}
    IF    not ${welcome}
        Run Keyword And Ignore Error    Terminate Application    ${STAGING_BUNDLE_ID}
        Sleep    2s
        Run Keyword And Ignore Error    Activate Application    ${STAGING_BUNDLE_ID}
        Sleep    3s
        ${home_now}=    Run Keyword And Return Status    Page Should Contain Element    ${ACCOUNT_SELECTION_BUTTON}
        Return From Keyword If    ${home_now}
        Wait For Welcome Screen
    END
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=60s
    Click Element    ${IMPORT_WALLET_BUTTON}
    Select Recover Wallet Then Type    ${IMPORT_OPTIONS_HD_WALLET_BUTTON}
    Enter Mnemonic Words    ${SEND_TESTNET_MNEMONICS}
    Wait Until Page Contains Element    ${IMPORT_BUTTON}    timeout=30s
    Click Element    ${IMPORT_BUTTON}
    Finish Import And Reach Home

Switch To Testnet Node
    [Documentation]    Menu -> Settings -> Developer Settings -> Node -> Testnet, then back to Home.
    ...                Leaves the app on Testnet so the funded account shows its balance.
    # Sweep BEFORE reaching for the tab bar. The analytics consent prompt and the PIN prompt both
    # arrive after a wallet exists and both cover the tab bar, so without this the tap misses and
    # the failure is reported against menu_settings_button, a screen with nothing wrong with it.
    Run Keyword And Ignore Error    common.Dismiss Analytics Consent If Present
    Run Keyword And Ignore Error    common.Dismiss Blocking Overlays
    Wait Until Page Contains Element    ${ONB_MENU_TAB}    timeout=30s
    Click Element    ${ONB_MENU_TAB}
    Wait Until Page Contains Element    ${ONB_MENU_SETTINGS}    timeout=20s
    Click Element    ${ONB_MENU_SETTINGS}
    FOR    ${i}    IN RANGE    6
        ${vis}=    Run Keyword And Return Status    Page Should Contain Element    ${ONB_SETTINGS_DEVELOPER}
        IF    ${vis}    BREAK
        common.Swipe By Percent    50    70    50    30
        Sleep    1s
    END
    Wait Until Page Contains Element    ${ONB_SETTINGS_DEVELOPER}    timeout=20s
    Click Element    ${ONB_SETTINGS_DEVELOPER}
    Wait Until Page Contains Element    ${ONB_DEV_NODE_ITEM}    timeout=20s
    Click Element    ${ONB_DEV_NODE_ITEM}
    # Developer Mode gates the per-chain network list; without it there is no testnet row.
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
    # Return to Home so the account overview re-renders with the (now funded) testnet balance.
    # The bottom tab bar is hidden on the pushed Node/Developer screens, so pop back until either
    # the account overview shows or the Home tab becomes tappable.
    FOR    ${i}    IN RANGE    6
        ${on_home}=    Run Keyword And Return Status    Page Should Contain Element    ${ACCOUNT_SELECTION_BUTTON}
        IF    ${on_home}    BREAK
        ${home_tab}=    Run Keyword And Return Status
        ...    Page Should Contain Element
        ...    xpath=//*[@resource-id='Home' or @content-desc='Home']
        IF    ${home_tab}
            Click Element    xpath=//*[@resource-id='Home' or @content-desc='Home']
            Sleep    1s
            BREAK
        END
        Run Keyword And Ignore Error    common.Robust Back
        Sleep    1s
    END
    # The node switch re-renders Home with the funded balance; the v7.0.x banners-carousel can
    # re-pop over the account selector on that re-render, so clear it before the Home assertion.
    Dismiss Banners Carousel Modal If Present
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s

# ─── RECEIVE ─────────────────────────────────────────────────────────────────

Open Receive Flow
    [Documentation]    Taps Receive on the account overview -> Receive QR view. Entering from a
    ...                menu can show an account-selection step first (canSelectAccount); tolerant of
    ...                both. Anchors on the copy button (plain testID -> content-desc, reliable),
    ...                not the QR SVG.
    Wait Until Page Contains Element    ${SR_RECEIVE_BUTTON}    timeout=30s
    Click Element    ${SR_RECEIVE_BUTTON}
    Pass Chain Selection If Present    ${SR_RECEIVE_CHAIN_ALGORAND}    Receive
    ${on_account_sel}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SR_RECEIVE_ACCOUNT_ROW_ANY}    timeout=8s
    IF    ${on_account_sel}    Click Element    ${SR_RECEIVE_ACCOUNT_ROW_ANY}
    Wait Until Page Contains Element    ${SR_RECEIVE_COPY_ADDRESS}    timeout=20s

Verify Receive QR Displayed
    Wait Until Page Contains Element    ${SR_RECEIVE_COPY_ADDRESS}    timeout=15s
    Page Should Contain Element    ${SR_RECEIVE_SHARE_ADDRESS}
    # QR image uses getTestProps (SVG) — assert best-effort, it is not the reliable anchor.
    Run Keyword And Ignore Error    Page Should Contain Element    ${SR_RECEIVE_QR_CODE}
    # Correctness: the QR view renders the funded account's own address as text — assert it is the
    # RIGHT account's address (KQB4… prefix; match tolerates any surrounding formatting).
    Page Should Contain Element    xpath=//*[contains(@text,'KQB4IQTG')]
    Safe Screenshot

Copy Receive Address
    Wait Until Page Contains Element    ${SR_RECEIVE_COPY_ADDRESS}    timeout=15s
    Click Element    ${SR_RECEIVE_COPY_ADDRESS}
    Sleep    1s
    Safe Screenshot

Share Receive Address
    Wait Until Page Contains Element    ${SR_RECEIVE_SHARE_ADDRESS}    timeout=15s
    Click Element    ${SR_RECEIVE_SHARE_ADDRESS}
    Sleep    2s
    Safe Screenshot
    # Dismiss the OS share sheet (back) so teardown returns cleanly.
    Run Keyword And Ignore Error    common.Robust Back

# ─── SEND ────────────────────────────────────────────────────────────────────

Open Send Flow
    [Documentation]    Taps Send on the account overview. Generic send opens the asset-selection
    ...                bottom sheet. Let the sheet's slide-up animation settle before any tap so a
    ...                tap doesn't land on the backdrop (which would dismiss the sheet).
    Wait Until Page Contains Element    ${SR_SEND_BUTTON}    timeout=30s
    Click Element    ${SR_SEND_BUTTON}
    Pass Chain Selection If Present    ${SR_SEND_CHAIN_ALGORAND}    Send
    Wait Until Page Contains Element    ${SR_ASSET_ROW_ANY}    timeout=20s
    Sleep    1.5s

Select First Send Asset
    [Documentation]    Selects the first asset (ALGO) from the send asset list -> amount screen, then
    ...                dismisses the transaction-info sheet that auto-opens over the NumberPad.
    ...                Retries the tap: a tap during the sheet animation can hit the backdrop and
    ...                dismiss the sheet, so confirm the amount screen appeared and re-open+retap if
    ...                the sheet closed.
    FOR    ${attempt}    IN RANGE    3
        ${on_sheet}=    Run Keyword And Return Status
        ...    Wait Until Element Is Visible    ${SR_ASSET_ROW_ANY}    timeout=10s
        IF    not ${on_sheet}    Open Send Flow
        Sleep    1s
        Tap    ${SR_ASSET_ROW_ANY}
        ${reached}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${SR_INPUT_NEXT_BUTTON}    timeout=12s
        IF    ${reached}    BREAK
    END
    Wait Until Page Contains Element    ${SR_INPUT_NEXT_BUTTON}    timeout=15s
    Dismiss Send Info Sheet

Dismiss Send Info Sheet
    [Documentation]    On the amount screen the app auto-opens a "transaction info" bottom sheet
    ...                ("I Understand") that COVERS the NumberPad — taps land on it, not the keys.
    ...                Dismiss it first so the numpad/MAX/Next controls become tappable. Shown only
    ...                until the user has agreed once; tolerant no-op if absent.
    ...
    ...                Matched by TEXT because neither the sheet nor its button carries a testID:
    ...                SendFundsInfoContent renders a bare PWButton, and getTestProps(undefined)
    ...                returns {} — there is no auto-injected id to fall back on. Worth an app-side
    ...                testID; until then this is the only handle.
    ...
    ...                That makes the text ambiguous in principle: 'I Understand' is also
    ...                send_funds.asset_inbox_warning.confirm, in this same flow, and
    ...                SendFundsRoutes sets detachInactiveScreens={false}, so a visited screen stays
    ...                in the page source. Today the order saves us — the inbox warning comes after
    ...                the amount screen, so only one is ever mounted here.
    ...
    ...                Deliberately does NOT assert the sheet disappeared. An absence oracle on an
    ...                ambiguous text locator is the one thing here that can fail spuriously: the
    ...                day a second 'I Understand' is mounted, the wait can never clear even though
    ...                the sheet was dismissed correctly. Nothing is lost by dropping it — if the
    ...                sheet were still covering the numpad the digits would not land, and the
    ...                amount read-back in Enter Amount On Numpad fails on the figure itself, which
    ...                is the assertion that actually protects the send.
    ${shown}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SR_SEND_INFO_UNDERSTAND}    timeout=12s
    IF    ${shown}    Click Element    ${SR_SEND_INFO_UNDERSTAND}

Enter Amount On Numpad
    [Documentation]    Types ${amount} on the NumberPad (Click by testID — works once the info sheet
    ...                is dismissed). Verifies the amount registered by waiting for Next to enable.
    [Arguments]    ${amount}
    Dismiss Send Info Sheet
    @{chars}=    Split String To Characters    ${amount}
    FOR    ${c}    IN    @{chars}
        # Dual xpath, not accessibility_id: on the current-main build these testIDs surface as
        # resource-id with an EMPTY content-desc, which is all accessibility_id can see on Android.
        # Measured - the numpad was on screen and the keys were simply invisible to the locator.
        ${key}=    Set Variable If    '${c}' == '.'    numpad_key_decimal    numpad_key_${c}
        ${loc}=    Set Variable
        ...    xpath=//*[@resource-id='${key}' or @content-desc='${key}']
        Wait Until Page Contains Element    ${loc}    timeout=10s
        Click Element    ${loc}
        Sleep    0.2s
    END
    Expect Element    ${SR_INPUT_NEXT_BUTTON}    enabled    timeout=5s    retry_interval=1s
    # Next going enabled only proves SOME amount registered. Read the figure back: the keys are
    # tapped by testID and the decimal is a differently-named key (numpad_key_decimal, not
    # numpad_key_.), so a drift there types 0001 instead of 0.001 — a thousand-fold send that
    # enables Next exactly the same way.
    ${shown}=    Read Entered Amount
    ${expected}=    Convert To Number    ${amount}
    Should Be True    $shown is not None
    ...    The amount screen shows no readable figure after typing ${amount}.
    Should Be True
    ...    abs($shown - $expected) < 1e-9
    ...    The amount screen reads ${shown} after typing ${amount} — the send would not be for the amount this test entered.

Tap Max Amount
    Dismiss Send Info Sheet
    Wait Until Page Contains Element    ${SR_INPUT_MAX_BUTTON}    timeout=10s
    Click Element    ${SR_INPUT_MAX_BUTTON}
    Expect Element    ${SR_INPUT_NEXT_BUTTON}    enabled    timeout=5s    retry_interval=1s
    # The claim is "Max fills the amount from the available balance", and Next enabling is not
    # that claim: a Max that filled nothing, or zero, would enable nothing and still pass here
    # if the field were never read. No exact balance is asserted — the account is topped up by
    # hand, so the stable, meaningful property is that Max put a spendable figure in the field.
    ${shown}=    Read Entered Amount
    Should Be True    $shown is not None
    ...    The amount screen shows no readable figure after tapping Max.
    Should Be True    $shown > 0
    ...    Max left the send amount at ${shown} — it did not populate the field from the balance.

Read Entered Amount
    [Documentation]    Return the figure currently on the NumberPad screen as a number, or None.
    ...
    ...                Reads the DESCENDANT text of send_input_amount, not the element itself:
    ...                that testID sits on the PWView wrapping the figure and carries an
    ...                accessibilityLabel, so on Android it surfaces as a resource-id whose own
    ...                text is empty while the digits sit in a Text node beneath it.
    ${raw}=    Get Text    ${SR_INPUT_AMOUNT_TEXT}
    ${num}=    Extract First Number    ${raw}
    RETURN    ${num}

Proceed To Destination
    Wait Until Page Contains Element    ${SR_INPUT_NEXT_BUTTON}    timeout=10s
    Wait Until Keyword Succeeds    3x    1s    Click Element    ${SR_INPUT_NEXT_BUTTON}
    Wait Until Page Contains Element    ${SR_ADDRESS_SEARCH_INPUT}    timeout=20s

Enter Recipient Address
    [Arguments]    ${address}
    Wait Until Page Contains Element    ${SR_ADDRESS_SEARCH_INPUT}    timeout=15s
    Input Text    ${SR_ADDRESS_SEARCH_INPUT}    ${address}
    Sleep    2s
    Safe Screenshot

Sender Must Not Be Offered As Recipient
    [Documentation]    Types the SENDER's own address into the destination search and asserts no
    ...                account row appears for it.
    ...
    ...                Scoped to the composed account_result_row_<address> id rather than to the
    ...                address text: only AddressSearchView renders that id, so a background screen
    ...                cannot satisfy or defeat it. A text-based negative would be meaningless here
    ...                — the sender's address is printed on several of the screens still mounted
    ...                behind this one.
    Enter Recipient Address    ${SR_SELF_ADDRESS}
    ${own_row}=    Set Variable
    ...    xpath=//*[@resource-id='account_result_row_${SR_SELF_ADDRESS}' or @content-desc='account_result_row_${SR_SELF_ADDRESS}']
    ${offered}=    common.Element Is Present    ${own_row}    3
    Should Not Be True
    ...    ${offered}
    ...    The destination list offers the account the money is leaving. excludeAddress is meant to remove it, so a send could be addressed back to its own source.

Select Recipient Account
    [Documentation]    Types the recipient address and taps ITS row, by the row's own testID.
    ...
    ...                This used to self-send, and could not work: SelectDestinationScreen passes
    ...                excludeAddress={senderAddress} and useAddressSearchView filters that address
    ...                out, so the sender is never listed as a destination. The app comments on the
    ...                case itself - "an excluded address (the send's own account) can leave nothing
    ...                to list before any query". The suite was waiting for a row the app had
    ...                deliberately removed.
    ...
    ...                It then fell back to the last element whose text contained the address. That
    ...                was worse than failing. SendFundsRoutes sets detachInactiveScreens={false},
    ...                so every screen behind this one stays in the page source, and the sender's
    ...                address is on several of them - the tap landed on a background screen, where
    ...                it did nothing and reported success. The page source taken before and after
    ...                that tap was byte-identical, which is what a tap on nothing looks like.
    ...
    ...                So: no text matching here, ever. AddressSearchRow gives a testID in its
    ...                'account' case only - account_result_row_<full address> - and the recipient
    ...                is one of the wallet's own accounts, so that id exists and is unique. A
    ...                missing row now fails loudly instead of being worked around.
    Enter Recipient Address    ${SR_RECIPIENT_ADDRESS}
    ${row}=    Set Variable
    ...    xpath=//*[@resource-id='account_result_row_${SR_RECIPIENT_ADDRESS}' or @content-desc='account_result_row_${SR_RECIPIENT_ADDRESS}']
    ${found}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${row}    timeout=20s
    Should Be True
    ...    ${found}
    ...    The destination list has no row for the recipient account. It is listed only when that account is in this wallet (AddressSearchRow's 'account' case); a bare address renders through its 'address' case, which carries no testID and must not be tapped by text.
    Tap    ${row}

Reach Send Confirmation
    [Documentation]    Walks the gates the send router puts between picking a recipient and the
    ...                confirmation screen, then asserts what the confirmation screen says.
    Pass Recipient Poisoning Warning If Present
    Pass Express Send Step If Present
    Fail Loudly On Insufficient Balance
    Wait Until Page Contains Element    ${SR_SEND_CONFIRM_SLIDE}    timeout=25s
    Verify Send Confirmation Values    ${SR_SEND_AMOUNT}
    Safe Screenshot

Verify Send Confirmation Values
    [Documentation]    Assert the confirmation screen shows the amount this test entered and the
    ...                recipient it chose — the last screen before a signature, and the one whose
    ...                whole purpose is to state what is about to leave the account.
    ...
    ...                Until now this screen was asserted by the presence of its slide-to-confirm
    ...                control alone, so a build that rendered the wrong amount, or a different
    ...                recipient, signed it with every test green.
    [Arguments]    ${expected_amount}
    ${raw}=    Get Text    ${SR_CONFIRM_AMOUNT}
    ${shown}=    Extract First Number    ${raw}
    ${expected}=    Convert To Number    ${expected_amount}
    Should Be True    $shown is not None
    ...    The confirmation screen shows no readable amount — it reads "${raw}".
    Should Be True    abs($shown - $expected) < 1e-9
    ...    The confirmation screen is about to send ${shown}, not the ${expected_amount} this test entered.
    Confirmation Recipient Must Be The Chosen Address

Confirmation Recipient Must Be The Chosen Address
    [Documentation]    Opens the recipient sheet and asserts the FULL address, then closes it.
    ...
    ...                The row itself cannot be read. send_confirm_recipient sits on a
    ...                PWTouchableOpacity with accessibilityRole='button' and an accessibilityHint,
    ...                so it is dumped as an accessibility LEAF and AddressDisplay is its CHILD —
    ...                device-measured: a following-sibling read matched nothing at all.
    ...
    ...                Tapping it is the app's own "view full address" affordance and lands a PWText
    ...                holding the whole address, so this asserts exact equality over all 58
    ...                characters rather than matching a 5...5 truncation. A truncation match would
    ...                accept any address sharing those ten characters, which is not a check worth
    ...                making on the screen immediately before a signature.
    Wait Until Page Contains Element    ${SR_CONFIRM_RECIPIENT_ROW}    timeout=15s
    # Not a bare Click: the confirmation screen scrolls, and Appium reports a below-viewport row as
    # clickable — the tap would land on the system nav bar and drop the app to the launcher. It was
    # in view on the run that verified this, which is exactly why the gate, not the run, caught it.
    common.Tap Element Onscreen    ${SR_CONFIRM_RECIPIENT_ROW}
    Wait Until Page Contains Element    ${SR_CONFIRM_RECIPIENT_FULL}    timeout=15s
    ${shown}=    Get Text    ${SR_CONFIRM_RECIPIENT_FULL}
    Should Be Equal    ${shown}    ${SR_RECIPIENT_ADDRESS}
    ...    msg=The confirmation screen is about to send to ${shown}, not the address this test selected.
    # Leave the screen as it was found: the executing case slides to confirm straight after this.
    common.Robust Back
    Wait Until Page Contains Element    ${SR_SEND_CONFIRM_SLIDE}    timeout=15s

Execute Send Via Slide
    [Documentation]    Drives the slide-to-confirm (a gesture-handler pan) by swiping the slider from
    ...                left to right, then verifies the Success screen — a real testnet transaction.
    Wait Until Page Contains Element    ${SR_SEND_CONFIRM_SLIDE}    timeout=25s
    # Assert BEFORE the slide, not after: once the gesture completes the transaction is signed
    # and broadcast, and a wrong amount or recipient discovered on the success screen has
    # already cost real funds.
    Verify Send Confirmation Values    ${SR_SEND_AMOUNT}
    ${loc}=    Get Element Location    ${SR_SEND_CONFIRM_SLIDE}
    ${size}=    Get Element Size    ${SR_SEND_CONFIRM_SLIDE}
    ${y}=    Evaluate    int($loc['y'] + $size['height'] / 2)
    ${x1}=    Evaluate    int($loc['x'] + $size['width'] * 0.12)
    ${x2}=    Evaluate    int($loc['x'] + $size['width'] * 0.95)
    Swipe    start_x=${x1}    start_y=${y}    end_x=${x2}    end_y=${y}    duration=1500
    Wait Until Page Contains Element    ${SR_SUCCESS_DONE}    timeout=45s
    Safe Screenshot

Pass Chain Selection If Present
    [Documentation]    Both money flows gained a chain-picker first step: the navigator takes
    ...                ChainSelection as its INITIAL route when needsChainSelection holds, which is
    ...                `options.length > 1 || options.some(o => !o.isEnabled)` — true for a
    ...                Universal wallet that merely LISTS an EVM chain, enabled or not. So Send
    ...                stopped opening on asset selection and Receive stopped opening on the QR
    ...                view, and every case in this suite would have timed out on its first step.
    ...
    ...                Algorand is pinned by chain id, never "the first row": this is a money flow,
    ...                and picking whatever row happens to be on top could put the user - and the
    ...                assertion - on an EVM chain. Tolerant, so builds without the step are
    ...                unaffected; nothing is asserted here and the caller still has to reach its
    ...                own next screen, so a tap that does not land fails there.
    [Arguments]    ${algorand_row}    ${flow}
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${algorand_row}    timeout=10s
    Return From Keyword If    not ${present}
    common.Tap Element Onscreen    ${algorand_row}
    Log    ${flow} flow: picked the Algorand chain on the chain-selection step.

Pass Recipient Poisoning Warning If Present
    [Documentation]    useSendDestinationRouter screens EVERY recipient before it routes anywhere.
    ...                When the address scores a risk it raises AddressPoisoningWarningContent,
    ...                and an unapproved warning makes the router call setDestination(undefined)
    ...                and return - no navigation, no error, no toast. The suite then waits out
    ...                its timeout against a screen that was never pushed, and reports the
    ...                confirmation slide as missing.
    ...
    ...                The acknowledgement has to be ticked first: Continue is
    ...                isConfirmDisabled={!isAcknowledged}. Tolerant — an address the wallet itself
    ...                owns normally scores no risk and raises no sheet.
    ...
    ...                Deliberately does NOT assert the warning disappeared. SendFundsRoutes sets
    ...                detachInactiveScreens={false}, so a screen left behind stays in the page
    ...                source and an absence oracle there can never clear — it would fail a case
    ...                whose acknowledgement worked perfectly. The rule this flow taught twice
    ...                already: assert ARRIVAL at the next screen, never the ABSENCE of the one you
    ...                left. The caller does exactly that, waiting on the confirmation slide, so
    ...                nothing is lost by dropping it.
    ${shown}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SR_POISONING_WARNING}    timeout=8s
    Return From Keyword If    not ${shown}
    common.Tap Element Onscreen    ${SR_POISONING_ACKNOWLEDGE}
    # Hard on purpose, unlike the rekeyed step: an unacknowledged poisoning warning must NOT be
    # worked around. The app refuses to route, and a suite that tiptoed past it would be claiming
    # a send path it never walked.
    Expect Element    ${SR_POISONING_CONTINUE}    enabled    timeout=8s    retry_interval=1s
    common.Tap Element Onscreen    ${SR_POISONING_CONTINUE}

Pass Express Send Step If Present
    [Documentation]    A non-native asset going to an account this wallet can sign for routes to
    ...                ExpressSend instead of ConfirmTransaction, so the confirmation slide is one
    ...                screen further on. A native-asset send skips it, which is why this is
    ...                tolerant rather than part of the path.
    ${shown}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SR_EXPRESS_CONTINUE}    timeout=6s
    Return From Keyword If    not ${shown}
    common.Tap Element Onscreen    ${SR_EXPRESS_CONTINUE}

Fail Loudly On Insufficient Balance
    [Documentation]    The router sends a short account to InsufficientBalance. Landing there is a
    ...                real condition worth naming: without this the suite would report the
    ...                confirmation slide as missing and the account's balance would never be
    ...                mentioned.
    ${short}=    Run Keyword And Return Status
    ...    Element State Is    ${SR_INSUFFICIENT_DONE}    visible
    Run Keyword If
    ...    ${short}
    ...    Fail
    ...    The send flow landed on the Insufficient Balance screen: the funded account cannot cover this send plus its fee. Top up KQB4 on testnet rather than treating this as a test defect.
