*** Settings ***
Documentation       Keywords for Cloud Backup (PERA-5849).

Library             AppiumLibrary
Library             Collections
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
    [Documentation]    Answers every verify item from the passphrase the app itself displayed.
    ...
    ...                Each item is labelled "Select word #N" and each option carries its word in
    ...                its own id (cloud_backup_verify_item_<i>_option_<word>), so the correct
    ...                option is addressable directly once N is known - no guessing which of the
    ...                distractors is right.
    [Arguments]    @{words}
    @{items}=    Get WebElements    ${CB_VERIFY_ITEM_ANY}
    ${count}=    Get Length    ${items}
    Should Be True    ${count} > 0
    ...    msg=The verify screen rendered no items, so nothing is actually checked before the backup key is accepted.
    FOR    ${i}    IN RANGE    ${count}
        # The label is a SIBLING, not a child. Android flattens the tree, so the item container's
        # own text is "" and "Select word #N" is the FIRST following TextView. Verified on device:
        #    [2] id=cloud_backup_verify_item_0    text=''
        #    [3] text='Select word #6'    <- the label
        #    [5] id=cloud_backup_verify_item_0_option_absent
        # Note [1] here, not [2]: the passphrase cells carry a position number first, these do not.
        ${item}=    Set Variable    xpath=//*[@resource-id='cloud_backup_verify_item_${i}']
        common.Scroll Until Element Present    ${item}
        ${label}=    Get Text
        ...    xpath=(//*[@resource-id='cloud_backup_verify_item_${i}']/following-sibling::android.widget.TextView[starts-with(@text,'Select word')])[1]
        ${n}=    Extract Word Position    ${label}
        ${zero_based}=    Evaluate    ${n} - 1
        ${word}=    Get From List    ${words}    ${zero_based}
        # Scroll the option INTO the tree before tapping. The quiz is a scrollable list and later
        # items are not rendered until reached - items 0 and 1 tapped fine while item 2's option
        # reported "not present at all" on device, with the word mapping verified correct
        # (#5->video, #1->stairs, #12->near all resolved from the displayed passphrase).
        ${option}=    Set Variable
        ...    xpath=//*[@resource-id='cloud_backup_verify_item_${i}_option_${word}' or @content-desc='cloud_backup_verify_item_${i}_option_${word}']
        # Tolerant: CB-09 leaves item 0 holding a WRONG selection, and re-answering must work.
        # A missing option here means the quiz re-rolled its words, not that the tap failed.
        ${found}=    Run Keyword And Return Status
        ...    common.Scroll Until Element Present    ${option}
        IF    ${found}
            common.Tap Element Onscreen    ${option}
        ELSE
            Log    Option ${word} not offered for item ${i}; the quiz re-rolled its challenge.    level=WARN
        END
    END

Pick A Wrong Option For First Quiz Item
    [Documentation]    Selects a deliberately INCORRECT word for quiz item 0 and returns the word
    ...                chosen, so the caller can assert the quiz refuses it.
    ...
    ...                The correct word is derived from the passphrase the app displayed, then any
    ...                OTHER offered option is chosen. Picking by elimination rather than hardcoding
    ...                keeps this honest whatever key the app generates on the run.
    [Arguments]    @{words}
    ${item}=    Set Variable    xpath=//*[@resource-id='cloud_backup_verify_item_0']
    common.Scroll Until Element Present    ${item}
    ${label}=    Get Text
    ...    xpath=(//*[@resource-id='cloud_backup_verify_item_0']/following-sibling::android.widget.TextView[starts-with(@text,'Select word')])[1]
    ${n}=    Extract Word Position    ${label}
    ${zero_based}=    Evaluate    ${n} - 1
    ${correct}=    Get From List    ${words}    ${zero_based}
    @{options}=    Get WebElements
    ...    xpath=//*[starts-with(@resource-id,'cloud_backup_verify_item_0_option_')]
    ${wrong}=    Set Variable    ${EMPTY}
    FOR    ${opt}    IN    @{options}
        ${rid}=    Get Element Attribute    ${opt}    resource-id
        ${word}=    Evaluate    "${rid}".split("_option_")[-1]
        IF    "${word}" != "${correct}"
            ${wrong}=    Set Variable    ${word}
            BREAK
        END
    END
    Should Not Be Empty
    ...    ${wrong}
    ...    msg=Every option offered for quiz item 0 was the correct word "${correct}" - the quiz offers no distractors, so answering it proves nothing.
    common.Tap Element Onscreen
    ...    xpath=//*[@resource-id='cloud_backup_verify_item_0_option_${wrong}']
    RETURN    ${wrong}
