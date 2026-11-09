*** Settings ***
Documentation       Keywords for Quantum (post-quantum) accounts — Android.
...
...                 Quantum Accounts ship dark: useIsQuantumAccountsEnabled falls back to true on
...                 dev and staging builds and false elsewhere, and Firebase Remote Config can
...                 override either way. The suite therefore gates on the entry being present
...                 rather than assuming it, but refuses to treat a broken Add Account screen as a
...                 disabled feature — see Assert Quantum Feature Available.

Library             AppiumLibrary
Resource            ../locators/quantum.resource
Resource            ../locators/accounts.resource
# The rekey cases reach the quantum target through the shared rekey entry, whose locator lives
# with the rekey feature rather than here.
Resource            ../locators/rekey.resource
Resource            ./common.resource
Resource            ./accounts.resource


*** Keywords ***
Open Add Account Screen
    [Documentation]    Opens the Add Account options from the account switcher and LEAVES them open.
    ...                Anchors on the import entry, which is always present, rather than on the
    ...                quantum entry the cases are about — otherwise a disabled feature and a broken
    ...                navigation would be indistinguishable here.
    # Start from Home, not from whatever the previous case left behind. The switcher is a
    # DRAWER: left open it covers Home and swallows this tap, so the Add Account screen never
    # opens and the wait below times out on a control that was never reached. Device-proven in
    # AccountsTest 2026-11-06, where the + was tapped with pw_drawer_content still present.
    #
    # On the redesign staging build (bs://1688d7ed) this is worse: the drawer can't be reliably
    # closed AND the '+' itself swallows taps even from a FRESH drawer. "Close -> fresh Open -> tap"
    # was tried and device-DISPROVEN 2026-11-09 (AccountsTest ACC-06 FAIL). The suite is parked
    # ExcludeFromCI until the app ships a working drawer-dismiss / add-account affordance (PERA-6321)
    # — do not re-attempt a tap-based workaround here without a new build to prove it against.
    Close Account Switcher
    Open Account Switcher
    Click Element    ${ACC_MENU_ADD_BUTTON}
    Wait Until Page Contains Element    ${QM_ADD_IMPORT_BUTTON}    timeout=20s

Close Add Account Screen
    [Documentation]    Dismiss the Add Account screen and the switcher behind it.
    common.Click If Present    ${QM_ADD_CLOSE_BUTTON}
    Sleep    1s
    # The bottom-sheet backdrop does not dismiss a drawer - close it properly instead.
    Close Account Switcher
    Sleep    1s
    Run Keyword And Ignore Error    Return To Account Home

Assert Quantum Feature Available
    [Documentation]    Skip only for a genuinely disabled feature, never for a broken screen.
    ...
    ...                The quantum entry is gated by useIsQuantumAccountsEnabled, so its absence on
    ...                a build with the flag off is a real reason to skip. But the Add Account
    ...                screen must still be showing its standard entries: if the import option is
    ...                gone too we are not where we think we are, and that is a broken test rather
    ...                than a disabled feature. Failing there is the difference between a skip that
    ...                means something and one that hides a defect.
    ${quantum}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${QM_ADD_CREATE_BUTTON}
    IF    not ${quantum}
        ${anchored}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${QM_ADD_IMPORT_BUTTON}
        Run Keyword If
        ...    not ${anchored}
        ...    Fail
        ...    Add Account is not showing its standard entries — navigation broke, the feature flag is not the cause.
        ${why}=    Catenate
        ...    Quantum Accounts are not exposed on this build: enable_quantum_accounts is off.
        ...    useIsQuantumAccountsEnabled falls back to true only on dev and staging builds, and
        ...    Remote Config can override it. The rest of Add Account renders, so this is the flag,
        ...    not a stale locator.
        Skip    ${why}
    END

Verify Quantum Create Option Renders
    [Documentation]    Q-01: the Add Account screen offers the quantum create entry alongside the
    ...                standard ones.
    Open Add Account Screen
    Assert Quantum Feature Available
    Page Should Contain Element    ${QM_ADD_CREATE_BUTTON}
    Page Should Contain Element    ${QM_ADD_IMPORT_BUTTON}
    Safe Screenshot
    Close Add Account Screen

Create Quantum Account
    [Documentation]    Q-02: create a quantum account end to end and land back on Home with it
    ...                active. Fund-free — a new account needs no balance.
    ...
    ...                Key generation is Falcon-1024 and is markedly slower than an Ed25519 create,
    ...                so the wait for the naming step is generous on purpose.
    Open Add Account Screen
    Assert Quantum Feature Available
    Click Element    ${QM_ADD_CREATE_BUTTON}
    Wait Until Page Contains Element    ${QM_NAME_FINISH_BUTTON}    timeout=120s
    Safe Screenshot
    Click Element    ${QM_NAME_FINISH_BUTTON}
    Run Keyword And Ignore Error    Dismiss PIN Prompt If Present
    Wait Until Page Contains Element    ${ACC_SELECTION_BUTTON}    timeout=90s
    Safe Screenshot

Verify Quantum Import Option Renders
    [Documentation]    Q-03: the import options expose the quantum entry and its explanatory note.
    Open Add Account Screen
    Assert Quantum Feature Available
    Click Element    ${QM_ADD_IMPORT_BUTTON}
    ${reached}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${QM_IMPORT_QUANTUM_BUTTON}    timeout=20s
    IF    not ${reached}
        ${any_import}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${QM_IMPORT_ALGO25_BUTTON}
        Run Keyword If
        ...    not ${any_import}
        ...    Fail
        ...    The import options screen did not render at all — navigation broke before the quantum entry could be judged.
        Skip    Import options render but expose no quantum entry on this build — the flag gates this path too.
    END
    Page Should Contain Element    ${QM_IMPORT_QUANTUM_BUTTON}
    Safe Screenshot
    Run Keyword And Ignore Error    common.Robust Back
    Close Add Account Screen

Skip Unless Quantum Is Enabled
    [Documentation]    Skip a case whose subject is a quantum account when this build cannot make
    ...                one.
    ...
    ...                Cases that read a quantum account's properties depend on an earlier case
    ...                having created it. With the feature flag off that creation skips, and without
    ...                this gate they then run against whatever ordinary account is active and fail
    ...                — a failure that reports the flag as a defect. Ask the Add Account screen
    ...                directly rather than inferring from the active account, so the reason given
    ...                is the real one.
    Open Add Account Screen
    ${enabled}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${QM_ADD_CREATE_BUTTON}
    Close Add Account Screen
    ${why}=    Catenate
    ...    Quantum Accounts are not exposed on this build (enable_quantum_accounts is off), so no
    ...    quantum account exists to read. The Add Account screen renders its other entries, so
    ...    this is the flag, not a stale locator.
    Skip If    not ${enabled}    msg=${why}

Verify Quantum Account Type Reads As Quantum
    [Documentation]    Q-03: a quantum account identifies itself as one in the account-options
    ...                header card.
    ...
    ...                Matched on the rendered label rather than a testID: the type text carries
    ...                none, and the label is the thing a user actually reads, so asserting it is
    ...                closer to the claim than asserting an id would be.
    Skip Unless Quantum Is Enabled
    Open Account Options Panel
    ${is_quantum}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${QM_TYPE_LABEL}    timeout=10s
    Safe Screenshot
    common.Click If Present    ${ACC_BOTTOM_SHEET_BACKDROP}
    Run Keyword If
    ...    not ${is_quantum}
    ...    Fail
    ...    The active account does not identify as a Quantum Account — Q-02 created it, so either the type is wrong or the wrong account is active.

Count Passphrase Words
    [Documentation]    Returns how many words the revealed passphrase grid shows.
    ...
    ...                The grid's word cells carry no testID, so the words are read off the grid the
    ...                way the app's own integration test does: every cell under the grid whose text
    ...                is a word rather than a position number.
    # The grid only renders on `!error && wordIndices.length > 0`, so its absence means the
    # passphrase never loaded - a different failure from "the words were not countable". Say which,
    # instead of letting Get Webelements raise a bare ValueError that names only an xpath.
    ${grid}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${QM_PASSPHRASE_GRID}
    Should Be True
    ...    ${grid}
    ...    msg=The passphrase grid (view_passphrase_bottom_sheet_grid) never rendered — the mnemonic did not load, so there was nothing to count
    # Count the word cells by their own ids when the build has them; otherwise fall back to
    # reading the grid's text, which cannot tell a word from a position number on its own.
    ${cells}=    Run Keyword And Return Status    Page Should Contain Element    ${QM_PASSPHRASE_WORD_ANY}
    IF    ${cells}
        ${found}=    Get Webelements    ${QM_PASSPHRASE_WORD_ANY}
        ${count}=    Get Length    ${found}
        RETURN    ${count}
    END
    # No per-word ids in this build. Get Webelements RAISES when nothing matches rather than
    # returning an empty list, so guard it - otherwise a grid whose cells expose no readable text
    # fails as a ValueError about an xpath instead of as a countable result of 0.
    ${any_text}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${QM_PASSPHRASE_WORD_FALLBACK}
    IF    not ${any_text}    RETURN    ${0}
    ${cells}=    Get Webelements    ${QM_PASSPHRASE_WORD_FALLBACK}
    ${count}=    Set Variable    ${0}
    FOR    ${cell}    IN    @{cells}
        ${is_word}=    Run Keyword And Return Status    Should Match Regexp    ${cell.text}    ^[a-zA-Z]+$
        IF    ${is_word}
            ${count}=    Evaluate    ${count} + 1
        END
    END
    RETURN    ${count}

Verify Quantum Passphrase Is 25 Words
    [Documentation]    Q-05: a quantum account's recovery passphrase is 25 words, where an ed25519
    ...                one is 24. The word count is the user-visible difference between the two key
    ...                types, so it is worth asserting rather than assuming.
    ...
    ...                Reveals the throwaway test wallet's mnemonic only, never a funded account.
    Skip Unless Quantum Is Enabled
    View Passphrase Reveal
    ${words}=    Count Passphrase Words
    Safe Screenshot
    Should Be Equal As Integers    ${words}    25
    ...    A quantum passphrase must be 25 words (an ed25519 one is 24); the grid showed ${words}.
