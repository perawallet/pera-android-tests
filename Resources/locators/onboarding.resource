*** Settings ***
Library     AppiumLibrary


*** Variables ***
# Onboarding welcome screen
${CREATE_WALLET_BUTTON}                     accessibility_id=onboarding_create_wallet_button
${IMPORT_WALLET_BUTTON}                     accessibility_id=onboarding_import_account_button

# Terms & Conditions acceptance gate (PERA-4468) — bottom sheet shown after tapping
# Create/Import on a fresh install (needsAcceptance defaults true; terms_version='1').
# accessibility_id, NOT a wildcard xpath: the T&C sheet renders the whole legal document, and
# an //*[...] scan over that tree does not resolve — the button is present and clickable but
# never found, so the gate silently stayed up and every fresh-install suite failed after it.
${TERMS_AGREE_BUTTON}                       accessibility_id=terms_agree_button

# Account naming
${ACCOUNT_NAME_INPUT}                       accessibility_id=name_account_name_input
${ACCOUNT_NAME_FINISH_BUTTON}               accessibility_id=name_account_finish_button
${TEST_ACCOUNT_NAME}                        Ashish

# Wallet creation confirmation
${CONFETTI_ANIMATION}                       accessibility_id=confetti_animation

# Account home / menu
${ADD_ACCOUNT_BUTTON}                       accessibility_id=account_menu_add_account_button
${ACCOUNT_SCREEN}                           accessibility_id=account_screen
${ACCOUNT_SELECTION_BUTTON}                 accessibility_id=account_selection_button

# PIN security prompt (appears ~3s after wallet creation, covers Home)
${STAGING_BUNDLE_ID}                        %{APP_PACKAGE=com.algorand.perarn.staging}
${PIN_DONT_ASK_BUTTON}                      accessibility_id=pin_security_prompt_dont_ask_button
# Promo "banners carousel" modal — a remote-config announcement that pops full-screen over Home
# after the first wallet creation (v7.0.2+). Covers account_selection_button, so the Home wait times
# out unless it is closed. Dismiss via the X (banners_carousel_modal_close).
${BANNERS_CAROUSEL_MODAL_CLOSE}             xpath=//*[@resource-id='banners_carousel_modal_close' or @content-desc='banners_carousel_modal_close']
# v7.1.0-rc.2 adds an in-page banner strip on Home (home_banners_strip) carrying a
# prompt and/or a card, each with its own dismiss control. They sit over
# account_selection_button, so leaving them up makes the account switcher appear to
# do nothing - 25 failures in the 2026-08-20 rc.2 run traced to exactly this.
${BANNER_PROMPT_CLOSE}                      xpath=//*[@resource-id='banner_prompt_close' or @content-desc='banner_prompt_close']
${BANNER_CARD_DISMISS}                      xpath=//*[@resource-id='banner_card_dismiss' or @content-desc='banner_card_dismiss']

# Import options
${IMPORT_OPTIONS_HD_WALLET_BUTTON}          accessibility_id=import_options_hd_wallet_button
${IMPORT_OPTIONS_ALGO25_BUTTON}             accessibility_id=import_options_algo25_button
${IMPORT_INFO_RECOVER_BUTTON}               accessibility_id=import_info_recover_button

# Import-account options screen (recovery methods) — testIDs confirmed in RN source
${IMPORT_OPTION_RECOVER_WALLET}             accessibility_id=import_account_options_recover_wallet_button
${IMPORT_OPTION_RECOVER_QR}                 accessibility_id=import_account_options_recover_qr_button
${IMPORT_OPTION_PAIR_LEDGER}                accessibility_id=import_account_options_pair_ledger_button
${IMPORT_OPTION_PERA_WEB}                   accessibility_id=import_account_options_pera_web_button
${IMPORT_OPTION_ASB}                        accessibility_id=import_account_options_asb_button

# AddAccount screen (full screen reached from account menu → Add Account). Android exposes:
# add / create_multisig / import / pera_card / see_other_options, and watch after See Other Options.
# There is NO algo25 option and NO close button on Android (close via native back-key).
${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}     accessibility_id=add_account_see_other_options_button
# Foreground sentinel for the AddAccount screen: present iff the screen is actually in front,
# which distinguishes "the control went away" from "the app went away".
${ADD_ACCOUNT_CLOSE_BUTTON}                 xpath=//*[@resource-id='add_account_close_button' or @content-desc='add_account_close_button']
${ADD_ACCOUNT_WATCH_BUTTON}                 accessibility_id=add_account_watch_button
${ADD_ACCOUNT_ADD_BUTTON}                   accessibility_id=add_account_add_button
${ADD_ACCOUNT_CREATE_MULTISIG_BUTTON}       accessibility_id=add_account_create_multisig_button

# Watch-account import (add_account_watch_button → info screen → address input → submit). The address
# field is an AddressEntryField → PWInput → react-native-elements Input; its EditText resource-id
# varies, so match the single EditText on the WatchAccountScreen.
${WATCH_ADDRESS_INPUT}                      xpath=//android.widget.EditText
${WATCH_ADDRESS_SUBMIT}                     accessibility_id=watch_account_submit_button
# Intermediate info screen after tapping Watch — button has no testID, matched by label (clickable).
${CREATE_WATCH_ACCOUNT_BUTTON}              xpath=//*[(@content-desc='Create a Watch Account' or @text='Create a Watch Account') and @clickable='true']
${WATCH_ACCOUNT_ADDRESS}                    UUZB34HTTJ6GM2XB44YSL333AWASFH7K3HSAK7R2AOJ4POGUXQSZIUM5XM

# Settings → Developer → Node (developer settings is a visible item; NO version-unlock needed)
# The Menu tab's tappable button is resource-id=tab_menu_button (tabBarButtonTestID).
# The label 'Menu' (content-desc / TextView) is NOT the touch target - tapping it
# reports success but never navigates, which silently killed this whole suite on
# v7.1.0-rc.2. Mirrors ${ACC_MENU_TAB} in accounts.resource.
${ONB_MENU_TAB}                             xpath=//*[@resource-id='tab_menu_button' or @content-desc='tab_menu_button']
${ONB_MENU_SETTINGS}                        accessibility_id=menu_settings_button
${ONB_SETTINGS_DEVELOPER}                   accessibility_id=settings_item_developer_settings
${ONB_DEV_NODE_ITEM}                        accessibility_id=developer_settings_node_item
# Node rows are PER CHAIN since the chain-abstraction refactor:
#    node_settings_${chainId}_${networkId}_radio    e.g. node_settings_algorand_testnet_radio
# and the whole list is gated behind Developer Mode
# ({isDeveloperMode && <NodeSettingsChainNetworks/>} in SettingsDeveloperNodeSettingsScreen).
# There is NO mainnet radio: mainnet is the non-developer default, so restoring it means
# switching Developer Mode back OFF rather than tapping a mainnet row.
${ONB_NODE_SCREEN}                          xpath=//*[@resource-id='node_settings_screen' or @content-desc='node_settings_screen']
${ONB_NODE_DEV_MODE_SWITCH}                 xpath=//*[@resource-id='node_settings_developer_mode_switch' or @content-desc='node_settings_developer_mode_switch']
${ONB_NODE_CHAIN_NETWORKS}                  xpath=//*[@resource-id='node_settings_chain_networks' or @content-desc='node_settings_chain_networks']
${ONB_NODE_TESTNET_RADIO}                   xpath=//*[@resource-id='node_settings_algorand_testnet_radio' or @content-desc='node_settings_algorand_testnet_radio']

# Passphrase inputs (0-indexed, app auto-distributes from input 0)
${PASSPHRASE_INPUT_0}                       accessibility_id=import_account_word_input_0
${PASSPHRASE_INPUT_1}                       accessibility_id=import_account_word_input_1
${PASSPHRASE_INPUT_2}                       accessibility_id=import_account_word_input_2
${PASSPHRASE_INPUT_3}                       accessibility_id=import_account_word_input_3
${PASSPHRASE_INPUT_4}                       accessibility_id=import_account_word_input_4
${PASSPHRASE_INPUT_5}                       accessibility_id=import_account_word_input_5
${PASSPHRASE_INPUT_6}                       accessibility_id=import_account_word_input_6
${PASSPHRASE_INPUT_7}                       accessibility_id=import_account_word_input_7
${PASSPHRASE_INPUT_8}                       accessibility_id=import_account_word_input_8
${PASSPHRASE_INPUT_9}                       accessibility_id=import_account_word_input_9
${PASSPHRASE_INPUT_10}                      accessibility_id=import_account_word_input_10
${PASSPHRASE_INPUT_11}                      accessibility_id=import_account_word_input_11
${PASSPHRASE_INPUT_12}                      accessibility_id=import_account_word_input_12
${PASSPHRASE_INPUT_13}                      accessibility_id=import_account_word_input_13
${PASSPHRASE_INPUT_14}                      accessibility_id=import_account_word_input_14
${PASSPHRASE_INPUT_15}                      accessibility_id=import_account_word_input_15
${PASSPHRASE_INPUT_16}                      accessibility_id=import_account_word_input_16
${PASSPHRASE_INPUT_17}                      accessibility_id=import_account_word_input_17
${PASSPHRASE_INPUT_18}                      accessibility_id=import_account_word_input_18
${PASSPHRASE_INPUT_19}                      accessibility_id=import_account_word_input_19
${PASSPHRASE_INPUT_20}                      accessibility_id=import_account_word_input_20
${PASSPHRASE_INPUT_21}                      accessibility_id=import_account_word_input_21
${PASSPHRASE_INPUT_22}                      accessibility_id=import_account_word_input_22
${PASSPHRASE_INPUT_23}                      accessibility_id=import_account_word_input_23
${PASSPHRASE_INPUT_24}                      accessibility_id=import_account_word_input_24

${IMPORT_BUTTON}                            accessibility_id=import_account_import_button

# Rekeyed accounts
${REKEYED_ADDRESS_SCREEN}                   accessibility_id=import_rekeyed_addresses_screen
${REKEYED_ACCOUNT_ITEM}                     accessibility_id=import_rekeyed_addresses_item
${REKEYED_ACCOUNT_CHECKBOX}                 accessibility_id=import_rekeyed_addresses_item_checkbox
${REKEYED_CONTINUE_BUTTON}                  accessibility_id=import_rekeyed_addresses_continue_button
${REKEYED_SKIP_BUTTON}                      accessibility_id=import_rekeyed_addresses_skip_button
# Per-rekeyed-account checkbox (selecting it enables Continue, like the select-addresses screen).
${REKEYED_ITEM_CHECKBOX_ANY}                xpath=//*[contains(@content-desc,'import_rekeyed_addresses_item_checkbox_') or contains(@name,'import_rekeyed_addresses_item_checkbox_')]

# Rescan-for-rekeyed flow (account options → See wallet structure → Scan new addresses). These are
# label-based on both platforms (not getTestProps testIDs).
${MORE_BUTTON}                              accessibility_id=more_button
${SEE_WALLET_STRUCTURE_BUTTON}              xpath=//*[@content-desc='See wallet structure' or @text='See wallet structure']
${SCAN_NEW_ADDRESSES_BUTTON}                xpath=//*[@content-desc='Scan new addresses' or @text='Scan new addresses']
${ADD_ACCOUNT_IMPORT_BUTTON}                accessibility_id=add_account_import_button

# Algorand Secure Backup import
${BACKUP_FILE_UPLOAD_BUTTON}                xpath=//android.view.ViewGroup[contains(@resource-id,":id/fileUploadView")]
${SELECT_ALL_CHECKBOX}                      accessibility_id=import_select_addresses_select_all_checkbox
${IMPORT_SELECT_CONTINUE_BUTTON}            accessibility_id=import_select_addresses_continue_button
# Per-address checkbox on the "Select addresses to add" screen (selecting it enables Continue).
${IMPORT_SELECT_ITEM_CHECKBOX_ANY}          xpath=//*[contains(@content-desc,'import_select_addresses_item_checkbox_') or contains(@name,'import_select_addresses_item_checkbox_')]

# Permission dialogs
${ALLOW_NOTIFICATION_BUTTON}                id=com.android.permissioncontroller:id/permission_allow_button

# Existing wallet indicator (shown when wallet already exists)
${EXISTING_WALLET_INDICATOR}                accessibility_id=account_selection_button

# React Native LogBox (development builds only): a console.error renders a full-screen
# overlay whose Dismiss control is label-based, not a testID.
${LOGBOX_DISMISS}                           xpath=//*[@content-desc='Dismiss' or @text='Dismiss']

# The T&C gate sheet itself (present before its agree button, which is below the fold).
${TERMS_SHEET}                              xpath=//*[@content-desc='Bottom Sheet' or @content-desc='Bottom sheet handle']

# expo-dev-launcher first-run overlays. `pm clear` wipes the dev client's own preferences too,
# so a wiped install replays its intro screen and then the RN dev menu before the app is reached.
# Marker unique to the dev launcher's own UI — the app has its own Continue/Close controls, so
# the overlay handling must be gated on actually being ON the launcher, not on those words.
${DEV_LAUNCHER_MARKER}                      xpath=//*[starts-with(@text,'Runtime version') or @text='Development Build' or @content-desc='React Native dev menu']
${DEV_LAUNCHER_CONTINUE}                    xpath=//*[@text='Continue' or @content-desc='Continue']
${DEV_MENU_CLOSE}                           accessibility_id=Close

# Android runtime-permission dialog (a system window; the app tree is invisible behind it).
${SYSTEM_PERMISSION_ALLOW}                  xpath=//*[@resource-id='com.android.permissioncontroller:id/permission_allow_button' or @text='Allow']
