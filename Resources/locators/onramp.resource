*** Settings ***
Library     AppiumLibrary


*** Variables ***
# ── Tab bar ─────────────────────────────────────────────────────────────────
# "Fund" is the onramp/Buy tab, always in the bottom tab bar. "Home" returns.
${ONRAMP_FUND_TAB}          xpath=//*[@resource-id='Fund' or @content-desc='Fund']
${ONRAMP_HOME_TAB}          xpath=//*[@resource-id='Home' or @content-desc='Home']

# ── Gates on first open ─────────────────────────────────────────────────────
# Onramp is withAgeGate-wrapped (shared AgeGate, same sheet as Discover) and shows
# a one-time introduction before the buy form.
${ONRAMP_AGE_CONFIRM}       xpath=//*[@text='I am 18 or older' or @content-desc='I am 18 or older']
${ONRAMP_INTRO_START}       xpath=//*[@resource-id='onramp-intro-start-button' or @content-desc='onramp-intro-start-button']

# ── Buy screen (mainnet) ────────────────────────────────────────────────────
# onramp-screen is a PWView container → resource-id only on Android.
${ONRAMP_SCREEN}            xpath=//*[@resource-id='onramp-screen' or @content-desc='onramp-screen']
${ONRAMP_TAB_FUND}          xpath=//*[@resource-id='onramp-tab-fund' or @content-desc='onramp-tab-fund']
${ONRAMP_TAB_HISTORY}       xpath=//*[@resource-id='onramp-tab-history' or @content-desc='onramp-tab-history']
${ONRAMP_COUNTRY_CHIP}      xpath=//*[@resource-id='onramp-country-chip' or @content-desc='onramp-country-chip']
${ONRAMP_BUY_BUTTON}        xpath=//*[@resource-id='onramp-buy-button' or @content-desc='onramp-buy-button']
${ONRAMP_PAY_INPUT}         xpath=//*[@resource-id='onramp-pay-input' or @content-desc='onramp-pay-input']

# ── Testnet placeholder (ramp is mainnet-only) ──────────────────────────────
${ONRAMP_TESTNET_TITLE}     xpath=//*[@text='Not available on TestNet' or @content-desc='Not available on TestNet']
