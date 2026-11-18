*** Settings ***
Library     AppiumLibrary


*** Variables ***
# Onboarding welcome screen
${CREATE_WALLET_BUTTON}                     xpath=//*[@resource-id='onboarding_create_wallet_button' or @content-desc='onboarding_create_wallet_button']
${IMPORT_WALLET_BUTTON}                     xpath=//*[@resource-id='onboarding_import_account_button' or @content-desc='onboarding_import_account_button']

# Terms & Conditions acceptance gate — bottom sheet shown after tapping Create/Import on a
# fresh install (needsAcceptance defaults true; terms_version='1').
# The same dual resource-id/content-desc xpath as the rest of this file, and deliberately NOT the
# two alternatives that look right here: accessibility_id matches only content-desc, which on this
# button carries the human label 'I Agree', not the testID; and the native id= strategy does not
# match a bare React Native resource-id in this Appium build at all (measured present=False on the
# live Terms sheet while this xpath resolved in ~1s). An earlier note claimed an //*[...] scan over
# the legal-document tree "does not resolve" — that is no longer true; it was measured at 0-1s.
${TERMS_AGREE_BUTTON}                       xpath=//*[@resource-id='terms_agree_button' or @content-desc='terms_agree_button']

# Account naming
${ACCOUNT_NAME_INPUT}                       xpath=//*[@resource-id='name_account_name_input' or @content-desc='name_account_name_input']
${ACCOUNT_NAME_FINISH_BUTTON}               xpath=//*[@resource-id='name_account_finish_button' or @content-desc='name_account_finish_button']
# NameAccountForm renders the clear icon as `value ? <PWTouchableIcon .../> : undefined`, so this
# element's ABSENCE is the app's own statement that the field is empty - a better oracle than
# reading the input back, which on Android returns the testID rather than the typed text.
# ─── Choose-networks step on the naming screen (app 930a30c23, 2026-11-12) ───
# NameAccountScreen renders a networks section below the name input whenever
# `isChoosingNetworks = networkRows.length > 1`, i.e. for any wallet with more than one chain
# row. Edit opens ChooseNetworksContent, a sheet of per-chain rows with an Enable/Disable action.
#
# Rows and toggles compose on the CHAIN ID, so they are pinned explicitly rather than matched by
# position — on a screen that decides which networks an account ends up with, "whichever row is
# first" is not an acceptable target.
${NAME_EDIT_NETWORKS_BUTTON}                xpath=//*[@resource-id='name_account_edit_networks_button' or @content-desc='name_account_edit_networks_button']
${CHOOSE_NETWORKS_HEADER}                   xpath=//*[@resource-id='choose_networks_header' or @content-desc='choose_networks_header']
${CHOOSE_NETWORKS_ROW_ALGORAND}             xpath=//*[@resource-id='choose_networks_row_algorand' or @content-desc='choose_networks_row_algorand']
${CHOOSE_NETWORKS_TOGGLE_ALGORAND}          xpath=//*[@resource-id='choose_networks_toggle_algorand' or @content-desc='choose_networks_toggle_algorand']
${CHOOSE_NETWORKS_ROW_ANY}                  xpath=//*[starts-with(@resource-id,'choose_networks_row_') or starts-with(@content-desc,'choose_networks_row_')]
${CHOOSE_NETWORKS_TOGGLE_ANY}               xpath=//*[starts-with(@resource-id,'choose_networks_toggle_') or starts-with(@content-desc,'choose_networks_toggle_')]

${ACCOUNT_NAME_CLEAR_BUTTON}                xpath=//*[@resource-id='name_account_clear_button' or @content-desc='name_account_clear_button']
# The duplicate-name error has no testID of its own (NameAccountForm passes it to PWInput as
# errorMessage), so match the sentence. A fragment, not the whole string: the copy is a full
# sentence that a wording change would break without the behaviour changing.
${ACCOUNT_NAME_TAKEN_ERROR}                 xpath=//*[contains(@text,'already have an account with this name')]
${TEST_ACCOUNT_NAME}                        Ashish
${SECOND_ACCOUNT_NAME}                      Ashish Second
${THIRD_ACCOUNT_NAME}                       Ashish Third

# Wallet creation confirmation
${CONFETTI_ANIMATION}                       xpath=//*[@resource-id='confetti_animation' or @content-desc='confetti_animation']

# Account home / menu
${ADD_ACCOUNT_BUTTON}                       xpath=//*[@resource-id='account_menu_add_account_button' or @content-desc='account_menu_add_account_button']
# The first row of the AddAccountOptions step, and the one that actually builds the account.
# add_account_add_button no longer creates anything - it pushes this step.
${ADD_ACCOUNT_OPTIONS_MULTICHAIN_BUTTON}    xpath=//*[@resource-id='add_account_options_multichain_button' or @content-desc='add_account_options_multichain_button']
${ACCOUNT_SCREEN}                           xpath=//*[@resource-id='account_screen' or @content-desc='account_screen']
${ACCOUNT_SELECTION_BUTTON}                 xpath=//*[@resource-id='account_selection_button' or @content-desc='account_selection_button']

# PIN security prompt (appears ~3s after wallet creation, covers Home)
${STAGING_BUNDLE_ID}                        %{APP_PACKAGE=com.algorand.perarn.staging}
# The prompt's own container, so the dismissal can prove the sheet is GONE rather than that a tap
# was issued at it. Measured on the current-main build: both this and the account drawer were
# still on screen after the old dismissal returned, and together they swallowed every later tab
# tap - which is how the entire funded suite came to fail in setup on a step that looked unrelated.
${PIN_PROMPT_CONTAINER}                     xpath=//*[@resource-id='pin_security_prompt' or @content-desc='pin_security_prompt']
${PIN_DONT_ASK_BUTTON}                      xpath=//*[@resource-id='pin_security_prompt_dont_ask_button' or @content-desc='pin_security_prompt_dont_ask_button']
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
${IMPORT_OPTIONS_HD_WALLET_BUTTON}          xpath=//*[@resource-id='import_options_hd_wallet_button' or @content-desc='import_options_hd_wallet_button']
${IMPORT_OPTIONS_ALGO25_BUTTON}             xpath=//*[@resource-id='import_options_algo25_button' or @content-desc='import_options_algo25_button']
${IMPORT_INFO_RECOVER_BUTTON}               xpath=//*[@resource-id='import_info_recover_button' or @content-desc='import_info_recover_button']

# Import-account options screen (recovery methods) — testIDs confirmed in RN source
# The import menu splits into always-shown options (recover wallet, private key, cloud backup,
# pair Ledger) and ones behind a one-way reveal (Pera Web, ASB, recover by QR). The reveal control
# is rendered as `{!isOtherOptionsVisible && <SeeOtherOptionsButton/>}`, so it UNMOUNTS once the
# options appear - its disappearance is proof the reveal landed.
${IMPORT_OPTION_SEE_OTHER_BUTTON}           xpath=//*[@resource-id='import_account_options_see_other_options_button' or @content-desc='import_account_options_see_other_options_button']
${IMPORT_OPTION_RECOVER_WALLET}             xpath=//*[@resource-id='import_account_options_recover_wallet_button' or @content-desc='import_account_options_recover_wallet_button']
${IMPORT_OPTION_RECOVER_QR}                 xpath=//*[@resource-id='import_account_options_recover_qr_button' or @content-desc='import_account_options_recover_qr_button']
${IMPORT_OPTION_PAIR_LEDGER}                xpath=//*[@resource-id='import_account_options_pair_ledger_button' or @content-desc='import_account_options_pair_ledger_button']
${IMPORT_OPTION_PERA_WEB}                   xpath=//*[@resource-id='import_account_options_pera_web_button' or @content-desc='import_account_options_pera_web_button']
${IMPORT_OPTION_ASB}                        xpath=//*[@resource-id='import_account_options_asb_button' or @content-desc='import_account_options_asb_button']

# AddAccount screen (full screen reached from account menu → Add Account). Android exposes:
# add / create_multisig / import / pera_card / see_other_options, and watch after See Other Options.
# There is NO algo25 option and NO close button on Android (close via native back-key).
${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}     xpath=//*[@resource-id='add_account_see_other_options_button' or @content-desc='add_account_see_other_options_button']
# Foreground sentinel for the AddAccount screen: present iff the screen is actually in front,
# which distinguishes "the control went away" from "the app went away".
${ADD_ACCOUNT_CLOSE_BUTTON}                 xpath=//*[@resource-id='add_account_close_button' or @content-desc='add_account_close_button']
${ADD_ACCOUNT_WATCH_BUTTON}                 xpath=//*[@resource-id='add_account_watch_button' or @content-desc='add_account_watch_button']
${ADD_ACCOUNT_ADD_BUTTON}                   xpath=//*[@resource-id='add_account_add_button' or @content-desc='add_account_add_button']
${ADD_ACCOUNT_CREATE_MULTISIG_BUTTON}       xpath=//*[@resource-id='add_account_create_multisig_button' or @content-desc='add_account_create_multisig_button']

# Watch-account import (add_account_watch_button → info screen → address input → submit). The address
# field is an AddressEntryField → PWInput → react-native-elements Input; its EditText resource-id
# varies, so match the single EditText on the WatchAccountScreen.
${WATCH_ADDRESS_INPUT}                      xpath=//android.widget.EditText
${WATCH_ADDRESS_SUBMIT}                     xpath=//*[@resource-id='watch_account_submit_button' or @content-desc='watch_account_submit_button']
# Intermediate info screen after tapping Watch — button has no testID, matched by label (clickable).
${CREATE_WATCH_ACCOUNT_BUTTON}              xpath=//*[(@content-desc='Create a Watch Account' or @text='Create a Watch Account') and @clickable='true']
${WATCH_ACCOUNT_ADDRESS}                    UUZB34HTTJ6GM2XB44YSL333AWASFH7K3HSAK7R2AOJ4POGUXQSZIUM5XM

# Settings → Developer → Node (developer settings is a visible item; NO version-unlock needed)
# The Menu tab's tappable button is resource-id=tab_menu_button (tabBarButtonTestID).
# The label 'Menu' (content-desc / TextView) is NOT the touch target - tapping it
# reports success but never navigates, which silently killed this whole suite on
# v7.1.0-rc.2. Mirrors ${ACC_MENU_TAB} in accounts.resource.
${ONB_MENU_TAB}                             xpath=//*[@resource-id='tab_menu_button' or @content-desc='tab_menu_button']
${ONB_MENU_SETTINGS}                        xpath=//*[@resource-id='menu_settings_button' or @content-desc='menu_settings_button']
${ONB_SETTINGS_DEVELOPER}                   xpath=//*[@resource-id='settings_item_developer_settings' or @content-desc='settings_item_developer_settings']
${ONB_DEV_NODE_ITEM}                        xpath=//*[@resource-id='developer_settings_node_item' or @content-desc='developer_settings_node_item']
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
${PASSPHRASE_INPUT_0}                       xpath=//*[@resource-id='import_account_word_input_0' or @content-desc='import_account_word_input_0']
${PASSPHRASE_INPUT_1}                       xpath=//*[@resource-id='import_account_word_input_1' or @content-desc='import_account_word_input_1']
${PASSPHRASE_INPUT_2}                       xpath=//*[@resource-id='import_account_word_input_2' or @content-desc='import_account_word_input_2']
${PASSPHRASE_INPUT_3}                       xpath=//*[@resource-id='import_account_word_input_3' or @content-desc='import_account_word_input_3']
${PASSPHRASE_INPUT_4}                       xpath=//*[@resource-id='import_account_word_input_4' or @content-desc='import_account_word_input_4']
${PASSPHRASE_INPUT_5}                       xpath=//*[@resource-id='import_account_word_input_5' or @content-desc='import_account_word_input_5']
${PASSPHRASE_INPUT_6}                       xpath=//*[@resource-id='import_account_word_input_6' or @content-desc='import_account_word_input_6']
${PASSPHRASE_INPUT_7}                       xpath=//*[@resource-id='import_account_word_input_7' or @content-desc='import_account_word_input_7']
${PASSPHRASE_INPUT_8}                       xpath=//*[@resource-id='import_account_word_input_8' or @content-desc='import_account_word_input_8']
${PASSPHRASE_INPUT_9}                       xpath=//*[@resource-id='import_account_word_input_9' or @content-desc='import_account_word_input_9']
${PASSPHRASE_INPUT_10}                      xpath=//*[@resource-id='import_account_word_input_10' or @content-desc='import_account_word_input_10']
${PASSPHRASE_INPUT_11}                      xpath=//*[@resource-id='import_account_word_input_11' or @content-desc='import_account_word_input_11']
${PASSPHRASE_INPUT_12}                      xpath=//*[@resource-id='import_account_word_input_12' or @content-desc='import_account_word_input_12']
${PASSPHRASE_INPUT_13}                      xpath=//*[@resource-id='import_account_word_input_13' or @content-desc='import_account_word_input_13']
${PASSPHRASE_INPUT_14}                      xpath=//*[@resource-id='import_account_word_input_14' or @content-desc='import_account_word_input_14']
${PASSPHRASE_INPUT_15}                      xpath=//*[@resource-id='import_account_word_input_15' or @content-desc='import_account_word_input_15']
${PASSPHRASE_INPUT_16}                      xpath=//*[@resource-id='import_account_word_input_16' or @content-desc='import_account_word_input_16']
${PASSPHRASE_INPUT_17}                      xpath=//*[@resource-id='import_account_word_input_17' or @content-desc='import_account_word_input_17']
${PASSPHRASE_INPUT_18}                      xpath=//*[@resource-id='import_account_word_input_18' or @content-desc='import_account_word_input_18']
${PASSPHRASE_INPUT_19}                      xpath=//*[@resource-id='import_account_word_input_19' or @content-desc='import_account_word_input_19']
${PASSPHRASE_INPUT_20}                      xpath=//*[@resource-id='import_account_word_input_20' or @content-desc='import_account_word_input_20']
${PASSPHRASE_INPUT_21}                      xpath=//*[@resource-id='import_account_word_input_21' or @content-desc='import_account_word_input_21']
${PASSPHRASE_INPUT_22}                      xpath=//*[@resource-id='import_account_word_input_22' or @content-desc='import_account_word_input_22']
${PASSPHRASE_INPUT_23}                      xpath=//*[@resource-id='import_account_word_input_23' or @content-desc='import_account_word_input_23']
${PASSPHRASE_INPUT_24}                      xpath=//*[@resource-id='import_account_word_input_24' or @content-desc='import_account_word_input_24']

${IMPORT_BUTTON}                            xpath=//*[@resource-id='import_account_import_button' or @content-desc='import_account_import_button']

# Rekeyed accounts
${REKEYED_ADDRESS_SCREEN}                   xpath=//*[@resource-id='import_rekeyed_addresses_screen' or @content-desc='import_rekeyed_addresses_screen']
${REKEYED_ACCOUNT_ITEM}                     xpath=//*[@resource-id='import_rekeyed_addresses_item' or @content-desc='import_rekeyed_addresses_item']
${REKEYED_ACCOUNT_CHECKBOX}                 xpath=//*[@resource-id='import_rekeyed_addresses_item_checkbox' or @content-desc='import_rekeyed_addresses_item_checkbox']
${REKEYED_CONTINUE_BUTTON}                  xpath=//*[@resource-id='import_rekeyed_addresses_continue_button' or @content-desc='import_rekeyed_addresses_continue_button']
${REKEYED_SKIP_BUTTON}                      xpath=//*[@resource-id='import_rekeyed_addresses_skip_button' or @content-desc='import_rekeyed_addresses_skip_button']
# Per-rekeyed-account checkbox (selecting it enables Continue, like the select-addresses screen).
${REKEYED_ITEM_CHECKBOX_ANY}                xpath=//*[contains(@content-desc,'import_rekeyed_addresses_item_checkbox_') or contains(@name,'import_rekeyed_addresses_item_checkbox_')]

# Rescan-for-rekeyed flow (account options → See wallet structure → Scan new addresses). These are
# label-based on both platforms (not getTestProps testIDs).
${MORE_BUTTON}                              xpath=//*[@resource-id='more_button' or @content-desc='more_button']
${SEE_WALLET_STRUCTURE_BUTTON}              xpath=//*[@content-desc='See wallet structure' or @text='See wallet structure']
${SCAN_NEW_ADDRESSES_BUTTON}                xpath=//*[@content-desc='Scan new addresses' or @text='Scan new addresses']
# A scan now always ends on a result screen (ScanAccountsResultScreen, a PWResultView), whether it
# found anything or not. PWResultView composes its buttons as `${testID}-primary`/`-secondary`, so
# the id below is real even though that exact string appears nowhere in the app source.
${SCAN_ACCOUNTS_RESULT}                     xpath=//*[@resource-id='scan_accounts_result' or @content-desc='scan_accounts_result']
${SCAN_ACCOUNTS_RESULT_PRIMARY}             xpath=//*[@resource-id='scan_accounts_result-primary' or @content-desc='scan_accounts_result-primary']
${ADD_ACCOUNT_IMPORT_BUTTON}                xpath=//*[@resource-id='add_account_import_button' or @content-desc='add_account_import_button']

# Algorand Secure Backup import
${BACKUP_FILE_UPLOAD_BUTTON}                xpath=//android.view.ViewGroup[contains(@resource-id,":id/fileUploadView")]
${SELECT_ALL_CHECKBOX}                      xpath=//*[@resource-id='import_select_addresses_select_all_checkbox' or @content-desc='import_select_addresses_select_all_checkbox']
${IMPORT_SELECT_CONTINUE_BUTTON}            xpath=//*[@resource-id='import_select_addresses_continue_button' or @content-desc='import_select_addresses_continue_button']
# Re-importing a wallet every address of which is already held. The EmptyView title is the
# build-stable half of this screen: the copy has read "Already in your wallet" since long before
# the current build, while the BUTTON's label only became "Go to wallet" later - hence two
# locators and two cases, so the stable behaviour is not parked behind the new wording.
${IMPORT_ALL_IMPORTED_TITLE}                xpath=//*[@text='Already in your wallet' or @content-desc='Already in your wallet']
${IMPORT_GO_TO_WALLET_LABEL}                xpath=//*[@text='Go to wallet' or @content-desc='Go to wallet']
# Shown only when the user holds MORE THAN ONE HD seed: with a single wallet the screen
# auto-selects it and renders nothing (`isAutoSelecting`). So this element appearing is the
# assertion - it means the app ASKED which wallet the new account should come from instead of
# silently deriving it from whichever seed it picked.
${SELECT_HD_WALLET_CREATE_NEW}              xpath=//*[@resource-id='select_hd_wallet_create_new' or @content-desc='select_hd_wallet_create_new']
# Per-address checkbox on the "Select addresses to add" screen (selecting it enables Continue).
${IMPORT_SELECT_ITEM_CHECKBOX_ANY}          xpath=//*[contains(@content-desc,'import_select_addresses_item_checkbox_') or contains(@name,'import_select_addresses_item_checkbox_')]

# Permission dialogs
${ALLOW_NOTIFICATION_BUTTON}                id=com.android.permissioncontroller:id/permission_allow_button

# Existing wallet indicator (shown when wallet already exists)
${EXISTING_WALLET_INDICATOR}                xpath=//*[@resource-id='account_selection_button' or @content-desc='account_selection_button']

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
${DEV_MENU_CLOSE}                           xpath=//*[@resource-id='Close' or @content-desc='Close']

# Android runtime-permission dialog (a system window; the app tree is invisible behind it).
${SYSTEM_PERMISSION_ALLOW}                  xpath=//*[@resource-id='com.android.permissioncontroller:id/permission_allow_button' or @text='Allow']
