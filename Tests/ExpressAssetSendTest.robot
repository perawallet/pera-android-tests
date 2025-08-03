#*** Settings ***
#Library           AppiumLibrary
#Suite Setup       Open Application    ${APPIUM_SERVER}    ${PLATFORM_CAPABILITIES}
#Suite Teardown    Close Application
#Test Setup        Reset App State
#Test Teardown     Capture Page Screenshot
#
#*** Variables ***
#${ASSET_NAME}             Asset X
#${SENDER_ACCOUNT}         Account A1
#${RECEIVER_ACCOUNT}       Account A2
#${SEND_AMOUNT}            10
#${EXPRESS_SEND_TEXT}      Recipient is not opted in. We’ll handle this for you with Express Send.
#${PLATFORM_CAPABILITIES}  platformName=Android  deviceName=Android Emulator  appPackage=com.example.app  appActivity=.MainActivity
#${APPIUM_SERVER}          http://localhost:4723/wd/hub
#
#*** Test Cases ***
#Express Send Triggered for Internal Account Without Asset Opt-In
#    [Documentation]    Verify Express Send flow triggers when sending an asset to an account in the same wallet that is not opted-in.
#
#    Launch App And Login
#    Navigate To Account    ${SENDER_ACCOUNT}
#    Open Asset Details     ${ASSET_NAME}
#    Tap On Send Button
#    Enter Recipient Account    ${RECEIVER_ACCOUNT}
#    Enter Asset Amount         ${SEND_AMOUNT}
#    Click Continue Or Next
#
#    Wait Until Page Contains    ${EXPRESS_SEND_TEXT}    timeout=10s
#    Page Should Contain         ${EXPRESS_SEND_TEXT}
#
#    Confirm And Send Transaction
#    Wait Until Page Contains    Transaction Successful    timeout=15s
#    Page Should Contain         Transaction Successful
#
#    Verify Recipient Opted In And Balance Updated
#
#*** Keywords ***
#Launch App And Login
#    # Assuming login is auto or handled
#    Wait Until Page Contains    Home
#
#Navigate To Account
#    [Arguments]    ${account_name}
#    Click Element    xpath=//android.widget.TextView[@text="${account_name}"]
#
#Open Asset Details
#    [Arguments]    ${asset_name}
#    Click Element    xpath=//android.widget.TextView[@text="${asset_name}"]
#
#Tap On Send Button
#    Click Element    xpath=//android.widget.Button[@text="Send"]
#
#Enter Recipient Account
#    [Arguments]    ${recipient}
#    Input Text    id=recipient_input_field    ${recipient}
#
#Enter Asset Amount
#    [Arguments]    ${amount}
#    Input Text    id=asset_amount_input_field    ${amount}
#
#Click Continue Or Next
#    Click Element    xpath=//android.widget.Button[contains(@text, "Next") or contains(@text, "Continue")]
#
#Confirm And Send Transaction
#    Click Element    xpath=//android.widget.Button[@text="Confirm"]
#
#Verify Recipient Opted In And Balance Updated
#    # Optionally: navigate to receiver account and check for the asset balance
#    Navigate To Account    ${RECEIVER_ACCOUNT}
#    Page Should Contain    ${ASSET_NAME}
#    # Optionally check balance via UI or API mock/stub
#
#
#
