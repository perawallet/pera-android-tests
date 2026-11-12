*** Settings ***
Library     AppiumLibrary


*** Variables ***
# ── Menu / navigation ───────────────────────────────────────────────────────
# The Menu tab's tappable button is resource-id=tab_menu_button (tabBarButtonTestID).
# The label 'Menu' (content-desc / TextView) is NOT the touch target - tapping it
# reports success but never navigates, which silently killed this whole suite on
# v7.1.0-rc.2. Mirrors ${ACC_MENU_TAB} in accounts.resource.
${MENU_TAB}                                     xpath=//*[@resource-id='tab_menu_button' or @content-desc='tab_menu_button']
${MENU_SETTINGS_BUTTON}                         xpath=//*[@resource-id='menu_settings_button' or @content-desc='menu_settings_button']
# Uniquely named to avoid collision with common/onboarding ${BACK_BUTTON} (native "Navigate up")
${SETTINGS_BACK_BUTTON}                         xpath=//*[@resource-id='navigation_back_button' or @content-desc='navigation_back_button']

# ── Settings screen items (settings_item_<title_lower_snake>) ────────────────
${SETTINGS_ITEM_SECURITY}                       xpath=//*[@resource-id='settings_item_security' or @content-desc='settings_item_security']
${SETTINGS_ITEM_NOTIFICATIONS}                  xpath=//*[@resource-id='settings_item_notifications' or @content-desc='settings_item_notifications']
${SETTINGS_ITEM_WALLET_CONNECT}                 xpath=//*[@resource-id='settings_item_walletconnect_sessions' or @content-desc='settings_item_walletconnect_sessions']
${SETTINGS_ITEM_PASSKEYS}                       xpath=//*[@resource-id='settings_item_passkeys' or @content-desc='settings_item_passkeys']
${SETTINGS_ITEM_CURRENCY}                       xpath=//*[@resource-id='settings_item_currency' or @content-desc='settings_item_currency']
${SETTINGS_ITEM_THEME}                          xpath=//*[@resource-id='settings_item_theme' or @content-desc='settings_item_theme']
${SETTINGS_ITEM_DEVELOPER}                      xpath=//*[@resource-id='settings_item_developer_settings' or @content-desc='settings_item_developer_settings']
# Raw <Pressable testID='settings_app_version'>, NOT getTestProps - so on Android it lands as
# resource-id ONLY and never as content-desc. accessibility_id maps to content-desc, so the
# plain form can never match: FF-01 failed twice with "did not match any elements" on a row
# that was rendered the whole time. Same family as the ParticipantCount gotcha.
${SETTINGS_APP_VERSION}                         xpath=//*[@resource-id='settings_app_version' or @content-desc='settings_app_version']
${SETTINGS_ITEM_RATE_APP}                       xpath=//*[@resource-id='settings_item_rate_pera_wallet' or @content-desc='settings_item_rate_pera_wallet']
${SETTINGS_ITEM_TERMS}                          xpath=//*[@resource-id='settings_item_terms_and_services' or @content-desc='settings_item_terms_and_services']
${SETTINGS_ITEM_PRIVACY}                        xpath=//*[@resource-id='settings_item_privacy_policy' or @content-desc='settings_item_privacy_policy']
${SETTINGS_REMOVE_ALL_ACCOUNTS_BUTTON}          xpath=//*[@resource-id='settings_remove_all_accounts_button' or @content-desc='settings_remove_all_accounts_button']

# ── Security settings ───────────────────────────────────────────────────────
${SETTINGS_SECURITY_PIN_TOGGLE}                 xpath=//*[@resource-id='settings_security_pin_toggle' or @content-desc='settings_security_pin_toggle']
${SETTINGS_SECURITY_CHANGE_PIN_BUTTON}          xpath=//*[@resource-id='settings_security_change_pin_button' or @content-desc='settings_security_change_pin_button']
${SETTINGS_SECURITY_PIN_EDIT_CLOSE}             xpath=//*[@resource-id='close-button' or @content-desc='close-button']
${SETTINGS_SECURITY_ADVANCED_PANEL_HEADER}      xpath=//*[@content-desc='Advanced Security Settings' or @name='Advanced Security Settings']
${SETTINGS_SECURITY_REKEY_TOGGLE}               xpath=//*[@resource-id='settings_security_rekey_toggle' or @content-desc='settings_security_rekey_toggle']

# ─── PERA-4283 Duress PIN / shake-to-lock ────────────────────────────────────
# Both toggles are gated behind the Firebase Remote Config flag `enable_duress_pin`
# (local default false), so their ABSENCE means the flag is off for this build, not
# that the locator is stale. Keywords must say which of the two it is.
${SETTINGS_SECURITY_DURESS_TOGGLE}              xpath=//*[@resource-id='settings_security_duress_pin_toggle' or @content-desc='settings_security_duress_pin_toggle']
${SETTINGS_SECURITY_SHAKE_TOGGLE}               xpath=//*[@resource-id='settings_security_shake_to_lock_toggle' or @content-desc='settings_security_shake_to_lock_toggle']
${PIN_EDIT_VIEW}                                xpath=//*[@resource-id='settings_security_pin_edit_view' or @content-desc='settings_security_pin_edit_view']
${PIN_EDIT_CLOSE}                               xpath=//*[@resource-id='close-button' or @content-desc='close-button']
# The PIN sheet has one testID for the whole view and none per step, so the step is
# identified by its title text. Titles carry a newline ("Choose your\n6-digit PIN"),
# hence contains() on the first line only.
${PIN_SETUP_TITLE}                              xpath=//*[contains(@text,'Choose your')]
${PIN_CONFIRM_TITLE}                            xpath=//*[contains(@text,'Re-enter your')]
${PIN_VERIFY_TITLE}                             xpath=//*[contains(@text,'Enter your PIN')]
${PIN_LOGGING_IN}                               xpath=//*[contains(@text,'Logging in')]
# After MAX_PIN_ATTEMPTS_BEFORE_LOCKOUT (5) wrong PINs the app swaps the PIN pad for a
# LockoutView — so the unlock title is GONE during a lockout, and asserting it there is
# asserting the wrong screen.
${PIN_LOCKOUT_VIEW}                             xpath=//*[contains(@text,'Too many incorrect PIN attempts')]
${PIN_LOCKOUT_RESET_BUTTON}                     xpath=//*[contains(@text,'Reset All Data')]
${PIN_CHANGE_OLD_TITLE}                         xpath=//*[contains(@text,'Enter your old')]
${DURESS_MATCHES_REGULAR_ERROR}                 xpath=//*[contains(@text,'must be different from your regular PIN')]
${SETTINGS_SECURITY_ASSET_FREEZE_TOGGLE}        xpath=//*[@resource-id='settings_security_asset_freeze_toggle' or @content-desc='settings_security_asset_freeze_toggle']

# ── Theme settings ──────────────────────────────────────────────────────────
${SETTINGS_THEME_SYSTEM_RADIO}                  xpath=//*[@resource-id='settings_theme_system_radio' or @content-desc='settings_theme_system_radio']
${SETTINGS_THEME_LIGHT_RADIO}                   xpath=//*[@resource-id='settings_theme_light_radio' or @content-desc='settings_theme_light_radio']
${SETTINGS_THEME_DARK_RADIO}                    xpath=//*[@resource-id='settings_theme_dark_radio' or @content-desc='settings_theme_dark_radio']

# ── Currency settings ───────────────────────────────────────────────────────
${SETTINGS_CURRENCY_SEARCH_INPUT}               xpath=//*[@resource-id='settings_currency_search_input' or @content-desc='settings_currency_search_input']
${SETTINGS_CURRENCY_ITEM_USD}                   xpath=//*[@resource-id='settings_currency_item_usd' or @content-desc='settings_currency_item_usd']
${SETTINGS_CURRENCY_ITEM_EUR}                   xpath=//*[@resource-id='settings_currency_item_eur' or @content-desc='settings_currency_item_eur']

# ── Developer / Node settings ───────────────────────────────────────────────
${DEVELOPER_SETTINGS_NODE_ITEM}                 xpath=//*[@resource-id='developer_settings_node_item' or @content-desc='developer_settings_node_item']
# Node-settings network rows were renamed PER CHAIN as part of the chain-abstraction refactor:
#    node_settings_${chainId}_${networkId}_radio    e.g. node_settings_algorand_testnet_radio
# There is no MAINNET radio any more - mainnet is the non-developer default and only the
# alternative networks get a row. The old flat node_settings_mainnet_radio / _testnet_radio
# ids no longer exist on any build, which is why the case failed waiting 30s for one.
#
# The whole block is also gated: SettingsDeveloperNodeSettingsScreen renders it as
#    {isDeveloperMode && (<NodeSettingsChainNetworks ... />)}
# so Developer Mode must be switched ON before any radio can be asserted.
${NODE_SETTINGS_SCREEN}                         xpath=//*[@resource-id='node_settings_screen' or @content-desc='node_settings_screen']
${NODE_SETTINGS_DEV_MODE_SWITCH}                xpath=//*[@resource-id='node_settings_developer_mode_switch' or @content-desc='node_settings_developer_mode_switch']
${NODE_SETTINGS_CHAIN_NETWORKS}                 xpath=//*[@resource-id='node_settings_chain_networks' or @content-desc='node_settings_chain_networks']
${NODE_SETTINGS_TESTNET_RADIO}                  xpath=//*[@resource-id='node_settings_algorand_testnet_radio' or @content-desc='node_settings_algorand_testnet_radio']
${NODE_SETTINGS_BETANET_RADIO}                  xpath=//*[@resource-id='node_settings_algorand_betanet_radio' or @content-desc='node_settings_algorand_betanet_radio']

# ── Wallet Connect (empty state) ────────────────────────────────────────────
${WALLET_CONNECT_CONNECT_BUTTON}                xpath=//*[@resource-id='wallet_connect_connect_button' or @content-desc='wallet_connect_connect_button']

# ── Passkeys (state containers are accessible:false on Android) ──────────────
${SETTINGS_PASSKEYS_DISABLED_STATE}             xpath=//*[@resource-id='settings_passkeys_disabled_state' or @content-desc='settings_passkeys_disabled_state']
${SETTINGS_PASSKEYS_EMPTY_STATE}                xpath=//*[@resource-id='settings_passkeys_empty_state' or @content-desc='settings_passkeys_empty_state']

# ── Remove-all confirmation sheet ───────────────────────────────────────────
${SETTINGS_DELETE_ALL_CANCEL_BUTTON}            xpath=//*[@resource-id='settings_delete_all_cancel_button' or @content-desc='settings_delete_all_cancel_button']
${SETTINGS_DELETE_ALL_CONFIRM_BUTTON}           xpath=//*[@resource-id='settings_delete_all_confirm_button' or @content-desc='settings_delete_all_confirm_button']

# ── WebView (ToS / Privacy) ─────────────────────────────────────────────────
${WEBVIEW_CLOSE_BUTTON}                         xpath=//*[@resource-id='webview_close_button' or @content-desc='webview_close_button']

# Android system overlays that can cover the app. The Assistant / Circle-to-Search hint is raised
# by the home gesture that Background Application uses, and it hides the lock screen behind it.
${SYSTEM_HINT_OVERLAY}                          xpath=//*[contains(@text,'Touch and hold the Home button') or contains(@content-desc,'Touch and hold the Home button')]
