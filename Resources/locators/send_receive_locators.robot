*** Settings ***
Library    AppiumLibrary

*** Variables ***

# Core Navigation Elements
${ACCOUNT_SCREEN}    accessibility_id=account_screen
${BUTTON_PANEL}    accessibility_id=button_panel
${SEND_BUTTON}    accessibility_id=send_button
${RECEIVE_BUTTON}    accessibility_id=receive_button

# Send Flow Elements
${ADDRESS_INPUT}    accessibility_id=address_input
${CURRENCY_INPUT}    accessibility_id=amount_input
${ASSET_SELECTOR}    accessibility_id=asset_selector
${FIRST_ASSET_OPTION}    accessibility_id=first_asset_option
${SEND_CONFIRM_BUTTON}    accessibility_id=send_confirm_button

# Receive Flow Elements
${ACCOUNT_SELECTION_BUTTON}    accessibility_id=account_selection_button
${ACCOUNT_1}    accessibility_id=account-Account 1
${ACCOUNT_2}    accessibility_id=account-Account 2
${ACCOUNT_3}    accessibility_id=account-Account 3
${RECEIVE_QR_CODE}    accessibility_id=receive_qr_code
${RECEIVE_ADDRESS_DISPLAY}    accessibility_id=receive_address_display
${RECEIVE_COPY_ADDRESS_BUTTON}    accessibility_id=receive_copy_address_button
${RECEIVE_SHARE_ADDRESS_BUTTON}    accessibility_id=receive_share_address_button

# QR Scanner Elements
${QR_SCANNER_VIEW}    accessibility_id=qr_scanner_view
${QR_PERMISSION_BUTTON}    accessibility_id=allow_camera_button
${QR_DENY_BUTTON}    accessibility_id=deny_camera_button

# Asset Selection Elements
${ASSET_LIST}    accessibility_id=asset_list
${ASSET_SEARCH_INPUT}    accessibility_id=asset_search_input
${ALGO_ASSET}    accessibility_id=asset-ALGO

# Transaction Elements
${TRANSACTION_AMOUNT_FIELD}    accessibility_id=transaction_amount_field
${TRANSACTION_NOTE_FIELD}    accessibility_id=transaction_note_field
${TRANSACTION_SEND_BUTTON}    accessibility_id=transaction_send_button
${TRANSACTION_CONFIRM_BUTTON}    accessibility_id=transaction_confirm_button

# Error/Validation Elements
${ERROR_MESSAGE}    accessibility_id=error_message
${INVALID_ADDRESS_ERROR}    accessibility_id=invalid_address_error
${INSUFFICIENT_BALANCE_ERROR}    accessibility_id=insufficient_balance_error
