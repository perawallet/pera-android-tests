*** Settings ***
Documentation       PERA-4283 Duress PIN slow lock cases — Android.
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
    Settle After Normal Unlock
    Assert Regular Pin Is Still Set
    # Put the regular PIN back. This case is the only one that changes it, and every other case
    # (and the shared anchor) assumes ${REGULAR_PIN} — leaving it changed made the NEXT case
    # unable to unlock at all, so it failed in setup on a Home screen it could never reach.
    [Teardown]    Restore Regular Pin    ${NEW_REGULAR_PIN}    ${REGULAR_PIN}

TC-15 Repeated Wrong Pins Lock The User Out Without Wiping
    [Documentation]    The ticket lists attempt-counter/lockout behaviour under regression areas
    ...                but gives it no case. It matters here specifically: the wrong-PIN path and
    ...                the duress path are the two ways a PIN can be refused, and a wallet must
    ...                never be wiped by someone simply guessing. MAX_PIN_ATTEMPTS_BEFORE_LOCKOUT
    ...                is 5 and INITIAL_LOCKOUT_SECONDS is 30 (packages/security/src/constants.ts).
    [Tags]    Security    duress    lockout    p0    severity:blocker    reliability:stable
    Assert Duress Feature Available
    Set Duress Pin    ${DURESS_PIN}
    Lock App
    FOR    ${attempt}    IN RANGE    5
        Unlock With Pin    ${OTHER_PIN}
        Sleep    1s
    END
    # Five wrong PINs swap the PIN pad for the LockoutView — asserting the unlock title here was
    # asserting the wrong screen. What matters is that the attacker is held off and the wallet is
    # untouched: the lockout is shown, and Reset All Data is offered rather than performed.
    Wait Until Page Contains Element    ${PIN_LOCKOUT_VIEW}    timeout=20s
    Page Should Contain Element    ${PIN_LOCKOUT_RESET_BUTTON}
    # INITIAL_LOCKOUT_SECONDS is 30 and doubles per block; wait it out, then the PIN pad must
    # come back and the real PIN must still work.
    Sleep    35s
    Wait Until Page Contains Element    ${PIN_VERIFY_TITLE}    timeout=30s
    Unlock With Pin    ${REGULAR_PIN}
    Settle After Normal Unlock
    Assert Regular Pin Is Still Set
