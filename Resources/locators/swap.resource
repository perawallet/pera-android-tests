*** Settings ***
Library     AppiumLibrary


*** Variables ***
# Every swap testID lands on Android as a bare resource-id with an EMPTY content-desc, so
# accessibility_id is blind to all of them - proven by a device source dump on 2026-11-06:
# the swap form carried swap-pay-input, swap-max-button and the rest as resource-id, and the
# only swap content-desc values on the screen were the 'Swap' tab label and 'Start Swapping'.
# That is why the intro never dismissed and the form wait timed out on a rendered screen.
# ── Bottom sheets (config/provider/asset/confirm are @gorhom sheets) ─────────
${SWAP_BOTTOM_SHEET_BACKDROP}           xpath=//*[@content-desc='Bottom sheet backdrop']
${SWAP_BOTTOM_SHEET_HANDLE}             xpath=//*[@content-desc='Bottom sheet handle']

# ── Entry / navigation ───────────────────────────────────────────────────────
${SWAP_STAGING_BUNDLE_ID}               %{APP_PACKAGE=com.algorand.perarn.staging}
${SWAP_TAB}                             xpath=//*[@resource-id='Swap' or @content-desc='Swap']
${SWAP_AGE_GATE_CONFIRM}                xpath=//*[@text='I am 18 or older' or @content-desc='I am 18 or older']
# account_selection_button exposes as a bare resource-id with an EMPTY content-desc on the
# redesigned Home, so accessibility_id is blind to it - proven on device 2026-11-06: in one run
# the session setup found Home through this dual xpath while the swap suite's accessibility_id
# form timed out twice on the same screen.
${SWAP_ACCOUNT_SELECTION_BUTTON}        xpath=//*[@resource-id='account_selection_button' or @content-desc='account_selection_button']

# ── Introduction sheet (first-time only) ─────────────────────────────────────
${SWAP_INTRO_START_BUTTON}              xpath=//*[@resource-id='swap-intro-start-button' or @content-desc='swap-intro-start-button']
${SWAP_INTRO_SCROLL}                    xpath=//*[@resource-id='swap-intro-scroll' or @content-desc='swap-intro-scroll']

# ── Swap form ────────────────────────────────────────────────────────────────
${SWAP_PAY_INPUT}                       xpath=//*[@resource-id='swap-pay-input' or @content-desc='swap-pay-input']
${SWAP_RECEIVE_AMOUNT}                  xpath=//*[@resource-id='swap-receive-amount' or @content-desc='swap-receive-amount']
${SWAP_BUTTON}                          xpath=//*[@resource-id='swap-button' or @content-desc='swap-button']
${SWAP_MAX_BUTTON}                      xpath=//*[@resource-id='swap-max-button' or @content-desc='swap-max-button']
${SWAP_CONFIGURE_BUTTON}                xpath=//*[@resource-id='swap-configure-button' or @content-desc='swap-configure-button']
${SWAP_PROVIDER_ROW}                    xpath=//*[@resource-id='swap-provider-row' or @content-desc='swap-provider-row']
${SWAP_QUOTE_DETAILS}                   xpath=//*[@resource-id='swap-quote-details' or @content-desc='swap-quote-details']
# ── Asset selection (S-C — PERA-4441 testIDs, validated on the new build) ────
${SWAP_PAY_ASSET_SELECTOR}              xpath=//*[@resource-id='swap-pay-asset-selector' or @content-desc='swap-pay-asset-selector']
${SWAP_RECEIVE_ASSET_SELECTOR}          xpath=//*[@resource-id='swap-receive-asset-selector' or @content-desc='swap-receive-asset-selector']
${SWAP_FLIP_BUTTON}                     xpath=//*[@resource-id='swap-flip-button' or @content-desc='swap-flip-button']
${SWAP_ASSET_SEARCH}                    xpath=//*[@resource-id='searchable-list-search-input' or @content-desc='searchable-list-search-input']
# Pay picker rows = asset-list-item-<id> (shared list); receive ("to") picker = swap-asset-item-<id>.
${SWAP_PAY_ASSET_ROW_ANY}               xpath=//*[starts-with(@resource-id,'asset-list-item-') or starts-with(@content-desc,'asset-list-item-')]
${SWAP_RECEIVE_ASSET_ROW_ANY}           xpath=//*[starts-with(@resource-id,'swap-asset-item-') or starts-with(@content-desc,'swap-asset-item-') or starts-with(@resource-id,'asset-list-item-') or starts-with(@content-desc,'asset-list-item-')]

# ── Configuration sheet ──────────────────────────────────────────────────────
${SWAP_CONFIG_BALANCE_INPUT}            xpath=//*[@resource-id='swap-config-balance-input' or @content-desc='swap-config-balance-input']
${SWAP_CONFIG_SLIPPAGE_INPUT}           xpath=//*[@resource-id='swap-config-slippage-input' or @content-desc='swap-config-slippage-input']
${SWAP_CONFIG_SLIPPAGE_CUSTOM}          xpath=//*[@resource-id='swap-config-slippage-chip-custom' or @content-desc='swap-config-slippage-chip-custom']
${SWAP_CONFIG_APPLY}                    xpath=//*[@resource-id='swap-config-apply' or @content-desc='swap-config-apply']

# ── Provider sheet ───────────────────────────────────────────────────────────
${SWAP_PROVIDER_OPTION_AUTO}            xpath=//*[@resource-id='swap-provider-option-auto' or @content-desc='swap-provider-option-auto']
${SWAP_PROVIDER_APPLY}                  xpath=//*[@resource-id='swap-provider-apply' or @content-desc='swap-provider-apply']

# ── Confirmation sheet (Tier 2 — execution) ──────────────────────────────────
${SWAP_CONFIRM}                         xpath=//*[@resource-id='swap-confirm' or @content-desc='swap-confirm']
${SWAP_CONFIRM_WARNING}                 xpath=//*[@resource-id='swap-confirm-warning' or @content-desc='swap-confirm-warning']
${SWAP_CONFIRM_SLIDE}                   xpath=//*[@resource-id='swap-confirm-slide' or @content-desc='swap-confirm-slide']
${SWAP_SLIDE_LOTTIE}                    xpath=//*[@resource-id='pw-slide-to-confirm-lottie' or @content-desc='pw-slide-to-confirm-lottie']
${SWAP_SLIDE_SUCCESS_CHECK}             xpath=//*[@resource-id='pw-slide-to-confirm-check' or @content-desc='pw-slide-to-confirm-check']
# Confirm-sheet detail rows have no testIDs — assert by visible text.
${SWAP_CONFIRM_HEADER}                  xpath=//*[@text='Confirm Swap']
${SWAP_CONFIRM_RATE}                    xpath=//*[@text='Rate']
${SWAP_CONFIRM_MIN_RECEIVED}            xpath=//*[@text='Minimum Received']
${SWAP_CONFIRM_PERA_FEE}                xpath=//*[@text='Pera Fee']
${SWAP_CONFIRM_SLIDE_TEXT}              xpath=//*[@text='Slide To Confirm']

# ── Tier-2 funded execution (mainnet ALGO -> USDC) ───────────────────────────
# The swap trades WITHIN the funded account via the DEX (not a send), on mainnet (testnet has no
# dex-swap liquidity). USDC (mainnet asset 31566704) is the receive asset and is already opted in.
${SWAP_USDC_MAINNET_ID}                 31566704
${SWAP_USDC_RECEIVE_ROW}                xpath=//*[@content-desc='swap-asset-item-31566704' or @content-desc='asset-list-item-31566704' or @resource-id='swap-asset-item-31566704']
${SWAP_RECEIVE_IS_USDC}                 xpath=//*[contains(@text,'USDC')]

# ── History & pairs ──────────────────────────────────────────────────────────
${SWAP_PAIR_HISTORY_WIDGET}             xpath=//*[@content-desc='swap-pair-history-widget' or @resource-id='swap-pair-history-widget']
${SWAP_PAIR_HISTORY_SEE_ALL}            xpath=//*[@resource-id='swap-pair-history-see-all' or @content-desc='swap-pair-history-see-all']
${SWAP_HISTORY_LIST}                    xpath=//*[@resource-id='swap-history-list' or @content-desc='swap-history-list']

# ── PERA-3065 Main Swap UI additions ─────────────────────────────────────────
${SWAP_INFO_BUTTON}                     xpath=//*[@resource-id='swap_info_button' or @content-desc='swap_info_button']
${SWAP_BALANCE_LABEL}                   xpath=//*[contains(@text,'Balance')]
# The balance row is FOUR separate text nodes, confirmed by a device probe on rc.3:
#    'You pay'    |    'Balance: '    |    '¦'    |    '0.00'
# Only the label matches SWAP_BALANCE_LABEL, so an existence check on it proved nothing, and the
# label's immediate sibling is the '¦' separator, not the figure. Select the first following
# sibling whose text is numeric instead of relying on position. The value carries no testID of its
# own — it deserves one (needs-swap-balance-testid); until then this xpath is the contract.
${SWAP_BALANCE_VALUE}                   xpath=//*[contains(@text,'Balance')]/following-sibling::*[string-length(normalize-space(@text))>0 and string-length(translate(@text,'0123456789.,',''))=0][1]
${SWAP_ACCOUNT_SELECT_TITLE}            xpath=//*[contains(@text,'Select') or contains(@text,'Account')]

# ── Swap-V2 gap coverage: provider manual-select + Top-5 ─────────────────────
${SWAP_PROVIDER_OPTION_NONAUTO}         xpath=(//*[(starts-with(@resource-id,'swap-provider-option-') and @resource-id!='swap-provider-option-auto') or (starts-with(@content-desc,'swap-provider-option-') and @content-desc!='swap-provider-option-auto')])[1]
# The swap form's pair strip is the user's OWN swap history on the selected chain
# (useDistinctPairsHistoryQuery), not a global top-5: PERA-5921 replaced swap-top-pairs /
# swap-top-pair-N with swap-pair-history-widget / swap-pair-chip-<assetIn>-<assetOut>.
# The widget renders nothing at all when that history is empty, which is every fund-free run.
${SWAP_PAIR_CHIP_FIRST}                 xpath=(//*[starts-with(@content-desc,'swap-pair-chip-') or starts-with(@resource-id,'swap-pair-chip-')])[1]
${SWAP_PAIR_CHIP_ANY}                   xpath=//*[starts-with(@content-desc,'swap-pair-chip-') or starts-with(@resource-id,'swap-pair-chip-')]

# ── Swap-V2 Batch-2 (need app testIDs shipping via swap-ui-testids PR) ────────
${SWAP_QUOTE_ERROR}                     xpath=//*[@resource-id='swap_quote_error' or @content-desc='swap_quote_error']
# The MESSAGE, not the box. swap_quote_error sits on a PWView (getContainerTestProps,
# accessible=false) with the text in a PWText child, so Get Text on the box returns "".
# The container being accessible=false is exactly why a descendant read works here and does
# NOT work on an accessibility leaf like send_confirm_recipient — measure, never assume.
${SWAP_QUOTE_ERROR_TEXT}                xpath=//*[@resource-id='swap_quote_error']//*[string-length(normalize-space(@text))>0][1]
${SWAP_QUOTE_ERROR_DESC}                xpath=//*[@resource-id='swap_quote_error']//*[string-length(normalize-space(@content-desc))>0][1]
${SWAP_LOCAL_CURRENCY_TOGGLE}           xpath=//*[@resource-id='swap_local_currency_toggle' or @content-desc='swap_local_currency_toggle']
${SWAP_CHOOSE_ASSET}                    xpath=//*[contains(@text,'Choose an asset')]

# ── Swap-V2 gap coverage (PERA-2795) ─────────────────────────────────────────
# Confirmation detail values. Labels were already matchable by text; these read the
# VALUE node, which is what an assertion on a money amount actually needs.
${SWAP_CONFIRM_RATE_VALUE}              xpath=//*[@resource-id='swap-confirm-rate' or @content-desc='swap-confirm-rate']
${SWAP_CONFIRM_PROVIDER_VALUE}          xpath=//*[@resource-id='swap-confirm-provider' or @content-desc='swap-confirm-provider']
${SWAP_CONFIRM_SLIPPAGE_VALUE}          xpath=//*[@resource-id='swap-confirm-slippage' or @content-desc='swap-confirm-slippage']
${SWAP_CONFIRM_PRICE_IMPACT_VALUE}      xpath=//*[@resource-id='swap-confirm-price-impact' or @content-desc='swap-confirm-price-impact']
${SWAP_CONFIRM_MIN_RECEIVED_VALUE}      xpath=//*[@resource-id='swap-confirm-min-received' or @content-desc='swap-confirm-min-received']
${SWAP_CONFIRM_PERA_FEE_VALUE}          xpath=//*[@resource-id='swap-confirm-pera-fee' or @content-desc='swap-confirm-pera-fee']

# Empty / insufficient states (exact en.json strings).
${SWAP_NO_BALANCE_TITLE}                xpath=//*[@text='Nothing to swap']
${SWAP_BALANCE_TOO_LOW_TITLE}           xpath=//*[@text='Balance too low']
${SWAP_EMPTY_STATE_ANY}                 xpath=//*[@text='Nothing to swap' or @text='Balance too low']
${SWAP_INSUFFICIENT_BALANCE}            xpath=//*[@resource-id='swap_insufficient_balance' or @content-desc='swap_insufficient_balance']
${SWAP_NO_MATCHING_ASSETS}              xpath=//*[@text='No Matching Assets']
${SWAP_HISTORY_EMPTY_TITLE}             xpath=//*[@text='No swaps yet']
${SWAP_PAIR_HISTORY_TITLE}              xpath=//*[@text='Swap History']

# History rows are swap-history-item-<uuid> — match by prefix, the id is server-side.
${SWAP_HISTORY_ROW_ANY}                 xpath=(//*[starts-with(@resource-id,'swap-history-item-') or starts-with(@content-desc,'swap-history-item-')])[1]

# Configuration: custom balance percentage. There is no custom CHIP - BALANCE_PRESETS is
# [25,50,75,100] and the free-form value goes straight into the input below. Only slippage has a
# custom chip. A swap-config-balance-chip-custom locator sat here and has never matched anything.
${SWAP_CONFIG_BALANCE_ERROR}            xpath=//*[contains(@text,'Balance percentage must be between')]

# Account-selection rows, for the balance-sort assertion.
# Proves the account picker sheet is actually open. SWAP_ACCOUNT_SELECT_TITLE matches any
# element whose text contains 'Account', which the swap screen satisfies on its own.
# The switcher is a DRAWER now and ships no close control, so account_menu_close_button never
# appears and could not tell whether the picker had opened. Anchor on the add entry, which the
# accounts suite already uses for exactly this; keep the old id as a fallback for older builds.
# The swap account picker is the account-switcher DRAWER, not the account-menu bottom sheet.
# A device probe on rc.3 tapped account_selection_button and diffed the page source: the only
# thing that APPEARED was pw_drawer_gesture_surface, while the whole swap screen
# (swap-pay-input, swap-max-button, the tab bar) disappeared. account_menu_add_account_button /
# account_menu_close_button belong to AccountMenuHeader and never render here, so anchoring on
# them made S-A-06 wait out 15s and report the picker as never opening when it had opened fine.
# Accept the drawer surface first; keep the menu ids for any screen that does use that component.
${SWAP_ACCOUNT_MENU_OPEN}               xpath=//*[@resource-id='pw_drawer_gesture_surface' or @content-desc='pw_drawer_gesture_surface' or @resource-id='account_menu_add_account_button' or @content-desc='account_menu_add_account_button' or @resource-id='account_menu_close_button' or @content-desc='account_menu_close_button']
${SWAP_ACCOUNT_ROW_ANY}                 xpath=//*[starts-with(@content-desc,'account_switcher_row_') or starts-with(@resource-id,'account_switcher_row_')]

# ── Multichain swap (PERA-5921..5924) ────────────────────────────────────────
# The chain filter is a FilterSelection whose chips are <prefix>_all and <prefix>_<chainId>.
# toChainFilterOptions returns [] for fewer than two chains, so on a single-network build the
# whole accessory is absent - that absence is the only part of this testable without one.
${SWAP_FROM_CHAIN_FILTER}               xpath=//*[@content-desc='swap_from_chain_filter' or @resource-id='swap_from_chain_filter']
${SWAP_TO_CHAIN_FILTER}                 xpath=//*[@content-desc='swap_to_chain_filter' or @resource-id='swap_to_chain_filter']
${SWAP_FROM_CHAIN_CHIP_ALL}             xpath=//*[@content-desc='swap_from_chain_filter_all' or @resource-id='swap_from_chain_filter_all']
${SWAP_TO_CHAIN_CHIP_ALL}               xpath=//*[@content-desc='swap_to_chain_filter_all' or @resource-id='swap_to_chain_filter_all']
${SWAP_FROM_CHAIN_CHIP_ANY}             xpath=//*[starts-with(@content-desc,'swap_from_chain_filter_') or starts-with(@resource-id,'swap_from_chain_filter_')]
${SWAP_TO_CHAIN_CHIP_ANY}               xpath=//*[starts-with(@content-desc,'swap_to_chain_filter_') or starts-with(@resource-id,'swap_to_chain_filter_')]
# Confirmation detail rows carry the quote's own numbers; they need a priced quote to exist.
${SWAP_CONFIRM_ROUTE}                   xpath=//*[@content-desc='swap-confirm-route' or @resource-id='swap-confirm-route']
${SWAP_CONFIRM_NETWORK_FEE}             xpath=//*[@content-desc='swap-confirm-network-fee' or @resource-id='swap-confirm-network-fee']
${SWAP_CONFIRM_PROVIDER_FEE}            xpath=//*[@content-desc='swap-confirm-provider-fee' or @resource-id='swap-confirm-provider-fee']
${SWAP_CONFIRM_RECEIVE_ACCOUNT}         xpath=//*[@content-desc='swap-confirm-receive-account' or @resource-id='swap-confirm-receive-account']
${SWAP_CONFIRM_CROSS_CHAIN_NOTE}        xpath=//*[@content-desc='swap-confirm-cross-chain-note' or @resource-id='swap-confirm-cross-chain-note']
${SWAP_CONFIRM_SPEND_APPROVAL_NOTE}     xpath=//*[@content-desc='swap-confirm-spend-approval-note' or @resource-id='swap-confirm-spend-approval-note']
${SWAP_CONFIRM_INSUFFICIENT_FEE}        xpath=//*[@content-desc='swap-confirm-insufficient-fee' or @resource-id='swap-confirm-insufficient-fee']
${SWAP_RECEIVING_ACCOUNT}               xpath=//*[@content-desc='swap_receiving_account' or @resource-id='swap_receiving_account']
${SWAP_TRACKED_ORDERS}                  xpath=//*[@content-desc='swap_tracked_orders' or @resource-id='swap_tracked_orders']
