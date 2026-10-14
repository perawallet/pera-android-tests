*** Settings ***
Documentation       Keywords for Cloud Backup (PERA-5849).

Library             AppiumLibrary
Library             Collections
Library             ../libraries/QuizParser.py
Library             String
Resource            ../locators/cloud_backup.resource
Resource            ../locators/backup.resource
Resource            ../keywords/backup.resource
Resource            ../keywords/common.resource
Resource            ../keywords/feature_flags.resource
Resource            ../keywords/settings.resource


*** Keywords ***
Enable Cloud Backup And Open It
    [Documentation]    Turns the enable_cloud_backup override on, then enters Cloud Backup from
    ...                Settings. The Settings row only renders when the flag is on, so the two
    ...                steps belong together - looking for the row first would just fail with a
    ...                missing element and say nothing about why.
    Open Feature Flags Screen
    Enable Feature Flag    ${FF_CLOUD_BACKUP_KEY}
    # Back out of the nested screens FIRST. After enabling the flag we are three levels deep
    # (Settings -> Developer -> Debug Tools -> Feature Flags) and those sub-screens have no bottom
    # tab bar, so Navigate To Settings Screen - which starts by tapping the Menu tab - can never
    # find its anchor. Measured: CB-01 failed here twice, waiting 30s for tab_menu_button on a
    # screen that structurally cannot show it, while the unlock and the flag toggle had both
    # already succeeded.
    # `Return To Settings Root` is NOT used here despite looking like the right tool: it ends with
    # `Run Keyword And Ignore Error    Navigate To Settings Screen`, so it reports PASS even when it
    # never reached Settings, and its recovery loop allows only 3s x 3 for the Menu tab after a cold
    # relaunch - too short for this app, after which it Back-presses out of it. Measured: it passed
    # while the very next Navigate To Settings Screen failed on the same anchor.
    #
    # Reach Home Or Relaunch is the honest equivalent: it waits 30s, relaunches once if Home is
    # missed, dismisses the PIN prompt and the banners carousel, and then FAILS if Home is still
    # absent instead of swallowing it.
    common.Reach Home Or Relaunch
    Settings.Navigate To Settings Screen
    common.Scroll Until Element Present    ${CB_SETTINGS_ROW}
    common.Tap Element Onscreen    ${CB_SETTINGS_ROW}
    Wait Until Page Contains Element    ${CB_INTRO_SCREEN}    timeout=20s

Reach Cloud Backup Setup Passphrase
    [Documentation]    Intro -> continue -> "Set Up a new Cloud Backup" -> the generated encryption
    ...                passphrase grid.
    common.Tap Element Onscreen    ${CB_INTRO_CONTINUE}
    Wait Until Page Contains Element    ${CB_SETUP_OPTION}    timeout=20s
    common.Tap Element Onscreen    ${CB_SETUP_OPTION}
    Wait Until Page Contains Element    ${CB_SETUP_SCREEN}    timeout=30s

Collect Cloud Backup Passphrase
    [Documentation]    Reads the generated encryption passphrase from the grid.
    ...
    ...                Shares PassphraseGrid with the account backup screens, so the same cell
    ...                structure applies: the id is on a ViewGroup whose own text is EMPTY, and the
    ...                word is the SECOND child TextView (the first is the position number).
    ...                Reading the cell returns "" for every entry.
    ...
    ...                Safe to read: this is a freshly generated backup-encryption key for a
    ...                throwaway wallet created by the suite, NOT a funded account's recovery
    ...                phrase. The passphrase-reminder suite is parked for exactly that reason.
    ...
    ...                Android FLATTENS the accessibility tree: the cell and its two TextViews are
    ...                SIBLINGS, not parent and children. Verified on device (2026-10-07):
    ...                    [4] ViewGroup  id=passphrase_word_1
    ...                    [5] TextView   text='1'      <- position number
    ...                    [6] TextView   text='calm'   <- the word
    ...                So no DESCENDANT xpath can work, and reading the cell returns "" because its
    ...                own text is empty - a word assertion would pass while checking nothing. The
    ...                word is the SECOND FOLLOWING SIBLING TextView in document order.
    ${count}=    Count Passphrase Words
    @{words}=    Create List
    FOR    ${i}    IN RANGE    1    ${count + 1}
        ${word}=    Get Text
        ...    xpath=//*[@resource-id='passphrase_word_${i}']/following-sibling::android.widget.TextView[2]
        Append To List    ${words}    ${word}
    END
    RETURN    @{words}

Answer Cloud Backup Verify Quiz
    [Documentation]    Answers the quiz until the app itself reports it filled.
    ...
    ...                One pass is not enough after a WRONG submission. The app re-rolls on a wrong
    ...                answer (useCloudBackupVerifyScreen.onWrong calls reroll()), which re-samples
    ...                which positions are asked about AND clears every selection. A pass that read
    ...                a label just before that rebuild computes a word the new challenge does not
    ...                offer, skips that item, and leaves the quiz part-filled - Proceed then stays
    ...                disabled and the failure reads "the verify step stayed blocked after every
    ...                word was answered", blaming the app for the test's stale read. Measured on
    ...                alpha.2: CB-08 and every case after it, nine failures from one stale label.
    ...
    ...                Proceed's enabled state IS the app's own isFilled, so looping until it turns
    ...                true asks the app whether the quiz is answered instead of assuming it.
    ...                Bounded at three passes, so a quiz that genuinely cannot be filled still
    ...                fails the caller's assertion rather than spinning.
    [Arguments]    @{words}
    FOR    ${pass}    IN RANGE    3
        Answer Cloud Backup Verify Quiz Once    @{words}
        ${enabled}=    Get Element Attribute    ${CB_VERIFY_PROCEED}    enabled
        IF    '${enabled}' == 'true'    RETURN
        Log    Quiz still not filled after pass ${pass}; the challenge re-rolled mid-pass. Re-reading it.    level=WARN
        Sleep    1s
    END

Answer Cloud Backup Verify Quiz Once
    [Documentation]    ONE pass over the items, pairing each item with its OWN "Select word #N"
    ...                label by document order over a single page source.
    ...
    ...                The previous version asked each item for its label with
    ...                `following-sibling::...[starts-with(@text,'Select word')])[1]`. Android
    ...                flattens the tree, so the label is a SIBLING, and that locator is correct
    ...                only while every item's own label is in the tree. The quiz is a virtualised
    ...                list: once the screen has been scrolled - which the wrong-answer case does -
    ...                the rows above the viewport are dropped, and item 0's query then returns
    ...                ITEM 1's label. Measured on v7.2.0-alpha.2, 2026-10-14: items 0 and 1 both
    ...                read "Select word #4" while item 2 read "#8". pickDistinctIndexes guarantees
    ...                distinct positions, so two items sharing one is proof the PAIRING was wrong,
    ...                not the app. The word computed for item 0 was never among its options, the
    ...                item stayed unanswered, and the suite reported "the verify step stayed
    ...                blocked after every word was answered" - nine failures blaming the app for a
    ...                locator that guessed.
    ...
    ...                Reading one source and walking it in order cannot make that mistake: an item
    ...                takes the first label that follows IT and precedes the next item, and an item
    ...                with no label at all is reported instead of silently given its neighbour's.
    [Arguments]    @{words}
    ${pairs}=    Read Quiz Challenge
    ${count}=    Get Length    ${pairs}
    Should Be True    ${count} > 0
    ...    msg=The verify screen rendered no items, so nothing is actually checked before the backup key is accepted.
    FOR    ${i}    IN    @{pairs}
        ${n}=    Get From Dictionary    ${pairs}    ${i}
        ${zero_based}=    Evaluate    ${n} - 1
        ${word}=    Get From List    ${words}    ${zero_based}
        ${option}=    Set Variable
        ...    xpath=//*[@resource-id='cloud_backup_verify_item_${i}_option_${word}' or @content-desc='cloud_backup_verify_item_${i}_option_${word}']
        # Tolerant: a missing option means the challenge re-rolled under this pass, which the
        # caller's loop handles by reading it again.
        ${found}=    Run Keyword And Return Status
        ...    common.Scroll Until Element Present    ${option}
        IF    ${found}
            common.Tap Element Onscreen    ${option}
        ELSE
            Log
            ...    Option ${word} not offered for item ${i} (asked for word #${n}); re-reading the challenge.
            ...    level=WARN
        END
    END

Read Quiz Challenge
    [Documentation]    Returns {item index: word position} for the quiz as it stands, scrolling the
    ...                list back to the top first so every item's label is in the tree.
    ...
    ...                Retries while the pairing is incomplete: a virtualised list can report fewer
    ...                labels than items, and answering on a partial reading is exactly the failure
    ...                this keyword exists to prevent.
    ${pairs}=    Create Dictionary
    FOR    ${attempt}    IN RANGE    4
        FOR    ${j}    IN RANGE    4
            common.Swipe By Percent    50    35    50    75
            Sleep    0.4s
        END
        ${src}=    Get Source
        ${pairs}=    Parse Quiz Challenge    ${src}
        @{items}=    Get WebElements    ${CB_VERIFY_ITEM_ANY}
        ${n_items}=    Get Length    ${items}
        ${n_pairs}=    Get Length    ${pairs}
        IF    ${n_pairs} >= ${n_items} and ${n_pairs} > 0    RETURN    ${pairs}
        Log
        ...    Quiz pairing incomplete (${n_pairs} labels for ${n_items} items); scrolling back and re-reading.
        ...    level=WARN
    END
    RETURN    ${pairs}

Re-Enter Cloud Backup From Settings
    [Documentation]    Leaves the feature entirely and walks back in from Settings, WITHOUT
    ...                assuming where it lands.
    ...
    ...                Enable Cloud Backup And Open It cannot be reused for this: it ends by
    ...                waiting for the INTRO screen, which is only correct before activation. Once
    ...                the backup is configured the same row opens the OVERVIEW, so re-using that
    ...                keyword would fail on correct app behaviour - and the flag is already on by
    ...                this point, so there is nothing to toggle either.
    common.Reach Home Or Relaunch
    Settings.Navigate To Settings Screen
    common.Scroll Until Element Present    ${CB_SETTINGS_ROW}
    common.Tap Element Onscreen    ${CB_SETTINGS_ROW}

Reach Home From Cloud Backup
    [Documentation]    Backs out of however deep the Cloud Backup stack currently is, then settles
    ...                on Home. Bounded: Back is attempted a fixed number of times and the relaunch
    ...                in Reach Home Or Relaunch is the backstop, so a screen Back cannot leave
    ...                never turns into an unbounded loop.
    FOR    ${i}    IN RANGE    6
        ${home}=    common.Element Is Present    ${ACCOUNT_SELECTION_BUTTON}
        IF    ${home}    BREAK
        Run Keyword And Ignore Error    common.Robust Back
        Sleep    1s
    END
    common.Reach Home Or Relaunch

Answer Cloud Backup Verify Quiz With One Wrong Word
    [Documentation]    Answers the quiz exactly as the correct-answer path does, except that ONE
    ...                item is given a deliberately incorrect word. Returns the wrong word used.
    ...
    ...                Deliberately fills the wrong answer FIRST rather than answering correctly
    ...                and then replacing one selection. Selection state is expressed only as a
    ...                STYLE on the option (BackupQuizItem sets no accessibilityState and no
    ...                selected attribute), so the tree cannot be read back to confirm a REPLACED
    ...                selection actually took. The earlier version did exactly that and, when the
    ...                app advanced, there was no way to tell "the quiz accepted a wrong answer"
    ...                from "the replacement tap never landed" - two findings a world apart, one a
    ...                p0 and one a test bug. One tap per item removes the question entirely.
    [Arguments]    ${wrong_index}    @{words}
    ${pairs}=    Read Quiz Challenge
    ${count}=    Get Length    ${pairs}
    Should Be True    ${count} > 0
    ...    msg=The verify screen rendered no items, so nothing is actually checked before the backup key is accepted.
    ${wrong_word}=    Set Variable    ${EMPTY}
    FOR    ${i}    IN    @{pairs}
        ${n}=    Get From Dictionary    ${pairs}    ${i}
        ${zero_based}=    Evaluate    ${n} - 1
        ${correct}=    Get From List    ${words}    ${zero_based}
        IF    ${i} == ${wrong_index}
            ${word}=    Pick A Distractor For Quiz Item    ${i}    ${correct}
            ${wrong_word}=    Set Variable    ${word}
        ELSE
            ${word}=    Set Variable    ${correct}
        END
        ${option}=    Set Variable
        ...    xpath=//*[@resource-id='cloud_backup_verify_item_${i}_option_${word}' or @content-desc='cloud_backup_verify_item_${i}_option_${word}']
        common.Scroll Until Element Present    ${option}
        common.Tap Element Onscreen    ${option}
    END
    Should Not Be Empty
    ...    ${wrong_word}
    ...    msg=No wrong word was placed: item ${wrong_index} was never reached, so this case would have submitted a fully CORRECT quiz and passed for the wrong reason.
    RETURN    ${wrong_word}

Pick A Distractor For Quiz Item
    [Documentation]    Returns an option offered for ${index} that is NOT ${correct}, WITHOUT
    ...                tapping anything. Chosen by elimination from what the app actually rendered,
    ...                so it stays honest whatever key is generated on the run.
    [Arguments]    ${index}    ${correct}
    ${src}=    Get Source
    ${by_item}=    Parse Quiz Options    ${src}
    ${options}=    Get From Dictionary    ${by_item}    ${index}
    ${wrong}=    Set Variable    ${EMPTY}
    FOR    ${word}    IN    @{options}
        IF    "${word}" != "${correct}"
            ${wrong}=    Set Variable    ${word}
            BREAK
        END
    END
    Should Not Be Empty
    ...    ${wrong}
    ...    msg=Every option offered for quiz item ${index} was the correct word "${correct}" - the quiz offers no distractors, so answering it proves nothing.
    RETURN    ${wrong}
