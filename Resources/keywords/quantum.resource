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
    Open Account Switcher
    Click Element    ${ACC_MENU_ADD_BUTTON}
    Wait Until Page Contains Element    ${QM_ADD_IMPORT_BUTTON}    timeout=20s

Close Add Account Screen
    [Documentation]    Dismiss the Add Account screen and the switcher behind it.
    Run Keyword And Ignore Error    Click Element    ${QM_ADD_CLOSE_BUTTON}
    Sleep    1s
    Run Keyword And Ignore Error    Click Element    ${ACC_BOTTOM_SHEET_BACKDROP}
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

Verify Quantum Rekey Option Renders
    [Documentation]    Q-04: the rekey options sheet offers the quantum target alongside standard.
    Open Account Options Panel
    Scroll Options Sheet Until Visible    ${RK_OPT_REKEY_ACCOUNT}
    Click Element    ${RK_OPT_REKEY_ACCOUNT}
    ${sheet}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${QM_REKEY_OPTION_STANDARD}    timeout=20s
    Run Keyword If    not ${sheet}    Fail
    ...    The rekey options sheet never opened, so the quantum entry could not be judged.
    ${quantum}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${QM_REKEY_OPTION}
    Safe Screenshot
    Run Keyword And Ignore Error    Click Element    ${ACC_BOTTOM_SHEET_BACKDROP}
    Run Keyword If    not ${quantum}
    ...    Skip    Rekey options render but expose no quantum target on this build — enable_quantum_accounts is off.
    Page Should Contain Element    ${QM_REKEY_OPTION}

Quantum Rekey Intro Advances To Target Selection
    [Documentation]    Q-05: the quantum rekey intro opens and its start control reaches the
    ...                target-selection screen. Stops there — selecting a target would submit an
    ...                on-chain rekey.
    Open Account Options Panel
    Scroll Options Sheet Until Visible    ${RK_OPT_REKEY_ACCOUNT}
    Click Element    ${RK_OPT_REKEY_ACCOUNT}
    Wait Until Page Contains Element    ${QM_REKEY_OPTION_STANDARD}    timeout=20s
    ${quantum}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${QM_REKEY_OPTION}
    IF    not ${quantum}
        Run Keyword And Ignore Error    Click Element    ${ACC_BOTTOM_SHEET_BACKDROP}
        Skip    Rekey options expose no quantum target on this build — enable_quantum_accounts is off.
    END
    Click Element    ${QM_REKEY_OPTION}
    Wait Until Page Contains Element    ${QM_REKEY_INTRO_SCREEN}    timeout=30s
    Safe Screenshot
    Click Element    ${QM_REKEY_INTRO_START}
    Wait Until Page Contains Element    ${QM_REKEY_SELECT_TARGET}    timeout=30s
    Safe Screenshot
    Run Keyword And Ignore Error    common.Robust Back
    Run Keyword And Ignore Error    common.Robust Back
