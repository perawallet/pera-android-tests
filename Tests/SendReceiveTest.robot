# *** Settings ***
# Resource      ../Resources/keywords/common.resource
# Resource      ../Resources/keywords/send_receive.resource
# Test Setup    Open Application For Tests
# Test Teardown    Close App

# *** Test Cases ***
# User Can Access Send Funds Screen
#     [Tags]    SendReceive    smoke
#     [Documentation]    Send funds screen is accessible and all required elements are present.
#     Open Send Flow
#     Verify Send Flow Elements

# User Can Access Receive Funds Screen
#     [Tags]    SendReceive    smoke
#     [Documentation]    Receive funds screen is accessible and all required elements are present.
#     Open Receive Flow
#     Verify Receive Flow Elements

# QR Scanner Opens From Send Screen
#     [Tags]    SendReceive    regression
#     [Documentation]    QR code scanner can be launched from the send flow for address entry.
#     Open Send Flow
#     Tap QR Scanner
#     Verify QR Scanner Opens

# User Can Enter Amount In Send Flow
#     [Tags]    SendReceive    regression
#     [Documentation]    Amount input field accepts a value in the send flow.
#     Open Send Flow
#     Enter Send Amount
#     Capture Page Screenshot

# User Can Complete Send Flow With Valid Address
#     [Tags]    SendReceive    critical
#     [Documentation]    Full send flow: address entry → amount → confirmation screen.
#     Open Send Flow
#     Enter Recipient Address
#     Enter Send Amount
#     Proceed To Send Confirmation
#     Verify Transaction Details Screen

# User Can Use Receive Flow Fully
#     [Tags]    SendReceive    critical
#     [Documentation]    Full receive flow: QR code, address display, copy and share visible.
#     Open Receive Flow
#     Verify Receive Flow Elements
#     Verify QR Code Displayed
#     Copy Wallet Address

# User Can Navigate Between Send And Receive
#     [Tags]    SendReceive    regression
#     [Documentation]    User can switch between send and receive flows without errors.
#     Open Send Flow
#     Capture Page Screenshot
#     Open Receive Flow
#     Capture Page Screenshot
