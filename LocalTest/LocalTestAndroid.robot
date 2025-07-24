# *** Settings ***
# Library    AppiumLibrary
# Library    ../../Resources/utils_and_variables/implicit_wait.py
# Library    ../../Resources/utils_and_variables/mark_test_status.py
# Resource   ../../Resources/keywords/common_keyword.robot
# Library    String
# Test Setup    Open app
# Test Teardown    Close app

# *** Variables ***
# ${APP_ID}=     bs://022fbabc7c692f2ccd73287a7402925d431e988b
# ${BSTACK_USERNAME}    ashishsharma_WR6DdO
# ${BSTACK_ACCESS_KEY}  BTaJ8qK7fxhzTTs6MEwc
# ${REMOTE_URL}  http://${BSTACK_USERNAME}:${BSTACK_ACCESS_KEY}@hub-cloud.browserstack.com/wd/hub
# *** Test Cases ***
# Test pera wallet app
#     Test connection
#     Validate output

# *** Keywords ***
# Open app
#     open application    ${REMOTE_URL}    app=${APP_ID}   platformName=android    platformVersion=9.0   deviceName=Google Pixel 3    browserstack.local=true     autoGrantPermissions=true
#     IMPLICIT WAIT    5

# Test connection
#     click element    xpath=//android.widget.Button[@text="Skip"]

# Validate output
#     Sleep    5s
#     ${search_results}=    Get Web Elements    class=android.widget.TextView
#     FOR    ${result}    IN    @{search_results}
#         ${result_text}=    Get Text    ${result}
#         ${modified_result_text}=    Replace String    ${result_text}    \n    ${EMPTY}
#         ${match}=    Run Keyword If    'The active connection is wifi' in '${modified_result_text}'    Set Variable    True    ELSE    Set Variable    False
#         Log    ${match}
#     END
#     Should Be True    ${match}
#     Run Keyword If    ${match} is True    Set Test Message    Test results have been validated!
#     Run Keyword If    ${match} is True    TEST STATUS    PASSED    Test results have been validated!
#     Run Keyword If    ${match} is False    TEST STATUS    FAILED    Something went wrong!
