*** Settings ***
Library     AppiumLibrary


*** Variables ***
# ── Tab bar ─────────────────────────────────────────────────────────────────
# "Fund" is the onramp/Buy tab, always in the bottom tab bar. "Home" returns.
${ONRAMP_FUND_TAB}          accessibility_id=Fund
${ONRAMP_HOME_TAB}          accessibility_id=Home

# ── Gates on first open ─────────────────────────────────────────────────────
# Onramp is withAgeGate-wrapped (shared AgeGate, same sheet as Discover) and shows
# a one-time introduction before the buy form.
${ONRAMP_AGE_CONFIRM}       xpath=//*[@text='I am 18 or older' or @content-desc='I am 18 or older']
${ONRAMP_INTRO_START}       accessibility_id=onramp-intro-start-button

# ── Buy screen (mainnet) ────────────────────────────────────────────────────
# onramp-screen is a PWView container → resource-id only on Android.
${ONRAMP_SCREEN}            xpath=//*[@resource-id='onramp-screen' or @content-desc='onramp-screen']
${ONRAMP_TAB_FUND}          accessibility_id=onramp-tab-fund
${ONRAMP_TAB_HISTORY}       accessibility_id=onramp-tab-history
${ONRAMP_COUNTRY_CHIP}      accessibility_id=onramp-country-chip
${ONRAMP_BUY_BUTTON}        accessibility_id=onramp-buy-button
${ONRAMP_PAY_INPUT}         accessibility_id=onramp-pay-input

# ── Testnet placeholder (ramp is mainnet-only) ──────────────────────────────
${ONRAMP_TESTNET_TITLE}     xpath=//*[@text='Not available on TestNet' or @content-desc='Not available on TestNet']
