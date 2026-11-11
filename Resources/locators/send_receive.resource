*** Settings ***
Library     AppiumLibrary


*** Variables ***
# Locators verified against the app source (modules/transactions/{send,receive}-funds) +
# testIDs added on app branch test/send-receive-testids. The earlier guessed locators
# (address_input / amount_input / asset_selector / transaction_confirm_button) did NOT exist.

# ─── Account overview entry (ButtonPanel funded / NoFundsButtonPanel unfunded) ───
# Android exposes these testIDs as resource-id with an EMPTY content-desc, so a bare
# accessibility_id= is blind to them. MEASURED on the current-main build: a page-source
# dump listed send_button and receive_button among the resource-ids and NOT among the
# content-descs, while the funded panel was plainly on screen showing 1,056.13 ALGO - so
# the setup failed waiting for a button that was right there. Dual xpath can only widen
# the match, never narrow it, which is why every one of these is converted rather than
# only the two that were caught.
${SR_SEND_BUTTON}                       xpath=//*[@resource-id='send_button' or @content-desc='send_button']
${SR_RECEIVE_BUTTON}                    xpath=//*[@resource-id='receive_button' or @content-desc='receive_button']
${SR_MORE_BUTTON}                       xpath=//*[@resource-id='more_button' or @content-desc='more_button']
${SR_SHOW_QR_BUTTON}                    xpath=//*[@resource-id='show_qr_button' or @content-desc='show_qr_button']

# ─── Receive flow ────────────────────────────────────────────────────────────
${SR_RECEIVE_QR_CODE}                   xpath=//*[@resource-id='receive_qr_code' or @content-desc='receive_qr_code']
${SR_RECEIVE_COPY_ADDRESS}              xpath=//*[@resource-id='receive_copy_address_button' or @content-desc='receive_copy_address_button']
${SR_RECEIVE_SHARE_ADDRESS}             xpath=//*[@resource-id='receive_share_address_button' or @content-desc='receive_share_address_button']
# Receive account-selection rows (only when canSelectAccount, e.g. from Menu receive)
${SR_RECEIVE_ACCOUNT_ROW_ANY}           xpath=//*[starts-with(@content-desc,'receive_account_row-') or starts-with(@resource-id,'receive_account_row-')]

# ─── Send: asset selection ───────────────────────────────────────────────────
${SR_ASSET_ROW_ANY}                     xpath=//*[starts-with(@content-desc,'asset-list-item-') or starts-with(@resource-id,'asset-list-item-')]

# ─── Send: amount entry (NumberPad — no free-text field) ─────────────────────
# Auto-opened transaction-info sheet that covers the NumberPad. No testID -> match by visible text.
${SR_SEND_INFO_UNDERSTAND}              xpath=//*[@text='I Understand']
# A new first step in BOTH money flows: SendFundsRoutes and useReceiveFundsRoutes now choose
# ChainSelection as the INITIAL route whenever `needsChainSelection(options)` holds, which is
# `options.length > 1 || options.some(o => !o.isEnabled)` — true for a Universal wallet with any
# EVM chain listed, enabled or not. So Send no longer opens on asset selection and Receive no
# longer opens on the QR view.
# ChainSelectionList composes `${testIDPrefix}_row_${chainId}`, and ALGORAND_CHAIN_ID is the
# literal 'algorand'. Pinned to Algorand on purpose: tapping "whatever row is first" on a money
# flow could pick an EVM chain and send on the wrong network.
${SR_SEND_CHAIN_ALGORAND}               xpath=//*[@resource-id='send_chain_row_algorand' or @content-desc='send_chain_row_algorand']
${SR_RECEIVE_CHAIN_ALGORAND}            xpath=//*[@resource-id='receive_chain_row_algorand' or @content-desc='receive_chain_row_algorand']
${SR_INPUT_NEXT_BUTTON}                 xpath=//*[@resource-id='send_input_next_button' or @content-desc='send_input_next_button']
${SR_INPUT_MAX_BUTTON}                  xpath=//*[@resource-id='send_input_max_button' or @content-desc='send_input_max_button']
# The figure the user is about to send. MEASURED on device 2026-11-10 (Galaxy S24 / uiautomator2)
# rather than reasoned about, because the obvious reading of the JSX is wrong. send_input_amount
# sits on the PWView wrapping the amount (InputScreen.tsx) and carries an accessibilityLabel, so:
#    * it surfaces as resource-id with content-desc="Amount" - the LABEL, never the digits;
#    * it is dumped as a LEAF. The accessibilityLabel makes it an accessibility leaf, so its
#    children are not in the tree at all - a descendant xpath matches nothing, which is not the
#    same as the element being absent, and cost a device run to tell apart.
# The digits are a SIBLING TextView at identical bounds, and CurrencyAmount keeps the whole
# figure in ONE Text ("One Text holds every part"), so the first following TextView is the
# complete amount, not a fragment of it.
${SR_INPUT_AMOUNT_TEXT}                 xpath=//*[@resource-id='send_input_amount']/following-sibling::android.widget.TextView[1]
${SR_INPUT_NOTE_BUTTON}                 xpath=//*[@resource-id='send_input_note_button' or @content-desc='send_input_note_button']
# NumberPad keys: accessibility_id=numpad_key_<digit> | numpad_key_decimal | numpad_key_delete

# ─── Send: destination ───────────────────────────────────────────────────────
${SR_ADDRESS_SEARCH_INPUT}              xpath=//*[@resource-id='address_search_input' or @content-desc='address_search_input']
${SR_ADDRESS_ADD_ICON}                  xpath=//*[@resource-id='address-search-add-icon' or @content-desc='address-search-add-icon']
${SR_ACCOUNT_RESULT_ROW_ANY}            xpath=//*[starts-with(@content-desc,'account_result_row_') or starts-with(@resource-id,'account_result_row_')]

# ─── Send: confirmation ──────────────────────────────────────────────────────
# Gates the send router puts BEFORE it navigates anywhere. useSendDestinationRouter screens
# every recipient first (screenRecipient); if the user does not approve, it calls
# setDestination(undefined) and simply returns - no navigation and no error - so a suite waiting
# for the confirmation screen waits for something that was never pushed. The acknowledgement must
# be ticked before Continue enables (isConfirmDisabled={!isAcknowledged}).
${SR_POISONING_WARNING}                 xpath=//*[@resource-id='address_poisoning_warning' or @content-desc='address_poisoning_warning']
${SR_POISONING_ACKNOWLEDGE}             xpath=//*[@resource-id='address_poisoning_acknowledge' or @content-desc='address_poisoning_acknowledge']
${SR_POISONING_CONTINUE}                xpath=//*[@resource-id='address_poisoning_continue' or @content-desc='address_poisoning_continue']
${SR_SEND_CONFIRM_SLIDE}                xpath=//*[@resource-id='send_confirm_button' or @content-desc='send_confirm_button']
# Confirmation values. Unlike send_input_amount, send_confirm_amount lands on a TEXT node:
# AssetAmount forwards it to CurrencyAmount, which spreads {...rest} onto a PWText in EVERY
# render branch, never onto the container - so this reads directly with Get Text.
${SR_CONFIRM_AMOUNT}                    xpath=//*[@resource-id='send_confirm_amount' or @content-desc='send_confirm_amount']
# The recipient row, and the sheet it opens. DEVICE-MEASURED 2026-11-11: the sibling read that
# used to be here matched nothing. send_confirm_recipient sits on a PWTouchableOpacity carrying
# accessibilityRole='button' and an accessibilityHint, which makes it an accessibility LEAF, and
# AddressDisplay is its CHILD, not its sibling - so neither a following-sibling nor a descendant
# xpath can reach the text. That locator was built on an assumption, and the device disproved it.
#
# The app's own affordance is better than any read of that row: tapping it opens a sheet whose
# PWText holds the address in FULL (unnamedAddressFormat='full' on the row, and the sheet is what
# the app's integration spec asserts on). So the recipient is checked by exact equality against
# the whole 58-character address instead of a 5...5 truncation match - on the screen that decides
# where the money goes, that difference matters.
${SR_CONFIRM_RECIPIENT_ROW}             xpath=//*[@resource-id='send_confirm_recipient' or @content-desc='send_confirm_recipient']
${SR_CONFIRM_RECIPIENT_FULL}            xpath=//*[@resource-id='send_confirm_recipient_full_address' or @content-desc='send_confirm_recipient_full_address']
${SR_ARC59_CONFIRM_SLIDE}               xpath=//*[@resource-id='arc59_send_confirm_slide' or @content-desc='arc59_send_confirm_slide']
${SR_ARC59_GO_BACK}                     xpath=//*[@resource-id='arc59_go_back_button' or @content-desc='arc59_go_back_button']
${SR_CLOSE_ACCOUNT_WARNING}             xpath=//*[@resource-id='close_account_warning' or @content-desc='close_account_warning']
# RecipientWarning renders one generic box for any ChainNotice - below-MBR included - under
# the single id recipient_warning. There is no per-notice id, so assert the warning is shown
# and read its text for which notice it is.
${SR_RECIPIENT_BELOW_MBR_WARNING}       xpath=//*[@resource-id='recipient_warning' or @content-desc='recipient_warning']

# ─── Send: add-note sheet ────────────────────────────────────────────────────
${SR_ADD_NOTE_INPUT}                    xpath=//*[@resource-id='add_note_input' or @content-desc='add_note_input']
${SR_ADD_NOTE_DONE}                     xpath=//*[@resource-id='add_note_done_button' or @content-desc='add_note_done_button']

# ─── Send: express (local unopted asset) ─────────────────────────────────────
${SR_EXPRESS_CONTINUE}                  xpath=//*[@resource-id='express_continue_button' or @content-desc='express_continue_button']
${SR_EXPRESS_DONT_SHOW}                 xpath=//*[@resource-id='express_dont_show_button' or @content-desc='express_dont_show_button']

# ─── Send: terminal screens (PWResultView -> <testID>-primary / -link) ───────
${SR_SUCCESS_DONE}                      xpath=//*[@resource-id='send_success-primary' or @content-desc='send_success-primary']
${SR_SUCCESS_EXPLORER}                  xpath=//*[@resource-id='send_success-link' or @content-desc='send_success-link']
${SR_INSUFFICIENT_DONE}                 xpath=//*[@resource-id='send_insufficient_balance-primary' or @content-desc='send_insufficient_balance-primary']
