*** Settings ***
Documentation       Locators for Cloud Backup (PERA-5849).
...
...                 Cloud Backup is the SECOND of the two backup features and the one that can
...                 actually be automated. It is gated on enable_cloud_backup, which defaults off -
...                 see Resources/keywords/feature_flags.resource for the on-device unlock.
...
...                 Unlike the red passphrase-reminder banner, Cloud Backup needs NO funded account:
...                 confirmed in product (Eric, 2026-10-07: "for cloud backup it makes no difference
...                 if an account has funds or not") and on device.
...
...                 Entry: Settings -> Cloud Backup (the row only renders when the flag is on).


*** Variables ***
# Entry + intro
${CB_SETTINGS_ROW}                      xpath=//*[@text='Cloud Backup']
${CB_INTRO_SCREEN}                      xpath=//*[@resource-id='cloud_backup_intro_screen' or @content-desc='cloud_backup_intro_screen']
${CB_INTRO_STEPS}                       xpath=//*[@resource-id='cloud_backup_intro_steps' or @content-desc='cloud_backup_intro_steps']
${CB_INTRO_CONTINUE}                    xpath=//*[@resource-id='cloud_backup_intro_continue_button' or @content-desc='cloud_backup_intro_continue_button']

# Choose set-up or restore
${CB_SCREEN}                            xpath=//*[@resource-id='cloud_backup_screen' or @content-desc='cloud_backup_screen']
${CB_SETUP_OPTION}                      xpath=//*[@resource-id='cloud_backup_setup_option' or @content-desc='cloud_backup_setup_option']
${CB_RESTORE_OPTION}                    xpath=//*[@resource-id='cloud_backup_restore_option' or @content-desc='cloud_backup_restore_option']

# Set-up: the generated encryption passphrase
${CB_SETUP_SCREEN}                      xpath=//*[@resource-id='cloud_backup_setup_screen' or @content-desc='cloud_backup_setup_screen']
${CB_SETUP_CHECKBOX}                    xpath=//*[@resource-id='cloud_backup_setup_checkbox' or @content-desc='cloud_backup_setup_checkbox']
${CB_SETUP_PROCEED}                     xpath=//*[@resource-id='cloud_backup_setup_proceed_button' or @content-desc='cloud_backup_setup_proceed_button']
${CB_CLOSE_BUTTON}                      xpath=//*[@resource-id='cloud_backup_close_button' or @content-desc='cloud_backup_close_button']

# Verify quiz - same shape as the passphrase quiz: item labelled "Select word #N",
# each option carrying its own word in the id.
${CB_VERIFY_SCREEN}                     xpath=//*[@resource-id='cloud_backup_verify_screen' or @content-desc='cloud_backup_verify_screen']
${CB_VERIFY_ITEM_ANY}                   xpath=//*[starts-with(@resource-id,'cloud_backup_verify_item_') and not(contains(@resource-id,'_option_'))]
${CB_VERIFY_PROCEED}                    xpath=//*[@resource-id='cloud_backup_verify_proceed_button' or @content-desc='cloud_backup_verify_proceed_button']

# Leave-setup confirmation
${CB_LEAVE_SHEET}                       xpath=//*[@resource-id='cloud_backup_leave_setup_sheet' or @content-desc='cloud_backup_leave_setup_sheet']
${CB_LEAVE_CANCEL}                      xpath=//*[@resource-id='cloud_backup_leave_setup_cancel' or @content-desc='cloud_backup_leave_setup_cancel']
${CB_LEAVE_CONFIRM}                     xpath=//*[@resource-id='cloud_backup_leave_setup_confirm' or @content-desc='cloud_backup_leave_setup_confirm']

# Selection screens
${CB_ACCOUNTS_SCREEN}                   xpath=//*[@resource-id='cloud_backup_accounts_screen' or @content-desc='cloud_backup_accounts_screen']
${CB_CONTACTS_SCREEN}                   xpath=//*[@resource-id='cloud_backup_contacts_screen' or @content-desc='cloud_backup_contacts_screen']
${CB_PASSKEYS_SCREEN}                   xpath=//*[@resource-id='cloud_backup_passkeys_screen' or @content-desc='cloud_backup_passkeys_screen']

# Overview
${CB_OVERVIEW_SCREEN}                   xpath=//*[@resource-id='cloud_backup_overview_screen' or @content-desc='cloud_backup_overview_screen']
${CB_OVERVIEW_ACCOUNTS}                 xpath=//*[@resource-id='cloud_backup_overview_accounts' or @content-desc='cloud_backup_overview_accounts']
${CB_STORE_KEY_SCREEN}                  xpath=//*[@resource-id='cloud_backup_store_encryption_key_screen' or @content-desc='cloud_backup_store_encryption_key_screen']
${CB_STORE_KEY_ENABLE}                  xpath=//*[@resource-id='cloud_backup_store_encryption_key_enable_button' or @content-desc='cloud_backup_store_encryption_key_enable_button']
${CB_STORE_KEY_CHECKBOX}                xpath=//*[@resource-id='cloud_backup_store_encryption_key_checkbox' or @content-desc='cloud_backup_store_encryption_key_checkbox']

# --- Downstream of activation -------------------------------------------------------------------
# Reachable only on a build carrying BACKEND_API_KEY (registration must succeed first). Confirmed
# on v7.2.0-alpha.2, 2026-10-14.
#
# Tapping Enable does NOT write to Google Drive or iCloud. useActivateCloudBackupMutation only
# persists the key material to the device keystore, marks the store configured and resets
# navigation to CloudBackupOverview - no cloud session is involved, which is why every screen below
# is testable on a BrowserStack device. The earlier note that Enable uploads was wrong.
${CB_OVERVIEW_CONTACTS}                 xpath=//*[@resource-id='cloud_backup_overview_contacts' or @content-desc='cloud_backup_overview_contacts']
${CB_OVERVIEW_PASSKEYS}                 xpath=//*[@resource-id='cloud_backup_overview_passkeys' or @content-desc='cloud_backup_overview_passkeys']
${CB_OVERVIEW_CREDENTIAL_ADDRESS}       xpath=//*[@resource-id='cloud_backup_overview_credential_address' or @content-desc='cloud_backup_overview_credential_address']
${CB_OVERVIEW_SYNC_DEVICES}             xpath=//*[@resource-id='cloud_backup_overview_sync_devices' or @content-desc='cloud_backup_overview_sync_devices']
${CB_OVERVIEW_TURN_OFF}                 xpath=//*[@resource-id='cloud_backup_overview_turn_off' or @content-desc='cloud_backup_overview_turn_off']
${CB_ACCOUNTS_SCREEN}                   xpath=//*[@resource-id='cloud_backup_accounts_screen' or @content-desc='cloud_backup_accounts_screen']
${CB_CONTACTS_SCREEN}                   xpath=//*[@resource-id='cloud_backup_contacts_screen' or @content-desc='cloud_backup_contacts_screen']
${CB_PASSKEYS_SCREEN}                   xpath=//*[@resource-id='cloud_backup_passkeys_screen' or @content-desc='cloud_backup_passkeys_screen']
# One row per account the device holds. The id carries the address, so matching the PREFIX asserts
# "at least one account is offered for backup" without the suite having to know the address of the
# throwaway wallet it created.
# The Back Up BUTTON shares the prefix (cloud_backup_account_back_up), so it is excluded by
# name - otherwise "an account is offered" would pass on a screen listing no accounts at all.
${CB_ACCOUNT_ROW_ANY}                   xpath=//*[(starts-with(@resource-id,'cloud_backup_account_') and not(contains(@resource-id,'_back_up'))) or (starts-with(@content-desc,'cloud_backup_account_') and not(contains(@content-desc,'_back_up')))]
${CB_ACCOUNT_BACK_UP}                   xpath=//*[@resource-id='cloud_backup_account_back_up' or @content-desc='cloud_backup_account_back_up']
# The app's own refusal message (cloud_backup.verify.error_message). Matched on text because the
# toast carries no id - asserting it is what separates "the quiz refused the answer" from "the
# submit never fired".
${CB_VERIFY_WRONG_TOAST}                xpath=//*[contains(@text,'Incorrect selection') or contains(@content-desc,'Incorrect selection')]
# The row states its own backup status, and the Back Up BUTTON is rendered only when the account is
# NOT yet backed up (DeviceAccountRow: `isBackedUp ? undefined : <PWButton .../>`). Asserting the
# button unconditionally fails against correct behaviour on a device whose only account activation
# already covered - which is exactly what happened on alpha.2.
${CB_ACCOUNT_BACKED_UP}                 xpath=//*[@resource-id='backup_account_row_backed_up' or @content-desc='backup_account_row_backed_up']
${CB_ACCOUNT_NOT_BACKED_UP}             xpath=//*[@resource-id='backup_account_row_not_backed_up' or @content-desc='backup_account_row_not_backed_up']
