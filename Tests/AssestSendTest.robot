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
#${EXPRESS_SEND_TITLE}     Express Send
#${EXPRESS_SEND_DESC}      You're sending to an account that isn't opted in to this asset. We'll handle the opt-in for you automatically.
#${PLATFORM_CAPABILITIES}  platformName=Android  deviceName=Android Emulator  appPackage=com.example.app  appActivity=.MainActivity
#${APPIUM_SERVER}          http://localhost:4723/wd/hub
#
#*** Test Cases ***
#EXPRESS SEND Screen Should Appear With Explanation Text
#    [Documentation]    Verify that the Express Send screen pops up with correct title and explanation when recipient is not opted-in to asset.
#
#    Launch App And Login
#    Navigate To Account    ${SENDER_ACCOUNT}
#    Open Asset Details     ${ASSET_NAME}
#    Tap On Send Button
#    Enter Recipient Account    ${RECEIVER_ACCOUNT}
#    Enter Asset Amount         ${SEND_AMOUNT}
#    Click Continue Or Next
#
#    Wait Until Page Contains Element    xpath=//android.widget.TextView[@text="${EXPRESS_SEND_TITLE}"]    timeout=10s
#    Page Should Contain Element         xpath=//android.widget.TextView[@text="${EXPRESS_SEND_DESC}"]
#
#    # Optional: Continue and verify successful transaction if needed
#    Tap Confirm On Express Send
#    Wait Until Page Contains    Transaction Successful    timeout=15s
#
#*** Keywords ***
#Launch App And Login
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
#Tap Confirm On Express Send
#    Click Element    xpath=//android.widget.Button[@text="Confirm"]
#
