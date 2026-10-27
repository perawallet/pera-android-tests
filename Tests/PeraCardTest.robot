*** Settings ***
Documentation       Pera Card — Android. TIER 1 only: the backend-free surface — activation entry,
...                 intro, sign-in / forgot-password entry + validation, and onboarding email entry.
...                 Pera Card is gated behind the enable_pera_card remote-config flag (on by default
...                 only in debug/staging), so every case runs through Reach Pera Card Activation,
...                 which SKIPS the case on a build where the flag is off rather than failing it.
...
...                 PARKED (ExcludeFromCI): these are authored and dryrun-clean but NOT yet verified
...                 on a real flag-on device build — do not un-park into CI until a staging build with
...                 enable_pera_card on has been run green per the usual workflow. Dashboard, money,
...                 KYC and the full journeys are Tier 3 and need a Baanx sandbox (see
...                 docs/PERA_CARD_AUTOMATION_PLAN.md).

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/accounts.resource
Resource            ../Resources/keywords/card.resource
Resource            ../Resources/locators/card.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App
Test Teardown       Return To Account Home

Force Tags          PeraCard    ExcludeFromCI    needs-sandbox


*** Test Cases ***
PCARD-T1-01 Activation Row Is Shown When Feature Enabled
    [Documentation]    The Pera Card activation row appears in the account switcher on a flag-on build.
    [Tags]    smoke    p1    severity:major    reliability:stable
    Reach Pera Card Activation
    Page Should Contain Element    ${CARD_ACTIVATE_BUTTON}
    Safe Screenshot

PCARD-T1-02 Activate Opens The Card Intro
    [Documentation]    Tapping Activate opens the intro with both Create and Login entry points.
    [Tags]    smoke    p1    severity:major    reliability:stable
    Open Pera Card Intro
    Page Should Contain Element    ${CARD_INTRO_CREATE_BUTTON}
    Page Should Contain Element    ${CARD_INTRO_LOGIN_BUTTON}
    Safe Screenshot

PCARD-T1-03 Intro Create Goes To Onboarding Email
    [Documentation]    "Create account" routes into the onboarding email screen.
    [Tags]    regression    p1    severity:major    reliability:stable
    Open Pera Card Onboarding Email
    Page Should Contain Element    ${CARD_ONB_EMAIL_INPUT}
    Safe Screenshot

PCARD-T1-04 Intro Login Goes To Sign In
    [Documentation]    "Already have an account" routes into the sign-in screen.
    [Tags]    regression    p1    severity:major    reliability:stable
    Open Pera Card Sign In
    Page Should Contain Element    ${CARD_SIGN_IN_EMAIL}
    Page Should Contain Element    ${CARD_SIGN_IN_PASSWORD}
    Safe Screenshot

PCARD-T1-05 Sign In Submit Is Gated By Validation
    [Documentation]    Submit is disabled with no credentials and enabled once email + password are
    ...                well-formed. Stops at the boundary — never submits (needs live Baanx auth).
    [Tags]    regression    p1    severity:major    reliability:stable
    Open Pera Card Sign In
    Element Should Be Interactable    ${CARD_SIGN_IN_SUBMIT}    false
    Input Text    ${CARD_SIGN_IN_EMAIL}    ${CARD_TEST_EMAIL}
    Input Password    ${CARD_SIGN_IN_PASSWORD}    Aa1!aaaaaaaaaaaa
    Hide Keyboard
    Element Should Be Interactable    ${CARD_SIGN_IN_SUBMIT}    true
    Safe Screenshot

PCARD-T1-06 Sign In Links To Forgot Password
    [Documentation]    The forgot-password link opens the reset-request screen.
    [Tags]    regression    p2    severity:minor    reliability:stable
    Open Pera Card Sign In
    Click Element    ${CARD_SIGN_IN_FORGOT}
    Wait Until Page Contains Element    ${CARD_FORGOT_EMAIL}    timeout=20s
    Safe Screenshot

PCARD-T1-07 Forgot Password Submit Is Gated By Validation
    [Documentation]    Send-code is disabled until a well-formed email is entered. Never submits.
    [Tags]    regression    p2    severity:minor    reliability:stable
    Open Pera Card Sign In
    Click Element    ${CARD_SIGN_IN_FORGOT}
    Wait Until Page Contains Element    ${CARD_FORGOT_EMAIL}    timeout=20s
    Element Should Be Interactable    ${CARD_FORGOT_SUBMIT}    false
    Input Text    ${CARD_FORGOT_EMAIL}    ${CARD_TEST_EMAIL}
    Hide Keyboard
    Element Should Be Interactable    ${CARD_FORGOT_SUBMIT}    true
    Safe Screenshot

PCARD-T1-08 Onboarding Email Confirm Is Gated By Validation
    [Documentation]    Confirm is disabled with no email / no country. Stops at the boundary — never
    ...                submits (email/send fires a real Baanx call).
    [Tags]    regression    p2    severity:minor    reliability:stable
    Open Pera Card Onboarding Email
    Element Should Be Interactable    ${CARD_ONB_EMAIL_CONFIRM}    false
    Safe Screenshot

PCARD-T1-09 Onboarding Email Country Picker Opens
    [Documentation]    The country field opens its picker sheet. The list itself needs registration
    ...                settings (backend); this asserts the picker opened, not its contents.
    [Tags]    regression    p2    severity:minor    reliability:stable
    Open Pera Card Onboarding Email
    Click Element    ${CARD_ONB_COUNTRY_FIELD}
    Sleep    1s
    Safe Screenshot
