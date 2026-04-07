*** Settings ***
Library    AppiumLibrary
Resource    ../locators/send_receive_locators.robot
Library    OperatingSystem
Library    Process
Library    RequestsLibrary
Variables   ../utils_and_variables/variables.py
Resource   ../utils_and_variables/common_vars.robot

*** Keywords ***
Navigate to Send Funds Flow
    [Documentation]    Opens send funds flow from main screen
    Wait Until Page Contains Element    ${SEND_BUTTON}    30s
    Click Element    ${SEND_BUTTON}
    Capture Page Screenshot

Enter Recipient Address
    [Documentation]    Enter recipient address in send flow
    Wait Until Page Contains Element    ${ADDRESS_INPUT}    30s
    Input Text    ${ADDRESS_INPUT}    ${TEST_RECIPIENT_ADDRESS}
    Capture Page Screenshot

Enter Amount
    [Documentation]    Enter amount to send
    Wait Until Page Contains Element    ${CURRENCY_INPUT}    30s
    Input Text    ${CURRENCY_INPUT}    ${TEST_AMOUNT}
    Capture Page Screenshot

Proceed to Confirmation
    [Documentation]    Proceeds to transaction confirmation
    Wait Until Page Contains Element    ${SEND_CONFIRM_BUTTON}    30s
    Click Element    ${SEND_CONFIRM_BUTTON}
    Capture Page Screenshot

Verify Transaction Details
    [Documentation]    Verifies transaction details on confirmation screen
    Wait Until Page Contains Element    ${TRANSACTION_CONFIRM_BUTTON}    30s
    Capture Page Screenshot

Open Receive Funds Flow
    [Documentation]    Opens receive funds flow from main screen
    Wait Until Page Contains Element    ${RECEIVE_BUTTON}    30s
    Click Element    ${RECEIVE_BUTTON}
    Capture Page Screenshot

Verify Receive Flow Elements
    [Documentation]    Verifies all receive flow elements are present
    Wait Until Page Contains Element    ${RECEIVE_QR_CODE}    30s
    Wait Until Page Contains Element    ${RECEIVE_ADDRESS_DISPLAY}    30s
    Wait Until Page Contains Element    ${RECEIVE_COPY_ADDRESS_BUTTON}    30s
    Wait Until Page Contains Element    ${RECEIVE_SHARE_ADDRESS_BUTTON}    30s
    Capture Page Screenshot

Verify QR Code Display
    [Documentation]    Verifies QR code is displayed in receive flow
    Wait Until Page Contains Element    ${RECEIVE_QR_CODE}    30s
    Capture Page Screenshot

Verify Wallet Address Visible
    [Documentation]    Verifies wallet address is visible
    Wait Until Page Contains Element    ${RECEIVE_ADDRESS_DISPLAY}    30s
    Capture Page Screenshot

Verify Copy and Share Buttons
    [Documentation]    Verifies copy and share buttons are present
    Wait Until Page Contains Element    ${RECEIVE_COPY_ADDRESS_BUTTON}    30s
    Wait Until Page Contains Element    ${RECEIVE_SHARE_ADDRESS_BUTTON}    30s
    Capture Page Screenshot

Copy Wallet Address
    [Documentation]    Copies wallet address to clipboard
    Wait Until Page Contains Element    ${RECEIVE_COPY_ADDRESS_BUTTON}    30s
    Click Element    ${RECEIVE_COPY_ADDRESS_BUTTON}
    Capture Page Screenshot

Test Send Navigation
    [Documentation]    Tests send flow navigation
    Navigate to Send Funds Flow
    Capture Page Screenshot

Test Send Navigation
    [Documentation]    Tests send flow navigation
    Navigate to Send Funds Flow
    Capture Page Screenshot

Test Receive Navigation
    [Documentation]    Tests receive flow navigation
    Open Receive Funds Flow
    Capture Page Screenshot

Tap QR Scanner Button
    [Documentation]    Taps QR scanner button in send flow
    Navigate to Send Funds Flow
    Wait Until Page Contains Element    ${QR_SCANNER_VIEW}    30s
    Click Element    ${QR_SCANNER_VIEW}
    Capture Page Screenshot

Verify QR Scanner Opens
    [Documentation]    Verifies QR scanner view opens
    Wait Until Page Contains Element    ${QR_SCANNER_VIEW}    30s
    Capture Page Screenshot

Verify Amount Entered
    [Documentation]    Verifies amount is entered in send flow
    Wait Until Page Contains Element    ${CURRENCY_INPUT}    30s
    Capture Page Screenshot

Verify Send Flow Elements
    [Documentation]    Verifies all send flow elements are present
    Wait Until Page Contains Element    ${ADDRESS_INPUT}    30s
    Wait Until Page Contains Element    ${CURRENCY_INPUT}    30s
    Wait Until Page Contains Element    ${SEND_CONFIRM_BUTTON}    30s
    Capture Page Screenshot
