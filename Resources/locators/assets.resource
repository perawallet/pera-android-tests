*** Settings ***
Documentation       Locators for the Assets feature — Android. Fund-free surface: add-asset search,
...                 opt-in CONFIRMATION sheet (assert-only — real opt-in needs ~0.1 ALGO MBR), and
...                 asset detail. Entry controls (Add Asset button, asset rows) have no testID in the
...                 app, so they use label/text xpath; inner controls (search input, opt_in_*) are
...                 real testIDs. Android exposes container/icon testIDs as resource-id only.

Library             AppiumLibrary


*** Variables ***
# account_selection_button exposes as a bare resource-id with an EMPTY content-desc on the
# redesigned Home, so accessibility_id is blind to it - proven on device 2026-11-06: in one run
# the session setup found Home through this dual xpath while the swap suite's accessibility_id
# form timed out twice on the same screen.
${AST_ACCOUNT_SELECTION_BUTTON}     xpath=//*[@resource-id='account_selection_button' or @content-desc='account_selection_button']
${AST_MORE_BUTTON}                  xpath=//*[@resource-id='more_button' or @content-desc='more_button']
# Add-asset "+" button — no testID; it carries the visible label "Add Asset".
${AST_ADD_ASSET_BUTTON}             xpath=//*[@text='Add Asset' or @content-desc='Add Asset']
# Shared search input (real testID, exposes as accessibility_id on both platforms).
# resource-id with empty content-desc on this build, so accessibility_id is blind — match either.
${AST_SEARCH_INPUT}                 xpath=//*[@resource-id='searchable-list-search-input' or @content-desc='searchable-list-search-input']
# Add-asset result rows have no testID -> tap the CLICKABLE ancestor of the USDC text (tapping the
# bare text node does not trigger the row's onPress).
# AssetItemView renders testID `asset_row_<assetId>` on the pressable row, so target that
# rather than guessing at a clickable ancestor containing the text 'USDC' — that heuristic
# matched a CONTAINER, and tapping it did nothing, so the opt-in sheet never opened.
# First row after a USDC search. Tapping the row is what requests the opt-in confirmation.
# Result rows carry the testID on resource-id (content-desc is the human asset text, e.g.
# "Algo, ALGO, ..."), so a content-desc starts-with match is blind on this build — match resource-id too.
${AST_USDC_RESULT}                  xpath=(//*[starts-with(@resource-id,'asset_row_') or starts-with(@content-desc,'asset_row_')])[1]
# Opt-in confirmation sheet. PWSlideToConfirm routes its testID through getTestProps, which sets
# accessibilityLabel too, so these ARE reachable as accessibility_id — the earlier comment claiming
# resource-id only was wrong. That matters: a wildcard //*[...] xpath does not resolve on these
# asset screens (same failure as the T&C gate), so the native strategy is the reliable one.
# resource-id with NO content-desc on the redesigned build (device-proven) → accessibility_id blind.
${AST_OPT_IN_CONFIRM}               xpath=//*[@resource-id='opt_in_confirm' or @content-desc='opt_in_confirm']
${AST_OPT_IN_FEE}                   xpath=//*[@resource-id='opt_in_fee' or @content-desc='opt_in_fee']
${AST_OPT_IN_COPY_ID}               xpath=//*[@resource-id='opt_in_copy_id' or @content-desc='opt_in_copy_id']
# Opt-out confirmation (funded/testnet execution): slide + cancel are raw testIDs -> resource-id.
${AST_OPT_OUT_CONFIRM}              xpath=//*[@resource-id='opt_out_confirm' or @content-desc='opt_out_confirm']
${AST_OPT_OUT_CANCEL}               xpath=//*[@resource-id='opt_out_cancel' or @content-desc='opt_out_cancel']
# Testnet ASA used for opt-in/opt-out execution (testnet USDC).
${AST_TESTNET_ASSET_ID}             10458941
# Asset detail screen — raw testID on a container -> resource-id on Android (match either).
${AST_ASSET_DETAILS_SCREEN}         xpath=//*[@resource-id='asset_details_screen' or @content-desc='asset_details_screen']
# ALGO row in the account overview list — no testID; the touchable row's aggregated content-desc
# STARTS WITH "Algo," (e.g. "Algo, ****, ****"). starts-with avoids matching the "Buy Algo" empty-
# state button (which also contains 'Algo').
${AST_ALGO_ROW}                     xpath=//*[@resource-id='asset_row_0' or @content-desc='asset_row_0']
# NFTs / collectibles (KQB4 opted into 3 testnet NFTs: Drizzy, PakTani@arc3, Algo Pixelboard).
${AST_NFT_TAB}                      xpath=//*[@resource-id='tab_nfts' or @content-desc='tab_nfts']
${AST_COLLECTIBLE_ROW_ANY}          xpath=//*[starts-with(@resource-id,'collectible_row_') or starts-with(@content-desc,'collectible_row_')]
${AST_COLLECTIBLE_DETAIL}           xpath=//*[@resource-id='collectible_detail_screen' or @content-desc='collectible_detail_screen']
${AST_BOTTOM_SHEET_BACKDROP}        xpath=//*[@content-desc='Bottom sheet backdrop']
${AST_APP_PACKAGE}                  %{APP_PACKAGE=com.algorand.perarn.staging}

# --- Manage sheet + sort/filter/remove (PERA-4686 manage button + existing inner testIDs) ---
# resource-id with EMPTY content-desc on this build (device-proven) → accessibility_id is blind.
${AST_MANAGE_BUTTON}                xpath=//*[@resource-id='manage_assets_button' or @content-desc='manage_assets_button']
# These rows are PWTouchableOpacity with a plain testID. On Android RN maps testID to
# resource-id, while accessibility_id matches content-desc — which is only set from
# accessibilityLabel. So accessibility_id never matched them, which is why every manage-sheet
# case failed on a sheet that was open. manage_assets_remove already used the dual form; these
# did not.
${AST_MANAGE_SORT}                  xpath=//*[@resource-id='manage_assets_sort' or @content-desc='manage_assets_sort']
${AST_MANAGE_FILTER}                xpath=//*[@resource-id='manage_assets_filter' or @content-desc='manage_assets_filter']
${AST_MANAGE_REMOVE}                xpath=//*[@resource-id='manage_assets_remove' or @content-desc='manage_assets_remove']
${AST_SORT_OPTION_ANY}              xpath=//*[starts-with(@resource-id,'asset_sort_option_') or starts-with(@content-desc,'asset_sort_option_')]
${AST_FILTER_HIDE_ZERO}             xpath=//*[@resource-id='asset_filter_hide_zero_balance' or @content-desc='asset_filter_hide_zero_balance']
${AST_FILTER_DISPLAY_NFTS}          xpath=//*[@resource-id='asset_filter_display_nfts' or @content-desc='asset_filter_display_nfts']
${AST_REMOVE_ASSETS_SCREEN}         xpath=//*[@resource-id='remove_assets_screen' or @content-desc='remove_assets_screen']
# --- Phase-2 (PERA-4686) NEW testIDs: sort/filter Apply + asset-detail action buttons + select-all ---
${AST_SORT_APPLY_BUTTON}            xpath=//*[@resource-id='asset_sort_apply_button' or @content-desc='asset_sort_apply_button']
${AST_FILTER_APPLY_BUTTON}          xpath=//*[@resource-id='asset_filter_apply_button' or @content-desc='asset_filter_apply_button']
${AST_SELECT_ALL_BUTTON}            xpath=//*[@resource-id='remove_assets_select_all_button' or @content-desc='remove_assets_select_all_button']
${AST_DETAIL_SWAP_BUTTON}           xpath=//*[@resource-id='asset_detail_swap_button' or @content-desc='asset_detail_swap_button']
${AST_DETAIL_SEND_BUTTON}           xpath=//*[@resource-id='asset_detail_send_button' or @content-desc='asset_detail_send_button']
${AST_DETAIL_RECEIVE_BUTTON}        xpath=//*[@resource-id='asset_detail_receive_button' or @content-desc='asset_detail_receive_button']
${AST_DETAIL_BUY_BUTTON}            xpath=//*[@resource-id='asset_detail_buy_button' or @content-desc='asset_detail_buy_button']
${AST_DETAIL_COPY_BUTTON}           xpath=//*[@resource-id='asset_detail_copy_address_button' or @content-desc='asset_detail_copy_address_button']
