*** Settings ***
Documentation       Locators for the Accounts feature (account detail, account switcher, add-account,
...                 account-options sheet, receive, Menu tab). testIDs verified against the app
...                 (apps/mobile/src/modules/accounts + modules/menu). Account CRUD is mostly gorhom
...                 bottom-sheet content over Home — dismiss via backdrop/close, not the back key.

Library             AppiumLibrary


*** Variables ***
# --- Account detail (Home) ---
# NOTE: account_screen is a RAW testID on the screen container -> Android exposes it as resource-id
# only (accessibilityLabel-override family), NOT accessibility_id. So we anchor "on Home" on
# account_selection_button + the button-panel actions (which DO expose as accessibility_id, proven by
# the send/receive suite), not on account_screen.
# account_selection_button exposes as a bare resource-id with an EMPTY content-desc on the
# redesigned Home, so accessibility_id is blind to it - proven on device 2026-11-06: in one run
# the session setup found Home through this dual xpath while the swap suite's accessibility_id
# form timed out twice on the same screen.
${ACC_SELECTION_BUTTON}             xpath=//*[@resource-id='account_selection_button' or @content-desc='account_selection_button']
${ACC_HOME_TAB}                     xpath=//*[@resource-id='Home' or @content-desc='Home']
${ACC_BUTTON_PANEL}                 xpath=//*[@resource-id='button_panel' or @content-desc='button_panel']
${ACC_SEND_BUTTON}                  xpath=//*[@resource-id='send_button' or @content-desc='send_button']
${ACC_RECEIVE_BUTTON}               xpath=//*[@resource-id='receive_button' or @content-desc='receive_button']
# Receive now opens on a chain picker whenever needsChainSelection holds
# (options.length > 1 || any option not enabled) - true for a Universal wallet that
# merely lists an EVM chain. Pinned to Algorand by chain id, never the first row.
${ACC_RECEIVE_CHAIN_ALGORAND}       xpath=//*[@resource-id='receive_chain_row_algorand' or @content-desc='receive_chain_row_algorand']
# more_button is an icon button: latest main exposes it as resource-id with an EMPTY content-desc
# (device-verified 2026-10-29 on the main staging build), so accessibility_id is blind. Match on
# resource-id, keeping content-desc as a fallback for builds that still label it.
${ACC_MORE_BUTTON}                  xpath=//*[@resource-id='more_button' or @content-desc='more_button']

# --- Account switcher / list (bottom sheet) ---
# add/search/close all match on resource-id OR content-desc. add-account was an accessibility_id
# until 2026-11-06: the same testID is dual-xpath in onboarding.resource, and because Robot
# resolves a colliding variable from the FIRST imported resource file, which form a suite got
# depended on its import order. Matching both attributes makes the form irrelevant.
${ACC_MENU_ADD_BUTTON}              xpath=//*[@resource-id='account_menu_add_account_button' or @content-desc='account_menu_add_account_button']
# The drawer renamed the search trigger; keep the old id too so this works either way.
${ACC_MENU_SEARCH_BUTTON}           xpath=//*[@resource-id='account_drawer_search_button' or @content-desc='account_drawer_search_button' or @resource-id='account_menu_search_button' or @content-desc='account_menu_search_button']
${ACC_MENU_CLOSE_BUTTON}            xpath=//*[@resource-id='account_menu_close_button' or @content-desc='account_menu_close_button']
# The drawer container + panel. WARNING: these are NOT reliable open/closed markers. The switcher
# is a 92%-width EDGE drawer (app PWDrawer); when it closes the panel stays MOUNTED, so
# pw_drawer_content / pw_drawer_panel (and account_menu_add_account_button) linger in the tree
# either way. Keying "closed" on them reports a clean dismissal as a failure.
${ACC_DRAWER_CONTENT}               xpath=//*[@resource-id='pw_drawer_content' or @content-desc='pw_drawer_content']
${ACC_DRAWER_PANEL}                 xpath=//*[@resource-id='pw_drawer_panel' or @content-desc='pw_drawer_panel']
# The ONLY honest open/closed marker, and the dismiss affordance. The drawer has no close control
# and a pointerEvents=none scrim, so it is dismissed by TAPPING pw_drawer_gesture_surface — the 87px
# sliver right of the panel, which carries a Gesture.Tap -> onClose while open (app PWDrawerGesture-
# Surface, hasTapToClose=isOpen). The sliver renders ONLY while the drawer is open and leaves on
# close. Open = tap the selector until it appears; closed = it is gone. Device-proven present on open
# (swap.resource rc.3 probe), and the app's own green e2e suite dismisses with it (app.resource:41).
${ACC_DRAWER_SLIVER}                xpath=//*[@resource-id='pw_drawer_gesture_surface' or @content-desc='pw_drawer_gesture_surface']
# v7.2.0 analytics-consent sheet ("Help improve Pera") — renders a few seconds after Home with a
# full-screen scrim that eats the selector tap, so the drawer never opens. Declined (never allowed)
# at the drawer interaction point. Device-confirmed id 2026-11-10 (bs://c433df55).
${ACC_CONSENT_DECLINE_BUTTON}       xpath=//*[@resource-id='analytics_consent_prompt_decline_button' or @content-desc='analytics_consent_prompt_decline_button']
# --- Add-account options screen ---
# The first slot on Add Account is one of two entries, never both: a wallet that already has an HD
# wallet is offered 'add account', one that does not is offered 'create universal wallet'
# (useAddAccountScreen: hasHDWallet && ... / !hasHDWallet && ...). Callers that just want a second
# account must accept whichever is showing.
${ACC_ADD_ADD_BUTTON}               xpath=//*[@resource-id='add_account_add_button' or @content-desc='add_account_add_button']
${ACC_ADD_CREATE_WALLET_BUTTON}     xpath=//*[@resource-id='add_account_create_universal_wallet_button' or @content-desc='add_account_create_universal_wallet_button']
# add_account_add_button stopped creating the account: it pushes an AddAccountOptions step whose
# first row builds it. add_account_create_universal_wallet_button still creates directly, so only
# the add_account_add_button branch needs this.
${ACC_ADD_OPTIONS_BUTTON}           xpath=//*[@resource-id='add_account_options_multichain_button' or @content-desc='add_account_options_multichain_button']
${ACC_ADD_IMPORT_BUTTON}            xpath=//*[@resource-id='add_account_import_button' or @content-desc='add_account_import_button']
${ACC_ADD_WATCH_BUTTON}             xpath=//*[@resource-id='add_account_watch_button' or @content-desc='add_account_watch_button']
${ACC_ADD_SEE_OTHER_BUTTON}         xpath=//*[@resource-id='add_account_see_other_options_button' or @content-desc='add_account_see_other_options_button']
# close is an icon button -> resource-id only on Android
${ACC_ADD_CLOSE_BUTTON}             xpath=//*[@resource-id='add_account_close_button' or @content-desc='add_account_close_button']
# --- Account-options sheet (more_button) ---
${ACC_TYPE_INFO_BUTTON}             xpath=//*[@resource-id='account-type-info-button' or @content-desc='account-type-info-button']
# Option rows have NO testID (app blocker) -> tapped by exact label text (en). See needs-accounts-testids.
${ACC_OPT_REMOVE_LABEL}             xpath=//*[@text='Remove Account' or @content-desc='Remove Account']
${ACC_OPT_RENAME_LABEL}             xpath=//*[@text='Rename Account' or @content-desc='Rename Account']
${ACC_OPT_COPY_LABEL}               xpath=//*[@text='Copy Address' or @content-desc='Copy Address']
# Remove-account CONFIRMATION button (this one DOES ship a testID)
${ACC_REMOVE_CONFIRM_BUTTON}        xpath=//*[@resource-id='remove_account_confirm_button' or @content-desc='remove_account_confirm_button']
# --- Account-options ROWS (PERA-4686 testIDs on the touchables → accessibility_id on Android) ---
${ACC_OPT_REMOVE}                   xpath=//*[@resource-id='account_option_remove-account' or @content-desc='account_option_remove-account']
${ACC_OPT_RENAME}                   xpath=//*[@resource-id='account_option_rename-account' or @content-desc='account_option_rename-account']
${ACC_OPT_VIEW_PASSPHRASE}          xpath=//*[@resource-id='account_option_view-passphrase' or @content-desc='account_option_view-passphrase']
${ACC_OPT_COPY_ADDRESS}             xpath=//*[@resource-id='account_option_copy-address' or @content-desc='account_option_copy-address']
# The #2175 redesign dropped the generic copy-address option (copy is now per-network:
# account_network_<chain>_copy). The always-present sheet-open anchor is the header title
# (device-verified 2026-10-29 against the main staging build; matches the app's own
# account-options-networks integration spec).
${ACC_OPT_HEADER}                   xpath=//*[@resource-id='account_options_header' or @content-desc='account_options_header']
# --- Rename sheet (PERA-4686) ---
# Android exposes these RN testIDs as resource-id with EMPTY content-desc on the redesigned build,
# so accessibility_id is blind (device-proven: ACC-R2/R3 failed waiting on them). Dual-xpath matches
# the id whether it lands on resource-id or content-desc.
${ACC_RENAME_INPUT}                 xpath=//*[@resource-id='rename_account_input' or @content-desc='rename_account_input']
${ACC_RENAME_SAVE}                  xpath=//*[@resource-id='rename_account_save_button' or @content-desc='rename_account_save_button']
# --- View-passphrase flow (existing app testIDs; resource-id on Android) ---
${ACC_PASSPHRASE_ACK_SHEET}         xpath=//*[@resource-id='passphrase_acknowledge_bottom_sheet' or @content-desc='passphrase_acknowledge_bottom_sheet']
${ACC_PASSPHRASE_ACK_REVEAL}        xpath=//*[@resource-id='passphrase_acknowledge_bottom_sheet_reveal' or @content-desc='passphrase_acknowledge_bottom_sheet_reveal']
${ACC_PASSPHRASE_ACK_CANCEL}        xpath=//*[@resource-id='passphrase_acknowledge_bottom_sheet_cancel' or @content-desc='passphrase_acknowledge_bottom_sheet_cancel']
${ACC_PASSPHRASE_ACK_ROW0}          xpath=//*[@resource-id='passphrase_acknowledge_bottom_sheet_row_0' or @content-desc='passphrase_acknowledge_bottom_sheet_row_0']
${ACC_PASSPHRASE_ACK_ROW1}          xpath=//*[@resource-id='passphrase_acknowledge_bottom_sheet_row_1' or @content-desc='passphrase_acknowledge_bottom_sheet_row_1']
${ACC_PASSPHRASE_ACK_ROW2}          xpath=//*[@resource-id='passphrase_acknowledge_bottom_sheet_row_2' or @content-desc='passphrase_acknowledge_bottom_sheet_row_2']
${ACC_PASSPHRASE_ACK_ROW3}          xpath=//*[@resource-id='passphrase_acknowledge_bottom_sheet_row_3' or @content-desc='passphrase_acknowledge_bottom_sheet_row_3']
${ACC_PASSPHRASE_GRID}              xpath=//*[@resource-id='view_passphrase_bottom_sheet_grid' or @content-desc='view_passphrase_bottom_sheet_grid']
${ACC_PASSPHRASE_SHEET}             xpath=//*[@resource-id='view_passphrase_bottom_sheet' or @content-desc='view_passphrase_bottom_sheet']
# The rekey target sheet (standard / ledger / quantum). Named here because the shared Home check
# has to know about it: left open, it covers the account-options rows the next case waits for.
${ACC_REKEY_TARGET_SHEET}           xpath=//*[@resource-id='rekey_option_standard_title' or @content-desc='rekey_option_standard_title' or @resource-id='rekey_option_standard' or @content-desc='rekey_option_standard']
${ACC_RENAME_NEW_NAME}              E2E Renamed
# Optional backup-warning "Continue" step before the confirm (fresh un-backed-up wallet)
${ACC_REMOVE_CONTINUE_LABEL}        xpath=//*[@text='Yes, continue' or @content-desc='Yes, continue']
${ACC_REMOVE_CANCEL_LABEL}          xpath=//*[@text='No, keep account' or @content-desc='No, keep account' or @text='Cancel' or @content-desc='Cancel']
# --- Phase-2 (PERA-4686) NEW testIDs: switcher-row select + remove-execute confirmations ---
${ACC_SWITCHER_ROW_ANY}             xpath=//*[starts-with(@resource-id,'account_switcher_row_') or starts-with(@content-desc,'account_switcher_row_')]
${ACC_REMOVE_CANCEL_BUTTON}         xpath=//*[@resource-id='remove_account_cancel_button' or @content-desc='remove_account_cancel_button']
${ACC_REMOVE_BACKUP_CONTINUE}       xpath=//*[@resource-id='remove_account_backup_continue_button' or @content-desc='remove_account_backup_continue_button']
${ACC_REMOVE_BACKUP_CANCEL}         xpath=//*[@resource-id='remove_account_backup_cancel_button' or @content-desc='remove_account_backup_cancel_button']

# --- Receive QR (shared with send/receive) ---
# The receive QR view is a PUSHED screen. Its marker is what tells Home apart from Home with this
# screen stacked on it: Android keeps the screen underneath in the page source, so more_button is
# present either way.
${ACC_RECEIVE_QR_CODE}              xpath=//*[@resource-id='receive_qr_code' or @content-desc='receive_qr_code']
${ACC_RECEIVE_COPY_ADDRESS}         xpath=//*[@resource-id='receive_copy_address_button' or @content-desc='receive_copy_address_button']
${ACC_RECEIVE_SHARE_ADDRESS}        xpath=//*[@resource-id='receive_share_address_button' or @content-desc='receive_share_address_button']

# --- Menu tab ---
# The Menu tab is the one tab with an explicit tabBarButtonTestID='tab_menu_button' -> on Android the
# real tappable button is resource-id=tab_menu_button. Tapping content-desc='Menu' (the label) does
# NOT switch tabs. (Home/Discover/Swap have no testID and navigate via their content-desc label.)
${ACC_MENU_TAB}                     xpath=//*[@resource-id='tab_menu_button' or @content-desc='tab_menu_button']
${ACC_MENU_SCREEN}                  xpath=//*[@resource-id='menu_screen' or @content-desc='menu_screen']
${ACC_MENU_SETTINGS_BUTTON}         xpath=//*[@resource-id='menu_settings_button' or @content-desc='menu_settings_button']
${ACC_MENU_STAKING_BUTTON}          xpath=//*[@resource-id='menu_staking_button' or @content-desc='menu_staking_button']
${ACC_MENU_CONTACTS_BUTTON}         xpath=//*[@resource-id='menu_contacts_button' or @content-desc='menu_contacts_button']
${ACC_SETTINGS_SECURITY_ITEM}       xpath=//*[@resource-id='settings_item_security' or @content-desc='settings_item_security']

# --- Bottom-sheet dismissal ---
${ACC_BOTTOM_SHEET_BACKDROP}        xpath=//*[@content-desc='Bottom sheet backdrop']

# --- App package (relaunch teardown recovery) ---
${ACC_APP_PACKAGE}                  %{APP_PACKAGE=com.algorand.perarn.staging}
