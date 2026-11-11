*** Settings ***
Documentation       Locators for Quantum (post-quantum / Falcon-1024) accounts — Android.
...
...                 Android exposes a plain testID as resource-id, and only exposes content-desc
...                 when the component also sets accessibilityLabel. getTestProps sets both, but
...                 matching on either keeps these working if a component is ever built without it.


*** Variables ***
# ── Add-account entry (gated by useIsQuantumAccountsEnabled) ──
${QM_ADD_CREATE_BUTTON}             xpath=//*[@resource-id='add_account_create_quantum_button' or @content-desc='add_account_create_quantum_button']
${QM_ADD_IMPORT_BUTTON}             xpath=//*[@resource-id='add_account_import_button' or @content-desc='add_account_import_button']

# ── Import path ──
${QM_IMPORT_QUANTUM_BUTTON}         xpath=//*[@resource-id='import_account_quantum_button' or @content-desc='import_account_quantum_button']
${QM_IMPORT_QUANTUM_NOTE}           xpath=//*[@resource-id='import_account_quantum_note' or @content-desc='import_account_quantum_note']
${QM_IMPORT_ALGO25_BUTTON}          xpath=//*[@resource-id='import_options_algo25_button' or @content-desc='import_options_algo25_button']
${QM_IMPORT_RECOVER_BUTTON}         xpath=//*[@resource-id='import_account_options_recover_wallet_button' or @content-desc='import_account_options_recover_wallet_button']

# ── Rekey-to-quantum (testIDs composed from testIdPrefix='rekey-to-quantum') ──
${QM_REKEY_OPTION}                  xpath=//*[@resource-id='rekey_option_quantum_title' or @content-desc='rekey_option_quantum_title' or @resource-id='rekey_option_quantum' or @content-desc='rekey_option_quantum']
${QM_REKEY_OPTION_STANDARD}         xpath=//*[@resource-id='rekey_option_standard_title' or @content-desc='rekey_option_standard_title' or @resource-id='rekey_option_standard' or @content-desc='rekey_option_standard']
${QM_REKEY_INTRO_SCREEN}            xpath=//*[@resource-id='rekey-to-quantum-intro-screen' or @content-desc='rekey-to-quantum-intro-screen']
${QM_REKEY_INTRO_START}             xpath=//*[@resource-id='rekey-to-quantum-intro-start' or @content-desc='rekey-to-quantum-intro-start']
${QM_REKEY_SELECT_TARGET}           xpath=//*[@resource-id='rekey-to-quantum-select-target-screen' or @content-desc='rekey-to-quantum-select-target-screen']
${QM_DOWNGRADE_SHEET}               xpath=//*[@resource-id='quantum-downgrade-warning-sheet' or @content-desc='quantum-downgrade-warning-sheet']

# ── Quantum surface elsewhere ──
${QM_DAPP_WARNING_SHEET}            xpath=//*[@resource-id='quantum-dapp-warning-sheet' or @content-desc='quantum-dapp-warning-sheet']
${QM_LEGACY_NOTICE}                 xpath=//*[@resource-id='legacy_quantum_notice_marker' or @content-desc='legacy_quantum_notice_marker']
${QM_LEGACY_PROMPT}                 xpath=//*[@resource-id='legacy_quantum_prompt' or @content-desc='legacy_quantum_prompt']

# ── Shared onboarding controls reused by the quantum flows ──
${QM_NAME_INPUT}                    xpath=//*[@resource-id='name_account_name_input' or @content-desc='name_account_name_input']
${QM_NAME_FINISH_BUTTON}            xpath=//*[@resource-id='name_account_finish_button' or @content-desc='name_account_finish_button']
${QM_ADD_CLOSE_BUTTON}              xpath=//*[@resource-id='add_account_close_button' or @content-desc='add_account_close_button']

# ── Identification (no testID on the type text; the app renders the i18n label) ──
# Prefer the testID; fall back to the rendered label so this also works on a build made before
# account_type_label landed. The text form only ever matched English.
${QM_TYPE_LABEL}                    xpath=//*[@resource-id='account_type_label' or @content-desc='account_type_label' or @text='Quantum Account' or @content-desc='Quantum Account']

# ── Passphrase (a quantum mnemonic is 25 words, an ed25519 one 24) ──
${QM_PASSPHRASE_GRID}               xpath=//*[@resource-id='view_passphrase_bottom_sheet_grid' or @content-desc='view_passphrase_bottom_sheet_grid']
# Each word cell carries its own id, so the count is the number of cells rather than a regex over
# whatever text the sheet renders. The grid-descendant form stays as the fallback.
#
# The id is `passphrase_word_<n>` (PassphraseGrid), NOT
# `view_passphrase_bottom_sheet_word_<n>` — that spelling has never existed in the app, so this
# locator matched nothing and every run silently fell through to the text-scanning fallback.
# `view_passphrase_bottom_sheet_grid` IS real, which is why the fallback kept working and the
# drift stayed invisible. PassphraseGrid puts the id on the CELL (a PWView, container test props)
# precisely so the word stays readable as a child node — a PWText id would set accessibilityLabel
# and overwrite the word it exists to expose.
${QM_PASSPHRASE_WORD_ANY}           xpath=//*[starts-with(@resource-id,'passphrase_word_') or starts-with(@content-desc,'passphrase_word_')]
${QM_PASSPHRASE_WORD_FALLBACK}      xpath=//*[@resource-id='view_passphrase_bottom_sheet_grid' or @content-desc='view_passphrase_bottom_sheet_grid']//*[@text!='']

# ── Signing restrictions (NOT flag-gated themselves; they need a quantum signer) ──
${QM_ARBITRARY_BLOCKED}             xpath=//*[@resource-id='arbitrary-data-quantum-blocked' or @content-desc='arbitrary-data-quantum-blocked']
${QM_ARC60_BLOCKED}                 xpath=//*[@resource-id='arc60-quantum-blocked' or @content-desc='arc60-quantum-blocked']
