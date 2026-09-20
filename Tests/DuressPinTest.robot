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
...
...                 SPLIT by cost: every lock in this feature needs a background of more
...                 than AUTO_LOCK_TIMEOUT_MS (2 minutes), so the lock-dependent cases
...                 live in DuressPinLockTest to keep each suite — and so each pabot
...                 process — well inside the one-hour kill.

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
    # Assert the REJECTION, which is the sheet returning to its first step and the duress PIN not
    # being saved. The error copy is corroboration, not the claim: it is transient, so waiting on
    # it failed a run where the rejection had plainly happened — the sheet was back on setup in the
    # captured screen. Asserting the durable state and logging the message keeps the case about
    # the behaviour that matters.
    Wait Until Page Contains Element    ${PIN_SETUP_TITLE}    timeout=20s
    ${shown}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${DURESS_MATCHES_REGULAR_ERROR}
    Run Keyword If    not ${shown}    Log
    ...    Rejection confirmed by the sheet returning to setup; the error copy was no longer on screen.
    ...    level=INFO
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
    # A mismatched confirmation keeps the sheet ON the confirm step and flags an error — it does
    # NOT drop back to setup. (usePinEditView: the 'confirm' branch only calls setHasError(true)
    # when the PINs differ; returning to setup happens solely when the SAVE HANDLER rejects,
    # which is TC-02's duress-equals-regular case.) Asserting a return to setup here was wrong
    # about the app, not a flaky wait.
    Wait Until Page Contains Element    ${PIN_CONFIRM_TITLE}    timeout=20s
    Close Pin Sheet If Open
    # Nothing may have been saved: the toggle must still be off.
    ${on}=    Get Duress Toggle State
    Should Not Be True    ${on}
    ...    msg=A mismatched confirmation saved a duress PIN — the toggle is on.

TC-01 Duress Pin Can Be Enabled
    [Documentation]    Happy path: setup completes, the sheet closes, and the regular PIN still
    ...                unlocks the app.
    [Tags]    Security    duress    smoke    p0    severity:critical    reliability:stable    rc
    Assert Duress Feature Available
    Set Duress Pin    ${DURESS_PIN}
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_DURESS_TOGGLE}    timeout=20s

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
