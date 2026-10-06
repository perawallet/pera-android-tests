*** Settings ***
Documentation       Passphrase backup reminder - PERA-5850.
...
...                 This is the flow behind the red "You need to backup the recovery passphrase /
...                 Backup now" banner on the accounts screen (BackupReminderBanner ->
...                 useBackupFlowLauncher). It is NOT Cloud Backup, which is a separate and newer
...                 feature gated on the enable_cloud_backup remote-config flag.
...
...                 Depends on the testIDs added in PERA-5848.
...
...                 MOST OF THIS FLOW CANNOT BE AUTOMATED HERE, AND THAT IS A PRODUCT RULE, NOT A
...                 TEST DEFECT. Proven on device 2026-10-06 against a build carrying the PERA-5848
...                 testIDs: the banner never rendered and the word "backup" did not appear anywhere
...                 in the page source. The cause is in packages/backup:
...
...                 useShouldPromptMnemonicBackup =
...                 requiresBackup && (isFunded || rekeyedToThisAccount.length > 0)
...
...                 An unfunded account with nothing rekeyed to it is DELIBERATELY not prompted -
...                 the app does not nag about a passphrase for an account with nothing at stake.
...                 BackupReminderBanner is also the ONLY caller of useBackupFlowLauncher, so the
...                 banner is the single entry point and the whole wizard is unreachable without a
...                 funded account.
...
...                 Funding a throwaway wallet to reach it would mean sending to a new address,
...                 which the standing send-address rule forbids (sends only between the two known
...                 accounts). So the wizard cases are parked, tagged needs-funded-account, rather
...                 than quietly deleted - the gap stays countable:
...                 grep -rc needs-funded-account Tests/
...
...                 Chained, like ContactsTest: the flow is a wizard and each case continues where
...                 the last stopped. Cases that inherit state therefore open with a guard rather
...                 than a teardown, for the reasons measured in the ContactsTest header.
...
...                 VALUE ASSERTIONS. A backup test that only checks screens rendered would pass on
...                 a backup that showed no words at all, which is the single worst outcome this
...                 feature can have. BK-03 asserts the word COUNT and BK-04 asserts every word is
...                 non-empty and alphabetic.

Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/accounts.resource
Resource            ../Resources/keywords/backup.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App


*** Test Cases ***
BK-01 Backup Reminder Banner Is Correctly Absent On An Unfunded Wallet
    [Documentation]    The positive assertion of the product rule above, and the one case here that
    ...                CAN run fund-free. A build that showed the banner on an empty, un-rekeyed
    ...                account would be nagging users about a passphrase protecting nothing - and
    ...                would also mean useShouldPromptMnemonicBackup had lost its funding guard.
    ...
    ...                Anchored on the accounts screen first, so "banner absent" can never be
    ...                satisfied by the app simply not having rendered yet.
    [Tags]    Backup    p2    severity:minor    reliability:stable
    Wait Until Page Contains Element    ${ACC_SELECTION_BUTTON}    timeout=30s
    Page Should Not Contain Element    ${BK_BANNER}
    Page Should Not Contain Element    ${BK_BANNER_CTA}

BK-02 Banner CTA Opens The Backup Info Screen
    [Tags]    Backup    p1    severity:major    ExcludeFromCI    needs-funded-account
    Open Backup Flow From Banner
    Wait Until Page Contains Element    ${BK_INFO_SCREEN}    timeout=20s
    Page Should Contain Element    ${BK_INFO_CONTINUE}

BK-03 Write Down Screen Renders The Whole Passphrase
    [Documentation]    The count is the point: a grid that renders a screen but no words, or a
    ...                truncated phrase, is unrecoverable for the user and would pass any
    ...                existence-only check.
    [Tags]    Backup    p1    severity:blocker    ExcludeFromCI    needs-funded-account
    Reach Mnemonic Screen
    ${n}=    Count Passphrase Words
    Should Be True
    ...    ${n} in (24, 25)
    ...    msg=Passphrase grid rendered ${n} words; a recovery phrase is 24 (standard) or 25 (quantum). A partial phrase cannot restore a wallet.

BK-04 Every Passphrase Word Is Readable
    [Documentation]    Guards the exposure trap: if an id is ever moved from the grid CELL onto the
    ...                word's PWText, getTestProps overwrites the word on Android content-desc and
    ...                every cell reads back blank while the screen still looks correct.
    [Tags]    Backup    p1    severity:blocker    ExcludeFromCI    needs-funded-account
    @{words}=    Collect Passphrase Words
    Set Suite Variable    @{PASSPHRASE}    @{words}
    FOR    ${w}    IN    @{words}
        Should Not Be Empty    ${w}    msg=A passphrase cell rendered no text.
        Should Match Regexp
        ...    ${w}
        ...    ^[a-zA-Z]+$
        ...    msg=Passphrase word "${w}" is not alphabetic - the cell is exposing an id or a label instead of the word.
    END

BK-05 Continue Reaches The Verification Quiz
    [Tags]    Backup    p1    severity:major    ExcludeFromCI    needs-funded-account
    common.Tap Element Onscreen    ${BK_MNEMONIC_CONTINUE}
    Wait Until Page Contains Element    ${BK_VERIFICATION_SCREEN}    timeout=20s

BK-06 Verification Offers Quiz Items To Answer
    [Tags]    Backup    p2    severity:major    ExcludeFromCI    needs-funded-account
    Wait Until Page Contains Element    ${BK_VERIFICATION_SCREEN}    timeout=20s
    @{items}=    Get WebElements    ${BK_QUIZ_ITEM_ANY}
    ${n}=    Get Length    ${items}
    Should Be True
    ...    ${n} > 0
    ...    msg=The verification screen rendered no quiz items, so nothing is actually verified before the wallet is marked backed up.

BK-07 Next Is Disabled Until Every Word Is Answered
    [Documentation]    The CTA is bound to isFilled, so a build that let Next through on an
    ...                unanswered quiz would mark a wallet "backed up" without verifying anything.
    [Tags]    Backup    p1    severity:blocker    ExcludeFromCI    needs-funded-account
    Wait Until Page Contains Element    ${BK_VERIFICATION_SCREEN}    timeout=20s
    ${enabled}=    Verification Next Is Enabled
    Should Be Equal    ${enabled}    false
    ...    msg=Next was enabled before any quiz item was answered - verification can be bypassed.

BK-08 Answering Every Word Correctly Enables Next
    [Tags]    Backup    p1    severity:blocker    ExcludeFromCI    needs-funded-account
    Answer Verification Quiz Correctly    @{PASSPHRASE}
    ${enabled}=    Verification Next Is Enabled
    Should Be Equal    ${enabled}    true
    ...    msg=Next stayed disabled after every quiz item was answered from the passphrase the app itself displayed.

BK-09 Completing Verification Reaches The Success Screen
    [Tags]    Backup    p1    severity:major    ExcludeFromCI    needs-funded-account
    common.Tap Element Onscreen    ${BK_VERIFICATION_NEXT}
    Wait Until Page Contains Element    ${BK_SUCCESS_SCREEN}    timeout=25s
    Page Should Contain Element    ${BK_SUCCESS_DONE}

BK-10 Backup Reminder Banner Is Gone Once The Wallet Is Backed Up
    [Documentation]    The end-to-end proof that the flow actually CHANGED something: the banner is
    ...                driven by useShouldPromptMnemonicBackup, so its disappearance is the app's
    ...                own statement that the backup was persisted.
    [Tags]    Backup    p1    severity:blocker    ExcludeFromCI    needs-funded-account
    common.Tap Element Onscreen    ${BK_SUCCESS_DONE}
    Wait Until Page Does Not Contain Element    ${BK_BANNER}    timeout=30s
