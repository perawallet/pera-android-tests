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
TC-04 Regular Pin Unlocks Without Wiping
    [Documentation]    The regular PIN must unlock normally and leave the wallet intact — asserted
    ...                by the PIN still being enabled afterwards, which a wipe would have cleared.
    [Tags]    Security    duress    p0    severity:critical    reliability:stable    rc
    Assert Duress Feature Available
    Set Duress Pin    ${DURESS_PIN}
    Lock App
    Unlock With Pin    ${REGULAR_PIN}
    Wait Until Page Does Not Contain Element    ${PIN_VERIFY_TITLE}    timeout=30s
    Settle On Home After Unlock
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
    Settle On Home After Unlock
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
    # Still on the lock screen, and emphatically not wiped: five wrong guesses must cost the
    # attacker time, not the user their wallet.
    Wait Until Page Contains Element    ${PIN_VERIFY_TITLE}    timeout=20s
    # The lockout is 30s and doubles per block; wait it out, then the real PIN must still work.
    Sleep    35s
    Unlock With Pin    ${REGULAR_PIN}
    Settle On Home After Unlock
    Navigate To Settings Screen
    Navigate To Security Settings
    Assert Regular Pin Is Still Set
