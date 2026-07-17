*** Settings ***
Documentation     Send / Receive funds — genuine end-to-end journeys on a funded testnet account.
...               Recipient for send flows is the account's OWN address (self-send): bare-minimum
...               testnet spend (~fee only), no recipient-below-MBR block. testnet only.
...
...               Active: full Receive journey + Send up to the amount screen. The deeper Send steps
...               (amount entry -> destination -> confirm) are PARKED: the send bottom sheet's
...               in-sheet controls (NumberPad keys, MAX, Next) do not receive Appium taps —
...               Click Element, positional Tap, and raw coordinate taps all fail to register, so
...               the amount never sets and Next stays disabled. Only the BottomSheetFlatList rows
...               (asset row, account row) are tappable. Tracked as an app/infra blocker; the parked
...               cases are kept (commented) ready to enable once in-sheet taps work.
Library           AppiumLibrary
Resource          ../Resources/keywords/common.resource
Resource          ../Resources/keywords/send_receive.resource
Test Setup        Reach Funded Account Overview
Test Teardown     Close App

*** Test Cases ***
# ─── RECEIVE ──────────────────────────────────────────────────────────────────
Receive Flow Opens QR View
    [Tags]    SendReceive    receive    smoke
    [Documentation]    Tapping Receive on the funded account overview opens the QR view.
    Open Receive Flow
    Verify Receive QR Displayed

Receive Address Can Be Copied
    [Tags]    SendReceive    receive    regression
    [Documentation]    The copy-address action on the receive QR view is usable.
    Open Receive Flow
    Copy Receive Address

Receive Address Can Be Shared
    [Tags]    SendReceive    receive    regression
    [Documentation]    The share-address action opens the OS share sheet from the receive QR view.
    Open Receive Flow
    Share Receive Address

# ─── SEND ─────────────────────────────────────────────────────────────────────
Send Flow Opens Asset Selection
    [Tags]    SendReceive    send    smoke
    [Documentation]    Tapping Send on the funded account overview opens the asset-selection list.
    Open Send Flow

Send Asset Selection Opens Amount Entry
    [Tags]    SendReceive    send    regression
    [Documentation]    Selecting an asset advances to the amount-entry (NumberPad) screen.
    Open Send Flow
    Select First Send Asset

# ─── SEND (deeper journey PARKED — in-sheet controls unreceptive to Appium taps; see suite doc) ──
# Send Amount Entry Reaches Destination
#     [Tags]    SendReceive    send    regression
#     Open Send Flow
#     Select First Send Asset
#     Enter Amount On Numpad    ${SR_SEND_AMOUNT}
#     Proceed To Destination
#
# Send Max Button Populates Amount
#     [Tags]    SendReceive    send    regression
#     Open Send Flow
#     Select First Send Asset
#     Tap Max Amount
#
# Send Recipient Search Shows Own Account
#     [Tags]    SendReceive    send    regression
#     Open Send Flow
#     Select First Send Asset
#     Enter Amount On Numpad    ${SR_SEND_AMOUNT}
#     Proceed To Destination
#     Select Own Account As Recipient
#
# Send Reaches Confirmation Screen
#     [Tags]    SendReceive    send    critical
#     Open Send Flow
#     Select First Send Asset
#     Enter Amount On Numpad    ${SR_SEND_AMOUNT}
#     Proceed To Destination
#     Select Own Account As Recipient
#     Reach Send Confirmation
