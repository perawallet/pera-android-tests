*** Settings ***
Library     AppiumLibrary


*** Variables ***
# Locators verified against the app source (modules/transactions/{send,receive}-funds) +
# testIDs added on app branch test/send-receive-testids. The earlier guessed locators
# (address_input / amount_input / asset_selector / transaction_confirm_button) did NOT exist.

# ─── Account overview entry (ButtonPanel funded / NoFundsButtonPanel unfunded) ───
${SR_SEND_BUTTON}                       accessibility_id=send_button
${SR_RECEIVE_BUTTON}                    accessibility_id=receive_button
${SR_MORE_BUTTON}                       xpath=//*[@resource-id='more_button' or @content-desc='more_button']
${SR_SHOW_QR_BUTTON}                    accessibility_id=show_qr_button

# ─── Receive flow ────────────────────────────────────────────────────────────
${SR_RECEIVE_QR_CODE}                   xpath=//*[@resource-id='receive_qr_code' or @content-desc='receive_qr_code']
${SR_RECEIVE_COPY_ADDRESS}              accessibility_id=receive_copy_address_button
${SR_RECEIVE_SHARE_ADDRESS}             accessibility_id=receive_share_address_button
# Receive account-selection rows (only when canSelectAccount, e.g. from Menu receive)
${SR_RECEIVE_ACCOUNT_ROW_ANY}           xpath=//*[starts-with(@content-desc,'receive_account_row-') or starts-with(@resource-id,'receive_account_row-')]

# ─── Send: asset selection ───────────────────────────────────────────────────
${SR_ASSET_ROW_ANY}                     xpath=//*[starts-with(@content-desc,'asset-list-item-')]

# ─── Send: amount entry (NumberPad — no free-text field) ─────────────────────
# Auto-opened transaction-info sheet that covers the NumberPad. No testID -> match by visible text.
${SR_SEND_INFO_UNDERSTAND}              xpath=//*[@text='I Understand']
${SR_INPUT_NEXT_BUTTON}                 accessibility_id=send_input_next_button
${SR_INPUT_MAX_BUTTON}                  accessibility_id=send_input_max_button
# The figure the user is about to send. send_input_amount sits on the PWView WRAPPING the
# amount (InputScreen.tsx) and carries an accessibilityLabel, so on Android it surfaces as a
# resource-id with the label - not the digits - in content-desc. The digits live in a Text
# BELOW it, so read the descendant rather than the container, which has no text of its own.
${SR_INPUT_AMOUNT_TEXT}                 xpath=//*[@resource-id='send_input_amount']//*[string-length(@text)>0]
${SR_INPUT_NOTE_BUTTON}                 accessibility_id=send_input_note_button
# NumberPad keys: accessibility_id=numpad_key_<digit> | numpad_key_decimal | numpad_key_delete

# ─── Send: destination ───────────────────────────────────────────────────────
${SR_ADDRESS_SEARCH_INPUT}              accessibility_id=address_search_input
${SR_ADDRESS_ADD_ICON}                  xpath=//*[@resource-id='address-search-add-icon' or @content-desc='address-search-add-icon']
${SR_ACCOUNT_RESULT_ROW_ANY}            xpath=//*[starts-with(@content-desc,'account_result_row_')]

# ─── Send: confirmation ──────────────────────────────────────────────────────
${SR_SEND_CONFIRM_SLIDE}                accessibility_id=send_confirm_button
# Confirmation values. Unlike send_input_amount, send_confirm_amount lands on a TEXT node:
# AssetAmount forwards it to CurrencyAmount, which spreads {...rest} onto a PWText in EVERY
# render branch, never onto the container - so this reads directly with Get Text.
${SR_CONFIRM_AMOUNT}                    xpath=//*[@resource-id='send_confirm_amount' or @content-desc='send_confirm_amount']
# The recipient testID is on the touchable WRAPPING AddressDisplay, which renders the account
# name plus the 5...5 truncated address beneath it, so read its descendant text. Scoped to the
# recipient on purpose: this suite self-sends, so the sender row shows the SAME address and a
# page-wide address match would pass even if the destination were wrong.
${SR_CONFIRM_RECIPIENT_TEXT}            xpath=//*[@resource-id='send_confirm_recipient' or @content-desc='send_confirm_recipient']//*[string-length(@text)>0]
${SR_ARC59_CONFIRM_SLIDE}               accessibility_id=arc59_send_confirm_slide
${SR_ARC59_GO_BACK}                     accessibility_id=arc59_go_back_button
${SR_CLOSE_ACCOUNT_WARNING}             accessibility_id=close_account_warning
# RecipientWarning renders one generic box for any ChainNotice - below-MBR included - under
# the single id recipient_warning. There is no per-notice id, so assert the warning is shown
# and read its text for which notice it is.
${SR_RECIPIENT_BELOW_MBR_WARNING}       xpath=//*[@resource-id='recipient_warning' or @content-desc='recipient_warning']

# ─── Send: add-note sheet ────────────────────────────────────────────────────
${SR_ADD_NOTE_INPUT}                    accessibility_id=add_note_input
${SR_ADD_NOTE_DONE}                     accessibility_id=add_note_done_button

# ─── Send: express (local unopted asset) ─────────────────────────────────────
${SR_EXPRESS_CONTINUE}                  accessibility_id=express_continue_button
${SR_EXPRESS_DONT_SHOW}                 accessibility_id=express_dont_show_button

# ─── Send: terminal screens (PWResultView -> <testID>-primary / -link) ───────
${SR_SUCCESS_DONE}                      accessibility_id=send_success-primary
${SR_SUCCESS_EXPLORER}                  accessibility_id=send_success-link
${SR_INSUFFICIENT_DONE}                 accessibility_id=send_insufficient_balance-primary
