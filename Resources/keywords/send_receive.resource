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
        ${home_tab}=    Run Keyword And Return Status    Page Should Contain Element    accessibility_id=Home
        IF    ${home_tab}
            Click Element    accessibility_id=Home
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
    ${shown}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SR_SEND_INFO_UNDERSTAND}    timeout=12s
    IF    ${shown}
        Click Element    ${SR_SEND_INFO_UNDERSTAND}
        Wait Until Page Does Not Contain Element    ${SR_SEND_INFO_UNDERSTAND}    timeout=10s
    END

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

Select Own Account As Recipient
    [Documentation]    Enters the account's own address (self-send) and taps the result row for
    ...                THAT address. Positional Tap for the bottom-sheet result row (see Select
    ...                First Send Asset).
    ...
    ...                It used to tap ${SR_ACCOUNT_RESULT_ROW_ANY} — the first row matching the
    ...                account_result_row_ prefix, whatever account that was. A search that
    ...                stopped filtering, or ranked another account first, would then send to
    ...                whoever happened to be on top and every assertion in this file still
    ...                passed. AddressSearchRow puts the FULL address in the row's testID, so the
    ...                intended row is directly addressable and the destination is pinned at the
    ...                point of the tap rather than hoped for afterwards.
    ...
    ...                MEASURED on the current-main build: that id is only given in
    ...                AddressSearchRow's 'account' case. A hit the app does not match to one of
    ...                your own accounts renders through its 'address' case, whose touchable
    ...                carries NO testID at all - so the exact-row wait timed out while the row
    ...                was plainly listed. The fallback below is still not "tap whatever is
    ...                first": it matches the row showing OUR address. And the destination is
    ...                proved again on the confirmation screen before anything is signed, which
    ...                is the check that actually protects the money.
    Enter Recipient Address    ${SR_SELF_ADDRESS}
    ${row}=    Set Variable
    ...    xpath=//*[@resource-id='account_result_row_${SR_SELF_ADDRESS}' or @content-desc='account_result_row_${SR_SELF_ADDRESS}']
    ${exact}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${row}    timeout=12s
    IF    ${exact}
        Tap    ${row}
        RETURN
    END
    ${head}=    Get Substring    ${SR_SELF_ADDRESS}    0    5
    # Take the LAST match, not the first, and do it in Python rather than in the xpath.
    #
    # Why not the first: SendFundsRoutes sets detachInactiveScreens={false}, so every screen
    # behind this one stays in the page source - the account overview included, and its header
    # shows the SAME truncated address. Matching the first hit tapped the header of a screen that
    # was not even visible; the selection never fired and the dump taken after the tap was
    # byte-identical to the one taken before it.
    #
    # Why not an xpath axis: `following::` is not usable here. uiautomator2's XPath engine throws
    # `ClassCastException: ArrayList$ListItr cannot be cast to NodeType` on an axis step, so the
    # scoped locator failed as a server error rather than as a miss. Document order still holds in
    # the returned list, and the destination screen is the one pushed last, so its row is last.
    ${by_address}=    Set Variable    xpath=//*[contains(@text,'${head}')]
    Wait Until Page Contains Element    ${by_address}    timeout=15s
    @{matches}=    Get Webelements    ${by_address}
    ${count}=    Get Length    ${matches}
    Should Be True    ${count} > 0
    ...    No row on the destination screen shows the sender's own address, so there is nothing safe to tap.
    ${target}=    Set Variable    ${matches}[-1]
    Call Method    ${target}    click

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
    # The recipient is shown as a name over the 5...5 truncation of the address, so match the
    # first and last five characters rather than a longer prefix: the receive screen prints the
    # address in full and asserts eight, which would fail here.
    ${head}=    Get Substring    ${SR_SELF_ADDRESS}    0    5
    ${tail}=    Get Substring    ${SR_SELF_ADDRESS}    -5
    ${to_text}=    Get Text    ${SR_CONFIRM_RECIPIENT_TEXT}
    Should Contain    ${to_text}    ${head}
    ...    msg=The confirmation screen's recipient reads "${to_text}", which is not the address this test selected.
    Should Contain    ${to_text}    ${tail}
    ...    msg=The confirmation screen's recipient reads "${to_text}", which is not the address this test selected.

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
    ...                isConfirmDisabled={!isAcknowledged}. Tolerant - a self-send to an address
    ...                the wallet itself owns normally scores no risk and raises no sheet.
    ${shown}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SR_POISONING_WARNING}    timeout=8s
    Return From Keyword If    not ${shown}
    common.Tap Element Onscreen    ${SR_POISONING_ACKNOWLEDGE}
    Expect Element    ${SR_POISONING_CONTINUE}    enabled    timeout=8s    retry_interval=1s
    common.Tap Element Onscreen    ${SR_POISONING_CONTINUE}
    Wait Until Page Does Not Contain Element    ${SR_POISONING_WARNING}    timeout=10s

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
