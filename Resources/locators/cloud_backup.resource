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
${CB_SETTINGS_ROW}          xpath=//*[@text='Cloud Backup']
${CB_INTRO_SCREEN}          xpath=//*[@resource-id='cloud_backup_intro_screen' or @content-desc='cloud_backup_intro_screen']
${CB_INTRO_STEPS}           xpath=//*[@resource-id='cloud_backup_intro_steps' or @content-desc='cloud_backup_intro_steps']
${CB_INTRO_CONTINUE}        accessibility_id=cloud_backup_intro_continue_button

# Choose set-up or restore
${CB_SCREEN}                xpath=//*[@resource-id='cloud_backup_screen' or @content-desc='cloud_backup_screen']
${CB_SETUP_OPTION}          xpath=//*[@resource-id='cloud_backup_setup_option' or @content-desc='cloud_backup_setup_option']
${CB_RESTORE_OPTION}        xpath=//*[@resource-id='cloud_backup_restore_option' or @content-desc='cloud_backup_restore_option']

# Set-up: the generated encryption passphrase
${CB_SETUP_SCREEN}          xpath=//*[@resource-id='cloud_backup_setup_screen' or @content-desc='cloud_backup_setup_screen']
${CB_SETUP_CHECKBOX}        xpath=//*[@resource-id='cloud_backup_setup_checkbox' or @content-desc='cloud_backup_setup_checkbox']
${CB_SETUP_PROCEED}         xpath=//*[@resource-id='cloud_backup_setup_proceed_button' or @content-desc='cloud_backup_setup_proceed_button']
${CB_CLOSE_BUTTON}          xpath=//*[@resource-id='cloud_backup_close_button' or @content-desc='cloud_backup_close_button']

# Verify quiz - same shape as the passphrase quiz: item labelled "Select word #N",
# each option carrying its own word in the id.
${CB_VERIFY_SCREEN}         xpath=//*[@resource-id='cloud_backup_verify_screen' or @content-desc='cloud_backup_verify_screen']
${CB_VERIFY_ITEM_ANY}       xpath=//*[starts-with(@resource-id,'cloud_backup_verify_item_') and not(contains(@resource-id,'_option_'))]
${CB_VERIFY_PROCEED}        xpath=//*[@resource-id='cloud_backup_verify_proceed_button' or @content-desc='cloud_backup_verify_proceed_button']

# Leave-setup confirmation
${CB_LEAVE_SHEET}           xpath=//*[@resource-id='cloud_backup_leave_setup_sheet' or @content-desc='cloud_backup_leave_setup_sheet']
${CB_LEAVE_CANCEL}          xpath=//*[@resource-id='cloud_backup_leave_setup_cancel' or @content-desc='cloud_backup_leave_setup_cancel']
${CB_LEAVE_CONFIRM}         xpath=//*[@resource-id='cloud_backup_leave_setup_confirm' or @content-desc='cloud_backup_leave_setup_confirm']

# Selection screens
${CB_ACCOUNTS_SCREEN}       xpath=//*[@resource-id='cloud_backup_accounts_screen' or @content-desc='cloud_backup_accounts_screen']
${CB_CONTACTS_SCREEN}       xpath=//*[@resource-id='cloud_backup_contacts_screen' or @content-desc='cloud_backup_contacts_screen']
${CB_PASSKEYS_SCREEN}       xpath=//*[@resource-id='cloud_backup_passkeys_screen' or @content-desc='cloud_backup_passkeys_screen']

# Overview
${CB_OVERVIEW_SCREEN}       xpath=//*[@resource-id='cloud_backup_overview_screen' or @content-desc='cloud_backup_overview_screen']
${CB_OVERVIEW_ACCOUNTS}     xpath=//*[@resource-id='cloud_backup_overview_accounts' or @content-desc='cloud_backup_overview_accounts']
${CB_STORE_KEY_SCREEN}      xpath=//*[@resource-id='cloud_backup_store_encryption_key_screen' or @content-desc='cloud_backup_store_encryption_key_screen']
${CB_STORE_KEY_ENABLE}      xpath=//*[@resource-id='cloud_backup_store_encryption_key_enable_button' or @content-desc='cloud_backup_store_encryption_key_enable_button']
${CB_STORE_KEY_CHECKBOX}    xpath=//*[@resource-id='cloud_backup_store_encryption_key_checkbox' or @content-desc='cloud_backup_store_encryption_key_checkbox']
