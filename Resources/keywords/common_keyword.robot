*** Settings ***
Library    AppiumLibrary
#Resource    ../utils_and_variables/common_vars.robot
Variables    ../utils_and_variables/variables.py

*** Keywords ***
Close app
    Close Application

Open Test Application
    [Arguments]    ${platform}=android
    Log To Console    Attempting to open app for platform: ${platform}
    Open Application    ${BROWSERSTACK_URL}




#*** Settings ***
#Library    AppiumLibrary
#Resource    ../utils_and_variables/common_vars.robot
#Variables    ../utils_and_variables/variables.py
#Library    ../utils_and_variables/variables.py    WITH NAME    VarsUtil
#
#Library           OperatingSystem
#Library           Collections
#Library           BuiltIn
#Library           String
#Library           Process
#Library           json
#
#
#
#*** Keywords ***
#
#Close app
#    [Documentation]    Closes the current application session.
#    Close Application
#
#Open Test Application
#    [Arguments]    ${platform}=android
#
#    Log To Console    Attempting to open app for platform: ${platform}
#
#    ${platform_caps}=    VarsUtil.Get Platform Capabilities    ${platform}
#
#    ${bstack_options}=    Create Dictionary
#    ...    userName=${BROWSERSTACK_USERNAME}
#    ...    accessKey=${BROWSERSTACK_ACCESS_KEY}
#    ...    projectName=${PROJECT_NAME}
#    ...    buildName=${BUILD_NAME}
#    ...    sessionName=${TEST_SESSION_NAME_PREFIX} (${platform})
#    ...    local=false
#    ...    idleTimeout=300
#
#    ${desired_caps}=    Create Dictionary
#    ...    platformName=${platform_caps}[platformName]
#    ...    platformVersion=${platform_caps}[platformVersion]
#    ...    deviceName=${platform_caps}[deviceName]
#    ...    app=${platform_caps}[app]
#    ...    automationName=${platform_caps}[automationName]
#    ...    autoGrantPermissions=${platform_caps}[autoGrantPermissions]
#    ...    bstack:options=${bstack_options}
#
#    Log To Console    Opening App with Android Capabilities
#
#    Open Application    ${BROWSERSTACK_URL}    &{desired_caps}
