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
...                 NEEDS A BUILD CARRYING BACKEND_API_KEY. Submitting a CORRECT quiz answer
...                 calls registerBackup, and useRegisterCloudBackupMutation needs a deviceId:
...
...                 const deviceId = useDeviceID(network)
...                 if (!deviceId) { ... }
...
...                 deviceId comes from POST /api/v3/devices, which returns 401 on a build without
...                 BACKEND_API_KEY. On such a build the flow never leaves the verify screen, so
...                 cloud_backup_store_encryption_key_screen never renders and everything
...                 downstream of registration is unreachable. That is the SAME blocker that stops
...                 shared-account creation (see the multisig suites), and it was mistaken three
...                 times for a locator fault: the message says the element never appeared, which
...                 looks identical to a bad selector. Check what the preceding action DOES before
...                 re-tuning a locator.
...
...                 Confirmed present on v7.2.0-alpha.2 (2026-10-14): CB-09 reached the store-key
...                 screen, so registration completed. Both cases are un-parked.
...
...                 ORDER IS DELIBERATE AND IS NOT THE CASE NUMBERING. CB-10 (wrong word) runs
...                 BETWEEN CB-07 and CB-08, because that is where a user actually makes the
...                 mistake - on a quiz they have not yet passed. It was written last, as the final
...                 case, back when registration could not succeed and the flow was stuck on verify
...                 forever; on a build that DOES register, walking back from the store-key screen
...                 no longer returns to the quiz, which is exactly how it failed on alpha.2. The
...                 numbers are kept so the Jira references stay valid.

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

CB-07 Verify Quiz Offers Word Challenges And Gates Proceed
    [Documentation]    Also asserts the BEFORE state of Proceed, which CB-08 used to own. It has to
    ...                live here now: CB-10 runs next and leaves the quiz answered, so "disabled
    ...                before anything is answered" is only observable at this point in the journey.
    ...                Without it, "enabled after answering" would pass on a build whose gating was
    ...                removed entirely - the button would simply always be enabled and the quiz
    ...                would wave everyone through. The app gates it today
    ...                (isDisabled={!isFilled || isRegistering}).
    [Tags]    CloudBackup    p1    severity:major    reliability:stable
    @{items}=    Get WebElements    ${CB_VERIFY_ITEM_ANY}
    ${n}=    Get Length    ${items}
    Should Be True
    ...    ${n} > 0
    ...    msg=The verify screen rendered no items, so the encryption key is accepted without the user ever confirming they have it.
    ${before}=    Get Element Attribute    ${CB_VERIFY_PROCEED}    enabled
    Should Be Equal
    ...    ${before}
    ...    false
    ...    msg=The verify Proceed button was enabled before any quiz item was answered, so the encryption-key check can be skipped entirely.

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
    ...
    ...                Runs BEFORE CB-08, not after it. Submitting a wrong answer makes the app
    ...                RE-ROLL its challenge; CB-08 re-reads the live challenge every time, so it
    ...                absorbs the re-roll, whereas the store-key case downstream cannot.
    [Tags]    CloudBackup    p1    severity:blocker    reliability:stable
    ${wrong}=    Answer Cloud Backup Verify Quiz With One Wrong Word    0    @{CB_PASSPHRASE}
    common.Tap Element Onscreen    ${CB_VERIFY_PROCEED}
    Sleep    2s
    # Two assertions, and the toast is the positive one. "Still on the verify screen" alone also
    # describes a submit that never fired at all, which is how this case passed for two weeks on a
    # build where registration could not succeed and the flow was physically incapable of leaving
    # verify whatever was answered. The toast is the app SAYING it refused.
    ${rejected}=    common.Element Is Present    ${CB_VERIFY_WRONG_TOAST}    probe_timeout=5
    Should Be True
    ...    ${rejected}
    ...    msg=Submitting a WRONG word ("${wrong}") produced no "Incorrect selection" feedback, so the quiz did not refuse it.
    Page Should Contain Element
    ...    ${CB_VERIFY_SCREEN}
    ...    message=Submitting a WRONG word ("${wrong}") left the verify screen, so the quiz accepted an answer it should have refused - anyone can pass the encryption-key check without holding the key.
    Page Should Not Contain Element    ${CB_STORE_KEY_SCREEN}
    ...    message=A wrong quiz answer advanced the flow to the store-encryption-key screen.

CB-08 Answering Every Word Correctly Is Accepted
    [Documentation]    Answers from the passphrase the app itself displayed, so this asserts the
    ...                quiz accepts the REAL key rather than merely that taps land.
    [Tags]    CloudBackup    p1    severity:blocker    reliability:stable
    # The pristine "Proceed is disabled before anything is answered" assertion lives in CB-07 now:
    # CB-10 runs in between and leaves the quiz answered, so it is no longer observable here.
    # Re-answers a quiz CB-10 made the app RE-ROLL, which is the point - the keyword reads the live
    # challenge rather than the one it saw first.
    Answer Cloud Backup Verify Quiz    @{CB_PASSPHRASE}
    ${enabled}=    Get Element Attribute    ${CB_VERIFY_PROCEED}    enabled
    Should Be Equal
    ...    ${enabled}
    ...    true
    ...    msg=The verify step stayed blocked after every word was answered from the passphrase the app displayed itself.

CB-09 Storing The Encryption Key Requires Acknowledgement
    [Documentation]    Asserts the credentials screen's own guard. Nothing downstream has to
    ...                recover from a re-rolled quiz: CB-10 ran upstream and CB-08 re-answered the
    ...                live challenge, so the flow arrives here in a clean, registered state.
    ...
    ...                That screen is the last point at which a user can lose access to their
    ...                backup forever - the app's own copy says these credentials are
    ...                unrecoverable - so Enable must stay disabled until acknowledged. Asserted in
    ...                BOTH directions so a build that removed the gate fails.
    ...
    ...                Stops short of tapping Enable: that writes to Google Drive / iCloud, which
    ...                BrowserStack devices have no session for. The GATING is testable without a
    ...                cloud account; the upload is not, and stays under PERA-5851.
    [Tags]    CloudBackup    p1    severity:blocker    reliability:stable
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

CB-11 Enabling The Backup Completes And Reaches The Overview
    [Documentation]    The activation step itself. Everything before this only proves the user was
    ...                ASKED for the key; this proves the app accepted it and the backup is on.
    ...
    ...                Tapping Enable is safe on a device with no Google or iCloud session.
    ...                useActivateCloudBackupMutation persists the key material to the keystore,
    ...                marks the store configured and resets navigation to CloudBackupOverview - no
    ...                upload happens here. An earlier note in this suite claimed Enable writes to
    ...                Drive and used that to justify stopping short; reading the hook settled it,
    ...                and the eight cases below are what that assumption was costing.
    [Tags]    CloudBackup    p1    severity:blocker    reliability:stable
    common.Tap Element Onscreen    ${CB_STORE_KEY_ENABLE}
    Wait Until Page Contains Element    ${CB_OVERVIEW_SCREEN}    timeout=30s

CB-12 The Overview Lists Every Category Of Protected Data
    [Documentation]    Accounts, contacts and passkeys are the three things the backup protects. A
    ...                build that dropped one row would leave that data silently unprotected while
    ...                the feature still reported itself as on - which no existence check on the
    ...                screen alone would catch.
    [Tags]    CloudBackup    p1    severity:major    reliability:stable
    Page Should Contain Element
    ...    ${CB_OVERVIEW_ACCOUNTS}
    ...    message=The overview offers no Accounts row, so there is no way to see or change which accounts are in the backup.
    Page Should Contain Element    ${CB_OVERVIEW_CONTACTS}
    ...    message=The overview offers no Contacts row.
    Page Should Contain Element    ${CB_OVERVIEW_PASSKEYS}
    ...    message=The overview offers no Passkeys row.

CB-13 The Overview Names The Credential The Backup Is Keyed To
    [Documentation]    The backup is bound to one credential address. Without it on screen a user
    ...                restoring on another device has no way to tell which identity to use.
    [Tags]    CloudBackup    p2    severity:major    reliability:stable
    Page Should Contain Element    ${CB_OVERVIEW_CREDENTIAL_ADDRESS}
    ...    message=The overview does not show the credential address the backup is keyed to.

CB-14 The Overview Offers Both Lifecycle Controls
    [Documentation]    Sync-to-another-device and turn-off are the two exits from the feature. A
    ...                backup that cannot be turned off is a data-retention problem, not a missing
    ...                button.
    [Tags]    CloudBackup    p2    severity:major    reliability:stable
    common.Scroll Until Element Present    ${CB_OVERVIEW_SYNC_DEVICES}
    Page Should Contain Element    ${CB_OVERVIEW_SYNC_DEVICES}
    ...    message=The overview offers no way to sync the backup to another device.
    common.Scroll Until Element Present    ${CB_OVERVIEW_TURN_OFF}
    Page Should Contain Element
    ...    ${CB_OVERVIEW_TURN_OFF}
    ...    message=The overview offers no way to turn the backup off, so a user cannot withdraw data they have already backed up.

CB-15 The Accounts Row Opens The Account List And Offers This Device's Wallet
    [Documentation]    The assertion that matters is the ROW, not the screen. A screen that opens
    ...                empty looks healthy and means the wallet this suite just created is not
    ...                being offered for backup at all - the exact failure a user would only
    ...                discover when a restore came back without their account.
    [Tags]    CloudBackup    p1    severity:blocker    reliability:stable
    common.Tap Until Screen Changes    ${CB_OVERVIEW_ACCOUNTS}    ${CB_ACCOUNTS_SCREEN}
    Page Should Contain Element
    ...    ${CB_ACCOUNT_ROW_ANY}
    ...    message=The cloud-backup account list rendered no account rows, so the wallet on this device is not offered for backup.
    # The row must declare a DEFINITE state. "Neither" is the dangerous outcome: a user reading that
    # screen would have no way to tell whether their account is protected.
    ${backed_up}=    common.Element Is Present    ${CB_ACCOUNT_BACKED_UP}
    ${not_backed_up}=    common.Element Is Present    ${CB_ACCOUNT_NOT_BACKED_UP}
    Should Be True
    ...    ${backed_up} or ${not_backed_up}
    ...    msg=The account row shows neither the backed-up nor the not-backed-up indicator, so the screen does not say whether this account is protected.
    # And when it says NOT backed up, it must offer the way to fix that. The button is deliberately
    # absent once the account is covered (DeviceAccountRow renders it only when isBackedUp is
    # false), so asserting it unconditionally would fail against correct app behaviour.
    IF    ${not_backed_up}
        Page Should Contain Element
        ...    ${CB_ACCOUNT_BACK_UP}
        ...    message=The account is marked NOT backed up but the row offers no Back Up action, so it can never be added to the backup.
    END

CB-16 The Contacts Row Opens The Contact List
    [Tags]    CloudBackup    p2    severity:major    reliability:stable
    common.Robust Back
    Wait Until Page Contains Element    ${CB_OVERVIEW_SCREEN}    timeout=20s
    common.Tap Until Screen Changes    ${CB_OVERVIEW_CONTACTS}    ${CB_CONTACTS_SCREEN}

CB-17 The Passkeys Row Opens The Passkey List
    [Tags]    CloudBackup    p2    severity:major    reliability:stable
    common.Robust Back
    Wait Until Page Contains Element    ${CB_OVERVIEW_SCREEN}    timeout=20s
    common.Tap Until Screen Changes    ${CB_OVERVIEW_PASSKEYS}    ${CB_PASSKEYS_SCREEN}

CB-18 The Overview Survives Leaving And Re-Entering The Feature
    [Documentation]    Activation is persisted state, not screen state. Re-entering Cloud Backup
    ...                from Settings must land on the OVERVIEW, not back at the intro - landing on
    ...                the intro would mean the activation never persisted and the user would be
    ...                walked through generating a second encryption key, orphaning the first
    ...                backup.
    ...
    ...                Runs last: it leaves the feature and comes back, so nothing after it can
    ...                depend on where the previous case stopped.
    [Tags]    CloudBackup    p1    severity:blocker    reliability:stable
    common.Robust Back
    Wait Until Page Contains Element    ${CB_OVERVIEW_SCREEN}    timeout=20s
    Reach Home From Cloud Backup
    Re-Enter Cloud Backup From Settings
    Wait Until Page Contains Element
    ...    ${CB_OVERVIEW_SCREEN}
    ...    timeout=30s
    ...    error=Re-entering Cloud Backup landed somewhere other than the overview, so the activation this suite completed did not persist (the intro screen here would mean a user is walked through generating a SECOND encryption key, orphaning the first backup).
