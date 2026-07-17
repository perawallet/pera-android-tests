*** Settings ***
Library       AppiumLibrary
Library       String
Resource      ../locators/send_receive.resource
Resource      ../locators/onboarding.resource
Resource      ../keywords/common.resource
Resource      ../keywords/onboarding.resource

*** Variables ***
# Funded testnet account for send/receive. SEND_TESTNET_MNEMONICS is a 24-word Universal (HD) wallet
# secret (GitHub Actions secret + local .test-secrets.env); its primary address is SR_SELF_ADDRESS
# (~1058 testnet ALGO). Send flows self-send the bare-minimum amount to this same address (already
# funded, so no recipient-below-MBR block, only the ~0.001 ALGO fee is spent). Testnet only.
${SR_SEND_AMOUNT}            0.001
${SR_SELF_ADDRESS}           KQB4IQTGUEICQYGBTUGCROPYEG5JPK25ACFUJUKWFPWFS3FUUZGCVHACII
${SEND_TESTNET_MNEMONICS}    %{SEND_TESTNET_MNEMONICS=}

*** Keywords ***
# ─── Entry (account overview ButtonPanel — account is funded so send_button shows) ──
Reach Funded Account Overview
    [Documentation]    Imports the funded SEND_TESTNET_MNEMONICS account (24-word Universal/HD wallet,
    ...                primary address KQB4…), switches the node to Testnet (the app defaults to
    ...                mainnet where the account reads as 0 -> NoFundsButtonPanel has no send_button),
    ...                and waits for the funded ButtonPanel (send_button present).
    Open Application For Onboarding
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=60s
    Click Element    ${IMPORT_WALLET_BUTTON}
    Select Recover Wallet Then Type    ${IMPORT_OPTIONS_HD_WALLET_BUTTON}
    Enter Mnemonic Words    ${SEND_TESTNET_MNEMONICS}
    Wait Until Page Contains Element    ${IMPORT_BUTTON}    timeout=30s
    Click Element    ${IMPORT_BUTTON}
    Finish Import And Reach Home
    Switch To Testnet Node
    # send_button only exists on the funded ButtonPanel -> definitive "funded view loaded" signal.
    Wait Until Page Contains Element    ${SR_SEND_BUTTON}    timeout=60s

Switch To Testnet Node
    [Documentation]    Menu -> Settings -> Developer Settings -> Node -> Testnet, then back to Home.
    ...                Leaves the app on Testnet so the funded account shows its balance.
    Wait Until Page Contains Element    ${ONB_MENU_TAB}    timeout=30s
    Click Element    ${ONB_MENU_TAB}
    Wait Until Page Contains Element    ${ONB_MENU_SETTINGS}    timeout=20s
    Click Element    ${ONB_MENU_SETTINGS}
    FOR    ${i}    IN RANGE    6
        ${vis}=    Run Keyword And Return Status    Page Should Contain Element    ${ONB_SETTINGS_DEVELOPER}
        Exit For Loop If    ${vis}
        common.Swipe By Percent    50    70    50    30
        Sleep    1s
    END
    Wait Until Page Contains Element    ${ONB_SETTINGS_DEVELOPER}    timeout=20s
    Click Element    ${ONB_SETTINGS_DEVELOPER}
    Wait Until Page Contains Element    ${ONB_DEV_NODE_ITEM}    timeout=20s
    Click Element    ${ONB_DEV_NODE_ITEM}
    Wait Until Page Contains Element    ${ONB_NODE_TESTNET_RADIO}    timeout=20s
    Click Element    ${ONB_NODE_TESTNET_RADIO}
    Sleep    2s
    # Return to Home so the account overview re-renders with the (now funded) testnet balance.
    # The bottom tab bar is hidden on the pushed Node/Developer screens, so pop back until either
    # the account overview shows or the Home tab becomes tappable.
    FOR    ${i}    IN RANGE    6
        ${on_home}=    Run Keyword And Return Status    Page Should Contain Element    ${ACCOUNT_SELECTION_BUTTON}
        Exit For Loop If    ${on_home}
        ${home_tab}=    Run Keyword And Return Status    Page Should Contain Element    accessibility_id=Home
        IF    ${home_tab}
            Click Element    accessibility_id=Home
            Sleep    1s
            Exit For Loop
        END
        Run Keyword And Ignore Error    Press Keycode    4
        Sleep    1s
    END
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s

# ─── RECEIVE ─────────────────────────────────────────────────────────────────
Open Receive Flow
    [Documentation]    Taps Receive on the account overview -> Receive QR view. Entering from a
    ...                menu can show an account-selection step first (canSelectAccount); tolerant of
    ...                both. Anchors on the copy button (plain testID -> content-desc, reliable),
    ...                not the QR SVG.
    Wait Until Page Contains Element    ${SR_RECEIVE_BUTTON}    timeout=30s
    Click Element    ${SR_RECEIVE_BUTTON}
    ${on_account_sel}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SR_RECEIVE_ACCOUNT_ROW_ANY}    timeout=8s
    IF    ${on_account_sel}
        Click Element    ${SR_RECEIVE_ACCOUNT_ROW_ANY}
    END
    Wait Until Page Contains Element    ${SR_RECEIVE_COPY_ADDRESS}    timeout=20s

Verify Receive QR Displayed
    Wait Until Page Contains Element    ${SR_RECEIVE_COPY_ADDRESS}    timeout=15s
    Page Should Contain Element    ${SR_RECEIVE_SHARE_ADDRESS}
    # QR image uses getTestProps (SVG) — assert best-effort, it is not the reliable anchor.
    Run Keyword And Ignore Error    Page Should Contain Element    ${SR_RECEIVE_QR_CODE}
    # Correctness: the QR view renders the funded account's own address as text — assert it is the
    # RIGHT account's address (KQB4… prefix; match tolerates any surrounding formatting).
    Page Should Contain Element    xpath=//*[contains(@text,'KQB4IQTG')]
    Capture Page Screenshot

Copy Receive Address
    Wait Until Page Contains Element    ${SR_RECEIVE_COPY_ADDRESS}    timeout=15s
    Click Element    ${SR_RECEIVE_COPY_ADDRESS}
    Sleep    1s
    Capture Page Screenshot

Share Receive Address
    Wait Until Page Contains Element    ${SR_RECEIVE_SHARE_ADDRESS}    timeout=15s
    Click Element    ${SR_RECEIVE_SHARE_ADDRESS}
    Sleep    2s
    Capture Page Screenshot
    # Dismiss the OS share sheet (back) so teardown returns cleanly.
    Run Keyword And Ignore Error    Press Keycode    4

# ─── SEND ────────────────────────────────────────────────────────────────────
Open Send Flow
    [Documentation]    Taps Send on the account overview. Generic send opens the asset-selection
    ...                bottom sheet. Let the sheet's slide-up animation settle before any tap so a
    ...                tap doesn't land on the backdrop (which would dismiss the sheet).
    Wait Until Page Contains Element    ${SR_SEND_BUTTON}    timeout=30s
    Click Element    ${SR_SEND_BUTTON}
    Wait Until Page Contains Element    ${SR_ASSET_ROW_ANY}    timeout=20s
    Sleep    1.5s

Select First Send Asset
    [Documentation]    Selects the first asset (ALGO) from the send asset list -> amount screen.
    ...                Retries the tap: a tap during the sheet animation can hit the backdrop and
    ...                dismiss the sheet, so confirm the amount screen appeared and re-open+retap if
    ...                the sheet closed.
    FOR    ${attempt}    IN RANGE    3
        ${on_sheet}=    Run Keyword And Return Status
        ...    Wait Until Element Is Visible    ${SR_ASSET_ROW_ANY}    timeout=10s
        IF    not ${on_sheet}
            Open Send Flow
        END
        Sleep    1s
        Tap    ${SR_ASSET_ROW_ANY}
        ${reached}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${SR_INPUT_NEXT_BUTTON}    timeout=12s
        Exit For Loop If    ${reached}
    END
    Wait Until Page Contains Element    ${SR_INPUT_NEXT_BUTTON}    timeout=15s

Enter Amount On Numpad
    [Documentation]    Types ${amount} on the NumberPad. Keys live in the send bottom sheet, so use
    ...                positional Tap (gesture-handler touchable). Verifies the amount registered by
    ...                waiting for the Next button to enable.
    [Arguments]    ${amount}
    @{chars}=    Split String To Characters    ${amount}
    FOR    ${c}    IN    @{chars}
        ${loc}=    Set Variable If    '${c}' == '.'    accessibility_id=numpad_key_decimal    accessibility_id=numpad_key_${c}
        Wait Until Page Contains Element    ${loc}    timeout=10s
        Tap    ${loc}
        Sleep    0.3s
    END
    Wait Until Keyword Succeeds    5x    1s    Element Should Be Enabled    ${SR_INPUT_NEXT_BUTTON}

Tap Max Amount
    Wait Until Page Contains Element    ${SR_INPUT_MAX_BUTTON}    timeout=10s
    Tap    ${SR_INPUT_MAX_BUTTON}
    Wait Until Keyword Succeeds    5x    1s    Element Should Be Enabled    ${SR_INPUT_NEXT_BUTTON}

Proceed To Destination
    Wait Until Page Contains Element    ${SR_INPUT_NEXT_BUTTON}    timeout=10s
    Wait Until Keyword Succeeds    3x    1s    Tap    ${SR_INPUT_NEXT_BUTTON}
    Wait Until Page Contains Element    ${SR_ADDRESS_SEARCH_INPUT}    timeout=20s

Enter Recipient Address
    [Arguments]    ${address}
    Wait Until Page Contains Element    ${SR_ADDRESS_SEARCH_INPUT}    timeout=15s
    Input Text    ${SR_ADDRESS_SEARCH_INPUT}    ${address}
    Sleep    2s
    Capture Page Screenshot

Select Own Account As Recipient
    [Documentation]    Enters the account's own address (self-send) and taps its result row.
    ...                Positional Tap for the bottom-sheet result row (see Select First Send Asset).
    Enter Recipient Address    ${SR_SELF_ADDRESS}
    Wait Until Page Contains Element    ${SR_ACCOUNT_RESULT_ROW_ANY}    timeout=15s
    Tap    ${SR_ACCOUNT_RESULT_ROW_ANY}

Reach Send Confirmation
    Wait Until Page Contains Element    ${SR_SEND_CONFIRM_SLIDE}    timeout=25s
    Capture Page Screenshot
