*** Settings ***
Documentation       Send / Receive funds — genuine end-to-end journeys on a funded testnet account.
...                 Recipient for send flows is the wallet's OTHER account (the 25-word
...                 MNEMONIC_25_WORD one) — the only other address the send rule allows. It is NOT a
...                 self-send: the app excludes the sender from its own destination list
...                 (excludeAddress={senderAddress}), so a self-send cannot be driven through this
...                 screen at all. Bare-minimum testnet spend (~fee only). testnet only.
...
...                 Full journey incl. real testnet execution: Receive (QR/copy/share) and Send
...                 (asset -> amount -> destination -> confirm -> slide-to-confirm -> Success). The
...                 amount screen auto-opens a "transaction info" sheet that covers the NumberPad;
...                 keywords dismiss it ("I Understand") so the numpad/MAX/Next Click by testID works,
...                 and the slide-to-confirm is driven by a swipe. No app changes required.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/send_receive.resource

Test Setup          Reach Funded Account Overview
Test Teardown       Close App

Force Tags          SendReceive    funded    ExcludeFromCI    needs-funded


*** Test Cases ***
# ─── RECEIVE ──────────────────────────────────────────────────────────────────
Receive Flow Opens QR View
    [Documentation]    Tapping Receive on the funded account overview opens the QR view.
    [Tags]    SendReceive    receive    smoke    p0    severity:critical    reliability:stable    rc
    Open Receive Flow
    Verify Receive QR Displayed

Receive Address Can Be Copied
    [Documentation]    The copy-address action on the receive QR view is usable.
    [Tags]    SendReceive    receive    regression    p1    severity:major    reliability:stable
    Open Receive Flow
    Copy Receive Address

Receive Address Can Be Shared
    [Documentation]    The share-address action opens the OS share sheet from the receive QR view.
    [Tags]    SendReceive    receive    regression    p1    severity:major    reliability:stable
    Open Receive Flow
    Share Receive Address

# ─── SEND ─────────────────────────────────────────────────────────────────────

Send Flow Opens Asset Selection
    [Documentation]    Tapping Send on the funded account overview opens the asset-selection list.
    [Tags]    SendReceive    send    smoke    p0    severity:critical    reliability:stable    rc
    Open Send Flow

Send Asset Selection Opens Amount Entry
    [Documentation]    Selecting an asset advances to the amount-entry (NumberPad) screen.
    [Tags]    SendReceive    send    regression    p1    severity:major    reliability:stable
    Open Send Flow
    Select First Send Asset

Send Amount Entry Reaches Destination
    [Documentation]    Enter a bare-minimum amount on the numpad and proceed to the destination search.
    [Tags]    SendReceive    send    regression    p1    severity:major    reliability:stable
    Open Send Flow
    Select First Send Asset
    Enter Amount On Numpad    ${SR_SEND_AMOUNT}
    Proceed To Destination

Send Max Button Populates Amount
    [Documentation]    The Max button fills the send amount from the available balance (Next enables).
    [Tags]    SendReceive    send    regression    p1    severity:major    reliability:stable
    Open Send Flow
    Select First Send Asset
    Tap Max Amount

Send Recipient Search Excludes The Sender And Finds The Other Account
    [Documentation]    The destination search offers the wallet's OTHER account and does NOT offer
    ...                the account the money is leaving.
    ...
    ...                This case used to read "typing the account's own address surfaces it as a
    ...                selectable result row", tagged stable. The app does the opposite on purpose
    ...                — SelectDestinationScreen passes excludeAddress={senderAddress} — so the
    ...                assertion was false, and it passed only because the keyword behind it fell
    ...                back to tapping whatever element's text contained the address, which on this
    ...                stack is a screen stacked behind the visible one. It asserted nothing.
    ...
    ...                The exclusion is worth a case of its own: without it the app would offer a
    ...                send to the account the money is leaving.
    ...
    ...                DEVICE-VERIFIED on the current-main build (bs://c433df55): the sender is
    ...                absent from its own destination list and the other account's row is present
    ...                and tappable by its composed testID.
    [Tags]    SendReceive    send    regression    p1    severity:major    reliability:stable
    [Setup]    Reach Funded Overview With Recipient Account
    Open Send Flow
    Select First Send Asset
    Enter Amount On Numpad    ${SR_SEND_AMOUNT}
    Proceed To Destination
    Sender Must Not Be Offered As Recipient
    Select Recipient Account

Send Reaches Confirmation Screen
    [Documentation]    Full send journey to the slide-to-confirm screen, stopping before signing.
    ...
    ...                The long-standing failure here was not a locator problem. The case
    ...                self-sent, and the app excludes the sender from its own destination list:
    ...                SelectDestinationScreen passes excludeAddress={senderAddress} and
    ...                useAddressSearchView filters it out, which the app's own comment calls out
    ...                ("an excluded address ... can leave nothing to list before any query"). The
    ...                row being waited for had been deliberately removed, and the text fallback
    ...                that stood in for it tapped a background screen — SendFundsRoutes keeps
    ...                inactive screens mounted, so the sender's address is on several of them.
    ...                That is why the page source before and after the tap was byte-identical.
    ...
    ...                Now sends to the wallet's other account, whose row carries a real testID
    ...                (account_result_row_<address>), with no text matching anywhere in the path.
    ...
    ...                DEVICE-VERIFIED on the current-main build (bs://c433df55), which also
    ...                disproved the recipient read this case used to end on: the row's testID sits
    ...                on a touchable carrying accessibilityRole='button', making it an
    ...                accessibility leaf, so neither a sibling nor a descendant xpath reaches the
    ...                address. It now opens the app's own full-address sheet and asserts all 58
    ...                characters. Needs both mnemonics (`set -a; source .test-secrets.env`).
    [Tags]    SendReceive    send    regression    p1    severity:major    reliability:stable
    [Setup]    Reach Funded Overview With Recipient Account
    Open Send Flow
    Select First Send Asset
    Enter Amount On Numpad    ${SR_SEND_AMOUNT}
    Proceed To Destination
    Select Recipient Account
    Reach Send Confirmation

Send Money Executes On Testnet
    [Documentation]    Complete send-money E2E: amount -> destination -> confirm -> slide-to-confirm
    ...                -> a real testnet transaction -> Success screen.
    ...
    ...                Sends a bare-minimum amount to the wallet's other account, the only other
    ...                address the send rule allows. It was a self-send, which the app no longer
    ...                permits through this screen (see Send Reaches Confirmation Screen).
    ...
    ...                Dropped from reliability:stable to unverified on purpose: this case signs a
    ...                real transaction, and its recipient changed. It stays unverified until it
    ...                has run on a device against the new path.
    [Tags]    SendReceive    send    critical    p0    severity:critical    reliability:unverified
    [Setup]    Reach Funded Overview With Recipient Account
    Open Send Flow
    Select First Send Asset
    Enter Amount On Numpad    ${SR_SEND_AMOUNT}
    Proceed To Destination
    Select Recipient Account
    Execute Send Via Slide
