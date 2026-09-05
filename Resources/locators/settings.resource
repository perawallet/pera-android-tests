*** Settings ***
Library     AppiumLibrary


*** Variables ***
# ── Menu / navigation ───────────────────────────────────────────────────────
# The Menu tab's tappable button is resource-id=tab_menu_button (tabBarButtonTestID).
# The label 'Menu' (content-desc / TextView) is NOT the touch target - tapping it
# reports success but never navigates, which silently killed this whole suite on
# v7.1.0-rc.2. Mirrors ${ACC_MENU_TAB} in accounts.resource.
${MENU_TAB}                                     xpath=//*[@resource-id='tab_menu_button' or @content-desc='tab_menu_button']
${MENU_SETTINGS_BUTTON}                         accessibility_id=menu_settings_button
# Uniquely named to avoid collision with common/onboarding ${BACK_BUTTON} (native "Navigate up")
${SETTINGS_BACK_BUTTON}                         accessibility_id=navigation_back_button

# ── Settings screen items (settings_item_<title_lower_snake>) ────────────────
${SETTINGS_ITEM_SECURITY}                       accessibility_id=settings_item_security
${SETTINGS_ITEM_NOTIFICATIONS}                  accessibility_id=settings_item_notifications
${SETTINGS_ITEM_WALLET_CONNECT}                 accessibility_id=settings_item_walletconnect_sessions
${SETTINGS_ITEM_PASSKEYS}                       accessibility_id=settings_item_passkeys
${SETTINGS_ITEM_CURRENCY}                       accessibility_id=settings_item_currency
${SETTINGS_ITEM_THEME}                          accessibility_id=settings_item_theme
${SETTINGS_ITEM_DEVELOPER}                      accessibility_id=settings_item_developer_settings
${SETTINGS_APP_VERSION}                         accessibility_id=settings_app_version
${SETTINGS_ITEM_RATE_APP}                       accessibility_id=settings_item_rate_pera_wallet
${SETTINGS_ITEM_TERMS}                          accessibility_id=settings_item_terms_and_services
${SETTINGS_ITEM_PRIVACY}                        accessibility_id=settings_item_privacy_policy
${SETTINGS_REMOVE_ALL_ACCOUNTS_BUTTON}          accessibility_id=settings_remove_all_accounts_button

# ── Security settings ───────────────────────────────────────────────────────
${SETTINGS_SECURITY_PIN_TOGGLE}                 accessibility_id=settings_security_pin_toggle
${SETTINGS_SECURITY_PIN_EDIT_CLOSE}             xpath=//*[@content-desc='close-button' or @name='close-button']
${SETTINGS_SECURITY_ADVANCED_PANEL_HEADER}      xpath=//*[@content-desc='Advanced Security Settings' or @name='Advanced Security Settings']
${SETTINGS_SECURITY_REKEY_TOGGLE}               accessibility_id=settings_security_rekey_toggle
${SETTINGS_SECURITY_ASSET_FREEZE_TOGGLE}        accessibility_id=settings_security_asset_freeze_toggle

# ── Theme settings ──────────────────────────────────────────────────────────
${SETTINGS_THEME_SYSTEM_RADIO}                  accessibility_id=settings_theme_system_radio
${SETTINGS_THEME_LIGHT_RADIO}                   accessibility_id=settings_theme_light_radio
${SETTINGS_THEME_DARK_RADIO}                    accessibility_id=settings_theme_dark_radio

# ── Currency settings ───────────────────────────────────────────────────────
${SETTINGS_CURRENCY_SEARCH_INPUT}               accessibility_id=settings_currency_search_input
${SETTINGS_CURRENCY_ITEM_USD}                   accessibility_id=settings_currency_item_usd
${SETTINGS_CURRENCY_ITEM_EUR}                   accessibility_id=settings_currency_item_eur

# ── Developer / Node settings ───────────────────────────────────────────────
${DEVELOPER_SETTINGS_NODE_ITEM}                 accessibility_id=developer_settings_node_item
${NODE_SETTINGS_MAINNET_RADIO}                  accessibility_id=node_settings_mainnet_radio
${NODE_SETTINGS_TESTNET_RADIO}                  accessibility_id=node_settings_testnet_radio

# ── Wallet Connect (empty state) ────────────────────────────────────────────
${WALLET_CONNECT_CONNECT_BUTTON}                accessibility_id=wallet_connect_connect_button

# ── Passkeys (state containers are accessible:false on Android) ──────────────
${SETTINGS_PASSKEYS_DISABLED_STATE}             accessibility_id=settings_passkeys_disabled_state
${SETTINGS_PASSKEYS_EMPTY_STATE}                accessibility_id=settings_passkeys_empty_state

# ── Remove-all confirmation sheet ───────────────────────────────────────────
${SETTINGS_DELETE_ALL_CANCEL_BUTTON}            accessibility_id=settings_delete_all_cancel_button
${SETTINGS_DELETE_ALL_CONFIRM_BUTTON}           accessibility_id=settings_delete_all_confirm_button

# ── WebView (ToS / Privacy) ─────────────────────────────────────────────────
${WEBVIEW_CLOSE_BUTTON}                         accessibility_id=webview_close_button
