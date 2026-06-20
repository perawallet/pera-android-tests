*** Settings ***
Library    AppiumLibrary

*** Variables ***
# ── Navigation ──────────────────────────────────────────────────────────────
${MENU_BUTTON}                            xpath=//android.widget.TextView[@text='Menu']
${MENU_CONTACTS_BUTTON}                   accessibility_id=menu_contacts_button
${CONTACTS_BACK_BUTTON}                   accessibility_id=navigation_back_button

# ── PIN security prompt (appears ~3s after account creation) ─────────────────
${PIN_DONT_ASK_BUTTON}                    accessibility_id=pin_security_prompt_dont_ask_button

# ── Contacts list / empty state ─────────────────────────────────────────────
${CONTACTS_SEARCH_INPUT}                  accessibility_id=contacts_search_input
${CONTACTS_ADD_BUTTON}                    accessibility_id=contacts_add_button
${CONTACTS_EMPTY_ADD_BUTTON}             accessibility_id=contacts_empty_add_button

# ── Add Contact screen ──────────────────────────────────────────────────────
${ADD_CONTACT_BUTTON}                     accessibility_id=add_contact_button
${CONTACT_NAME_INPUT}                     accessibility_id=contact_name_input
${CONTACT_ADDRESS_INPUT}                  accessibility_id=contact_address_input

# ── Contact row (dynamic — substitute full address at runtime) ──────────────
# accessibility_id=contact_row_<address> · accessibility_id=contact_row_qr_button_<address>

# ── View Contact screen ─────────────────────────────────────────────────────
${VIEW_CONTACT_SHARE_BUTTON}              accessibility_id=view_contact_share_button
${VIEW_CONTACT_EDIT_BUTTON}               accessibility_id=view_contact_edit_button
${VIEW_CONTACT_QR_BUTTON}                 accessibility_id=view_contact_qr_button

# ── Edit / Delete ───────────────────────────────────────────────────────────
${EDIT_CONTACT_DONE_BUTTON}               accessibility_id=edit_contact_done_button
${EDIT_CONTACT_DELETE_BUTTON}             accessibility_id=edit_contact_delete_button
${CONTACT_DELETE_CONFIRM_BUTTON}          accessibility_id=contact_delete_confirm_button
${CONTACT_DELETE_CANCEL_BUTTON}           accessibility_id=contact_delete_cancel_button

# ── Contact QR sheet ────────────────────────────────────────────────────────
${CONTACT_QR_COPY_BUTTON}                 accessibility_id=contact_qr_copy_button
${CONTACT_QR_SHARE_BUTTON}                accessibility_id=contact_qr_share_button
