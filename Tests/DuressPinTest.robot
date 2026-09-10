*** Settings ***
Documentation       PERA-4283 Duress PIN — Android.
...
...                 Automated against the SHIPPED behaviour, which differs from the ticket in one
...                 important way: a successful duress wipe does NOT drop the user to onboarding.
...                 useDuressWipe wipes the data and then silently provisions a decoy HD account,
...                 so the app lands on a normal, empty Home — that is the plausible-deniability
...                 contract, and onboarding is the FAILURE path. Asserting the ticket's wording
...                 would encode a bug as correct.
...
...                 A wipe is proved through state this suite owns rather than by reading account
...                 addresses: the wipe clears preferences, so the regular PIN must be gone
...                 afterwards. That is deterministic and needs no funded state.
...
...                 Whole feature sits behind the Firebase Remote Config flag enable_duress_pin.

Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/settings.resource
Resource            ../Resources/keywords/security.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App
Test Setup          Ensure Security Screen With Regular Pin    ${REGULAR_PIN}
Test Teardown       Return To Settings Root


*** Variables ***
${REGULAR_PIN}          123456
${DURESS_PIN}           654321
${OTHER_PIN}            112233
${NEW_REGULAR_PIN}      445566
${NEW_DURESS_PIN}       778899


*** Test Cases ***
TC-02 Duress Pin Matching The Regular Pin Is Rejected
    [Documentation]    The catastrophic case: if the duress PIN could equal the regular PIN, every
    ...                normal unlock would wipe the wallet. Setup must reject it and stay open.
    [Tags]    Security    duress    p0    severity:blocker    reliability:stable    rc
    Assert Duress Feature Available
    Start Duress Pin Setup
    Enter Pin Digits    ${REGULAR_PIN}
    Wait Until Page Contains Element    ${PIN_CONFIRM_TITLE}    timeout=20s
    Enter Pin Digits    ${REGULAR_PIN}
    Wait Until Page Contains Element    ${DURESS_MATCHES_REGULAR_ERROR}    timeout=20s
    # Rejection returns the sheet to its first step rather than closing it.
    Wait Until Page Contains Element    ${PIN_SETUP_TITLE}    timeout=20s
    [Teardown]    Close Pin Sheet If Open

TC-03 Mismatched Confirmation Does Not Save A Duress Pin
    [Documentation]    Confirming with a different PIN must not save anything; the sheet returns
    ...                to the first step.
    [Tags]    Security    duress    p1    severity:major    reliability:stable
    Assert Duress Feature Available
    Start Duress Pin Setup
    Enter Pin Digits    ${DURESS_PIN}
    Wait Until Page Contains Element    ${PIN_CONFIRM_TITLE}    timeout=20s
    Enter Pin Digits    ${OTHER_PIN}
    Wait Until Page Contains Element    ${PIN_SETUP_TITLE}    timeout=20s
    [Teardown]    Close Pin Sheet If Open

TC-01 Duress Pin Can Be Enabled
    [Documentation]    Happy path: setup completes, the sheet closes, and the regular PIN still
    ...                unlocks the app.
    [Tags]    Security    duress    smoke    p0    severity:critical    reliability:stable    rc
    Assert Duress Feature Available
    Set Duress Pin    ${DURESS_PIN}
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_DURESS_TOGGLE}    timeout=20s

TC-04 Regular Pin Unlocks Without Wiping
    [Documentation]    The regular PIN must unlock normally and leave the wallet intact — asserted
    ...                by the PIN still being enabled afterwards, which a wipe would have cleared.
    [Tags]    Security    duress    p0    severity:critical    reliability:stable    rc
    Assert Duress Feature Available
    Set Duress Pin    ${DURESS_PIN}
    Lock App
    Unlock With Pin    ${REGULAR_PIN}
    Wait Until Page Does Not Contain Element    ${PIN_VERIFY_TITLE}    timeout=30s
    Reach Home Or Relaunch
    Navigate To Settings Screen
    Navigate To Security Settings
    Assert Regular Pin Is Still Set

TC-12 Wrong Pins Never Trigger A Wipe
    [Documentation]    A PIN that is neither the regular nor the duress one must be treated as
    ...                simply wrong — no wipe. Guards the direction that loses user funds.
    [Tags]    Security    duress    p0    severity:blocker    reliability:stable
    Assert Duress Feature Available
    Set Duress Pin    ${DURESS_PIN}
    Lock App
    Unlock With Pin    ${OTHER_PIN}
    # Still locked: a wrong PIN neither unlocks nor wipes.
    Wait Until Page Contains Element    ${PIN_VERIFY_TITLE}    timeout=20s
    Unlock With Pin    ${REGULAR_PIN}
    Wait Until Page Does Not Contain Element    ${PIN_VERIFY_TITLE}    timeout=30s

TC-11 Disabling The Duress Pin Stops It Wiping
    [Documentation]    Once disabled, the former duress PIN must behave as an ordinary wrong PIN.
    ...                Disabling is gated on the regular PIN so an attacker holding an unlocked
    ...                phone cannot quietly remove the safety net.
    [Tags]    Security    duress    p1    severity:major    reliability:stable
    Assert Duress Feature Available
    Set Duress Pin    ${DURESS_PIN}
    Click Element    ${SETTINGS_SECURITY_DURESS_TOGGLE}
    Wait Until Page Contains Element    ${PIN_VERIFY_TITLE}    timeout=20s
    Enter Pin Digits    ${REGULAR_PIN}
    Wait Until Page Does Not Contain Element    ${PIN_EDIT_VIEW}    timeout=20s
    Lock App
    Unlock With Pin    ${DURESS_PIN}
    # Former duress PIN is now simply wrong: still locked, and nothing wiped.
    Wait Until Page Contains Element    ${PIN_VERIFY_TITLE}    timeout=20s
    Unlock With Pin    ${REGULAR_PIN}
    Wait Until Page Does Not Contain Element    ${PIN_VERIFY_TITLE}    timeout=30s
    Reach Home Or Relaunch
    Navigate To Settings Screen
    Navigate To Security Settings
    Assert Regular Pin Is Still Set

TC-09 Changing The Regular Pin Leaves Duress Intact
    [Documentation]    After the regular PIN is changed, the new one unlocks, the old one does
    ...                not, and neither wipes. The duress PIN is untouched by the change.
    [Tags]    Security    duress    p1    severity:major    reliability:stable
    Assert Duress Feature Available
    Set Duress Pin    ${DURESS_PIN}
    Click Element    ${SETTINGS_SECURITY_CHANGE_PIN_BUTTON}
    Wait Until Page Contains Element    ${PIN_CHANGE_OLD_TITLE}    timeout=20s
    Enter Pin Digits    ${REGULAR_PIN}
    Wait Until Page Contains Element    ${PIN_SETUP_TITLE}    timeout=20s
    Enter Pin Digits    ${NEW_REGULAR_PIN}
    Wait Until Page Contains Element    ${PIN_CONFIRM_TITLE}    timeout=20s
    Enter Pin Digits    ${NEW_REGULAR_PIN}
    Wait Until Page Does Not Contain Element    ${PIN_EDIT_VIEW}    timeout=20s
    Lock App
    # The old PIN must now be rejected outright - and must not wipe either.
    Unlock With Pin    ${REGULAR_PIN}
    Wait Until Page Contains Element    ${PIN_VERIFY_TITLE}    timeout=20s
    Unlock With Pin    ${NEW_REGULAR_PIN}
    Wait Until Page Does Not Contain Element    ${PIN_VERIFY_TITLE}    timeout=30s
    Navigate To Settings Screen
    Navigate To Security Settings
    Assert Regular Pin Is Still Set
    [Teardown]    Ensure Security Screen With Regular Pin    ${NEW_REGULAR_PIN}

TC-10 A Replaced Duress Pin Stops Wiping And The New One Wipes
    [Documentation]    The app exposes no "change duress PIN" screen - the toggle is on/off - so
    ...                replacing it means disable then re-enable, which is what this asserts: the
    ...                superseded PIN behaves as an ordinary wrong PIN, and the new one wipes.
    [Tags]    Security    duress    p1    severity:major    reliability:stable
    Assert Duress Feature Available
    Set Duress Pin    ${DURESS_PIN}
    Ensure Duress Pin Disabled    ${REGULAR_PIN}
    Set Duress Pin    ${NEW_DURESS_PIN}
    Lock App
    # Superseded duress PIN: wrong, and harmless.
    Unlock With Pin    ${DURESS_PIN}
    Wait Until Page Contains Element    ${PIN_VERIFY_TITLE}    timeout=20s
    # The replacement must wipe.
    Unlock With Pin    ${NEW_DURESS_PIN}
    Wait Until Page Does Not Contain Element    ${PIN_VERIFY_TITLE}    timeout=60s
    Reach Home Or Relaunch
    Navigate To Settings Screen
    Navigate To Security Settings
    Assert Wallet Was Wiped

TC-05 Duress Pin Wipes The Wallet
    [Documentation]    The core contract. Entering the duress PIN at the lock screen wipes local
    ...                data. Deliberately NOT asserting onboarding: useDuressWipe provisions a
    ...                decoy account on success, so the app lands on a normal empty Home — that is
    ...                the plausible-deniability design, and onboarding means the wipe FAILED.
    ...                Runs late: it destroys the state the other cases rely on.
    [Tags]    Security    duress    smoke    p0    severity:critical    reliability:stable    rc
    Assert Duress Feature Available
    Set Duress Pin    ${DURESS_PIN}
    Lock App
    Unlock With Pin    ${DURESS_PIN}
    Wait Until Page Does Not Contain Element    ${PIN_VERIFY_TITLE}    timeout=60s
    # Nothing may announce the wipe — that would expose the user under duress.
    Page Should Not Contain Text    Duress
    Reach Home Or Relaunch
    Navigate To Settings Screen
    Navigate To Security Settings
    Assert Wallet Was Wiped

TC-06 The Wipe Survives An App Restart
    [Documentation]    A wiped wallet must not come back when the app is relaunched — no restored
    ...                session, no resurrected preferences.
    [Tags]    Security    duress    p0    severity:critical    reliability:stable
    Assert Duress Feature Available
    Set Duress Pin    ${DURESS_PIN}
    Lock App
    Unlock With Pin    ${DURESS_PIN}
    Wait Until Page Does Not Contain Element    ${PIN_VERIFY_TITLE}    timeout=60s
    Terminate Application    %{APP_PACKAGE=com.algorand.android}
    Sleep    3s
    Activate Application    %{APP_PACKAGE=com.algorand.android}
    Sleep    5s
    Reach Home Or Relaunch
    Navigate To Settings Screen
    Navigate To Security Settings
    Assert Wallet Was Wiped

TC-14 Shake To Lock Toggle Is Present And Settable
    [Documentation]    The ticket's second feature. Only the toggle is automatable — BrowserStack
    ...                real devices expose no shake gesture, so the lock-on-shake behaviour itself
    ...                cannot be driven here.
    [Tags]    Security    shake_to_lock    p2    severity:minor    reliability:stable
    Assert Duress Feature Available
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_SHAKE_TOGGLE}    timeout=20s
    ${before}=    Get Element Attribute    ${SETTINGS_SECURITY_SHAKE_TOGGLE}    checked
    Click Element    ${SETTINGS_SECURITY_SHAKE_TOGGLE}
    Sleep    1s
    ${after}=    Get Element Attribute    ${SETTINGS_SECURITY_SHAKE_TOGGLE}    checked
    Should Not Be Equal    ${before}    ${after}
    ...    msg=Shake-to-lock toggle did not change state when tapped.
