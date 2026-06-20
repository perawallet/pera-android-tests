*** Settings ***
Library       AppiumLibrary
Resource      ../locators/contacts.resource
Resource      ../variables/common.resource

*** Keywords ***
Dismiss PIN Prompt If Present
    [Documentation]    Dismisses the PIN security prompt (appears ~3s after the account
    ...                screen). Waits for the button (the prompt container is accessible:false
    ...                so invisible to the Android accessibility tree); taps "Don't ask again".
    ${shown}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${PIN_DONT_ASK_BUTTON}    timeout=20s
    IF    ${shown}
        Click Element    ${PIN_DONT_ASK_BUTTON}
        Sleep    1s
    END

Navigate To Contacts Screen
    [Documentation]    From the account screen: tap Menu tab → Contacts. Lands on the
    ...                contacts screen (empty state for a fresh wallet).
    Wait Until Page Contains Element    ${MENU_BUTTON}    timeout=30s
    Click Element    ${MENU_BUTTON}
    Wait Until Page Contains Element    ${MENU_CONTACTS_BUTTON}    timeout=30s
    Click Element    ${MENU_CONTACTS_BUTTON}
    Capture Page Screenshot

Verify Contacts Empty State
    [Documentation]    Verifies the empty contacts state — the "Add Contact" button in the
    ...                empty view is visible.
    Wait Until Page Contains Element    ${CONTACTS_EMPTY_ADD_BUTTON}    timeout=15s
    Capture Page Screenshot

Verify Contacts List Screen
    [Documentation]    Verifies the contacts list screen via the search input (the screen
    ...                container is accessible:false).
    Wait Until Page Contains Element    ${CONTACTS_SEARCH_INPUT}    timeout=15s
    Capture Page Screenshot

Navigate To Add Contact Screen From Empty State
    [Documentation]    Taps the Add Contact button in the empty state view.
    Wait Until Page Contains Element    ${CONTACTS_EMPTY_ADD_BUTTON}    timeout=15s
    Click Element    ${CONTACTS_EMPTY_ADD_BUTTON}
    Wait Until Page Contains Element    ${ADD_CONTACT_BUTTON}    timeout=15s
    Capture Page Screenshot

Fill Contact Form
    [Documentation]    Fills the contact name and address fields.
    [Arguments]    ${name}    ${address}
    Wait Until Page Contains Element    ${CONTACT_NAME_INPUT}    timeout=15s
    Clear Text    ${CONTACT_NAME_INPUT}
    Input Text    ${CONTACT_NAME_INPUT}    ${name}
    Clear Text    ${CONTACT_ADDRESS_INPUT}
    Input Text    ${CONTACT_ADDRESS_INPUT}    ${address}

Save Contact
    [Documentation]    Taps the Save/Add Contact button.
    Click Element    ${ADD_CONTACT_BUTTON}

Tap Contact Row
    [Documentation]    Taps a contact row by full address; waits for the View Contact screen
    ...                (share button, accessible:true).
    [Arguments]    ${address}
    ${locator}=    Set Variable    accessibility_id=contact_row_${address}
    Wait Until Page Contains Element    ${locator}    timeout=15s
    Click Element    ${locator}
    Wait Until Page Contains Element    ${VIEW_CONTACT_SHARE_BUTTON}    timeout=15s
    Capture Page Screenshot

Tap Contact QR Button In Row
    [Documentation]    Taps the QR icon on a contact row; waits for the QR sheet copy button.
    [Arguments]    ${address}
    ${locator}=    Set Variable    accessibility_id=contact_row_qr_button_${address}
    Wait Until Page Contains Element    ${locator}    timeout=15s
    Click Element    ${locator}
    Wait Until Page Contains Element    ${CONTACT_QR_COPY_BUTTON}    timeout=15s
    Capture Page Screenshot

Verify View Contact Screen
    [Documentation]    Verifies the View Contact screen: share, edit, QR buttons.
    Wait Until Page Contains Element    ${VIEW_CONTACT_SHARE_BUTTON}    timeout=15s
    Wait Until Page Contains Element    ${VIEW_CONTACT_EDIT_BUTTON}    timeout=10s
    Wait Until Page Contains Element    ${VIEW_CONTACT_QR_BUTTON}    timeout=10s
    Capture Page Screenshot

Navigate To Edit Contact Screen
    [Documentation]    Taps Edit in the View Contact header.
    Wait Until Page Contains Element    ${VIEW_CONTACT_EDIT_BUTTON}    timeout=15s
    Click Element    ${VIEW_CONTACT_EDIT_BUTTON}
    Wait Until Page Contains Element    ${EDIT_CONTACT_DONE_BUTTON}    timeout=15s
    Capture Page Screenshot

Save Edited Contact
    [Documentation]    Taps Done in the Edit Contact header; waits for the View Contact screen.
    Wait Until Page Contains Element    ${EDIT_CONTACT_DONE_BUTTON}    timeout=15s
    Sleep    0.5s
    Click Element    ${EDIT_CONTACT_DONE_BUTTON}
    Wait Until Page Contains Element    ${VIEW_CONTACT_SHARE_BUTTON}    timeout=15s
    Capture Page Screenshot

Open Delete Contact Confirmation
    [Documentation]    Taps Delete in Edit Contact to open the confirmation sheet.
    Wait Until Page Contains Element    ${EDIT_CONTACT_DELETE_BUTTON}    timeout=15s
    Click Element    ${EDIT_CONTACT_DELETE_BUTTON}
    Wait Until Page Contains Element    ${CONTACT_DELETE_CONFIRM_BUTTON}    timeout=15s
    Capture Page Screenshot

Cancel Delete Contact
    [Documentation]    Cancels the delete confirmation.
    Wait Until Page Contains Element    ${CONTACT_DELETE_CANCEL_BUTTON}    timeout=10s
    Click Element    ${CONTACT_DELETE_CANCEL_BUTTON}
    Wait Until Page Contains Element    ${EDIT_CONTACT_DELETE_BUTTON}    timeout=15s
    Capture Page Screenshot

Confirm Delete Contact
    [Documentation]    Confirms deletion.
    Wait Until Page Contains Element    ${CONTACT_DELETE_CONFIRM_BUTTON}    timeout=10s
    Click Element    ${CONTACT_DELETE_CONFIRM_BUTTON}

Verify Contact QR Sheet
    [Documentation]    Verifies the QR sheet via its copy + share buttons (getTestProps).
    Wait Until Page Contains Element    ${CONTACT_QR_COPY_BUTTON}    timeout=15s
    Wait Until Page Contains Element    ${CONTACT_QR_SHARE_BUTTON}    timeout=10s
    Capture Page Screenshot

Close Contact QR Sheet
    [Documentation]    Dismisses the QR bottom sheet by swiping down from the drag-handle area
    ...                (no close-button testID on the sheet).
    ${w}=    Get Window Width
    ${h}=    Get Window Height
    ${x}=    Evaluate    int(${w} * 0.5)
    ${y1}=   Evaluate    int(${h} * 0.4)
    ${y2}=   Evaluate    int(${h} * 0.9)
    Swipe    start_x=${x}    start_y=${y1}    end_x=${x}    end_y=${y2}    duration=800
    Sleep    1s

Search Contacts
    [Documentation]    Types a term into the contacts search field.
    [Arguments]    ${term}
    Wait Until Page Contains Element    ${CONTACTS_SEARCH_INPUT}    timeout=15s
    Click Element    ${CONTACTS_SEARCH_INPUT}
    Input Text    ${CONTACTS_SEARCH_INPUT}    ${term}
    Sleep    0.5s
    Capture Page Screenshot

Clear Contact Search
    [Documentation]    Clears the contacts search field.
    Clear Text    ${CONTACTS_SEARCH_INPUT}
    Sleep    0.5s
