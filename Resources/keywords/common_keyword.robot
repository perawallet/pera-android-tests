*** Settings ***
Library    AppiumLibrary
#Resource    ../utils_and_variables/common_vars.robot
Variables    ../utils_and_variables/variables.py

*** Keywords ***
Close app
    [Documentation]    Closes the current application session.
    Close Application

Open Test Application
    [Arguments]    ${platform}=android
    [Documentation]    Opens the application with BrowserStack capabilities.
    Log To Console    Attempting to open app for platform: ${platform}
    Open Application    ${BROWSERSTACK_URL}
