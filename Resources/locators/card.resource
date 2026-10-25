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
${CARD_ACTIVATE_BUTTON}         xpath=//*[@resource-id='pera_card_activate_button' or @content-desc='pera_card_activate_button']
${CARD_CONNECTED_ROW}           xpath=//*[@resource-id='pera_card_connected_row' or @content-desc='pera_card_connected_row']

# Intro screen (no screen-root testID ships yet — the create button is the reliable sentinel)
${CARD_INTRO_CREATE_BUTTON}     xpath=//*[@resource-id='pera_card_intro_create_button' or @content-desc='pera_card_intro_create_button']
${CARD_INTRO_LOGIN_BUTTON}      xpath=//*[@resource-id='pera_card_intro_login_button' or @content-desc='pera_card_intro_login_button']
${CARD_INTRO_LEARN_MORE}        xpath=//*[@resource-id='pera_card_intro_learn_more' or @content-desc='pera_card_intro_learn_more']

# Sign-in
${CARD_SIGN_IN_SCREEN}          xpath=//*[@resource-id='card-sign-in' or @content-desc='card-sign-in']
${CARD_SIGN_IN_EMAIL}           xpath=//*[@resource-id='card-sign-in-email-input' or @content-desc='card-sign-in-email-input']
${CARD_SIGN_IN_PASSWORD}        xpath=//*[@resource-id='card-sign-in-password-input' or @content-desc='card-sign-in-password-input']
${CARD_SIGN_IN_FORGOT}          xpath=//*[@resource-id='card-sign-in-forgot-password' or @content-desc='card-sign-in-forgot-password']
${CARD_SIGN_IN_SUBMIT}          xpath=//*[@resource-id='card-sign-in-submit' or @content-desc='card-sign-in-submit']

# Forgot password
${CARD_FORGOT_SCREEN}           xpath=//*[@resource-id='card-forgot-password' or @content-desc='card-forgot-password']
${CARD_FORGOT_EMAIL}            xpath=//*[@resource-id='card-forgot-password-email-input' or @content-desc='card-forgot-password-email-input']
${CARD_FORGOT_SUBMIT}           xpath=//*[@resource-id='card-forgot-password-submit' or @content-desc='card-forgot-password-submit']

# Onboarding — email entry (first onboarding screen; deeper screens need backend)
${CARD_ONB_EMAIL_INPUT}         xpath=//*[@resource-id='card-onboarding-email-input' or @content-desc='card-onboarding-email-input']
${CARD_ONB_COUNTRY_FIELD}       xpath=//*[@resource-id='card-onboarding-country-field' or @content-desc='card-onboarding-country-field']
${CARD_ONB_EMAIL_CONFIRM}       xpath=//*[@resource-id='card-onboarding-email-confirm' or @content-desc='card-onboarding-email-confirm']

# Test data
${CARD_TEST_EMAIL}              qa.peracard@example.com
