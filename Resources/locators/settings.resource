*** Settings ***
Library    AppiumLibrary

*** Variables ***

# Settings entry point
${SETTINGS_BUTTON}                              accessibility_id=menu_settings_button
${BACK_BUTTON}                                  xpath=//android.widget.ImageButton[@content-desc="Navigate up"]

# Settings main screen
${SETTINGS_SCREEN}                              accessibility_id=settings_screen
${SETTINGS_SECTION_SECURITY}                    accessibility_id=settings_section_security
${SETTINGS_SECTION_THEME}                       accessibility_id=settings_section_theme
${SETTINGS_SECTION_NOTIFICATIONS}               accessibility_id=settings_section_notifications
${SETTINGS_SECTION_PASSKEYS}                    accessibility_id=settings_section_passkeys
${SETTINGS_SECTION_WALLET_CONNECT}              accessibility_id=settings_section_wallet_connect
${SETTINGS_SECTION_DEVELOPER}                   accessibility_id=settings_section_developer

# Settings menu items
${SETTINGS_ITEM_SECURITY}                       accessibility_id=settings_item_security
${SETTINGS_ITEM_THEME}                          accessibility_id=settings_item_theme
${SETTINGS_ITEM_NOTIFICATIONS}                  accessibility_id=settings_item_notifications
${SETTINGS_ITEM_PASSKEYS}                       accessibility_id=settings_item_passkeys
${SETTINGS_ITEM_WALLET_CONNECT}                 accessibility_id=settings_item_wallet_connect
${SETTINGS_ITEM_DEVELOPER}                      accessibility_id=settings_item_developer

# Security settings
${SECURITY_SCREEN}                              accessibility_id=settings_security_screen
${SECURITY_PIN_TOGGLE}                          accessibility_id=settings_security_pin_toggle
${SECURITY_CHANGE_PIN_BUTTON}                   accessibility_id=settings_security_change_pin_button
${SECURITY_BIOMETRIC_TOGGLE}                    accessibility_id=settings_security_biometric_toggle
${SECURITY_ADVANCED_TOGGLE}                     accessibility_id=settings_security_advanced_toggle
${SECURITY_REKEY_TOGGLE}                        accessibility_id=settings_security_rekey_toggle
${SECURITY_ASSET_FREEZE_TOGGLE}                 accessibility_id=settings_security_asset_freeze_toggle
${SECURITY_PIN_EDIT_VIEW}                       accessibility_id=settings_security_pin_edit_view

# Theme settings
${THEME_SCREEN}                                 accessibility_id=settings_theme_screen
${THEME_SYSTEM_RADIO}                           accessibility_id=settings_theme_system_radio
${THEME_LIGHT_RADIO}                            accessibility_id=settings_theme_light_radio
${THEME_DARK_RADIO}                             accessibility_id=settings_theme_dark_radio

# Notifications settings
${NOTIFICATIONS_SCREEN}                         accessibility_id=settings_notifications_screen

# Passkeys settings
${PASSKEYS_SCREEN}                              accessibility_id=settings_passkeys_screen

# Developer settings
${DEVELOPER_SETTINGS_SCREEN}                    accessibility_id=developer_settings_screen
${DEVELOPER_SETTINGS_NODE_ITEM}                 accessibility_id=developer_settings_node_item
${DEVELOPER_SETTINGS_DISPENSER_ITEM}            accessibility_id=developer_settings_dispenser_item
${DEVELOPER_SETTINGS_MENU_ITEM}                 accessibility_id=developer_settings_menu_item

# Wallet Connect details
${WALLET_CONNECT_DETAILS_SCREEN}                accessibility_id=wallet_connect_details_screen
${WALLET_CONNECT_DETAILS_URL_LINK}              accessibility_id=wallet_connect_details_url_link
${WALLET_CONNECT_DETAILS_DELETE_BUTTON}         accessibility_id=wallet_connect_details_delete_button
${WALLET_CONNECT_DETAILS_CONFIRM_DELETE_BUTTON}  accessibility_id=wallet_connect_details_confirm_delete_button
${WALLET_CONNECT_DETAILS_CANCEL_BUTTON}         accessibility_id=wallet_connect_details_cancel_button
