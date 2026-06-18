*** Settings ***
Library    AppiumLibrary

*** Variables ***

# Account screen navigation
${ACCOUNT_SCREEN}                        accessibility_id=account_screen
${SEND_BUTTON}                           accessibility_id=send_button
${RECEIVE_BUTTON}                        accessibility_id=receive_button

# Send flow
${ADDRESS_INPUT}                         accessibility_id=address_input
${AMOUNT_INPUT}                          accessibility_id=amount_input
${ASSET_SELECTOR}                        accessibility_id=asset_selector
${SEND_CONFIRM_BUTTON}                   accessibility_id=send_confirm_button
${TRANSACTION_CONFIRM_BUTTON}            accessibility_id=transaction_confirm_button
${TRANSACTION_NOTE_INPUT}                accessibility_id=transaction_note_field

# QR scanner
${QR_SCANNER_BUTTON}                     accessibility_id=qr_scanner_view
${ALLOW_CAMERA_BUTTON}                   accessibility_id=allow_camera_button

# Receive flow
${RECEIVE_QR_CODE}                       accessibility_id=receive_qr_code
${RECEIVE_ADDRESS_DISPLAY}               accessibility_id=receive_address_display
${RECEIVE_COPY_ADDRESS_BUTTON}           accessibility_id=receive_copy_address_button
${RECEIVE_SHARE_ADDRESS_BUTTON}          accessibility_id=receive_share_address_button

# Error states
${ERROR_MESSAGE}                         accessibility_id=error_message
${INVALID_ADDRESS_ERROR}                 accessibility_id=invalid_address_error
${INSUFFICIENT_BALANCE_ERROR}            accessibility_id=insufficient_balance_error

# Navigation
${BACK_BUTTON}                           xpath=//android.widget.ImageButton[@content-desc="Navigate up"]
