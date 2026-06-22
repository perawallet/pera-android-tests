*** Settings ***
Library    AppiumLibrary

*** Variables ***
# ── Bottom sheets (config/provider/asset/confirm are @gorhom sheets) ─────────
${SWAP_BOTTOM_SHEET_BACKDROP}     xpath=//*[@content-desc='Bottom sheet backdrop']
${SWAP_BOTTOM_SHEET_HANDLE}       xpath=//*[@content-desc='Bottom sheet handle']

# ── Entry / navigation ───────────────────────────────────────────────────────
${SWAP_STAGING_BUNDLE_ID}         com.algorand.perarn.staging
${SWAP_TAB}                       accessibility_id=Swap
${SWAP_AGE_GATE_CONFIRM}          xpath=//*[@text='I am 18 or older' or @content-desc='I am 18 or older']
${SWAP_ACCOUNT_SELECTION_BUTTON}  accessibility_id=account_selection_button

# ── Introduction sheet (first-time only) ─────────────────────────────────────
${SWAP_INTRO_START_BUTTON}        accessibility_id=swap-intro-start-button
${SWAP_INTRO_SCROLL}              accessibility_id=swap-intro-scroll

# ── Swap form ────────────────────────────────────────────────────────────────
${SWAP_PAY_INPUT}                 accessibility_id=swap-pay-input
${SWAP_RECEIVE_AMOUNT}            accessibility_id=swap-receive-amount
${SWAP_BUTTON}                    accessibility_id=swap-button
${SWAP_MAX_BUTTON}                accessibility_id=swap-max-button
${SWAP_CONFIGURE_BUTTON}          accessibility_id=swap-configure-button
${SWAP_PROVIDER_ROW}              accessibility_id=swap-provider-row
${SWAP_QUOTE_DETAILS}             accessibility_id=swap-quote-details
# Missing testIDs (pending app PR) — placeholder locators, refine after testID PR lands:
${SWAP_FLIP_DIRECTION}            accessibility_id=swap-flip-direction
${SWAP_ASSET_SELECTOR_PAY}        accessibility_id=swap-asset-selector-pay
${SWAP_ASSET_SELECTOR_RECEIVE}    accessibility_id=swap-asset-selector-receive

# ── Configuration sheet ──────────────────────────────────────────────────────
${SWAP_CONFIG_BALANCE_INPUT}      accessibility_id=swap-config-balance-input
${SWAP_CONFIG_SLIPPAGE_INPUT}     accessibility_id=swap-config-slippage-input
${SWAP_CONFIG_SLIPPAGE_CUSTOM}    accessibility_id=swap-config-slippage-chip-custom
${SWAP_CONFIG_APPLY}              accessibility_id=swap-config-apply

# ── Provider sheet ───────────────────────────────────────────────────────────
${SWAP_PROVIDER_OPTION_AUTO}      accessibility_id=swap-provider-option-auto
${SWAP_PROVIDER_APPLY}            accessibility_id=swap-provider-apply

# ── Confirmation sheet (Tier 2 — execution; not run in Tier-1 suite) ─────────
${SWAP_CONFIRM}                   accessibility_id=swap-confirm
${SWAP_CONFIRM_WARNING}           accessibility_id=swap-confirm-warning
${SWAP_CONFIRM_SLIDE}             accessibility_id=swap-confirm-slide

# ── History & pairs ──────────────────────────────────────────────────────────
${SWAP_PAIR_HISTORY_WIDGET}       accessibility_id=swap-pair-history-widget
${SWAP_PAIR_HISTORY_SEE_ALL}      accessibility_id=swap-pair-history-see-all
${SWAP_HISTORY_LIST}              accessibility_id=swap-history-list
${SWAP_TOP_PAIRS}                 accessibility_id=swap-top-pairs
