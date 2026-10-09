*** Settings ***
Documentation       Cloud Backup - PERA-5849.
...
...                 The SECOND of the two features called "backup", and the one that can actually
...                 be automated. Confirmed with product (2026-10-07): the red "You need to backup
...                 the recovery passphrase" banner is a DIFFERENT feature, shown only when an
...                 account holds funds and has never been through passphrase confirmation. Cloud
...                 Backup is independent of funding entirely.
...
...                 Gated on enable_cloud_backup, which defaults off and cannot be set from a test
...                 via Firebase. The suite turns it on through the on-device override screen - see
...                 FeatureFlagsTest, which proves that path separately so a failure here is never
...                 ambiguous about whether the flag was the problem.
...
...                 Fund-free throughout, so unlike the passphrase-reminder suite nothing here is
...                 parked. The encryption passphrase this flow generates belongs to a throwaway
...                 wallet the suite creates, which is why reading it is acceptable where reading a
...                 funded account's recovery phrase is not.
...
...                 Chained: the flow is a wizard and each case continues where the last stopped.
...
...                 CB-09 AND CB-10 ARE PARKED, AND NOT FOR A TEST REASON. Submitting a CORRECT
...                 quiz answer calls registerBackup, and useRegisterCloudBackupMutation needs a
...                 deviceId:
...
...                 const deviceId = useDeviceID(network)
...                 if (!deviceId) { ... }
...
...                 deviceId comes from POST /api/v3/devices, which returns 401 on a build without
...                 BACKEND_API_KEY. On such a build the flow simply never leaves the verify screen,
...                 so cloud_backup_store_encryption_key_screen never renders and everything
...                 downstream of registration - the store-key guard, the overview, the account,
...                 contact and passkey selection and review screens - is unreachable.
...
...                 This is the SAME blocker that stops shared-account creation (see the multisig
...                 suites), and it was mistaken three times for a locator fault: the message says
...                 the element never appeared, which looks identical to a bad selector. Check what
...                 the preceding action DOES before re-tuning a locator.
...
...                 Un-park both on a build carrying BACKEND_API_KEY - a team CI build does.

Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/cloud_backup.resource
Resource            ../Resources/locators/cloud_backup.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App


*** Test Cases ***
CB-01 Cloud Backup Is Reachable Once The Flag Is Enabled
    [Documentation]    The whole suite rests on this: the Settings row renders only when
    ...                enable_cloud_backup is on, so this case also proves the override actually
    ...                took effect rather than merely being toggled.
    [Tags]    CloudBackup    p1    severity:blocker    reliability:stable
    Enable Cloud Backup And Open It
    Page Should Contain Element    ${CB_INTRO_STEPS}

CB-02 Intro Continues To The Set-Up Or Restore Choice
    [Documentation]    Both routes must be offered - a build that lost the restore entry would
    ...                strand anyone with an existing backup.
    [Tags]    CloudBackup    p1    severity:major    reliability:stable
    common.Tap Element Onscreen    ${CB_INTRO_CONTINUE}
    Wait Until Page Contains Element    ${CB_SCREEN}    timeout=20s
    Page Should Contain Element    ${CB_SETUP_OPTION}
    Page Should Contain Element    ${CB_RESTORE_OPTION}

CB-03 Set Up Generates An Encryption Passphrase
    [Documentation]    The count is the point. A grid that renders a screen but no words, or a
    ...                truncated key, leaves a backup that can never be restored - and would pass
    ...                any existence-only check.
    [Tags]    CloudBackup    p1    severity:blocker    reliability:stable
    common.Tap Element Onscreen    ${CB_SETUP_OPTION}
    Wait Until Page Contains Element    ${CB_SETUP_SCREEN}    timeout=30s
    ${n}=    Count Passphrase Words
    Should Be True
    ...    ${n} >= 12
    ...    msg=The Cloud Backup encryption passphrase rendered ${n} words. A partial key cannot decrypt a backup, so the backup it protects would be unrecoverable.

CB-04 Every Encryption Passphrase Word Is Readable
    [Documentation]    Guards the exposure trap: the id sits on the grid CELL, whose own text is
    ...                empty, and the word is a child TextView. If an id is ever moved onto the
    ...                word's PWText, getTestProps overwrites it on Android content-desc and every
    ...                cell reads back blank while the screen still looks perfectly correct.
    [Tags]    CloudBackup    p1    severity:blocker    reliability:stable
    @{words}=    Collect Cloud Backup Passphrase
    Set Suite Variable    @{CB_PASSPHRASE}    @{words}
    FOR    ${w}    IN    @{words}
        Should Not Be Empty    ${w}    msg=A passphrase cell rendered no text.
        Should Match Regexp
        ...    ${w}
        ...    ^[a-zA-Z]+$
        ...    msg=Passphrase word "${w}" is not alphabetic - the cell is exposing an id or a position number instead of the word.
    END

CB-05 Proceed Requires Acknowledging The Passphrase Was Saved
    [Documentation]    The checkbox is the user's statement that they wrote the key down. A build
    ...                that let Proceed through without it would move people past the only copy of
    ...                a key they cannot otherwise recover.
    [Tags]    CloudBackup    p1    severity:blocker    reliability:stable
    ${enabled}=    Get Element Attribute    ${CB_SETUP_PROCEED}    enabled
    Should Be Equal
    ...    ${enabled}
    ...    false
    ...    msg=Proceed was enabled before the "I saved it" checkbox was ticked, so a user can pass the encryption key screen without ever confirming they kept it.

CB-06 Acknowledging Enables Proceed And Reaches The Verify Quiz
    [Tags]    CloudBackup    p1    severity:major    reliability:stable
    # The checkbox sits near the bottom of a scrollable screen and is not in the tree until
    # scrolled in on a shorter viewport - CB-06 failed on device with "not present at all" while
    # the same element was plainly there on a taller emulator screen.
    common.Scroll Until Element Present    ${CB_SETUP_CHECKBOX}
    common.Tap Element Onscreen    ${CB_SETUP_CHECKBOX}
    ${enabled}=    Get Element Attribute    ${CB_SETUP_PROCEED}    enabled
    Should Be Equal    ${enabled}    true
    ...    msg=Proceed stayed disabled after the acknowledgement checkbox was ticked.
    common.Tap Element Onscreen    ${CB_SETUP_PROCEED}
    Wait Until Page Contains Element    ${CB_VERIFY_SCREEN}    timeout=20s

CB-07 Verify Quiz Offers Word Challenges
    [Tags]    CloudBackup    p2    severity:major    reliability:stable
    @{items}=    Get WebElements    ${CB_VERIFY_ITEM_ANY}
    ${n}=    Get Length    ${items}
    Should Be True
    ...    ${n} > 0
    ...    msg=The verify screen rendered no items, so the encryption key is accepted without the user ever confirming they have it.

CB-08 Answering Every Word Correctly Is Accepted
    [Documentation]    Answers from the passphrase the app itself displayed, so this asserts the
    ...                quiz accepts the REAL key rather than merely that taps land.
    [Tags]    CloudBackup    p1    severity:blocker    reliability:stable
    # Assert the BEFORE state too. Without it, "enabled after answering" passes on a build whose
    # gating was removed entirely - the button would simply always be enabled and the quiz would
    # wave everyone through. The app gates it today (isDisabled={!isFilled || isRegistering}); this
    # is what notices if that stops being true.
    ${before}=    Get Element Attribute    ${CB_VERIFY_PROCEED}    enabled
    Should Be Equal
    ...    ${before}
    ...    false
    ...    msg=The verify Proceed button was enabled before any quiz item was answered, so the encryption-key check can be skipped entirely.
    Answer Cloud Backup Verify Quiz    @{CB_PASSPHRASE}
    ${enabled}=    Get Element Attribute    ${CB_VERIFY_PROCEED}    enabled
    Should Be Equal
    ...    ${enabled}
    ...    true
    ...    msg=The verify step stayed blocked after every word was answered from the passphrase the app displayed itself.

CB-09 Storing The Encryption Key Requires Acknowledgement
    [Documentation]    Asserts the credentials screen's own guard, on a quiz that is still in its
    ...                original state - the wrong-answer case runs LAST, deliberately, so nothing
    ...                has to recover from it.
    ...
    ...                That screen is the last point at which a user can lose access to their
    ...                backup forever - the app's own copy says these credentials are
    ...                unrecoverable - so Enable must stay disabled until acknowledged. Asserted in
    ...                BOTH directions so a build that removed the gate fails.
    ...
    ...                Stops short of tapping Enable: that writes to Google Drive / iCloud, which
    ...                BrowserStack devices have no session for. The GATING is testable without a
    ...                cloud account; the upload is not, and stays under PERA-5851.
    [Tags]    CloudBackup    p1    severity:blocker    reliability:stable    ExcludeFromCI    needs-backend-key
    common.Tap Element Onscreen    ${CB_VERIFY_PROCEED}
    Wait Until Page Contains Element    ${CB_STORE_KEY_SCREEN}    timeout=25s
    ${before}=    Get Element Attribute    ${CB_STORE_KEY_ENABLE}    enabled
    Should Be Equal
    ...    ${before}
    ...    false
    ...    msg=The Enable button was active before the user acknowledged the encryption key, so someone can pass the only screen warning these credentials are unrecoverable.
    common.Scroll Until Element Present    ${CB_STORE_KEY_CHECKBOX}
    common.Tap Element Onscreen    ${CB_STORE_KEY_CHECKBOX}
    ${after}=    Get Element Attribute    ${CB_STORE_KEY_ENABLE}    enabled
    Should Be Equal    ${after}    true
    ...    msg=Enable stayed disabled after the acknowledgement was ticked, so the flow cannot be completed at all.

CB-10 A Wrong Word Is Rejected On Submit
    [Documentation]    The half CB-08 cannot prove. CB-08 shows the quiz ACCEPTS the real key;
    ...                only this shows it REJECTS anything else. Without it the quiz could accept
    ...                any tap and both the positive case and the feature would still look
    ...                correct, while the user never confirms they hold the key that decrypts
    ...                their backup.
    ...
    ...                Asserted on SUBMIT, not on button state. isFilled means "every item has an
    ...                answer", not "every answer is right", so Proceed is legitimately enabled
    ...                with a wrong word selected - an earlier version of this case asserted the
    ...                button and failed against correct app behaviour. Correctness is checked when
    ...                Proceed is pressed: the app shows "Incorrect selection. Please try again."
    ...                and stays on the verify screen.
    [Tags]    CloudBackup    p1    severity:blocker    reliability:stable    ExcludeFromCI    needs-backend-key
    # Runs LAST and walks back to the quiz on purpose. Submitting a wrong answer makes the app
    # RE-ROLL its challenge, and anything that then had to re-answer would be recovering from a
    # state this case created - which is how the store-key case kept failing for a reason that had
    # nothing to do with what it asserts. Nothing follows this case, so the re-roll harms nobody.
    common.Robust Back
    Wait Until Page Contains Element    ${CB_VERIFY_SCREEN}    timeout=20s
    Answer Cloud Backup Verify Quiz    @{CB_PASSPHRASE}
    ${wrong}=    Pick A Wrong Option For First Quiz Item    @{CB_PASSPHRASE}
    common.Tap Element Onscreen    ${CB_VERIFY_PROCEED}
    Sleep    2s
    Page Should Contain Element
    ...    ${CB_VERIFY_SCREEN}
    ...    message=Submitting a WRONG word ("${wrong}") left the verify screen, so the quiz accepted an answer it should have refused - anyone can pass the encryption-key check without holding the key.
    Page Should Not Contain Element    ${CB_STORE_KEY_SCREEN}
    ...    message=A wrong quiz answer advanced the flow to the store-encryption-key screen.
