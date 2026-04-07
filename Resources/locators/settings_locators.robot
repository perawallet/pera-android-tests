*** Settings ***
Library    AppiumLibrary

*** Variables ***

# Settings Screen Elements (from app code)
${SETTINGS_SCREEN}                        accessibility_id=settings_screen
${SETTINGS_SECTION_SECURITY}              accessibility_id=settings_section_security
${SETTINGS_SECTION_THEME}                 accessibility_id=settings_section_theme
${SETTINGS_SECTION_NOTIFICATIONS}          accessibility_id=settings_section_notifications
${SETTINGS_SECTION_PASSKEYS}              accessibility_id=settings_section_passkeys
${SETTINGS_SECTION_WALLET_CONNECT}        accessibility_id=settings_section_wallet_connect
${SETTINGS_SECTION_DEVELOPER}             accessibility_id=settings_section_developer

# Settings Menu Items (dynamic from app code)
${SETTINGS_ITEM_SECURITY}                 accessibility_id=settings_item_security
${SETTINGS_ITEM_THEME}                    accessibility_id=settings_item_theme
${SETTINGS_ITEM_NOTIFICATIONS}            accessibility_id=settings_item_notifications
${SETTINGS_ITEM_PASSKEYS}                accessibility_id=settings_item_passkeys
${SETTINGS_ITEM_WALLET_CONNECT}           accessibility_id=settings_item_wallet_connect
${SETTINGS_ITEM_DEVELOPER}                accessibility_id=settings_item_developer

# Security Settings Screen
${SETTINGS_SECURITY_SCREEN}               accessibility_id=settings_security_screen
${SETTINGS_SECURITY_PIN_TOGGLE}           accessibility_id=settings_security_pin_toggle
${SETTINGS_SECURITY_CHANGE_PIN_BUTTON}    accessibility_id=settings_security_change_pin_button
${SETTINGS_SECURITY_BIOMETRIC_TOGGLE}     accessibility_id=settings_security_biometric_toggle
${SETTINGS_SECURITY_ADVANCED_TOGGLE}      accessibility_id=settings_security_advanced_toggle
${SETTINGS_SECURITY_REKEY_TOGGLE}         accessibility_id=settings_security_rekey_toggle
${SETTINGS_SECURITY_ASSET_FREEZE_TOGGLE}   accessibility_id=settings_security_asset_freeze_toggle
${SETTINGS_SECURITY_PIN_EDIT_VIEW}        accessibility_id=settings_security_pin_edit_view

# Theme Settings Screen
${SETTINGS_THEME_SCREEN}                  accessibility_id=settings_theme_screen
${SETTINGS_THEME_SYSTEM_RADIO}            accessibility_id=settings_theme_system_radio
${SETTINGS_THEME_LIGHT_RADIO}             accessibility_id=settings_theme_light_radio
${SETTINGS_THEME_DARK_RADIO}              accessibility_id=settings_theme_dark_radio

# Notifications Settings Screen
${SETTINGS_NOTIFICATIONS_SCREEN}          accessibility_id=settings_notifications_screen

# Passkeys Settings Screen
${SETTINGS_PASSKEYS_SCREEN}              accessibility_id=settings_passkeys_screen

# Developer Settings Screen
${DEVELOPER_SETTINGS_SCREEN}              accessibility_id=developer_settings_screen
${DEVELOPER_SETTINGS_NODE_ITEM}          accessibility_id=developer_settings_node_item
${DEVELOPER_SETTINGS_DISPENSER_ITEM}     accessibility_id=developer_settings_dispenser_item
${DEVELOPER_SETTINGS_MENU_ITEM}          accessibility_id=developer_settings_menu_item

# Wallet Connect Details Screen
${WALLET_CONNECT_DETAILS_SCREEN}          accessibility_id=wallet_connect_details_screen
${WALLET_CONNECT_DETAILS_URL_LINK}        accessibility_id=wallet_connect_details_url_link
${WALLET_CONNECT_DETAILS_DELETE_BUTTON}   accessibility_id=wallet_connect_details_delete_button
${WALLET_CONNECT_DETAILS_CONFIRM_DELETE_BUTTON}    accessibility_id=wallet_connect_details_confirm_delete_button
${WALLET_CONNECT_DETAILS_CANCEL_BUTTON}  accessibility_id=wallet_connect_details_cancel_button

# Bottom Sheets
${SETTINGS_DELETE_ALL_CONFIRM_BOTTOM_SHEET}     accessibility_id=settings_delete_all_confirm_bottom_sheet
${SETTINGS_DELETE_ALL_SUCCESS_BOTTOM_SHEET}     accessibility_id=settings_delete_all_success_bottom_sheet
${SETTINGS_RATINGS_BOTTOM_SHEET}                accessibility_id=settings_ratings_bottom_sheet

# Send/Receive Elements (from app code)
${SEND_BUTTON}                          accessibility_id=send_button
${RECEIVE_BUTTON}                       accessibility_id=receive_button
${ADDRESS_INPUT}                         accessibility_id=address_input
${CURRENCY_INPUT}                        accessibility_id=amount_input
${SEND_CONFIRM_BUTTON}                    accessibility_id=send_confirm_button
${RECEIVE_QR_CODE}                      accessibility_id=receive_qr_code
${RECEIVE_ADDRESS_DISPLAY}                accessibility_id=receive_address_display
${RECEIVE_COPY_ADDRESS_BUTTON}            accessibility_id=receive_copy_address_button
${RECEIVE_SHARE_ADDRESS_BUTTON}           accessibility_id=receive_share_address_button

# Navigation Elements (reuse existing)
${ACCOUNT_SCREEN_SETTINGS_BUTTON}       accessibility_id=account_screen_settings_button
${BACK_BUTTON}                          xpath=//android.widget.ImageButton[@content-desc="Navigate up"]
