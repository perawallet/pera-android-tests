*** Settings ***
Documentation       PERA-4283 Duress PIN keywords (Android).
...
...                 The PIN sheet is a small state machine: `setup` takes six digits and advances
...                 to `confirm`; `confirm` takes six more and calls the save handler. A rejected
...                 save (duress equal to the regular PIN, or a mismatched confirmation) returns
...                 the sheet to `setup` rather than closing it — which is what the negative cases
...                 assert.

Library             AppiumLibrary
Resource            ../locators/settings.resource
Resource            ./common.resource
Resource            ./settings.resource


*** Variables ***
# Single source of truth for the PIN fixtures. These live here, not only in the suites, because
# the keywords take them as argument defaults — a default that referenced a suite variable broke
# the keyword for any suite that did not happen to define it. Suites may still override.
${REGULAR_PIN}          123456
${DURESS_PIN}           654321
${OTHER_PIN}            112233
${NEW_REGULAR_PIN}      445566
${NEW_DURESS_PIN}       778899


*** Keywords ***
Assert Duress Feature Available
    [Documentation]    Duress PIN is gated behind the Firebase Remote Config flag
    ...                `enable_duress_pin`, whose built-in default is false. When the toggle is
    ...                absent the feature is off for this build — a real reason to skip. But the
    ...                Security screen must still be on display: if even the PIN toggle is gone we
    ...                are not where we think we are, and that is a broken test, not a disabled
    ...                feature. Failing that case is the difference between a skip that means
    ...                something and one that hides a defect.
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_PIN_TOGGLE}    timeout=30s
    Expand Advanced Security Panel
    ${duress}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${SETTINGS_SECURITY_DURESS_TOGGLE}
    IF    not ${duress}
        ${anchored}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${SETTINGS_SECURITY_REKEY_TOGGLE}
        Run Keyword If
        ...    not ${anchored}
        ...    Fail
        ...    Advanced Security panel is not showing its toggles — navigation broke, the feature flag is not the cause.
        ${why}=    Catenate
        ...    Duress PIN is not exposed on this build: the Firebase Remote Config flag
        ...    enable_duress_pin is off (its built-in default is false). The rest of the
        ...    Advanced Security panel renders, so this is the flag, not a stale locator.
        Skip    ${why}
    END

Get Duress Toggle State
    [Documentation]    Reads the duress switch. Android exposes it through `checked`.
    ${raw}=    Get Element Attribute    ${SETTINGS_SECURITY_DURESS_TOGGLE}    checked
    ${state}=    Evaluate    str($raw).strip().lower() in ('1', 'true')
    RETURN    ${state}

Enter Pin Digits
    [Documentation]    Types a 6-digit PIN on the numpad. The sheet advances by itself on the
    ...                sixth digit — there is no confirm button to press.
    [Arguments]    ${pin}
    FOR    ${digit}    IN    @{{ list($pin) }}
        Wait Until Page Contains Element
        ...    xpath=//*[@resource-id='numpad_key_${digit}' or @content-desc='numpad_key_${digit}']
        ...    timeout=15s
        Click Element    xpath=//*[@resource-id='numpad_key_${digit}' or @content-desc='numpad_key_${digit}']
        Sleep    0.2s
    END
    Sleep    1s

Set Regular Pin
    [Documentation]    Turns the regular PIN on and sets it (setup then confirm).
    [Arguments]    ${pin}
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_PIN_TOGGLE}    timeout=30s
    Click Element    ${SETTINGS_SECURITY_PIN_TOGGLE}
    Wait Until Page Contains Element    ${PIN_SETUP_TITLE}    timeout=20s
    Enter Pin Digits    ${pin}
    Wait Until Page Contains Element    ${PIN_CONFIRM_TITLE}    timeout=20s
    Enter Pin Digits    ${pin}
    Wait Until Page Does Not Contain Element    ${PIN_EDIT_VIEW}    timeout=20s

Start Duress Pin Setup
    [Documentation]    Taps the duress toggle and waits for the SETUP step of the PIN sheet.
    ...
    ...                The toggle is context-sensitive: OFF opens setup ("Choose your"), ON opens
    ...                the disable flow ("Enter your PIN"). If the tap lands on an ON toggle we
    ...                answer the verify step to clear it and tap again, rather than waiting out a
    ...                title that is never coming — and if neither step appears, we say so instead
    ...                of reporting a bare timeout that names no cause.
    [Arguments]    ${regular_pin}=${REGULAR_PIN}
    # A sheet left open by a previous case swallows the toggle tap (it cannot be dismissed by
    # backdrop or swipe), so clear it before tapping rather than tapping into it.
    Run Keyword And Ignore Error    Close Pin Sheet If Open
    Click Element    ${SETTINGS_SECURITY_DURESS_TOGGLE}
    ${setup}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${PIN_SETUP_TITLE}    timeout=15s
    Return From Keyword If    ${setup}
    ${verify}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${PIN_VERIFY_TITLE}
    IF    ${verify}
        # The toggle was ON: this is the disable flow. Clear it, then start setup properly.
        Enter Pin Digits    ${regular_pin}
        Run Keyword And Ignore Error
        ...    Wait Until Page Does Not Contain Element    ${PIN_EDIT_VIEW}    timeout=20s
        Run Keyword And Ignore Error    Close Pin Sheet If Open
        Click Element    ${SETTINGS_SECURITY_DURESS_TOGGLE}
    END
    ${open}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${PIN_EDIT_VIEW}
    Run Keyword If    not ${open}    Fail
    ...    Tapping the duress toggle opened no PIN sheet at all — the toggle is not reachable or not responding.
    # Name the step we actually landed on. A bare wait here reported only "Choose your did not
    # appear", which is true of every wrong state and says nothing about which one.
    ${on_setup}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${PIN_SETUP_TITLE}    timeout=20s
    Return From Keyword If    ${on_setup}
    ${confirm}=    Run Keyword And Return Status    Page Should Contain Element    ${PIN_CONFIRM_TITLE}
    ${verify2}=    Run Keyword And Return Status    Page Should Contain Element    ${PIN_VERIFY_TITLE}
    Fail    PIN sheet is open but not on the setup step (confirm=${confirm} verify=${verify2}) —
    ...    the duress flow started from an unexpected state.

Set Duress Pin
    [Documentation]    Full happy-path duress setup: setup digits, confirm digits, sheet closes.
    [Arguments]    ${pin}
    Start Duress Pin Setup
    Enter Pin Digits    ${pin}
    Wait Until Page Contains Element    ${PIN_CONFIRM_TITLE}    timeout=20s
    Enter Pin Digits    ${pin}
    Wait Until Page Does Not Contain Element    ${PIN_EDIT_VIEW}    timeout=20s

Dismiss System Overlay If Present
    [Documentation]    Clear an Android system overlay sitting over the app.
    ...
    ...                Backgrounding uses the home gesture, which on this device can raise Google's
    ...                Assistant / Circle-to-Search hint ("Touch and hold the Home button..."). It
    ...                covers the whole screen, so the lock screen behind it is never found and the
    ...                case fails reporting a lock that did in fact arm. Nothing here is the app's,
    ...                so dismiss it and carry on rather than asserting against it.
    ${overlay}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${SYSTEM_HINT_OVERLAY}
    Return From Keyword If    not ${overlay}
    Log    System overlay is covering the app; dismissing it    level=WARN
    FOR    ${attempt}    IN RANGE    3
        Run Keyword And Ignore Error    common.Robust Back
        Sleep    1s
        ${gone}=    Run Keyword And Return Status
        ...    Page Should Not Contain Element    ${SYSTEM_HINT_OVERLAY}
        IF    ${gone}    BREAK
    END

Lock App
    [Documentation]    Backgrounds the app long enough for the auto-lock to expire, then asserts
    ...                the lock screen (by its title — the overlay carries no testID).
    ...
    ...                125s is not padding: AUTO_LOCK_TIMEOUT_MS is 2 minutes
    ...                (packages/security/src/constants.ts), and usePinCode only reports the lock
    ...                as expired when the elapsed background time EXCEEDS it. Measured on device:
    ...                3s and 12s backgrounds do not lock at all, which is what made every
    ...                lock-dependent case here fail. Each call therefore costs just over two
    ...                minutes of wall clock — the reason this suite is split in two.
    FOR    ${attempt}    IN RANGE    3
        Background Application    125
        Dismiss System Overlay If Present
        ${locked}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${PIN_VERIFY_TITLE}    timeout=40s
        IF    ${locked}    BREAK
        Log    App did not lock on attempt ${attempt}; backgrounding again    level=WARN
    END
    # The lock only arms if React Native actually saw the background transition:
    # setAutoLockStartedAt runs on that event, and checkAutoLock returns false while it is null.
    # Appium's backgrounding does not always produce it, which is why this retries rather than
    # trusting one hop — measured, the same keyword locks on some runs and not others.
    Wait Until Page Contains Element    ${PIN_VERIFY_TITLE}    timeout=40s

Unlock With Pin
    [Documentation]    Enters a PIN at the lock screen. Does not assert the outcome — the caller
    ...                decides whether it expects Home, a wipe, or a rejection.
    [Arguments]    ${pin}
    Wait Until Page Contains Element    ${PIN_VERIFY_TITLE}    timeout=30s
    Enter Pin Digits    ${pin}

Complete Duress Unlock
    [Documentation]    Enters the duress PIN at the lock screen and waits for the wipe to finish.
    ...
    ...                The duress branch is deliberately slow and silent: useLockScreen raises a
    ...                "Logging in" overlay, runs performDuressWipe (wipe, then provision a decoy
    ...                HD account), and only then unlocks. Treating it like a normal unlock — wait
    ...                for the lock title to go, then navigate — races the wipe and lands on a
    ...                half-built Home, which is why the wipe cases failed on the Menu tab.
    [Arguments]    ${pin}
    Unlock With Pin    ${pin}
    # The overlay may come and go quickly; its absence is not an error, so only its persistence
    # is waited on.
    Run Keyword And Ignore Error
    ...    Wait Until Page Does Not Contain Element    ${PIN_LOGGING_IN}    timeout=120s
    Wait Until Page Does Not Contain Element    ${PIN_VERIFY_TITLE}    timeout=60s
    Settle On Home After Unlock
    # Relaunch once the wipe has finished. performDuressWipe clears every store and then
    # provisions a decoy account, so the tree is still rebuilding when Home first appears:
    # measured, account_selection_button is there but the Menu tab's contents are not, and
    # navigation to Settings times out on a wallet that is actually fine. A relaunch settles it
    # deterministically, and the wipe is already complete so nothing is lost.
    Relaunch App
    Settle On Home After Unlock

Settle After Normal Unlock
    [Documentation]    Waits out a NORMAL unlock, which returns you where you were rather than to
    ...                Home. The lock overlay simply lifts, so a case that backgrounded from the
    ...                Security screen is back on the Security screen — waiting for
    ...                account_selection_button there times out on a perfectly healthy app. Only
    ...                the duress path lands on Home, because the wipe resets navigation, which is
    ...                why the wipe cases pass with the Home wait and these did not.
    Wait Until Page Does Not Contain Element    ${PIN_VERIFY_TITLE}    timeout=45s
    Run Keyword And Ignore Error    Dismiss PIN Prompt If Present
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_PIN_TOGGLE}    timeout=30s

Settle On Home After Unlock
    [Documentation]    Waits out the post-unlock transition and clears what can sit over Home.
    ...                A successful unlock does not land on Home instantly — the overlay tears
    ...                down, and on the wipe path a decoy account is provisioned first — so a
    ...                bare wait for account_selection_button times out on a perfectly healthy
    ...                app. Dismiss while polling instead.
    FOR    ${i}    IN RANGE    6
        # The duress wipe clears preferences, so the app comes back in a fresh-install state and
        # re-shows the onboarding Terms sheet. Measured on device: post-wipe the tree carries
        # terms_agree_button and "I Agree" ON TOP of a perfectly normal Home — tab_menu_button is
        # present but the sheet swallows the tap, which is why navigating to Settings kept timing
        # out after a wipe. Clear the gate, not just the banners.
        Run Keyword And Ignore Error    Handle Terms Gate If Present
        Run Keyword And Ignore Error    Dismiss PIN Prompt If Present
        Run Keyword And Ignore Error    Dismiss Banners Carousel Modal If Present
        ${home}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=10s
        IF    ${home}    BREAK
    END
    Run Keyword And Ignore Error    Handle Terms Gate If Present
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s

Close Pin Sheet If Open
    [Documentation]    The PIN sheet sets enablePanDownToClose and enableCloseOnBackdropPress to
    ...                false, so its close button is the only way out. A negative case that leaves
    ...                the sheet standing would otherwise strand every case after it.
    ${open}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${PIN_EDIT_VIEW}
    IF    ${open}
        common.Click If Present    ${PIN_EDIT_CLOSE}
        Run Keyword And Ignore Error
        ...    Wait Until Page Does Not Contain Element    ${PIN_EDIT_VIEW}    timeout=10s
    END

Unlock If Locked
    [Documentation]    Enters the PIN when the lock screen is up; a no-op otherwise.
    [Arguments]    ${pin}
    ${locked}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${PIN_VERIFY_TITLE}
    IF    ${locked}
        Enter Pin Digits    ${pin}
        Sleep    3s
    END

Ensure Security Screen With Regular Pin
    [Documentation]    Idempotent test anchor: get to the Security screen with a regular PIN set.
    ...                Must be idempotent because these cases destroy their own preconditions — a
    ...                duress wipe clears the PIN, so the next case has to re-establish it.
    ...
    ...                Unlocking happens INSIDE the recovery loop, not before it: once a PIN is
    ...                set, every relaunch comes back to the lock screen, so a relaunch-then-wait
    ...                for Home can never succeed. That is what stranded the first eight cases.
    [Arguments]    ${pin}
    Run Keyword And Ignore Error    Close Pin Sheet If Open
    FOR    ${i}    IN RANGE    3
        Run Keyword And Ignore Error    Unlock If Locked    ${pin}
        Run Keyword And Ignore Error    Dismiss PIN Prompt If Present
        Run Keyword And Ignore Error    Dismiss Banners Carousel Modal If Present
        ${home}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=15s
        IF    ${home}    BREAK
        Relaunch App
    END
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s
    Navigate To Settings Screen
    Navigate To Security Settings
    ${pin_on}=    Get Element Attribute    ${SETTINGS_SECURITY_PIN_TOGGLE}    checked
    IF    '${pin_on}' != 'true'    Set Regular Pin    ${pin}
    # Normalise the duress toggle to OFF as well. Tapping it is context-sensitive: OFF opens the
    # setup flow, ON opens the disable flow. Leaving it ON from a previous case meant the next
    # case tapped for "setup" and got "verify" — every case after the first enable failed waiting
    # for a title that was never coming.
    Ensure Duress Pin Disabled    ${pin}

Ensure Duress Pin Disabled
    [Documentation]    Leaves the duress toggle OFF. Disabling is gated on the regular PIN, so the
    ...                verify step has to be answered before the toggle actually clears.
    [Arguments]    ${pin}
    ${present}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${SETTINGS_SECURITY_DURESS_TOGGLE}
    Return From Keyword If    not ${present}
    ${on}=    Get Element Attribute    ${SETTINGS_SECURITY_DURESS_TOGGLE}    checked
    Return From Keyword If    '${on}' != 'true'
    Click Element    ${SETTINGS_SECURITY_DURESS_TOGGLE}
    ${verify}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${PIN_VERIFY_TITLE}    timeout=15s
    IF    ${verify}
        Enter Pin Digits    ${pin}
        Run Keyword And Ignore Error
        ...    Wait Until Page Does Not Contain Element    ${PIN_EDIT_VIEW}    timeout=20s
    END
    Run Keyword And Ignore Error    Close Pin Sheet If Open

Restore Regular Pin
    [Documentation]    Changes the regular PIN back after a case that altered it, so the suite
    ...                returns to the state every other case and the shared anchor assume. A test
    ...                that changes global state and leaves it changed breaks its successors, not
    ...                itself — which is exactly how this showed up: the next case failed in setup.
    [Arguments]    ${current}    ${target}
    Run Keyword And Ignore Error    Unlock If Locked    ${current}
    Run Keyword And Ignore Error    Close Pin Sheet If Open
    ${on_security}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${SETTINGS_SECURITY_CHANGE_PIN_BUTTON}
    IF    not ${on_security}
        Run Keyword And Ignore Error    Ensure Security Screen With Regular Pin    ${current}
    END
    common.Click If Present    ${SETTINGS_SECURITY_CHANGE_PIN_BUTTON}
    ${asked}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${PIN_CHANGE_OLD_TITLE}    timeout=20s
    IF    ${asked}
        Enter Pin Digits    ${current}
        Run Keyword And Ignore Error
        ...    Wait Until Page Contains Element    ${PIN_SETUP_TITLE}    timeout=20s
        Enter Pin Digits    ${target}
        Run Keyword And Ignore Error
        ...    Wait Until Page Contains Element    ${PIN_CONFIRM_TITLE}    timeout=20s
        Enter Pin Digits    ${target}
        Run Keyword And Ignore Error
        ...    Wait Until Page Does Not Contain Element    ${PIN_EDIT_VIEW}    timeout=20s
    END
    Run Keyword And Ignore Error    Close Pin Sheet If Open

Assert Regular Pin Is Still Set
    [Documentation]    Proves no wipe occurred. A duress wipe clears preferences, so the PIN would
    ...                be gone; asserting the toggle is still on is a stronger check than "we
    ...                reached Home", which is equally true after a wipe (the decoy wallet lands
    ...                on Home too).
    ${pin_on}=    Get Element Attribute    ${SETTINGS_SECURITY_PIN_TOGGLE}    checked
    Should Be Equal    ${pin_on}    true
    ...    msg=Regular PIN is no longer set — preferences were cleared, which means a wipe ran when it should not have.

Assert Wallet Was Wiped
    [Documentation]    Proves the duress wipe ran, using state this suite owns. The wipe clears
    ...                preferences, so the regular PIN must be gone. Reading account addresses
    ...                would be the obvious check, but the decoy wallet also lands on Home with an
    ...                account, so presence alone proves nothing.
    ${pin_on}=    Get Element Attribute    ${SETTINGS_SECURITY_PIN_TOGGLE}    checked
    Should Be Equal    ${pin_on}    false
    ...    msg=Regular PIN survived the duress PIN entry — the wipe did not run.
