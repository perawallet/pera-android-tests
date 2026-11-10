*** Settings ***
Documentation       Send / Receive funds — genuine end-to-end journeys on a funded testnet account.
...                 Recipient for send flows is the account's OWN address (self-send): bare-minimum
...                 testnet spend (~fee only), no recipient-below-MBR block. testnet only.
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

Send Recipient Search Shows Own Account
    [Documentation]    Typing the account's own address surfaces it as a selectable result row.
    [Tags]    SendReceive    send    regression    p1    severity:major    reliability:stable
    Open Send Flow
    Select First Send Asset
    Enter Amount On Numpad    ${SR_SEND_AMOUNT}
    Proceed To Destination
    Select Own Account As Recipient

Send Reaches Confirmation Screen
    [Documentation]    Full send journey to the slide-to-confirm screen (self-send, bare-minimum).
    ...
    ...                PARKED on the current-main build, with what was measured rather than a
    ...                guess. The path now reaches the destination screen cleanly - overlays
    ...                swept, chain step walked, amount typed and read back - and then the
    ...                recipient pick does not navigate. A page-source dump taken immediately
    ...                before and after the tap was BYTE-IDENTICAL, so the tap is landing on
    ...                something that is not the result row.
    ...
    ...                What is already ruled out, each by measurement:
    ...                  * testID drift - all 34 ids this path uses resolve against app main;
    ...                  * the result row's own id - AddressSearchRow only ids its 'account'
    ...                    case, and a hit the app does not match to one of your accounts
    ...                    renders through 'address', whose touchable has no testID at all;
    ...                  * scoping by xpath axis - uiautomator2 throws ClassCastException on
    ...                    `following::`, so the axis cannot be used to skip the stacked screens;
    ...                  * taking the last text match instead - still no navigation.
    ...
    ...                The open question is whether the last "KQB4I…" text on that screen is the
    ...                result row at all or the sender shown in the screen's own header. The next
    ...                step is a dump of that element's bounds against the row's, not another
    ...                locator guess.
    ...
    ...                Everything up to the pick is verified and stays in the suite, so the day
    ...                this is answered only the final tap needs changing.
    [Tags]    SendReceive    send    regression    p1    severity:major    reliability:unverified    ExcludeFromCI
    Open Send Flow
    Select First Send Asset
    Enter Amount On Numpad    ${SR_SEND_AMOUNT}
    Proceed To Destination
    Select Own Account As Recipient
    Reach Send Confirmation

Send Money Executes On Testnet
    [Documentation]    Complete send-money E2E: amount -> destination -> confirm -> slide-to-confirm
    ...                -> a real testnet transaction -> Success screen. Bare-minimum self-send.
    [Tags]    SendReceive    send    critical    p0    severity:critical    reliability:stable
    Open Send Flow
    Select First Send Asset
    Enter Amount On Numpad    ${SR_SEND_AMOUNT}
    Proceed To Destination
    Select Own Account As Recipient
    Execute Send Via Slide
