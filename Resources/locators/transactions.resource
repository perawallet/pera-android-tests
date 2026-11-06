*** Settings ***
Documentation       Locators for Transactions/Activity + Notifications — Android. Fund-free surface:
...                 the account History tab empty-state, Overview/NFTs/History tab switching, and the
...                 notifications center (bell -> Messages screen). Transaction rows / detail need a
...                 funded account with history (see TransactionsExecutionTest). Android exposes
...                 container testIDs as resource-id; touchables as accessibility_id.

Library             AppiumLibrary


*** Variables ***
# account_selection_button exposes as a bare resource-id with an EMPTY content-desc on the
# redesigned Home, so accessibility_id is blind to it - proven on device 2026-11-06: in one run
# the session setup found Home through this dual xpath while the swap suite's accessibility_id
# form timed out twice on the same screen.
${TX_ACCOUNT_SELECTION}         xpath=//*[@resource-id='account_selection_button' or @content-desc='account_selection_button']
# more_button is an icon button: the redesigned main staging build exposes it as resource-id with an
# EMPTY content-desc (device-verified in the accounts suite 2026-10-29), so accessibility_id is blind.
# This suite HARD-waits on it (Open History Tab / Verify Account Tabs Switch), so a blind form sinks
# TX-01/TX-02. Dual-xpath matches the id whether it lands on resource-id or content-desc.
${TX_MORE_BUTTON}               xpath=//*[@resource-id='more_button' or @content-desc='more_button']
# In-screen material-top tabs on the account detail (Overview / NFTs / History) — no testID; tapped
# by their visible label (like the bottom-nav labels). Match content-desc/text as a fallback.
${TX_OVERVIEW_TAB}              xpath=//*[@content-desc='Overview' or @text='Overview']
${TX_NFTS_TAB}                  xpath=//*[@resource-id='tab_nfts' or @content-desc='tab_nfts' or @content-desc='NFTs' or @text='NFTs']
${TX_HISTORY_TAB}               xpath=//*[@resource-id='tab_history' or @content-desc='tab_history' or @content-desc='History' or @text='History']
${TX_HISTORY_EMPTY_TEXT}        xpath=//*[contains(@text,'No transactions found') or contains(@content-desc,'No transactions found')]
# NFT tab empty state — body "Welcome to your NFT Gallery! ..." (distinctive; the title is just "NFTs").
${TX_NFT_EMPTY_TEXT}            xpath=//*[contains(@text,'NFT Gallery') or contains(@content-desc,'NFT Gallery')]
# Notifications center — notifications_icon is the tappable touchable (raw testID). Messages screen
# has an Inbox tab (inbox_screen / inbox_empty_state) + a Notifications tab (empty text).
${TX_NOTIFICATIONS_ICON}        xpath=//*[@resource-id='notifications_icon' or @content-desc='notifications_icon']
${TX_INBOX_SCREEN}              xpath=//*[@resource-id='inbox_screen' or @content-desc='inbox_screen']
${TX_INBOX_EMPTY}               xpath=//*[@resource-id='inbox_empty_state' or @content-desc='inbox_empty_state']
${TX_NOTIF_EMPTY_TEXT}          xpath=//*[contains(@text,'No current notifications') or contains(@content-desc,'No current notifications')]
${TX_MESSAGES_ANY}              xpath=//*[@resource-id='inbox_screen' or @content-desc='inbox_screen' or contains(@text,'Notifications') or contains(@text,'Inbox')]
# Messages tab pager can default to the Notifications tab (unread notifications) -> tap tab_inbox to
# bring inbox_screen on-screen. Tab bar is always present once Messages loads.
${TX_INBOX_TAB}                 xpath=//*[@resource-id='tab_inbox' or @content-desc='tab_inbox' or @text='Inbox' or @content-desc='Inbox']

# --- Transaction detail (PERA-4686 transaction_row_* + existing transaction_details_screen) ---
${TX_ROW_ANY}                   xpath=//*[starts-with(@resource-id,'transaction_row_') or starts-with(@content-desc,'transaction_row_')]
${TX_DETAILS_SCREEN}            xpath=//*[@resource-id='transaction_details_screen' or @content-desc='transaction_details_screen']
# Payment-detail field rows (testID-only, KeyValueRow/PWButton). TX-D2.
${TX_DETAIL_AMOUNT}             xpath=//*[@resource-id='transaction_detail_amount' or @content-desc='transaction_detail_amount']
${TX_DETAIL_FROM}               xpath=//*[@resource-id='transaction_detail_from' or @content-desc='transaction_detail_from']
${TX_DETAIL_TO}                 xpath=//*[@resource-id='transaction_detail_to' or @content-desc='transaction_detail_to']
${TX_DETAIL_FEE}                xpath=//*[@resource-id='transaction_detail_fee' or @content-desc='transaction_detail_fee']
${TX_DETAIL_EXPLORER}           xpath=//*[@resource-id='transaction_detail_explorer' or @content-desc='transaction_detail_explorer']
# --- Notifications / Inbox rows (PERA-4686 NEW testIDs: notification_row_<id> + asa_inbox_item) ---
${TX_NOTIFICATION_ROW_ANY}      xpath=//*[starts-with(@resource-id,'notification_row_') or starts-with(@content-desc,'notification_row_')]
${TX_ASA_INBOX_ITEM}            xpath=//*[@resource-id='asa_inbox_item' or @content-desc='asa_inbox_item']
${TX_NOTIFICATIONS_TAB}         xpath=//*[@text='Notifications' or @content-desc='Notifications']
