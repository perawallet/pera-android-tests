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

Launch App Session
    [Documentation]    Opens BrowserStack by default, or a connected Android device when
    ...                TEST_TARGET=local.
    IF    '${TEST_TARGET}' == 'local'
        Open Local Session
    ELSE
        Open Application    ${BROWSERSTACK_URL}
    END

Open Local Session
    [Documentation]    Opens a local UiAutomator2 session with app data cleared.
    Open Application    ${APPIUM_SERVER_URL}
    ...    platformName=Android
    ...    automationName=UiAutomator2
    ...    deviceName=${ANDROID_DEVICE_NAME}
    ...    udid=${ANDROID_DEVICE_UDID}
    ...    appPackage=${APP_PACKAGE}
    ...    appActivity=${APP_ACTIVITY}
    ...    autoGrantPermissions=${True}
    ...    noReset=${False}
    ...    fullReset=${False}
    ...    newCommandTimeout=${300}
    ...    adbExecTimeout=${60000}
    ...    uiautomator2ServerInstallTimeout=${120000}
    ...    skipDeviceInitialization=${SKIP_APPIUM_INIT}
    ...    skipServerInstallation=${SKIP_APPIUM_INIT}
    ...    disableWindowAnimation=${True}
    ...    ignoreHiddenApiPolicyError=${True}
    Set Global Variable    ${SESSION_OPEN}    ${True}
    Prepare Expo Dev Client If Present

Prepare Expo Dev Client If Present
    [Documentation]    Local installs are often Expo development clients. Connect to Metro,
    ...                dismiss the first-run developer-menu intro, then return to the app UI.
    IF    '${TEST_TARGET}' != 'local'    RETURN
    ${on_launcher}=    Run Keyword And Return Status
    ...    Wait Until Page Contains    Development Build    timeout=10s
    Return From Keyword If    not ${on_launcher}
    Click Element    xpath=//android.widget.EditText
    Clear Text    xpath=//android.widget.EditText
    Input Text    xpath=//android.widget.EditText    ${EXPO_DEV_SERVER_URL}
    Click Element    xpath=//*[@text='Connect']
    Wait Until Page Contains    developer menu    timeout=120s
    ${continue}=    Run Keyword And Return Status
    ...    Wait Until Page Contains    Continue    timeout=15s
    Run Keyword If    ${continue}    Click Element    xpath=//*[@text='Continue']
    Run Keyword If    ${continue}    Sleep    2s
    Press Keycode    4
    Sleep    3s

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
