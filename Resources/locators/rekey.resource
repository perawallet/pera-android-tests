*** Settings ***
Documentation       Locators for the Rekey feature — Android. Fund-free slice: reach rekey-to-standard's
...                 confirm and assert the underfunded/blocked state on a zero-balance source (executing
...                 a rekey needs an on-chain fee → funded, out of scope), plus the rescan-rekeyed screen.
...                 Android testID exposure: PWScreen containers (rekey-to-standard-intro-screen /
...                 -confirm-screen / rescan-rekeyed-select-screen) are accessible:false → NOT queryable;
...                 anchor on the accessible BUTTONS (intro-start, confirm-cta) + the PWText notice.

Library             AppiumLibrary


*** Variables ***
# ── Entry points (account options sheet — pressable rows, resource-id like the other options) ──
${RK_OPT_TO_STANDARD}               xpath=//*[@resource-id='account_option_rekey-to-standard' or @content-desc='account_option_rekey-to-standard']
${RK_OPT_TO_SHARED}                 xpath=//*[@resource-id='account_option_rekey-to-shared' or @content-desc='account_option_rekey-to-shared']
# A shared account skips the target sheet entirely and lands here: it can only be rekeyed to
# another shared account, so the sheet would hold a single row (useAccountOptions.handleRekeyAccount).
${RK_SHARED_INTRO_SCREEN}           xpath=//*[@resource-id='rekey-to-shared-intro-screen' or @content-desc='rekey-to-shared-intro-screen']
${RK_OPT_TO_LEDGER}                 xpath=//*[@resource-id='account_option_rekey-to-ledger' or @content-desc='account_option_rekey-to-ledger']
${RK_OPT_SCAN_REKEYED}              xpath=//*[@resource-id='account_option_scan-rekeyed' or @content-desc='account_option_scan-rekeyed']
# ── Unified rekey menu (PERA-4971, app 2026-08-25) ────────────────────────────
# The per-target rows above were replaced by ONE 'rekey-account' entry that opens a
# target-type sheet. Builds older than 2026-08-25 (including v7.1.0-rc.2, which these
# suites run against) still show the old rows, so both shapes are kept and the keyword
# tries the new one first.
${RK_OPT_REKEY_ACCOUNT}             xpath=//*[@resource-id='account_option_rekey-account' or @content-desc='account_option_rekey-account']
# The rekey option rows render as '<type>_title' / '<type>_description' (testID + '_title'):
# device bundle has ONLY rekey_option_<type>_title/_description, NEVER the bare id. Match _title
# (the visible label) first, bare id kept as forward-compat fallback. Bundle-confirmed bs://c433df55.
${RK_TYPE_STANDARD}                 xpath=//*[@resource-id='rekey_option_standard_title' or @content-desc='rekey_option_standard_title' or @resource-id='rekey_option_standard' or @content-desc='rekey_option_standard']
${RK_TYPE_LEDGER}                   xpath=//*[@resource-id='rekey_option_ledger_title' or @content-desc='rekey_option_ledger_title' or @resource-id='rekey_option_ledger' or @content-desc='rekey_option_ledger']
# Quantum is gated on the enable_quantum_accounts remote-config flag (default false), so
# its ABSENCE means the flag is off — not that the locator is stale.
${RK_TYPE_QUANTUM}                  xpath=//*[@resource-id='rekey_option_quantum_title' or @content-desc='rekey_option_quantum_title' or @resource-id='rekey_option_quantum' or @content-desc='rekey_option_quantum']

# ── Rekey to quantum ──────────────────────────────────────────────────────────
${RK_QTM_INTRO_SCREEN}              xpath=//*[@resource-id='rekey-to-quantum-intro-screen' or @content-desc='rekey-to-quantum-intro-screen']
${RK_QTM_INTRO_START}               xpath=//*[@resource-id='rekey-to-quantum-intro-start' or @content-desc='rekey-to-quantum-intro-start']
${RK_QTM_SELECT_TARGET_SCREEN}      xpath=//*[@resource-id='rekey-to-quantum-select-target-screen' or @content-desc='rekey-to-quantum-select-target-screen']
${RK_QTM_CONFIRM_SCREEN}            xpath=//*[@resource-id='rekey-to-quantum-confirm-screen' or @content-desc='rekey-to-quantum-confirm-screen']
${RK_QTM_CONFIRM_CTA}               xpath=//*[@resource-id='rekey-to-quantum-confirm-cta' or @content-desc='rekey-to-quantum-confirm-cta']
${RK_QTM_UNDERFUNDED_NOTICE}        xpath=//*[@resource-id='rekey-to-quantum-underfunded-notice' or @content-desc='rekey-to-quantum-underfunded-notice']

# ── Warning sheets (previously untested) ──────────────────────────────────────
${RK_STD_PREV_REKEY_WARNING}        xpath=//*[@resource-id='rekey-to-standard-previous-rekey-warning-sheet' or @content-desc='rekey-to-standard-previous-rekey-warning-sheet']
${RK_QUANTUM_DOWNGRADE_WARNING}     xpath=//*[@resource-id='quantum-downgrade-warning-sheet' or @content-desc='quantum-downgrade-warning-sheet']
# ── Rekey to standard ──────────────────────────────────────────────────────────
${RK_STD_INTRO_SCREEN}              xpath=//*[@resource-id='rekey-to-standard-intro-screen' or @content-desc='rekey-to-standard-intro-screen']
${RK_STD_INTRO_START}               xpath=//*[@resource-id='rekey-to-standard-intro-start' or @content-desc='rekey-to-standard-intro-start']
${RK_STD_SELECT_TARGET_SCREEN}      xpath=//*[@resource-id='rekey-to-standard-select-target-screen' or @content-desc='rekey-to-standard-select-target-screen']
${RK_STD_CONFIRM_SCREEN}            xpath=//*[@resource-id='rekey-to-standard-confirm-screen' or @content-desc='rekey-to-standard-confirm-screen']
${RK_STD_CONFIRM_CTA}               xpath=//*[@resource-id='rekey-to-standard-confirm-cta' or @content-desc='rekey-to-standard-confirm-cta']
${RK_STD_UNDERFUNDED_NOTICE}        xpath=//*[@resource-id='rekey-to-standard-underfunded-notice' or @content-desc='rekey-to-standard-underfunded-notice']
${RK_STD_SUCCESS_SCREEN}            xpath=//*[@resource-id='rekey-to-standard-success-screen' or @content-desc='rekey-to-standard-success-screen']
${RK_STD_SUCCESS_DONE}              xpath=//*[@resource-id='rekey-to-standard-success-done' or @content-desc='rekey-to-standard-success-done']

# ── Rekey to shared (multisig) ─────────────────────────────────────────────────
${RK_SHR_INTRO_SCREEN}              xpath=//*[@resource-id='rekey-to-shared-intro-screen' or @content-desc='rekey-to-shared-intro-screen']
${RK_SHR_INTRO_START}               xpath=//*[@resource-id='rekey-to-shared-intro-start' or @content-desc='rekey-to-shared-intro-start']
${RK_SHR_SELECT_TARGET_SCREEN}      xpath=//*[@resource-id='rekey-to-shared-select-target-screen' or @content-desc='rekey-to-shared-select-target-screen']
${RK_SHR_CONFIRM_SCREEN}            xpath=//*[@resource-id='rekey-to-shared-confirm-screen' or @content-desc='rekey-to-shared-confirm-screen']
${RK_SHR_CONFIRM_CTA}               xpath=//*[@resource-id='rekey-to-shared-confirm-cta' or @content-desc='rekey-to-shared-confirm-cta']
${RK_SHR_SUCCESS_SCREEN}            xpath=//*[@resource-id='rekey-to-shared-success-screen' or @content-desc='rekey-to-shared-success-screen']
${RK_SHR_SUCCESS_DONE}              xpath=//*[@resource-id='rekey-to-shared-success-done' or @content-desc='rekey-to-shared-success-done']

# ── Rekey to ledger (hardware — ExcludeFromCI) ─────────────────────────────────
${RK_LDG_INTRO_SCREEN}              xpath=//*[@resource-id='rekey-to-ledger-intro-screen' or @content-desc='rekey-to-ledger-intro-screen']
${RK_LDG_INTRO_START}               xpath=//*[@resource-id='rekey-to-ledger-intro-start' or @content-desc='rekey-to-ledger-intro-start']
${RK_LDG_SELECT_TARGET_SCREEN}      xpath=//*[@resource-id='rekey-to-ledger-select-target-screen' or @content-desc='rekey-to-ledger-select-target-screen']
${RK_LDG_CONFIRM_SCREEN}            xpath=//*[@resource-id='rekey-to-ledger-confirm-screen' or @content-desc='rekey-to-ledger-confirm-screen']
${RK_LDG_SUCCESS_SCREEN}            xpath=//*[@resource-id='rekey-to-ledger-success-screen' or @content-desc='rekey-to-ledger-success-screen']
# ── Undo rekey ─────────────────────────────────────────────────────────────────
${RK_UNDO_CONFIRM_SCREEN}           xpath=//*[@resource-id='undo-rekey-confirm-screen' or @content-desc='undo-rekey-confirm-screen']
${RK_UNDO_CONFIRM_CTA}              xpath=//*[@resource-id='undo-rekey-confirm-cta' or @content-desc='undo-rekey-confirm-cta']
${RK_UNDO_UNDERFUNDED_NOTICE}       xpath=//*[@resource-id='undo-rekey-underfunded-notice' or @content-desc='undo-rekey-underfunded-notice']
${RK_UNDO_WARNING_SHEET}            xpath=//*[@resource-id='undo-rekey-warning-sheet' or @content-desc='undo-rekey-warning-sheet']
${RK_UNDO_SUCCESS_SCREEN}           xpath=//*[@resource-id='undo-rekey-success-screen' or @content-desc='undo-rekey-success-screen']
${RK_UNDO_SUCCESS_DONE}             xpath=//*[@resource-id='undo-rekey-success-done' or @content-desc='undo-rekey-success-done']

# ── Rescan rekeyed accounts ────────────────────────────────────────────────────
${RK_SCAN_SELECT_SCREEN}            xpath=//*[@resource-id='rescan-rekeyed-select-screen' or @content-desc='rescan-rekeyed-select-screen']
${RK_SCAN_SELECT_ALL}               xpath=//*[@resource-id='rescan-rekeyed-select-all-checkbox' or @content-desc='rescan-rekeyed-select-all-checkbox']
${RK_SCAN_ADD}                      xpath=//*[@resource-id='rescan-rekeyed-add' or @content-desc='rescan-rekeyed-add']
${RK_SCAN_SKIP}                     xpath=//*[@resource-id='rescan-rekeyed-skip' or @content-desc='rescan-rekeyed-skip']
${RK_SCAN_EMPTY}                    xpath=//*[@resource-id='rescan-rekeyed-empty' or @content-desc='rescan-rekeyed-empty']
${RK_SCAN_ERROR}                    xpath=//*[@resource-id='rescan-rekeyed-error' or @content-desc='rescan-rekeyed-error']
${RK_SCAN_PARTIAL_NOTICE}           xpath=//*[@resource-id='rescan-rekeyed-partial-notice' or @content-desc='rescan-rekeyed-partial-notice']
# Rows are `rescan-rekeyed-row-<address>` — match either exposure.
${RK_SCAN_ROW_ANY}                  xpath=//*[starts-with(@content-desc,'rescan-rekeyed-row-') or starts-with(@resource-id,'rescan-rekeyed-row-')]

# ── Target picker rows (AccountPicker rowTestIDPrefix='rekey-target-row') ──────
${RK_TARGET_ROW_ANY}                xpath=//*[starts-with(@content-desc,'rekey-target-row') or starts-with(@resource-id,'rekey-target-row')]

# ── Upstream fund-free slice (REK-*) — independent locators, distinct prefix ──
# Account-options rows that launch the rekey flows (touchables → resource-id or content-desc)
${REK_OPT_REKEY_TO_STANDARD}        xpath=//*[@resource-id='account_option_rekey-to-standard' or @content-desc='account_option_rekey-to-standard']
${REK_OPT_SCAN_REKEYED}             xpath=//*[@resource-id='account_option_scan-rekeyed' or @content-desc='account_option_scan-rekeyed']
# rekey-to-standard flow — accessible buttons + the underfunded PWText notice
${REK_INTRO_START}                  xpath=//*[@resource-id='rekey-to-standard-intro-start' or @content-desc='rekey-to-standard-intro-start']
${REK_TARGET_ROW_ANY}               xpath=//*[starts-with(@resource-id,'rekey-target-row') or starts-with(@content-desc,'rekey-target-row')]
${REK_CONFIRM_CTA}                  xpath=//*[@resource-id='rekey-to-standard-confirm-cta' or @content-desc='rekey-to-standard-confirm-cta']
${REK_UNDERFUNDED_NOTICE}           xpath=//*[@resource-id='rekey-to-standard-underfunded-notice' or @content-desc='rekey-to-standard-underfunded-notice']
# rescan-rekeyed — a fresh wallet (no rekeyed accounts) shows the empty state; tolerate either anchor.
# RescanRekeyedSelectScreen has FOUR render branches: loading (no testID), error, empty, select-list.
# REK_RESCAN_ANY deliberately omits the error state so a rescan that errored can never read as a pass.
${REK_RESCAN_ANY}                   xpath=//*[@resource-id='rescan-rekeyed-empty' or @content-desc='rescan-rekeyed-empty' or @resource-id='rescan-rekeyed-select-screen' or @content-desc='rescan-rekeyed-select-screen']
# Every terminal branch, error included. Wait on THIS so the screen is known to have settled, then
# assert the outcome — otherwise an errored rescan just burns the timeout and reports "element not
# found", which says nothing about what the app actually did.
${REK_RESCAN_TERMINAL}              xpath=//*[@resource-id='rescan-rekeyed-empty' or @content-desc='rescan-rekeyed-empty' or @resource-id='rescan-rekeyed-select-screen' or @content-desc='rescan-rekeyed-select-screen' or @resource-id='rescan-rekeyed-error' or @content-desc='rescan-rekeyed-error']
