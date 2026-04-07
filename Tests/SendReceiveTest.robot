*** Settings ***
Resource    ../Resources/keywords/common_keyword.robot
Resource    ../Resources/keywords/send_receive_keywords.robot
Test Setup     Open Test Application
Test Teardown  Close app

*** Test Cases ***
Test Open Send Funds - Verify user can access send funds functionality
    [Tags]    SendReceive
    [Documentation]    Test case to verify that user can access send funds functionality
    Open Send Funds Flow
    Verify Send Flow Elements

Test Open Receive Funds - Verify user can access receive funds functionality
    [Tags]    SendReceive
    [Documentation]    Test case to verify that user can access receive funds functionality
    Open Receive Funds Flow
    Verify Receive Flow Elements

Test QR Code Scanner for Address - Verify QR scanner works for address entry
    [Tags]    SendReceive
    [Documentation]    Test case to verify QR code scanner for address entry
    Navigate to Send Funds Flow
    Tap QR Scanner Button
    Verify QR Scanner Opens

Test Enter Amount for Send - Verify amount entry functionality
    [Tags]    SendReceive
    [Documentation]    Test case to verify amount entry for send
    Navigate to Send Funds Flow
    Enter Amount
    Verify Amount Entered

Test Send Funds with Valid Address - Verify complete send flow
    [Tags]    SendReceive
    [Documentation]    Test case to verify complete send funds flow with valid address
    Navigate to Send Funds Flow
    Enter Recipient Address
    Enter Amount
    Proceed to Confirmation
    Verify Transaction Details

Test Receive Funds - Verify complete receive flow
    [Tags]    SendReceive
    [Documentation]    Test case to verify complete receive funds flow
    Open Receive Funds Flow
    Verify Receive Flow Elements
    Verify QR Code Display
    Verify Wallet Address Visible
    Verify Copy and Share Buttons
    Copy Wallet Address

Test Navigation Between Send and Receive - Verify flow switching
    [Tags]    SendReceive
    [Documentation]    Test case to verify navigation between send and receive flows
    Test Send Navigation
    Test Receive Navigation
