*** Settings ***
Library       AppiumLibrary
Library       OperatingSystem
Library       RequestsLibrary
Resource      ../locators/send_receive.resource
Variables     ../variables/config.py

*** Keywords ***
Open Send Flow
    [Documentation]    Opens the send funds flow from the account screen.
    Wait Until Page Contains Element    ${SEND_BUTTON}    timeout=30s
    Click Element    ${SEND_BUTTON}
    Capture Page Screenshot

Open Receive Flow
    [Documentation]    Opens the receive funds flow from the account screen.
    Wait Until Page Contains Element    ${RECEIVE_BUTTON}    timeout=30s
    Click Element    ${RECEIVE_BUTTON}
    Capture Page Screenshot

Verify Send Flow Elements
    [Documentation]    Verifies all required send flow elements are present.
    Wait Until Page Contains Element    ${ADDRESS_INPUT}    timeout=30s
    Wait Until Page Contains Element    ${AMOUNT_INPUT}    timeout=30s
    Wait Until Page Contains Element    ${SEND_CONFIRM_BUTTON}    timeout=30s
    Capture Page Screenshot

Verify Receive Flow Elements
    [Documentation]    Verifies all required receive flow elements are present.
    Wait Until Page Contains Element    ${RECEIVE_QR_CODE}    timeout=30s
    Wait Until Page Contains Element    ${RECEIVE_ADDRESS_DISPLAY}    timeout=30s
    Wait Until Page Contains Element    ${RECEIVE_COPY_ADDRESS_BUTTON}    timeout=30s
    Wait Until Page Contains Element    ${RECEIVE_SHARE_ADDRESS_BUTTON}    timeout=30s
    Capture Page Screenshot

Enter Recipient Address
    [Documentation]    Enters the recipient address in the send flow.
    Wait Until Page Contains Element    ${ADDRESS_INPUT}    timeout=30s
    Input Text    ${ADDRESS_INPUT}    ${TEST_RECIPIENT_ADDRESS}
    Capture Page Screenshot

Enter Send Amount
    [Documentation]    Enters the amount to send.
    Wait Until Page Contains Element    ${AMOUNT_INPUT}    timeout=30s
    Input Text    ${AMOUNT_INPUT}    ${TEST_AMOUNT}
    Capture Page Screenshot

Proceed To Send Confirmation
    [Documentation]    Taps the confirm button to proceed to the transaction review screen.
    Wait Until Page Contains Element    ${SEND_CONFIRM_BUTTON}    timeout=30s
    Click Element    ${SEND_CONFIRM_BUTTON}
    Capture Page Screenshot

Verify Transaction Details Screen
    [Documentation]    Verifies the transaction details screen is shown.
    Wait Until Page Contains Element    ${TRANSACTION_CONFIRM_BUTTON}    timeout=30s
    Capture Page Screenshot

Tap QR Scanner
    [Documentation]    Taps the QR scanner button in the send flow.
    Wait Until Page Contains Element    ${QR_SCANNER_BUTTON}    timeout=30s
    Click Element    ${QR_SCANNER_BUTTON}
    Capture Page Screenshot

Verify QR Scanner Opens
    [Documentation]    Verifies the QR scanner view is open.
    Wait Until Page Contains Element    ${QR_SCANNER_BUTTON}    timeout=30s
    Capture Page Screenshot

Verify QR Code Displayed
    [Documentation]    Verifies QR code is visible in the receive screen.
    Wait Until Page Contains Element    ${RECEIVE_QR_CODE}    timeout=30s
    Capture Page Screenshot

Copy Wallet Address
    [Documentation]    Taps the copy address button in the receive flow.
    Wait Until Page Contains Element    ${RECEIVE_COPY_ADDRESS_BUTTON}    timeout=30s
    Click Element    ${RECEIVE_COPY_ADDRESS_BUTTON}
    Capture Page Screenshot
