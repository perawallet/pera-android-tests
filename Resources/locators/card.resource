*** Settings ***
Library     AppiumLibrary


*** Variables ***
# Pera Card locators — Android. The card module's testIDs land on resource-id with an EMPTY
# content-desc, so accessibility_id is blind here (the same exposure that broke the onboarding
# locators); every value below is the dual resource-id/content-desc xpath. iOS keeps
# accessibility_id in its own repo copy.
#
# TIER 1 ONLY (backend-free): activation entry, intro, sign-in/forgot entry + validation, and the
# onboarding email entry. Dashboard, money, and the deeper onboarding locators are intentionally
# NOT here yet — they need a Baanx sandbox session (see docs/PERA_CARD_AUTOMATION_PLAN.md).

# Activation entry — inside the account switcher (shown only when enable_pera_card is on)
${CARD_ACTIVATE_BUTTON}             xpath=//*[@resource-id='pera_card_activate_button' or @content-desc='pera_card_activate_button']
${CARD_CONNECTED_ROW}               xpath=//*[@resource-id='pera_card_connected_row' or @content-desc='pera_card_connected_row']

# Intro screen (no screen-root testID ships yet — the create button is the reliable sentinel)
${CARD_INTRO_CREATE_BUTTON}         xpath=//*[@resource-id='pera_card_intro_create_button' or @content-desc='pera_card_intro_create_button']
${CARD_INTRO_LOGIN_BUTTON}          xpath=//*[@resource-id='pera_card_intro_login_button' or @content-desc='pera_card_intro_login_button']
${CARD_INTRO_LEARN_MORE}            xpath=//*[@resource-id='pera_card_intro_learn_more' or @content-desc='pera_card_intro_learn_more']

# Sign-in
${CARD_SIGN_IN_SCREEN}              xpath=//*[@resource-id='card-sign-in' or @content-desc='card-sign-in']
${CARD_SIGN_IN_EMAIL}               xpath=//*[@resource-id='card-sign-in-email-input' or @content-desc='card-sign-in-email-input']
${CARD_SIGN_IN_PASSWORD}            xpath=//*[@resource-id='card-sign-in-password-input' or @content-desc='card-sign-in-password-input']
${CARD_SIGN_IN_FORGOT}              xpath=//*[@resource-id='card-sign-in-forgot-password' or @content-desc='card-sign-in-forgot-password']
${CARD_SIGN_IN_SUBMIT}              xpath=//*[@resource-id='card-sign-in-submit' or @content-desc='card-sign-in-submit']

# Forgot password
${CARD_FORGOT_SCREEN}               xpath=//*[@resource-id='card-forgot-password' or @content-desc='card-forgot-password']
${CARD_FORGOT_EMAIL}                xpath=//*[@resource-id='card-forgot-password-email-input' or @content-desc='card-forgot-password-email-input']
${CARD_FORGOT_SUBMIT}               xpath=//*[@resource-id='card-forgot-password-submit' or @content-desc='card-forgot-password-submit']

# Onboarding — email entry (first onboarding screen; deeper screens need backend)
${CARD_ONB_EMAIL_INPUT}             xpath=//*[@resource-id='card-onboarding-email-input' or @content-desc='card-onboarding-email-input']
${CARD_ONB_COUNTRY_FIELD}           xpath=//*[@resource-id='card-onboarding-country-field' or @content-desc='card-onboarding-country-field']
${CARD_ONB_EMAIL_CONFIRM}           xpath=//*[@resource-id='card-onboarding-email-confirm' or @content-desc='card-onboarding-email-confirm']

# Test data
${CARD_TEST_EMAIL}                  qa.peracard@example.com

# ============================================================================
# TIER 3 — money flows (dashboard -> add funds / withdraw / wallet balance).
# These only run with an authenticated Baanx sandbox card (the dashboard sits
# behind a session guard), so the suite SKIPS without one. Cases assert disabled
# / empty states and displayed values ONLY — they never tap a deposit / withdraw
# / confirm control, because every one of those moves real funds to or from the
# card escrow (NOT a KQB4<->46BWX send). Some values reference testIDs still in
# the test/pera-card-testids app PR; they resolve structurally and light up once
# that PR merges. See docs/PERA_CARD_AUTOMATION_PLAN.md.
# ============================================================================

# Dashboard entry + action buttons
${CARD_DASH_SCREEN}                 xpath=//*[@resource-id='pera_card_account_screen' or @content-desc='pera_card_account_screen']
${CARD_DASH_ADD_FUNDS}              xpath=//*[@resource-id='pera_card_add_funds_button' or @content-desc='pera_card_add_funds_button']
${CARD_DASH_WITHDRAW}               xpath=//*[@resource-id='pera_card_withdraw_button' or @content-desc='pera_card_withdraw_button']
${CARD_DASH_REWARDS_ROW}            xpath=//*[@resource-id='pera_card_rewards_row' or @content-desc='pera_card_rewards_row']
${CARD_DASH_SHOW_ALL_TX}            xpath=//*[@resource-id='pera_card_show_all_transactions' or @content-desc='pera_card_show_all_transactions']

# Add Funds
${CARD_ADD_FUNDS_SCREEN}            xpath=//*[@resource-id='card-add-funds' or @content-desc='card-add-funds']
${CARD_ADD_FUNDS_AMOUNT}            xpath=//*[@resource-id='card-add-funds-amount' or @content-desc='card-add-funds-amount']
${CARD_ADD_FUNDS_ASSET_SEL}         xpath=//*[@resource-id='card-add-funds-asset-selector' or @content-desc='card-add-funds-asset-selector']
${CARD_ADD_FUNDS_RATE}              xpath=//*[@resource-id='card-add-funds-rate' or @content-desc='card-add-funds-rate']
${CARD_ADD_FUNDS_DEPOSIT_BTN}       xpath=//*[@resource-id='card_add_funds_deposit_button' or @content-desc='card_add_funds_deposit_button']

# Confirm Swap (value testIDs land with the app testID PR)
${CARD_SWAP_SCREEN}                 xpath=//*[@resource-id='card-confirm-swap' or @content-desc='card-confirm-swap']
${CARD_SWAP_PAY}                    xpath=//*[@resource-id='card-confirm-swap-pay' or @content-desc='card-confirm-swap-pay']
${CARD_SWAP_RECEIVE}                xpath=//*[@resource-id='card-confirm-swap-receive' or @content-desc='card-confirm-swap-receive']
${CARD_SWAP_PERA_FEE}               xpath=//*[@resource-id='card-confirm-swap-pera-fee' or @content-desc='card-confirm-swap-pera-fee']
${CARD_SWAP_CONFIRM_BTN}            xpath=//*[@resource-id='card_confirm_swap_button' or @content-desc='card_confirm_swap_button']

# Withdraw + its confirmation sheet
${CARD_WD_TO_ACCOUNT}               xpath=//*[@resource-id='card-withdraw-to-account' or @content-desc='card-withdraw-to-account']
${CARD_WD_AMOUNT}                   xpath=//*[@resource-id='card-withdraw-amount' or @content-desc='card-withdraw-amount']
${CARD_WD_PENDING_HINT}             xpath=//*[@resource-id='card-withdraw-pending-hint' or @content-desc='card-withdraw-pending-hint']
${CARD_WD_BUTTON}                   xpath=//*[@resource-id='card_withdraw_button' or @content-desc='card_withdraw_button']
${CARD_WD_CONFIRM_SHEET}            xpath=//*[@resource-id='card_withdraw_confirmation_sheet' or @content-desc='card_withdraw_confirmation_sheet']
${CARD_WD_CONFIRM_BTN}              xpath=//*[@resource-id='card_withdraw_confirm_button' or @content-desc='card_withdraw_confirm_button']
${CARD_WD_CLOSE_BTN}                xpath=//*[@resource-id='card_withdraw_close_button' or @content-desc='card_withdraw_close_button']

# Withdraw status
${CARD_WD_STATUS_SCREEN}            xpath=//*[@resource-id='card-withdraw-status' or @content-desc='card-withdraw-status']
${CARD_WD_STATUS_AMOUNT}            xpath=//*[@resource-id='card-withdraw-status-amount' or @content-desc='card-withdraw-status-amount']
${CARD_WD_STATUS_NONE}              xpath=//*[@resource-id='card-withdraw-status-none' or @content-desc='card-withdraw-status-none']

# Wallet balance (rewards / refunds)
${CARD_WALLET_AMOUNT}               xpath=//*[@resource-id='card-wallet-balance-amount' or @content-desc='card-wallet-balance-amount']
${CARD_WALLET_CLAIM_CTA}            xpath=//*[@resource-id='card-wallet-balance-claim-cta' or @content-desc='card-wallet-balance-claim-cta']

# Shared NumberPad (the only amount entry in every card money flow)
${NUMPAD_1}                         xpath=//*[@resource-id='numpad_key_1' or @content-desc='numpad_key_1']
${NUMPAD_0}                         xpath=//*[@resource-id='numpad_key_0' or @content-desc='numpad_key_0']
${NUMPAD_DELETE}                    xpath=//*[@resource-id='numpad_key_delete' or @content-desc='numpad_key_delete']

# ---- Tier 3 dashboard / card management (read-only asserts; never freeze/report-confirm) ----
# Most of these ship already; the tab buttons + account-details sheet are in the app testID PR.
${CARD_DASH_MORE}                   xpath=//*[@resource-id='pera_card_account_more_button' or @content-desc='pera_card_account_more_button']
# The card Overview/Details tabs have no testID yet (PWTabView doesn't thread
# one — app infra TODO), so fall back to the visible tab label.
${CARD_TAB_OVERVIEW}                xpath=//*[@resource-id='pera_card_tab_overview' or @content-desc='pera_card_tab_overview' or @text='Overview']
${CARD_TAB_DETAILS}                 xpath=//*[@resource-id='pera_card_tab_details' or @content-desc='pera_card_tab_details' or @text='Card Details']
${CARD_REVEAL_BTN}                  xpath=//*[@resource-id='pera_card_reveal_button' or @content-desc='pera_card_reveal_button']
${CARD_FUNDING_ACCOUNT_ROW}         xpath=//*[@resource-id='pera_card_funding_account_row' or @content-desc='pera_card_funding_account_row']
${CARD_ACCOUNTS_DETAILS_ROW}        xpath=//*[@resource-id='pera_card_accounts_details_row' or @content-desc='pera_card_accounts_details_row']
${CARD_SET_PIN_ROW}                 xpath=//*[@resource-id='pera_card_set_pin_row' or @content-desc='pera_card_set_pin_row']
${CARD_FREEZE_ROW}                  xpath=//*[@resource-id='pera_card_freeze_row' or @content-desc='pera_card_freeze_row']
${CARD_REPORT_LOST_ROW}             xpath=//*[@resource-id='pera_card_report_lost_row' or @content-desc='pera_card_report_lost_row']
${CARD_REPORT_SUSPICIOUS_ROW}       xpath=//*[@resource-id='pera_card_report_suspicious_row' or @content-desc='pera_card_report_suspicious_row']
${CARD_ACCOUNT_DETAILS_SHEET}       xpath=//*[@resource-id='card_account_details_sheet' or @content-desc='card_account_details_sheet']
${CARD_TX_SCREEN}                   xpath=//*[@resource-id='card_transactions_screen' or @content-desc='card_transactions_screen']
${CARD_TX_EMPTY}                    xpath=//*[@resource-id='card_transactions_empty' or @content-desc='card_transactions_empty']
