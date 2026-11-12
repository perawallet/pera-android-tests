*** Settings ***
Library     AppiumLibrary


*** Variables ***
# Discover is a chrome-less full-screen WebView loading discover-mobile[-staging].perawallet.app.
# Only the tab, the age-gate, and the WebView container are natively assertable; all in-page content
# (search/dApps/tokens/NFTs) is remote HTML and would need webview-context (brittle) — out of scope
# for this stable native suite.
${DISCOVER_TAB}                 xpath=//*[@resource-id='Discover' or @content-desc='Discover']
${DISCOVER_WEBVIEW}             xpath=//android.webkit.WebView
# account_selection_button exposes as a bare resource-id with an EMPTY content-desc on the
# redesigned Home, so accessibility_id is blind to it - proven on device 2026-11-06: in one run
# the session setup found Home through this dual xpath while the swap suite's accessibility_id
# form timed out twice on the same screen.
${DISCOVER_ACCOUNT_BUTTON}      xpath=//*[@resource-id='account_selection_button' or @content-desc='account_selection_button']
${DISCOVER_HOME_TAB}            xpath=//*[@resource-id='Home' or @content-desc='Home']
# Age gate (shared component wrapping Discover)
${DISCOVER_AGE_CONFIRM}         xpath=//*[@text='I am 18 or older' or @content-desc='I am 18 or older']
${DISCOVER_AGE_LOADING}         xpath=//*[@resource-id='age-gate-loading' or @content-desc='age-gate-loading']
${DISCOVER_AGE_DECLARATION}     xpath=//*[@resource-id='age-gate-declaration' or @content-desc='age-gate-declaration']
${DISCOVER_AGE_RETRY}           xpath=//*[@resource-id='age-gate-retry' or @content-desc='age-gate-retry']
