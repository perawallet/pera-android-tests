*** Settings ***
Library     AppiumLibrary


*** Variables ***
# Six names here also exist in onboarding.resource (MORE_BUTTON, PIN_DONT_ASK_BUTTON,
# WATCH_ADDRESS_SUBMIT, ADD_ACCOUNT_WATCH_BUTTON, ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON,
# ADD_ACCOUNT_CREATE_MULTISIG_BUTTON). Robot resolves a colliding variable from the FIRST
# imported resource file, so this file's form only wins where onboarding.resource is not
# imported - measured on RF 6.1.1, 2026-11-06. They held accessibility_id here and the dual
# xpath there, which made the locator depend on import order. Both forms are now identical,
# so the order no longer matters; keep them in step when either side changes.
# ── Entry / navigation (cross-platform testIDs via getTestProps) ─────────────
# account_selection_button exposes as a bare resource-id with an EMPTY content-desc on the
# redesigned Home, so accessibility_id is blind to it - proven on device 2026-11-06: in one run
# the session setup found Home through this dual xpath while the swap suite's accessibility_id
# form timed out twice on the same screen.
${ACCOUNT_SELECTION_BUTTON}                 xpath=//*[@resource-id='account_selection_button' or @content-desc='account_selection_button']
${ACCOUNT_MENU_ADD_BUTTON}                  xpath=//*[@resource-id='account_menu_add_account_button' or @content-desc='account_menu_add_account_button']
${ACCOUNT_MENU_CLOSE_BUTTON}                xpath=//*[@resource-id='account_menu_close_button' or @content-desc='account_menu_close_button']
${ADD_ACCOUNT_CREATE_MULTISIG_BUTTON}       xpath=//*[@resource-id='add_account_create_multisig_button' or @content-desc='add_account_create_multisig_button']
${MULTISIG_BACK_BUTTON}                     xpath=//*[@resource-id='navigation_back_button' or @content-desc='navigation_back_button']

# ── Introduction dialog ─────────────────────────────────────────────────────
${MULTISIG_INTRO_DIALOG}                    xpath=//*[@resource-id='multisig_introduction_dialog' or @content-desc='multisig_introduction_dialog']
${MULTISIG_INTRO_CONTINUE_BUTTON}           xpath=//*[@resource-id='multisig_introduction_continue_button' or @content-desc='multisig_introduction_continue_button']

# ── Create multisig screen ──────────────────────────────────────────────────
${CREATE_MULTISIG_CONTINUE_BUTTON}          xpath=//*[@resource-id='create_multisig_continue_button' or @content-desc='create_multisig_continue_button']
${ADD_PARTICIPANT_BUTTON}                   xpath=//*[@resource-id='add_participant_button' or @content-desc='add_participant_button']
# The participant address field now exposes a proper testID: the EditText carries
# content-desc/resource-id=address_search_input (migrated from the old generic RNE__Input__text-input).
${ADDRESS_SEARCH_INPUT}                     xpath=//*[@resource-id='address_search_input' or @content-desc='address_search_input']
# add-icon testID is not exposed on Android either; participants are added by tapping the
# typed address's result row instead (account_result_row_<addr>, a getTestProps content-desc).
${ADDRESS_SEARCH_ADD_ICON}                  xpath=//*[@resource-id='address-search-add-icon' or @content-desc='address-search-add-icon']
# Participant rows — dynamic ids; Android uses @content-desc (iOS @name)
${PARTICIPANT_ITEM_FIRST}                   xpath=//*[contains(@content-desc,'participant_item_0_') or contains(@name,'participant_item_0_')]
${PARTICIPANT_ITEM_SECOND}                  xpath=//*[contains(@content-desc,'participant_item_1_') or contains(@name,'participant_item_1_')]
${PARTICIPANT_REMOVE_FIRST}                 xpath=//*[contains(@content-desc,'participant_remove_0_') or contains(@name,'participant_remove_0_')]
${PARTICIPANT_EDIT_FIRST}                   xpath=//*[contains(@content-desc,'participant_edit_0_') or contains(@name,'participant_edit_0_')]
${ACCOUNT_RESULT_ROW_FIRST}                 xpath=//*[contains(@content-desc,'account_result_row_') or contains(@name,'account_result_row_')]
# The wallet's OWN account in the participant search "Accounts" section: a clickable ViewGroup whose
# content-desc holds the account name. Open Application For Tests names the account "Test Account".
${OWN_ACCOUNT_PARTICIPANT_ROW}              xpath=//*[contains(@content-desc,'account_result_row_') or contains(@name,'account_result_row_')]

# ── Before-you-create sheet ─────────────────────────────────────────────────
${BEFORE_CREATE_PROCEED_BUTTON}             xpath=//*[@resource-id='before_create_proceed_button' or @content-desc='before_create_proceed_button']
${BEFORE_CREATE_GO_BACK_BUTTON}             xpath=//*[@resource-id='before_create_go_back_button' or @content-desc='before_create_go_back_button']

# ── Set threshold screen ────────────────────────────────────────────────────
${SET_THRESHOLD_CONTINUE_BUTTON}            xpath=//*[@resource-id='set_threshold_continue_button' or @content-desc='set_threshold_continue_button']
${THRESHOLD_DECREMENT_BUTTON}               xpath=//*[@resource-id='threshold_decrement_button' or @content-desc='threshold_decrement_button']
${THRESHOLD_INCREMENT_BUTTON}               xpath=//*[@resource-id='threshold_increment_button' or @content-desc='threshold_increment_button']
# Value displays are TextViews whose content-desc is the NUMBER; the testID maps to resource-id.
${THRESHOLD_VALUE}                          xpath=//*[@resource-id='threshold_value' or @content-desc='threshold_value']
${PARTICIPANT_COUNT_VALUE}                  xpath=//*[@resource-id='participant_count_value' or @content-desc='participant_count_value']
# ── Edit participant / known-multisig (A-09, A-11) ──────────────────────────
${CONTACT_NAME_INPUT}                       xpath=//*[@resource-id='contact_name_input' or @content-desc='contact_name_input']
${KNOWN_MAINNET_MULTISIG_ADDRESS}           TODO_FILL_KNOWN_MAINNET_MULTISIG_ADDRESS

# ── Name screen ─────────────────────────────────────────────────────────────
${NAME_ACCOUNT_INPUT}                       xpath=//*[@resource-id='name_account_name_input' or @content-desc='name_account_name_input']
${NAME_ACCOUNT_CLEAR_BUTTON}                xpath=//*[@resource-id='name_account_clear_button' or @content-desc='name_account_clear_button']
${NAME_ACCOUNT_FINISH_BUTTON}               xpath=//*[@resource-id='name_account_finish_button' or @content-desc='name_account_finish_button']

# ── Bottom sheets (account menu, options, detail all use @gorhom bottom-sheet) ──
# Back-key does NOT dismiss these; swipe the handle down / the backdrop is the open-signal.
${BOTTOM_SHEET_BACKDROP}                    xpath=//*[@content-desc='Bottom sheet backdrop']
${BOTTOM_SHEET_HANDLE}                      xpath=//*[@content-desc='Bottom sheet handle']

# ── Account options / shared-account details ────────────────────────────────
${MORE_BUTTON}                              xpath=//*[@resource-id='more_button' or @content-desc='more_button']
${SHARED_ACCOUNT_THRESHOLD}                 xpath=//*[@resource-id='shared_account_threshold' or @content-desc='shared_account_threshold']
# ParticipantCount sets accessibilityLabel=<number>, so content-desc is the count value
# (e.g. "3"), not the testID — the testID is exposed only as resource-id on Android.
${SHARED_ACCOUNT_PARTICIPANT_COUNT}         xpath=//*[@resource-id='shared_account_participant_count' or @content-desc='shared_account_participant_count']
${ACCOUNT_TYPE_INFO_BUTTON}                 xpath=//*[@resource-id='account-type-info-button' or @content-desc='account-type-info-button']
# The remove confirmation dialog's confirm button is exactly "Remove" (Cancel is the other) —
# match EXACTLY so it doesn't also hit the "Remove Account" option row / dialog title.
${REMOVE_ACCOUNT_CONFIRM_BUTTON}            xpath=//*[@content-desc='Remove' or @text='Remove']

# ── Import shared account (deeplink flow) ───────────────────────────────────
${IMPORT_SHARED_ACCOUNT_SCREEN}             xpath=//*[@resource-id='import-shared-account-screen' or @content-desc='import-shared-account-screen']
${IMPORT_SHARED_ACCOUNT_ADD_BUTTON}         xpath=//*[@resource-id='import-shared-account-add-button' or @content-desc='import-shared-account-add-button']
${IMPORT_SHARED_ACCOUNT_IGNORE_BUTTON}      xpath=//*[@resource-id='import-shared-account-ignore-button' or @content-desc='import-shared-account-ignore-button']
${IMPORT_SHARED_ACCOUNT_RETRY}              xpath=//*[@resource-id='import-shared-account-retry' or @content-desc='import-shared-account-retry']
${IMPORT_PARTICIPANT_ROW_ANY}               xpath=//*[contains(@content-desc,'import-participant-row-') or contains(@name,'import-participant-row-')]
${IMPORT_PARTICIPANT_ROW_P1}                xpath=//*[contains(@content-desc,'import-participant-row-YMSZFDG4') or contains(@name,'import-participant-row-YMSZFDG4')]
# Individual participant rows are accessible:false on Android (not exposed). The import screen DOES
# expose accessible participant-count + threshold + address elements — verify those instead.
# Same ParticipantCount resource-id pattern as SHARED_ACCOUNT_PARTICIPANT_COUNT (content-desc
# is the number, testID is resource-id only).
${IMPORT_PARTICIPANT_COUNT}                 xpath=//*[@resource-id='import-shared-account-participant-count' or @content-desc='import-shared-account-participant-count']
${IMPORT_SHARED_ACCOUNT_THRESHOLD}          xpath=//*[@resource-id='import-shared-account-threshold' or @content-desc='import-shared-account-threshold']
${IMPORT_SHARED_ACCOUNT_ADDRESS}            xpath=//*[@resource-id='import-shared-account-address' or @content-desc='import-shared-account-address']
# A known mainnet multisig account (participant 0 = PARTICIPANT_1 / YMSZFDG4…) imported read-only.
${PHASE4_KNOWN_MSIG_ADDRESS}                XUYLM5AGYOJ2JDHUKZVQFSP47K447G54BS36MRAEHSILEMEX2CWW3SHU64

# ── Watch-account import (for A-08: watch account cannot be a participant) ───
${ADD_ACCOUNT_SEE_OTHER_OPTIONS_BUTTON}     xpath=//*[@resource-id='add_account_see_other_options_button' or @content-desc='add_account_see_other_options_button']
${ADD_ACCOUNT_WATCH_BUTTON}                 xpath=//*[@resource-id='add_account_watch_button' or @content-desc='add_account_watch_button']
${CREATE_WATCH_ACCOUNT_BUTTON}              xpath=//*[(@content-desc='Create a Watch Account' or @text='Create a Watch Account') and @clickable='true']
${WATCH_ADDRESS_INPUT}                      xpath=//android.widget.EditText
${WATCH_ADDRESS_SUBMIT}                     xpath=//*[@resource-id='watch_account_submit_button' or @content-desc='watch_account_submit_button']
${WATCH_ACCOUNT_ADDRESS}                    UUZB34HTTJ6GM2XB44YSL333AWASFH7K3HSAK7R2AOJ4POGUXQSZIUM5XM

# ── PIN prompt ──────────────────────────────────────────────────────────────
${PIN_DONT_ASK_BUTTON}                      xpath=//*[@resource-id='pin_security_prompt_dont_ask_button' or @content-desc='pin_security_prompt_dont_ask_button']

# ── App / test data ─────────────────────────────────────────────────────────
${STAGING_BUNDLE_ID}                        %{APP_PACKAGE=com.algorand.perarn.staging}
${PHASE2_SETUP_ACCOUNT_NAME}                Phase2ShAccount
${PARTICIPANT_1}                            YMSZFDG4DBNPTTQUYH6WIQ7YEPJGVDGGBHII6JW3C6BAWUN7ENHOAP5BTY
${PARTICIPANT_2}                            O7Y6N65VUJPLIXG6ZHJDY2GBOR3JFDHSGMNYZKQYZHO32MIHBYGLZC2HC4
${PARTICIPANT_3}                            2PO3E4FM2G7RR3FGB7CHQCGF5744CPSMTJ6TQ32F3WJYVNIAIPUBKNRLGU
${PARTICIPANT_4}                            QZNKYCQXYZPPMXSAEADF6QQP5KBXVAMNG3WTSNBOGBG3ISOV2LMSVNSM4M
