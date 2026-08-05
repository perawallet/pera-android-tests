*** Settings ***
Documentation       Locators for the Rekey feature — Android. Fund-free slice: reach rekey-to-standard's
...                 confirm and assert the underfunded/blocked state on a zero-balance source (executing
...                 a rekey needs an on-chain fee → funded, out of scope), plus the rescan-rekeyed screen.
...                 Android testID exposure: PWScreen containers (rekey-to-standard-intro-screen /
...                 -confirm-screen / rescan-rekeyed-select-screen) are accessible:false → NOT queryable;
...                 anchor on the accessible BUTTONS (intro-start, confirm-cta) + the PWText notice.

Library             AppiumLibrary


*** Variables ***
# Account-options rows that launch the rekey flows (touchables → resource-id or content-desc)
${REK_OPT_REKEY_TO_STANDARD}    xpath=//*[@resource-id='account_option_rekey-to-standard' or @content-desc='account_option_rekey-to-standard']
${REK_OPT_SCAN_REKEYED}         xpath=//*[@resource-id='account_option_scan-rekeyed' or @content-desc='account_option_scan-rekeyed']
# rekey-to-standard flow — accessible buttons + the underfunded PWText notice
${REK_INTRO_START}              xpath=//*[@resource-id='rekey-to-standard-intro-start' or @content-desc='rekey-to-standard-intro-start']
${REK_TARGET_ROW_ANY}           xpath=//*[starts-with(@resource-id,'rekey-target-row') or starts-with(@content-desc,'rekey-target-row')]
${REK_CONFIRM_CTA}              xpath=//*[@resource-id='rekey-to-standard-confirm-cta' or @content-desc='rekey-to-standard-confirm-cta']
${REK_UNDERFUNDED_NOTICE}       xpath=//*[@resource-id='rekey-to-standard-underfunded-notice' or @content-desc='rekey-to-standard-underfunded-notice']
# rescan-rekeyed — a fresh wallet (no rekeyed accounts) shows the empty state; tolerate either anchor
${REK_RESCAN_ANY}               xpath=//*[@resource-id='rescan-rekeyed-empty' or @content-desc='rescan-rekeyed-empty' or @resource-id='rescan-rekeyed-select-screen' or @content-desc='rescan-rekeyed-select-screen']
