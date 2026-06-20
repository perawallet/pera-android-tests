*** Settings ***
Library       AppiumLibrary
Resource      ../locators/multisig.resource
Resource      ../keywords/common.resource

*** Keywords ***
Navigate To Multisig Introduction Dialog
    [Documentation]    Home → account menu → Add Account → Create Shared Account. Ends at the
    ...                intro dialog. Waits for the add button to disappear before tapping the
    ...                AddAccount screen so a stale node isn't tapped mid-animation.
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s
    Click Element    ${ACCOUNT_SELECTION_BUTTON}
    Wait Until Page Contains Element    ${ACCOUNT_MENU_ADD_BUTTON}    timeout=15s
    Click Element    ${ACCOUNT_MENU_ADD_BUTTON}
    Wait Until Page Does Not Contain Element    ${ACCOUNT_MENU_ADD_BUTTON}    timeout=10s
    Wait Until Page Contains Element    ${ADD_ACCOUNT_CREATE_MULTISIG_BUTTON}    timeout=15s
    Click Element    ${ADD_ACCOUNT_CREATE_MULTISIG_BUTTON}
    Wait Until Page Contains Element    ${MULTISIG_INTRO_CONTINUE_BUTTON}    timeout=30s
    Capture Page Screenshot

Proceed Through Multisig Introduction Dialog
    [Documentation]    Taps Continue on the intro dialog. Ends at CreateMultisigScreen.
    Click Element    ${MULTISIG_INTRO_CONTINUE_BUTTON}
    Wait Until Page Contains Element    ${ADD_PARTICIPANT_BUTTON}    timeout=15s

Navigate To Create Multisig Screen
    [Documentation]    Full navigation from Home to CreateMultisigScreen.
    Navigate To Multisig Introduction Dialog
    Proceed Through Multisig Introduction Dialog

Add Participant By Address
    [Documentation]    Taps Add Participant, types the address, then adds it. On Android the
    ...                add-icon testID isn't exposed, so add by tapping the typed address's
    ...                result row (account_result_row_<addr>) or the add-icon if present.
    [Arguments]    ${address}
    Click Element    ${ADD_PARTICIPANT_BUTTON}
    Wait Until Page Contains Element    ${ADDRESS_SEARCH_INPUT}    timeout=15s
    Input Text    ${ADDRESS_SEARCH_INPUT}    ${address}
    Sleep    2s
    Capture Page Screenshot
    ${row}=    Set Variable    xpath=//*[contains(@content-desc,'account_result_row_${address}') or contains(@name,'account_result_row_${address}')]
    ${icon}=    Run Keyword And Return Status    Element Should Be Visible    ${ADDRESS_SEARCH_ADD_ICON}
    IF    ${icon}
        Click Element    ${ADDRESS_SEARCH_ADD_ICON}
    ELSE
        Wait Until Page Contains Element    ${row}    timeout=10s
        Click Element    ${row}
    END
    Sleep    2s
    Wait Until Page Contains Element    ${CREATE_MULTISIG_CONTINUE_BUTTON}    timeout=15s

Proceed To Set Threshold Screen
    [Documentation]    Taps Continue on CreateMultisigScreen. Ends at SetThresholdScreen.
    Wait Until Page Contains Element    ${CREATE_MULTISIG_CONTINUE_BUTTON}    timeout=10s
    Wait Until Keyword Succeeds    3x    1s    Click Element    ${CREATE_MULTISIG_CONTINUE_BUTTON}
    Wait Until Page Contains Element    ${SET_THRESHOLD_CONTINUE_BUTTON}    timeout=15s

Proceed To Before You Create Sheet
    [Documentation]    Taps Continue on SetThresholdScreen. Ends at BeforeYouCreate sheet.
    Click Element    ${SET_THRESHOLD_CONTINUE_BUTTON}
    Wait Until Page Contains Element    ${BEFORE_CREATE_PROCEED_BUTTON}    timeout=15s

Proceed To Name Screen
    [Documentation]    Taps Proceed on BeforeYouCreate sheet. Ends at NameMultisigScreen.
    Click Element    ${BEFORE_CREATE_PROCEED_BUTTON}
    Wait Until Page Contains Element    ${NAME_ACCOUNT_FINISH_BUTTON}    timeout=15s

Complete Creation With Default Name
    [Documentation]    Taps Finish without entering a name. Returns to Home.
    Click Element    ${NAME_ACCOUNT_FINISH_BUTTON}
    Dismiss PIN Prompt If Present
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s
    Capture Page Screenshot

Navigate Back To Home
    [Documentation]    Teardown — return to Home if not already there (back presses + relaunch
    ...                fallback). account_selection_button is the accessible Home signal.
    ${home}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=3s
    Return From Keyword If    ${home}
    Run Keyword And Ignore Error    Click Element    ${MULTISIG_BACK_BUTTON}
    Sleep    0.5s
    Run Keyword And Ignore Error    Click Element    ${MULTISIG_BACK_BUTTON}
    Sleep    0.5s
    Run Keyword And Ignore Error    Click Element    ${ACCOUNT_MENU_CLOSE_BUTTON}
    Sleep    0.5s
    ${home2}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=5s
    IF    not ${home2}
        Terminate Application    ${STAGING_BUNDLE_ID}
        Sleep    2s
        Activate Application    ${STAGING_BUNDLE_ID}
        Sleep    2s
        Dismiss PIN Prompt If Present
    END
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=20s

# ─── Group A creation test keywords ──────────────────────────────────────────
Create Shared Account 2 Of 2 Happy Path
    [Documentation]    A-01: create a 2-of-2 shared account end-to-end.
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Add Participant By Address    ${PARTICIPANT_2}
    Proceed To Set Threshold Screen
    Proceed To Before You Create Sheet
    Proceed To Name Screen
    Complete Creation With Default Name

Create Shared Account 2 Of 3 Happy Path
    [Documentation]    A-02: create a 2-of-3 shared account end-to-end.
    Navigate To Create Multisig Screen
    Add Participant By Address    ${PARTICIPANT_1}
    Add Participant By Address    ${PARTICIPANT_2}
    Add Participant By Address    ${PARTICIPANT_3}
    Proceed To Set Threshold Screen
    Proceed To Before You Create Sheet
    Proceed To Name Screen
    Complete Creation With Default Name
