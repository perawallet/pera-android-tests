*** Settings ***
Documentation       Locators for the passphrase backup reminder flow (PERA-5848 / PERA-5850).
...                 This is the flow behind the red "You need to backup the recovery passphrase"
...                 banner on the accounts screen - NOT Cloud Backup, which is a separate, newer,
...                 flag-gated feature.
...
...                 Android exposure note: ids added with getTestProps carry BOTH resource-id and
...                 content-desc, so accessibility_id works. Ids added with getContainerTestProps
...                 (PWView) set testID only, so they land as resource-id and need the xpath form.
...                 passphrase_word_<n> is on a PWView cell, hence the xpath - and deliberately so:
...                 the cell keeps testID only, which leaves the WORD readable as a child text node.


*** Variables ***
# Entry point - the banner on the accounts screen
${BK_BANNER}                    xpath=//*[@resource-id='backup_reminder_banner' or @content-desc='backup_reminder_banner']
${BK_BANNER_CTA}                xpath=//*[@resource-id='backup_reminder_banner_cta' or @content-desc='backup_reminder_banner_cta']

# Screen anchors (PWInfoView / PWScreen -> container props, resource-id only)
${BK_INFO_SCREEN}               xpath=//*[@resource-id='backup_info_screen' or @content-desc='backup_info_screen']
${BK_WRITE_DOWN_SCREEN}         xpath=//*[@resource-id='backup_write_down_screen' or @content-desc='backup_write_down_screen']
${BK_MNEMONIC_SCREEN}           xpath=//*[@resource-id='backup_mnemonic_screen' or @content-desc='backup_mnemonic_screen']
${BK_SUCCESS_SCREEN}            xpath=//*[@resource-id='backup_success_screen' or @content-desc='backup_success_screen']
${BK_VERIFICATION_SCREEN}       xpath=//*[@resource-id='backup_verification_screen' or @content-desc='backup_verification_screen']

# Actions
${BK_INFO_CONTINUE}             xpath=//*[@resource-id='backup_info_continue' or @content-desc='backup_info_continue']
${BK_WRITE_DOWN_BEGIN}          xpath=//*[@resource-id='backup_write_down_begin' or @content-desc='backup_write_down_begin']
${BK_MNEMONIC_CONTINUE}         xpath=//*[@resource-id='backup_mnemonic_continue' or @content-desc='backup_mnemonic_continue']
${BK_VERIFICATION_NEXT}         xpath=//*[@resource-id='backup_verification_next' or @content-desc='backup_verification_next']
${BK_SUCCESS_DONE}              xpath=//*[@resource-id='backup_success_done' or @content-desc='backup_success_done']

# Passphrase grid - one cell per word, 1-indexed
${BK_WORD_ANY}                  xpath=//*[starts-with(@resource-id,'passphrase_word_')]
${BK_QUIZ_ITEM_ANY}             xpath=//*[starts-with(@resource-id,'backup_verification_item_') or starts-with(@content-desc,'backup_verification_item_')]
