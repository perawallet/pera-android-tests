# *** Settings ***
# Library    AppiumLibrary
# Library    ../../Resources/utils_and_variables/implicit_wait.py
# Library    ../../Resources/utils_and_variables/mark_test_status.py
# Resource   ../../Resources/keywords/common_keyword.robot
# Library    String
# Test Setup    Open app
# Test Teardown    Close app

# *** Variables ***
# ${APP_ID}=     bs://724bc7ab6e2485e11ac6c5e9bafeb2a27ecb7ed0
# ${BSTACK_USERNAME}    ashishsharma_WR6DdO
# ${BSTACK_ACCESS_KEY}  BTaJ8qK7fxhzTTs6MEwc
# ${REMOTE_URL}  http://${BSTACK_USERNAME}:${BSTACK_ACCESS_KEY}@hub-cloud.browserstack.com/wd/hub
# *** Test Cases ***
# Test Networking app
#     Test connection
#     Validate output

# *** Keywords ***
# Open app
#     open application    ${REMOTE_URL}    app=${APP_ID}   platformName=ios    platformVersion=17   deviceName=iPhone 13    browserstack.local=true     autoGrantPermissions=true
#     IMPLICIT WAIT    5

# Test connection
#     click element    id=TestBrowserStackLocal

# Validate output
#     ${output}=      get text    id=ResultBrowserStackLocal
#     run keyword and return if    "${output}"=="Up and running"   TEST STATUS    passed  Test passed!
#     run keyword and return    TEST STATUS    failed   Test failed!
