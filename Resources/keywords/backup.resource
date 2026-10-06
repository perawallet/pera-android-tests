*** Settings ***
Documentation       Keywords for the passphrase backup reminder flow (PERA-5850).

Library             AppiumLibrary
Library             Collections
Library             String
Resource            ../locators/backup.resource
Resource            ../locators/accounts.resource
Resource            ../keywords/common.resource


*** Keywords ***
Open Backup Flow From Banner
    [Documentation]    The red "You need to backup the recovery passphrase" banner on the accounts
    ...                screen is the flow's entry point. It renders only while
    ...                useShouldPromptMnemonicBackup is true for the account, so a wallet that has
    ...                already been backed up legitimately has no banner - the caller decides
    ...                whether that is a skip or a failure.
    common.Tap Element Onscreen    ${BK_BANNER_CTA}

Reach Write Down Screen
    [Documentation]    Banner -> info -> write-down. Each step is anchored on its own screen id so
    ...                a failure names the step that broke rather than the one after it.
    Open Backup Flow From Banner
    Wait Until Page Contains Element    ${BK_INFO_SCREEN}    timeout=20s
    common.Tap Element Onscreen    ${BK_INFO_CONTINUE}
    Wait Until Page Contains Element    ${BK_WRITE_DOWN_SCREEN}    timeout=20s

Reach Mnemonic Screen
    [Documentation]    Continues past the write-down warning into the passphrase grid. The grid is
    ...                behind a PIN gate (PERA-5782), so the PIN prompt is handled if it appears.
    Reach Write Down Screen
    common.Tap Element Onscreen    ${BK_WRITE_DOWN_BEGIN}
    Run Keyword And Ignore Error    common.Dismiss PIN Prompt If Present
    Wait Until Page Contains Element    ${BK_MNEMONIC_SCREEN}    timeout=30s

Collect Passphrase Words
    [Documentation]    Returns the passphrase as a list of words read from the grid cells.
    ...
    ...                Reads the WORD, not the cell id. The id lives on the wrapping PWView, which
    ...                uses getContainerTestProps (testID only, no accessible:true), precisely so
    ...                the word survives as a readable child text node. Had the id gone on the
    ...                PWText instead, getTestProps would have set accessibilityLabel and
    ...                overwritten the word on Android content-desc - the value this keyword exists
    ...                to read.
    @{cells}=    Get WebElements    ${BK_WORD_ANY}
    @{words}=    Create List
    FOR    ${cell}    IN    @{cells}
        ${text}=    Get Text    ${cell}
        Append To List    ${words}    ${text}
    END
    RETURN    @{words}

Count Passphrase Words
    [Documentation]    Number of word cells rendered in the grid.
    @{cells}=    Get WebElements    ${BK_WORD_ANY}
    ${n}=    Get Length    ${cells}
    RETURN    ${n}

Answer Verification Quiz Correctly
    [Documentation]    Answers every quiz item using the passphrase captured from the grid.
    ...
    ...                Each item is labelled "Select word #N" and each option carries the word in
    ...                its own id (backup_verification_item_<i>_option_<word>), so the correct
    ...                option is addressable directly once N is known - no guessing which of the
    ...                distractors is right.
    ...
    ...                [Arguments] words is 1-indexed by passphrase position, matching the label.
    [Arguments]    @{words}
    @{items}=    Get WebElements    ${BK_QUIZ_ITEM_ANY}
    ${count}=    Get Length    ${items}
    Should Be True
    ...    ${count} > 0
    ...    msg=The verification screen rendered no quiz items, so nothing is verified before the wallet is marked backed up.
    FOR    ${i}    IN RANGE    ${count}
        # Explicit, not inline ${i + 1}: Robot accepts the inline form but the
        # variable-scope gate cannot tell it from an undefined variable, and an
        # off-by-one here would answer the WRONG word and still look green.
        ${nth}=    Evaluate    ${i} + 1
        ${label}=    Get Text    xpath=(//*[starts-with(@resource-id,'backup_verification_item_')])[${nth}]
        ${n}=    Extract Word Position    ${label}
        ${zero_based}=    Evaluate    ${n} - 1
        ${word}=    Get From List    ${words}    ${zero_based}
        common.Tap Element Onscreen
        ...    xpath=//*[@resource-id='backup_verification_item_${i}_option_${word}' or @content-desc='backup_verification_item_${i}_option_${word}']
    END

Extract Word Position
    [Documentation]    Pulls N out of the item label "Select word #N". Fails loudly rather than
    ...                defaulting, because a silent default would answer the wrong word and turn a
    ...                real verification bug into a green test.
    [Arguments]    ${label}
    # The pattern deliberately omits the literal '#' from "Select word #N": in Robot a
    # '#' preceded by whitespace opens a COMMENT, so the pattern and the group argument
    # were both swallowed and the keyword saw one argument instead of two.
    ${m}=    Get Regexp Matches    ${label}    (\\d+)    1
    Should Not Be Empty
    ...    ${m}
    ...    msg=Could not read a word position out of the quiz label "${label}" - the label format changed, so the quiz can no longer be answered deterministically.
    ${n}=    Convert To Integer    ${m}[0]
    RETURN    ${n}

Verification Next Is Enabled
    [Documentation]    The Next button is bound to isFilled, so its enabled state is the app's own
    ...                statement about whether every item has been answered.
    ${v}=    Get Element Attribute    ${BK_VERIFICATION_NEXT}    enabled
    RETURN    ${v}
