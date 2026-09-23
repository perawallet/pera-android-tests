*** Settings ***
Documentation       Contacts section test suite — full lifecycle coverage (Android).
...                 Suite Setup opens the app once, creates a fresh wallet, dismisses the PIN
...                 prompt, and navigates to the Contacts screen (empty state). Tests run in
...                 order and share state: early tests verify the empty state, a contact is
...                 added mid-suite, later tests operate on it, and the final test deletes it.
...
...                 DO NOT ADD A TEST TEARDOWN. The absence is deliberate, not an oversight. The
...                 cases form a narrative chain and each one starts where the last ended — "Open
...                 View Contact Screen By Tapping A Row" leaves the view screen up, and the next
...                 case opens the QR sheet FROM it. A teardown that returns to the contacts list
...                 breaks that handover.
...
...                 Measured, not assumed: adding a return-to-anchor teardown took this suite from
...                 13/13 in 3 minutes to 8/13 in 7.5 minutes (14s -> 34s per test), failing exactly
...                 the cases that depend on the previous screen — QR-from-view, edit, cancel-delete
...                 and delete. Reverted 2026-09-23.
...
...                 The cascade risk that teardowns exist to prevent is real elsewhere (see the swap
...                 suite's WebView overlay), but it does not apply to a suite whose chain is its
...                 design. If a case here needs isolation, give THAT case its own setup rather than
...                 imposing a teardown on all thirteen.

Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/contacts.resource

Suite Setup         Contacts Suite Setup
Suite Teardown      Close App


*** Variables ***
${TEST_CONTACT_NAME}            AutoTestContact
${TEST_CONTACT_NAME_EDITED}     AutoTestEdited
${TEST_CONTACT_ADDRESS}         CBLWUBRWCWNKZ2Y2Q5HFKN7XISNBVAN47422MZOKH5OGCZ3H5JYLTDPLOA


*** Test Cases ***
User Should See Empty State When No Contacts Exist
    [Tags]    Contacts    EmptyState    p2    severity:minor    reliability:stable
    Verify Contacts Empty State

User Can Navigate To Add Contact Screen From Empty State
    [Tags]    Contacts    AddContact    p2    severity:minor    reliability:stable
    Navigate To Add Contact Screen From Empty State
    Wait Until Page Contains Element    ${CONTACT_NAME_INPUT}    timeout=15s
    Wait Until Page Contains Element    ${CONTACT_ADDRESS_INPUT}    timeout=10s
    Click Element    ${CONTACTS_BACK_BUTTON}
    Verify Contacts Empty State

User Can Add A New Contact
    [Tags]    Contacts    AddContact    p1    severity:major    reliability:stable
    Navigate To Add Contact Screen From Empty State
    Fill Contact Form    ${TEST_CONTACT_NAME}    ${TEST_CONTACT_ADDRESS}
    Save Contact
    Wait Until Page Contains Element    ${CONTACTS_SEARCH_INPUT}    timeout=20s
    Safe Screenshot

User Should See The Contact In The Contacts List
    [Tags]    Contacts    ContactList    p2    severity:minor    reliability:stable
    Wait Until Page Contains Element    accessibility_id=contact_row_${TEST_CONTACT_ADDRESS}    timeout=15s
    Safe Screenshot

User Can Search For A Contact
    [Tags]    Contacts    Search    p1    severity:major    reliability:stable
    Search Contacts    ${TEST_CONTACT_NAME}
    Wait Until Page Contains Element    accessibility_id=contact_row_${TEST_CONTACT_ADDRESS}    timeout=15s
    Safe Screenshot

User Can Clear Search And See Full List
    [Tags]    Contacts    Search    p2    severity:minor    reliability:stable
    Clear Contact Search
    Wait Until Page Contains Element    accessibility_id=contact_row_${TEST_CONTACT_ADDRESS}    timeout=15s
    Safe Screenshot

User Can Open View Contact Screen By Tapping A Row
    [Tags]    Contacts    ViewContact    p2    severity:blocker    reliability:stable
    Tap Contact Row    ${TEST_CONTACT_ADDRESS}
    Verify View Contact Screen

User Can Open QR Sheet From View Contact Screen
    [Tags]    Contacts    QR    p2    severity:minor    reliability:stable
    Wait Until Page Contains Element    ${VIEW_CONTACT_QR_BUTTON}    timeout=10s
    Click Element    ${VIEW_CONTACT_QR_BUTTON}
    Verify Contact QR Sheet
    Close Contact QR Sheet
    Wait Until Page Contains Element    ${VIEW_CONTACT_SHARE_BUTTON}    timeout=15s

User Can Open QR Sheet From The Contacts List Row
    [Tags]    Contacts    QR    p2    severity:minor    reliability:stable
    Click Element    ${CONTACTS_BACK_BUTTON}
    Verify Contacts List Screen
    Tap Contact QR Button In Row    ${TEST_CONTACT_ADDRESS}
    Verify Contact QR Sheet
    Close Contact QR Sheet
    Verify Contacts List Screen

User Can Navigate To Edit Contact Screen
    [Tags]    Contacts    EditContact    p2    severity:minor    reliability:stable
    Tap Contact Row    ${TEST_CONTACT_ADDRESS}
    Navigate To Edit Contact Screen
    Wait Until Page Contains Element    ${EDIT_CONTACT_DELETE_BUTTON}    timeout=10s
    Safe Screenshot

User Can Edit A Contact Name And Save
    [Tags]    Contacts    EditContact    p1    severity:major    reliability:stable
    Wait Until Page Contains Element    ${CONTACT_NAME_INPUT}    timeout=10s
    Clear Text    ${CONTACT_NAME_INPUT}
    Input Text    ${CONTACT_NAME_INPUT}    ${TEST_CONTACT_NAME_EDITED}
    Save Edited Contact
    Safe Screenshot

User Can Cancel Contact Deletion
    [Tags]    Contacts    DeleteContact    p1    severity:major    reliability:stable
    Navigate To Edit Contact Screen
    Open Delete Contact Confirmation
    Cancel Delete Contact

User Can Delete A Contact
    [Tags]    Contacts    DeleteContact    p1    severity:major    reliability:stable
    Open Delete Contact Confirmation
    Confirm Delete Contact
    Verify Contacts Empty State
    Safe Screenshot


*** Keywords ***
Contacts Suite Setup
    [Documentation]    Open app once, create a fresh wallet (Open Application For Tests now
    ...                dismisses the PIN prompt + lands on Home), then navigate to the Contacts
    ...                screen (empty state). Runs once before all tests.
    ...                reset=True: the first case asserts the EMPTY state, and contacts written by
    ...                an earlier run survive on a local device, so the suite is not idempotent
    ...                without a wipe.
    Open Application For Tests    reset=${True}
    Navigate To Contacts Screen
