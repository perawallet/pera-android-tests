*** Settings ***
Documentation       Pera Card — Tier 1 (backend-free) keywords. Reaching the activation entry,
...                 opening the intro, and the auth/onboarding entry screens. Everything deeper
...                 (dashboard, money, KYC) needs a Baanx sandbox session and is NOT here yet —
...                 see docs/PERA_CARD_AUTOMATION_PLAN.md.

Library             AppiumLibrary
Resource            ./common.resource
Resource            ./accounts.resource
Resource            ../locators/card.resource


*** Keywords ***
Reach Pera Card Activation
    [Documentation]    Open the account switcher and ensure the Pera Card activation row is present.
    ...                SKIPS (not fails) when the row is absent: Pera Card is gated behind the
    ...                enable_pera_card remote-config flag (on by default only in debug/staging
    ...                builds), so its absence on a given build is a precondition, not a defect.
    accounts.Open Account Switcher
    ${shown}=    common.Element Is Present    ${CARD_ACTIVATE_BUTTON}
    IF    not ${shown}
        Skip
        ...    Pera Card activation row absent — enable_pera_card is off on this build (it defaults on only in debug/staging). The card suite needs a flag-on build.
    END

Open Pera Card Intro
    [Documentation]    From the switcher's activation row into the Pera Card intro screen.
    Reach Pera Card Activation
    Click Element    ${CARD_ACTIVATE_BUTTON}
    Wait Until Page Contains Element    ${CARD_INTRO_CREATE_BUTTON}    timeout=30s

Open Pera Card Sign In
    [Documentation]    Intro -> "already have an account" -> sign-in screen.
    Open Pera Card Intro
    Click Element    ${CARD_INTRO_LOGIN_BUTTON}
    Wait Until Page Contains Element    ${CARD_SIGN_IN_EMAIL}    timeout=30s

Open Pera Card Onboarding Email
    [Documentation]    Intro -> "create account" -> onboarding email screen.
    Open Pera Card Intro
    Click Element    ${CARD_INTRO_CREATE_BUTTON}
    Wait Until Page Contains Element    ${CARD_ONB_EMAIL_INPUT}    timeout=30s

Element Should Be Interactable
    [Documentation]    Assert an element's `enabled` attribute equals the expected value, so a
    ...                disabled/enabled CTA can be proven without moving past it.
    [Arguments]    ${locator}    ${expected}
    Element Attribute Should Match    ${locator}    enabled    ${expected}

Reach Pera Card Dashboard
    [Documentation]    Open the card dashboard. SKIPS when there is no authenticated Baanx card
    ...                session: the dashboard is session-guarded, so without a sandbox card the
    ...                connected row routes to sign-in / onboarding instead. The whole money suite
    ...                needs this, so a missing session skips the case rather than failing it.
    accounts.Open Account Switcher
    ${connected}=    common.Element Is Present    ${CARD_CONNECTED_ROW}
    IF    ${connected}    Click Element    ${CARD_CONNECTED_ROW}
    ${on_dash}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${CARD_DASH_SCREEN}    timeout=20s
    IF    not ${on_dash}
        Skip
        ...    Pera Card dashboard not reachable — needs an authenticated Baanx sandbox card session (the dashboard is session-guarded). The money suite requires a provisioned card.
    END
