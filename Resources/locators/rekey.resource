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
${RK_OPT_TO_LEDGER}                 xpath=//*[@resource-id='account_option_rekey-to-ledger' or @content-desc='account_option_rekey-to-ledger']
${RK_OPT_SCAN_REKEYED}              xpath=//*[@resource-id='account_option_scan-rekeyed' or @content-desc='account_option_scan-rekeyed']
# ── Rekey to standard ──────────────────────────────────────────────────────────
${RK_STD_INTRO_SCREEN}              xpath=//*[@resource-id='rekey-to-standard-intro-screen' or @content-desc='rekey-to-standard-intro-screen']
${RK_STD_INTRO_START}               accessibility_id=rekey-to-standard-intro-start
${RK_STD_SELECT_TARGET_SCREEN}      xpath=//*[@resource-id='rekey-to-standard-select-target-screen' or @content-desc='rekey-to-standard-select-target-screen']
${RK_STD_CONFIRM_SCREEN}            xpath=//*[@resource-id='rekey-to-standard-confirm-screen' or @content-desc='rekey-to-standard-confirm-screen']
${RK_STD_CONFIRM_CTA}               accessibility_id=rekey-to-standard-confirm-cta
${RK_STD_UNDERFUNDED_NOTICE}        xpath=//*[@resource-id='rekey-to-standard-underfunded-notice' or @content-desc='rekey-to-standard-underfunded-notice']
${RK_STD_SUCCESS_SCREEN}            xpath=//*[@resource-id='rekey-to-standard-success-screen' or @content-desc='rekey-to-standard-success-screen']
${RK_STD_SUCCESS_DONE}              accessibility_id=rekey-to-standard-success-done

# ── Rekey to shared (multisig) ─────────────────────────────────────────────────
${RK_SHR_INTRO_SCREEN}              xpath=//*[@resource-id='rekey-to-shared-intro-screen' or @content-desc='rekey-to-shared-intro-screen']
${RK_SHR_INTRO_START}               accessibility_id=rekey-to-shared-intro-start
${RK_SHR_SELECT_TARGET_SCREEN}      xpath=//*[@resource-id='rekey-to-shared-select-target-screen' or @content-desc='rekey-to-shared-select-target-screen']
${RK_SHR_CONFIRM_SCREEN}            xpath=//*[@resource-id='rekey-to-shared-confirm-screen' or @content-desc='rekey-to-shared-confirm-screen']
${RK_SHR_CONFIRM_CTA}               accessibility_id=rekey-to-shared-confirm-cta
${RK_SHR_SUCCESS_SCREEN}            xpath=//*[@resource-id='rekey-to-shared-success-screen' or @content-desc='rekey-to-shared-success-screen']
${RK_SHR_SUCCESS_DONE}              accessibility_id=rekey-to-shared-success-done

# ── Rekey to ledger (hardware — ExcludeFromCI) ─────────────────────────────────
${RK_LDG_INTRO_SCREEN}              xpath=//*[@resource-id='rekey-to-ledger-intro-screen' or @content-desc='rekey-to-ledger-intro-screen']
${RK_LDG_INTRO_START}               accessibility_id=rekey-to-ledger-intro-start
${RK_LDG_SELECT_TARGET_SCREEN}      xpath=//*[@resource-id='rekey-to-ledger-select-target-screen' or @content-desc='rekey-to-ledger-select-target-screen']
${RK_LDG_CONFIRM_SCREEN}            xpath=//*[@resource-id='rekey-to-ledger-confirm-screen' or @content-desc='rekey-to-ledger-confirm-screen']
${RK_LDG_SUCCESS_SCREEN}            xpath=//*[@resource-id='rekey-to-ledger-success-screen' or @content-desc='rekey-to-ledger-success-screen']
# ── Undo rekey ─────────────────────────────────────────────────────────────────
${RK_UNDO_CONFIRM_SCREEN}           xpath=//*[@resource-id='undo-rekey-confirm-screen' or @content-desc='undo-rekey-confirm-screen']
${RK_UNDO_CONFIRM_CTA}              accessibility_id=undo-rekey-confirm-cta
${RK_UNDO_UNDERFUNDED_NOTICE}       xpath=//*[@resource-id='undo-rekey-underfunded-notice' or @content-desc='undo-rekey-underfunded-notice']
${RK_UNDO_WARNING_SHEET}            xpath=//*[@resource-id='undo-rekey-warning-sheet' or @content-desc='undo-rekey-warning-sheet']
${RK_UNDO_SUCCESS_SCREEN}           xpath=//*[@resource-id='undo-rekey-success-screen' or @content-desc='undo-rekey-success-screen']
${RK_UNDO_SUCCESS_DONE}             accessibility_id=undo-rekey-success-done

# ── Rescan rekeyed accounts ────────────────────────────────────────────────────
${RK_SCAN_SELECT_SCREEN}            xpath=//*[@resource-id='rescan-rekeyed-select-screen' or @content-desc='rescan-rekeyed-select-screen']
${RK_SCAN_SELECT_ALL}               accessibility_id=rescan-rekeyed-select-all-checkbox
${RK_SCAN_ADD}                      accessibility_id=rescan-rekeyed-add
${RK_SCAN_SKIP}                     accessibility_id=rescan-rekeyed-skip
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
# rescan-rekeyed — a fresh wallet (no rekeyed accounts) shows the empty state; tolerate either anchor
${REK_RESCAN_ANY}                   xpath=//*[@resource-id='rescan-rekeyed-empty' or @content-desc='rescan-rekeyed-empty' or @resource-id='rescan-rekeyed-select-screen' or @content-desc='rescan-rekeyed-select-screen']
