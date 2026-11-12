*** Settings ***
Library     AppiumLibrary


*** Variables ***
# ── Navigation ──────────────────────────────────────────────────────────────
# The Menu tab's tappable button is resource-id=tab_menu_button (tabBarButtonTestID).
# The label 'Menu' (content-desc / TextView) is NOT the touch target - tapping it
# reports success but never navigates, which silently killed this whole suite on
# v7.1.0-rc.2. Mirrors ${ACC_MENU_TAB} in accounts.resource.
${MENU_BUTTON}                      xpath=//*[@resource-id='tab_menu_button' or @content-desc='tab_menu_button']
${MENU_CONTACTS_BUTTON}             xpath=//*[@resource-id='menu_contacts_button' or @content-desc='menu_contacts_button']
${CONTACTS_BACK_BUTTON}             xpath=//*[@resource-id='navigation_back_button' or @content-desc='navigation_back_button']

# ── Contacts list / empty state ─────────────────────────────────────────────
${CONTACTS_SEARCH_INPUT}            xpath=//*[@resource-id='contacts_search_input' or @content-desc='contacts_search_input']
${CONTACTS_ADD_BUTTON}              xpath=//*[@resource-id='contacts_add_button' or @content-desc='contacts_add_button']
${CONTACTS_EMPTY_ADD_BUTTON}        xpath=//*[@resource-id='contacts_empty_add_button' or @content-desc='contacts_empty_add_button']

# ── Add Contact screen ──────────────────────────────────────────────────────
${ADD_CONTACT_BUTTON}               xpath=//*[@resource-id='add_contact_button' or @content-desc='add_contact_button']
${CONTACT_NAME_INPUT}               xpath=//*[@resource-id='contact_name_input' or @content-desc='contact_name_input']
${CONTACT_ADDRESS_INPUT}            xpath=//*[@resource-id='contact_address_input' or @content-desc='contact_address_input']

# ── Contact row (dynamic — substitute full address at runtime) ──────────────
# accessibility_id=contact_row_<address> · accessibility_id=contact_row_qr_button_<address>

# ── View Contact screen ─────────────────────────────────────────────────────
${VIEW_CONTACT_SHARE_BUTTON}        xpath=//*[@resource-id='view_contact_share_button' or @content-desc='view_contact_share_button']
${VIEW_CONTACT_EDIT_BUTTON}         xpath=//*[@resource-id='view_contact_edit_button' or @content-desc='view_contact_edit_button']
# DRIFT, device-caught 2026-11-12: `view_contact_qr_button` is NOT in the app. The multichain
# rewrite made the row per chain family, so the id composes as `view_contact_qr_${family}` with
# CHAIN_FAMILIES = ['algorand', 'evm'] (ViewContactScreen.tsx). Pinned to algorand rather than
# "whichever row renders first": this screen can list an EVM address too, and a QR for the wrong
# chain is the kind of thing a user acts on.
#
# The testid-drift gate did NOT catch this and could not: it matches composed suffixes, so the
# dead `view_contact_qr_` reads as a prefix of the live `view_contact_qr_<family>` and counts as
# explained. Silence from that gate is not proof an id exists.
${VIEW_CONTACT_QR_BUTTON}           xpath=//*[@resource-id='view_contact_qr_algorand' or @content-desc='view_contact_qr_algorand']
${VIEW_CONTACT_SCREEN}              xpath=//*[@resource-id='view_contact_screen' or @content-desc='view_contact_screen']

# ── Edit / Delete ───────────────────────────────────────────────────────────
${EDIT_CONTACT_DONE_BUTTON}         xpath=//*[@resource-id='edit_contact_done_button' or @content-desc='edit_contact_done_button']
${EDIT_CONTACT_DELETE_BUTTON}       xpath=//*[@resource-id='edit_contact_delete_button' or @content-desc='edit_contact_delete_button']
${CONTACT_DELETE_CONFIRM_BUTTON}    xpath=//*[@resource-id='contact_delete_confirm_button' or @content-desc='contact_delete_confirm_button']
${CONTACT_DELETE_CANCEL_BUTTON}     xpath=//*[@resource-id='contact_delete_cancel_button' or @content-desc='contact_delete_cancel_button']

# ── Contact QR sheet ────────────────────────────────────────────────────────
${CONTACT_QR_COPY_BUTTON}           xpath=//*[@resource-id='contact_qr_copy_button' or @content-desc='contact_qr_copy_button']
${CONTACT_QR_SHARE_BUTTON}          xpath=//*[@resource-id='contact_qr_share_button' or @content-desc='contact_qr_share_button']
