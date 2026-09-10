*** Settings ***
Documentation       Diagnostic: what is actually on screen after a duress wipe?

Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/settings.resource
Resource            ../Resources/keywords/security.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App


*** Test Cases ***
Probe Post Wipe State
    [Tags]    probe
    Ensure Security Screen With Regular Pin    123456
    Set Duress Pin    654321
    Lock App
    Unlock With Pin    654321
    Run Keyword And Ignore Error
    ...    Wait Until Page Does Not Contain Element    ${PIN_LOGGING_IN}    timeout=120s
    Sleep    15s
    ${src1}=    Get Source
    ${ids1}=    Evaluate
    ...    sorted(set(__import__('re').findall(r'(?:resource-id|content-desc)="([^"]+)"', r'''${src1}''')))[:30]
    Log    POSTWIPE immediately=${ids1}    console=True

    Run Keyword And Ignore Error    Terminate Application    %{APP_PACKAGE=com.algorand.android}
    Sleep    3s
    Run Keyword And Ignore Error    Activate Application    %{APP_PACKAGE=com.algorand.android}
    Sleep    12s
    ${src2}=    Get Source
    ${ids2}=    Evaluate
    ...    sorted(set(__import__('re').findall(r'(?:resource-id|content-desc)="([^"]+)"', r'''${src2}''')))[:30]
    Log    POSTWIPE after_relaunch=${ids2}    console=True
    ${txt}=    Evaluate    sorted(set(__import__('re').findall(r'text="([^"]{3,30})"', r'''${src2}''')))[:20]
    Log    POSTWIPE texts=${txt}    console=True
