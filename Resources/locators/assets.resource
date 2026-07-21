*** Settings ***
Documentation     Locators for the Assets feature — Android. Fund-free surface: add-asset search,
...               opt-in CONFIRMATION sheet (assert-only — real opt-in needs ~0.1 ALGO MBR), and
...               asset detail. Entry controls (Add Asset button, asset rows) have no testID in the
...               app, so they use label/text xpath; inner controls (search input, opt_in_*) are
...               real testIDs. Android exposes container/icon testIDs as resource-id only.
Library           AppiumLibrary

*** Variables ***
${AST_ACCOUNT_SELECTION_BUTTON}   accessibility_id=account_selection_button
${AST_MORE_BUTTON}                accessibility_id=more_button
# Add-asset "+" button — no testID; it carries the visible label "Add Asset".
${AST_ADD_ASSET_BUTTON}           xpath=//*[@text='Add Asset' or @content-desc='Add Asset']
# Shared search input (real testID, exposes as accessibility_id on both platforms).
${AST_SEARCH_INPUT}               accessibility_id=searchable-list-search-input
# Add-asset result rows have no testID -> tap the CLICKABLE ancestor of the USDC text (tapping the
# bare text node does not trigger the row's onPress).
${AST_USDC_RESULT}                xpath=//*[@clickable='true' and .//*[@text='USDC']]
# Opt-in confirmation sheet: opt_in_confirm is a PWSlideToConfirm raw testID -> Android resource-id
# only (accessibilityLabel-override family, same as the swap slide); opt_in_fee likewise.
${AST_OPT_IN_CONFIRM}             xpath=//*[@resource-id='opt_in_confirm' or @content-desc='opt_in_confirm']
${AST_OPT_IN_FEE}                 xpath=//*[@resource-id='opt_in_fee' or @content-desc='opt_in_fee']
${AST_OPT_IN_COPY_ID}             xpath=//*[@resource-id='opt_in_copy_id' or @content-desc='opt_in_copy_id']
# Asset detail screen — raw testID on a container -> resource-id on Android (match either).
${AST_ASSET_DETAILS_SCREEN}       xpath=//*[@resource-id='asset_details_screen' or @content-desc='asset_details_screen']
# ALGO row in the account overview list — no testID; the touchable row carries an aggregated
# content-desc ("Algo, Algo, 0.00, $ 0.00"). Tap the clickable row, not the bare 'Algo' text node.
${AST_ALGO_ROW}                   xpath=//*[@clickable='true' and contains(@content-desc,'Algo')]
${AST_BOTTOM_SHEET_BACKDROP}      xpath=//*[@content-desc='Bottom sheet backdrop']
${AST_APP_PACKAGE}                com.algorand.perarn.staging
