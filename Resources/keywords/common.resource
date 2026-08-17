*** Settings ***
Library     AppiumLibrary
Resource    ../locators/onboarding.resource
Resource    ../locators/send_receive.resource
Resource    ../variables/common.resource


*** Keywords ***
Open Application For Tests
    [Documentation]    Opens the app and sets up a test account (create or import).
    [Arguments]    ${account_type}=create
    Open Application    ${BROWSERSTACK_URL}
    Setup Test Account    ${account_type}

Open Application For Onboarding
    [Documentation]    Opens the app without account setup — for onboarding tests.
    Open Application    ${BROWSERSTACK_URL}
    Wait For Welcome Screen

Wait For Welcome Screen
    [Documentation]    Cold app launch on a loaded CI device can take well over 30s to render the
    ...                welcome screen (native start + JS bundle + first paint), which intermittently
    ...                failed "onboarding_create_wallet_button did not appear in 30s". Wait
    ...                generously for either welcome CTA; if it still hasn't appeared, relaunch once
    ...                (a cold start can occasionally fail to foreground) and wait again. This is a
    ...                launch-timing safeguard, not a genuine app assertion.
    ${ready}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${CREATE_WALLET_BUTTON}    timeout=60s
    Return From Keyword If    ${ready}
    Run Keyword And Ignore Error    Terminate Application    ${STAGING_BUNDLE_ID}
    Sleep    2s
    Run Keyword And Ignore Error    Activate Application    ${STAGING_BUNDLE_ID}
    Wait Until Page Contains Element    ${CREATE_WALLET_BUTTON}    timeout=60s

Handle Terms Gate If Present
    [Documentation]    PERA-4468: tapping Create/Import on a fresh install opens a Terms &
    ...                Conditions bottom sheet that must be accepted before the flow proceeds.
    ...                Tolerant no-op once the current terms version is already accepted.
    ${shown}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${TERMS_AGREE_BUTTON}    timeout=8s
    Run Keyword If    ${shown}    Click Element    ${TERMS_AGREE_BUTTON}
    Run Keyword If    ${shown}    Sleep    1s

Setup Test Account
    [Documentation]    Creates or imports a test account and lands on the account screen.
    [Arguments]    ${account_type}=create
    # Cold app launch on a loaded CI device can take >10s to render the welcome screen; a too-short
    # detect window would wrongly conclude "not on welcome" and take the else branch. 40s tolerates
    # cold start on a fresh install (welcome always appears); an already-onboarded relaunch simply
    # waits it out then falls through to the else.
    ${on_welcome}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${CREATE_WALLET_BUTTON}    timeout=40s
    IF    ${on_welcome} and '${account_type}' == 'create'
        Create New Test Account
    ELSE IF    ${on_welcome} and '${account_type}' == 'import'
        Import Test Account
    ELSE
        Dismiss PIN Prompt If Present
        Dismiss Banners Carousel Modal If Present
        Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s
    END

Create New Test Account
    [Documentation]    Creates a new wallet and lands on Home. account_screen is a PWScreen
    ...                (accessible:false) — invisible to the Android accessibility tree — so we
    ...                dismiss the PIN prompt (it covers Home ~3s after creation) and confirm
    ...                Home via account_selection_button (accessible:true) instead.
    Wait Until Page Contains Element    ${CREATE_WALLET_BUTTON}    timeout=30s
    Click Element    ${CREATE_WALLET_BUTTON}
    Handle Terms Gate If Present
    Wait Until Page Contains Element    ${ACCOUNT_NAME_INPUT}    timeout=30s
    Input Text    ${ACCOUNT_NAME_INPUT}    Test Account
    Wait Until Page Contains Element    ${ACCOUNT_NAME_FINISH_BUTTON}    timeout=30s
    Click Element    ${ACCOUNT_NAME_FINISH_BUTTON}
    Dismiss PIN Prompt If Present
    Dismiss Banners Carousel Modal If Present
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s

Import Test Account
    [Documentation]    Imports an account using the 25-word mnemonic from environment.
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Click Element    ${IMPORT_WALLET_BUTTON}
    Handle Terms Gate If Present
    # Recent builds insert an ImportAccountOptions screen (choose "recover wallet") between the
    # Import button and the algo25/universal option sheet. Tolerant: click it if shown, then
    # re-check the terms gate (it can surface here instead), else proceed straight to algo25.
    ${recover_shown}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${IMPORT_OPTION_RECOVER_WALLET}    timeout=15s
    IF    ${recover_shown}
        Click Element    ${IMPORT_OPTION_RECOVER_WALLET}
        Handle Terms Gate If Present
    END
    Wait Until Page Contains Element    ${IMPORT_OPTIONS_ALGO25_BUTTON}    timeout=30s
    Click Element    ${IMPORT_OPTIONS_ALGO25_BUTTON}
    # Recent builds route through an ImportInfo screen (a "Recover" CTA) before the word-entry
    # screen. Tolerant: click it if shown, else proceed straight to the passphrase fields.
    ${info_shown}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${IMPORT_INFO_RECOVER_BUTTON}    timeout=15s
    IF    ${info_shown}    Click Element    ${IMPORT_INFO_RECOVER_BUTTON}
    Wait Until Page Contains Element    ${PASSPHRASE_INPUT_0}    timeout=30s
    Input Text    ${PASSPHRASE_INPUT_0}    ${MNEMONIC_25_WORD}
    Wait Until Page Contains Element    ${IMPORT_BUTTON}    timeout=30s
    Click Element    ${IMPORT_BUTTON}
    Wait Until Page Contains Element    ${ACCOUNT_NAME_FINISH_BUTTON}    timeout=30s
    Click Element    ${ACCOUNT_NAME_FINISH_BUTTON}
    Dismiss PIN Prompt If Present
    Dismiss Banners Carousel Modal If Present
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s

Dismiss PIN Prompt If Present
    [Documentation]    Dismisses the "Increase your security with a PIN" prompt that appears
    ...                ~3s after wallet creation/import. Taps "Don't ask again" (persists
    ...                suppression). No-op if not shown.
    ${shown}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${PIN_DONT_ASK_BUTTON}    timeout=20s
    IF    ${shown}
        Click Element    ${PIN_DONT_ASK_BUTTON}
        Sleep    1s
    END

Dismiss Banners Carousel Modal If Present
    [Documentation]    v7.0.2+ pops a full-screen promo "banners carousel" modal over Home after the
    ...                first wallet creation (remote-config announcement, e.g. "This is a test"). It
    ...                covers account_selection_button, so the Home wait times out unless it is closed.
    ...                Tap the X if present; no-op when absent (later launches / suppressed).
    ${shown}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${BANNERS_CAROUSEL_MODAL_CLOSE}    timeout=8s
    IF    ${shown}
        Click Element    ${BANNERS_CAROUSEL_MODAL_CLOSE}
        Sleep    1s
    END

Robust Back
    [Documentation]    Android back navigation that survives BrowserStack's Appium-node variance.
    ...                AppiumLibrary's `Press Keycode 4` now routes through `mobile: pressKey`, which
    ...                older uiautomator2 driver nodes don't expose -> intermittent
    ...                `UnknownMethodException: Unknown mobile command "pressKey"` (a real CI flake:
    ...                back-nav in setups/teardowns silently no-ops, so the next Home-surface wait
    ...                times out and the whole shared-session suite cascades). `Go Back` uses
    ...                driver.back() (the always-supported endpoint). Try it first; only if it errors
    ...                fall back to Press Keycode 4 — so this is a strict superset of the old behaviour
    ...                (never worse, and fixes the flake wherever Go Back is available).
    ${ok}=    Run Keyword And Return Status    Go Back
    Run Keyword If    not ${ok}    Run Keyword And Ignore Error    Press Keycode    4

Swipe By Percent
    [Documentation]    Swipes between two points expressed as % of screen width/height —
    ...                device-independent. AppiumLibrary 3.x Swipe uses keyword-only args.
    [Arguments]    ${start_x_pct}    ${start_y_pct}    ${end_x_pct}    ${end_y_pct}    ${duration}=800
    ${w}=    Get Window Width
    ${h}=    Get Window Height
    ${sx}=    Evaluate    int(${w} * ${start_x_pct} / 100)
    ${sy}=    Evaluate    int(${h} * ${start_y_pct} / 100)
    ${ex}=    Evaluate    int(${w} * ${end_x_pct} / 100)
    ${ey}=    Evaluate    int(${h} * ${end_y_pct} / 100)
    Swipe    start_x=${sx}    start_y=${sy}    end_x=${ex}    end_y=${ey}    duration=${duration}

Close App
    [Documentation]    Closes the current application session.
    Close Application
