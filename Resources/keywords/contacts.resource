*** Settings ***
Library     AppiumLibrary
Resource    ../locators/contacts.resource
Resource    ../variables/common.resource


*** Keywords ***
Navigate To Contacts Screen
    [Documentation]    From the account screen: tap Menu tab → Contacts. Lands on the
    ...                contacts screen (empty state for a fresh wallet).
    # The PIN prompt appears AFTER the menu tap and swallows it, so the tap must be repeated
    # once the prompt is gone - dismissing and re-waiting alone never leaves the account screen.
    common.Tap Until Screen Changes    ${MENU_BUTTON}    ${MENU_CONTACTS_BUTTON}
    common.Tap Element Onscreen    ${MENU_CONTACTS_BUTTON}
    Safe Screenshot

Verify Contacts Empty State
    [Documentation]    Verifies the empty contacts state — the "Add Contact" button in the
    ...                empty view is visible.
    Wait Until Page Contains Element    ${CONTACTS_EMPTY_ADD_BUTTON}    timeout=15s
    Safe Screenshot

Verify Contacts List Screen
    [Documentation]    Verifies the contacts list screen via the search input (the screen
    ...                container is accessible:false).
    Wait Until Page Contains Element    ${CONTACTS_SEARCH_INPUT}    timeout=15s
    Safe Screenshot

Navigate To Add Contact Screen From Empty State
    [Documentation]    Taps the Add Contact button in the empty state view.
    Wait Until Page Contains Element    ${CONTACTS_EMPTY_ADD_BUTTON}    timeout=15s
    Click Element    ${CONTACTS_EMPTY_ADD_BUTTON}
    Wait Until Page Contains Element    ${ADD_CONTACT_BUTTON}    timeout=15s
    Safe Screenshot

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
    ${locator}=    Set Variable
    ...    xpath=//*[@resource-id='contact_row_${address}' or @content-desc='contact_row_${address}']
    Wait Until Page Contains Element    ${locator}    timeout=15s
    Click Element    ${locator}
    Wait Until Page Contains Element    ${VIEW_CONTACT_SHARE_BUTTON}    timeout=15s
    Safe Screenshot

Tap Contact QR Button In Row
    [Documentation]    Taps the QR icon on a contact row; waits for the QR sheet copy button.
    [Arguments]    ${address}
    ${locator}=    Set Variable
    ...    xpath=//*[@resource-id='contact_row_qr_button_${address}' or @content-desc='contact_row_qr_button_${address}']
    Wait Until Page Contains Element    ${locator}    timeout=15s
    Click Element    ${locator}
    Wait Until Page Contains Element    ${CONTACT_QR_COPY_BUTTON}    timeout=15s
    Safe Screenshot

Verify View Contact Screen
    [Documentation]    Verifies the View Contact screen: share, edit, QR buttons.
    Wait Until Page Contains Element    ${VIEW_CONTACT_SHARE_BUTTON}    timeout=15s
    Wait Until Page Contains Element    ${VIEW_CONTACT_EDIT_BUTTON}    timeout=10s
    Wait Until Page Contains Element    ${VIEW_CONTACT_QR_BUTTON}    timeout=10s
    Safe Screenshot

Navigate To Edit Contact Screen
    [Documentation]    Taps Edit in the View Contact header.
    Wait Until Page Contains Element    ${VIEW_CONTACT_EDIT_BUTTON}    timeout=15s
    Click Element    ${VIEW_CONTACT_EDIT_BUTTON}
    Wait Until Page Contains Element    ${EDIT_CONTACT_DONE_BUTTON}    timeout=15s
    Safe Screenshot

Save Edited Contact
    [Documentation]    Taps Done in the Edit Contact header; waits for the View Contact screen.
    Wait Until Page Contains Element    ${EDIT_CONTACT_DONE_BUTTON}    timeout=15s
    Sleep    0.5s
    Click Element    ${EDIT_CONTACT_DONE_BUTTON}
    Wait Until Page Contains Element    ${VIEW_CONTACT_SHARE_BUTTON}    timeout=15s
    Safe Screenshot

Open Delete Contact Confirmation
    [Documentation]    Taps Delete in Edit Contact to open the confirmation sheet.
    Wait Until Page Contains Element    ${EDIT_CONTACT_DELETE_BUTTON}    timeout=15s
    Click Element    ${EDIT_CONTACT_DELETE_BUTTON}
    Wait Until Page Contains Element    ${CONTACT_DELETE_CONFIRM_BUTTON}    timeout=15s
    Safe Screenshot

Cancel Delete Contact
    [Documentation]    Cancels the delete confirmation.
    Wait Until Page Contains Element    ${CONTACT_DELETE_CANCEL_BUTTON}    timeout=10s
    Click Element    ${CONTACT_DELETE_CANCEL_BUTTON}
    Wait Until Page Contains Element    ${EDIT_CONTACT_DELETE_BUTTON}    timeout=15s
    Safe Screenshot

Confirm Delete Contact
    [Documentation]    Confirms deletion.
    Wait Until Page Contains Element    ${CONTACT_DELETE_CONFIRM_BUTTON}    timeout=10s
    Click Element    ${CONTACT_DELETE_CONFIRM_BUTTON}

Verify Contact QR Sheet
    [Documentation]    Verifies the QR sheet via its copy + share buttons (getTestProps).
    Wait Until Page Contains Element    ${CONTACT_QR_COPY_BUTTON}    timeout=15s
    Wait Until Page Contains Element    ${CONTACT_QR_SHARE_BUTTON}    timeout=10s
    Safe Screenshot

Close Contact QR Sheet
    [Documentation]    Dismisses the QR bottom sheet by swiping down from the drag-handle area
    ...                (no close-button testID on the sheet).
    ${w}=    Get Window Width
    ${h}=    Get Window Height
    ${x}=    Evaluate    int(${w} * 0.5)
    ${y1}=    Evaluate    int(${h} * 0.4)
    ${y2}=    Evaluate    int(${h} * 0.9)
    Swipe    start_x=${x}    start_y=${y1}    end_x=${x}    end_y=${y2}    duration=800
    Sleep    1s

Search Contacts
    [Documentation]    Types a term into the contacts search field.
    [Arguments]    ${term}
    Wait Until Page Contains Element    ${CONTACTS_SEARCH_INPUT}    timeout=15s
    Click Element    ${CONTACTS_SEARCH_INPUT}
    Input Text    ${CONTACTS_SEARCH_INPUT}    ${term}
    Sleep    0.5s
    Safe Screenshot

Clear Contact Search
    [Documentation]    Clears the contacts search field.
    Clear Text    ${CONTACTS_SEARCH_INPUT}
    Sleep    0.5s

Ensure On Contacts List
    [Documentation]    Cheap precondition guard for this suite's narrative chain.
    ...
    ...                This is NOT a Test Teardown and must not become one. A measured teardown on
    ...                this suite cost ~20s per test and took it from 13/13 in 3 minutes to 8/13 in
    ...                7.5 — see the note at the top of Tests/ContactsTest.robot. This instead runs
    ...                only in the tests that need the list, and in the normal case it is a single
    ...                source read (~1s) that changes nothing.
    ...
    ...                Why it exists: on 2026-10-06 against RC v7.1.8-rc.3 the BrowserStack session
    ...                stalled for 466 seconds between "User Can Clear Search And See Full List" and
    ...                the next test (median inter-test gap in that same run: 8s; in the three
    ...                preceding green runs: 3-4s). The app was no longer on the contacts list when
    ...                it resumed, and because every later test assumed that state, ONE environmental
    ...                stall became SEVEN red tests. The suite reported 6/13 for a build that three
    ...                earlier runs had passed 13/13. Chained state is a deliberate, measured choice
    ...                here; having no way back to the anchor was not.
    ${ok}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${CONTACTS_SEARCH_INPUT}
    IF    ${ok}    RETURN
    Log    Contacts list anchor missing - recovering before the test body runs.    level=WARN
    Recover To Contacts List

Recover To Contacts List
    [Documentation]    Backs out of whatever screen or sheet we were left on until the Menu tab is
    ...                reachable, then re-enters Contacts. Bounded so a genuinely broken app fails
    ...                the test instead of looping.
    FOR    ${i}    IN RANGE    4
        ${home}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${MENU_BUTTON}
        IF    ${home}    BREAK
        Robust Back
        Sleep    0.5s
    END
    Wait Until Page Contains Element    ${MENU_BUTTON}    timeout=20s
    Navigate To Contacts Screen
    Wait Until Page Contains Element    ${CONTACTS_SEARCH_INPUT}    timeout=20s

Ensure On View Contact Screen
    [Documentation]    Same contract as `Ensure On Contacts List`, one level deeper in the chain:
    ...                a no-op source read when the View Contact screen is already up, otherwise it
    ...                rebuilds that state from the list. Recovery is keyed on the contact ADDRESS,
    ...                which is stable for the whole suite - the NAME changes partway through
    ...                ("User Can Edit A Contact Name And Save"), so a name-keyed recovery would
    ...                silently stop working after that test.
    ${ok}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${VIEW_CONTACT_SHARE_BUTTON}
    IF    ${ok}    RETURN
    Log    View Contact anchor missing - recovering before the test body runs.    level=WARN
    Ensure On Contacts List
    Tap Contact Row    ${TEST_CONTACT_ADDRESS}

Ensure On Edit Contact Screen
    [Documentation]    Deepest link of the chain - see `Ensure On Contacts List` for why these
    ...                guards exist and why they are not a Test Teardown.
    ${ok}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${EDIT_CONTACT_DELETE_BUTTON}
    IF    ${ok}    RETURN
    Log    Edit Contact anchor missing - recovering before the test body runs.    level=WARN
    Ensure On View Contact Screen
    Navigate To Edit Contact Screen
