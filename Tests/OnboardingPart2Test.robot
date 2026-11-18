*** Settings ***
Documentation       Onboarding suite - Android (part 2).
...                 SPLIT across two suites: an 18-case run exceeded the one-hour pabot
...                 process timeout that browserstack-sdk enforces, so the case in flight
...                 was SIGTERMed and every case after it reported a fatal error - which
...                 reads as a product failure and is not one. Keeping each suite (and so
...                 each process) well under the hour is the reliable remedy:
...                 --processtimeout is accepted into pabot's options, but the SDK wrapper
...                 still applies its own 3600s default, so passing it does not help.

Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/onboarding.resource

Test Setup          Open Application For Onboarding
Test Teardown       Close App


*** Test Cases ***
Import Watch Account Via Direct Address
    [Documentation]    A watch-only account can be added by entering a direct Algorand address.
    [Tags]    Onboarding    regression    p1    severity:blocker    reliability:stable
    Import Watch Account Via Direct Address

Change Node To Testnet Then Restore Mainnet
    [Documentation]    User switches the node to Testnet via Developer Settings, then restores Mainnet.
    [Tags]    Onboarding    regression    p1    severity:blocker    reliability:stable
    Change Node To Testnet And Restore Mainnet

Recover Wallet With 24-Word Universal Passphrase
    [Documentation]    Recovers a Universal (HD) wallet via 24-word passphrase. CI-only (needs the
    ...                MNEMONIC_24_WORD GitHub secret — fails locally without it).
    [Tags]    Onboarding    critical    CI    p0    severity:blocker    reliability:stable
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Click Element    ${IMPORT_WALLET_BUTTON}
    Recover Wallet With 24 Word Universal Passphrase

Import Universal And Algo25 Accounts Via Passphrases
    [Documentation]    Imports a 24-word Universal wallet then a 25-word Algo25 account. CI-only.
    [Tags]    Onboarding    regression    CI    p1    severity:blocker    reliability:stable
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Click Element    ${IMPORT_WALLET_BUTTON}
    Import Universal Then Algo25 Passphrases

Scan For Rekeyed Accounts After Importing An Account
    [Documentation]    Imports a rekeyed account then rescans for new rekeyed addresses. CI-only.
    [Tags]    Onboarding    regression    CI    p1    severity:blocker    reliability:stable
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Click Element    ${IMPORT_WALLET_BUTTON}
    Scan For Rekeyed Accounts After Importing

Scan For Rekeyed Accounts When Skipped Earlier
    [Documentation]    Imports a rekeyed account, skips the rekeyed import, then rescans later. CI-only.
    [Tags]    Onboarding    regression    CI    p1    severity:blocker    reliability:stable
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Click Element    ${IMPORT_WALLET_BUTTON}
    Scan For Rekeyed Accounts When Skipped Earlier

Duplicate Account Name Is Refused
    [Documentation]    A second account cannot take the name the first already uses: the app shows
    ...                the name-taken error and keeps Finish disabled, then releases both once a
    ...                free name is typed.
    ...
    ...                Device-verified on current main (app 00aa6d037). ExcludeFromCI STAYS: CI
    ...                pins a build that predates the duplicate-name gate, where this would fail
    ...                for the build's age rather than for a defect. Drop it when CI's pinned
    ...                build moves past that change.
    [Tags]    Onboarding    regression    p1    severity:major    reliability:stable    ExcludeFromCI
    # The name has to be held by ANOTHER account, so it is given to one and then typed on the
    # next. Typing the name of the account being named proves nothing: isTakenByAnother exempts
    # an account's own stored name on purpose, so the app accepts it and the test would read that
    # correct behaviour as a missing guard. Device-measured — the first version did exactly that.
    Open Naming Screen For A Second Account
    Name This Account And Finish    ${SECOND_ACCOUNT_NAME}
    Open Naming Screen For Another Account
    Account Name Should Be Refused As Taken    ${SECOND_ACCOUNT_NAME}
    Account Name Should Be Accepted    ${THIRD_ACCOUNT_NAME}

Duplicate Name Check Ignores Case And Padding
    [Documentation]    The clash is on the normalised name, so a differently-cased, space-padded
    ...                copy is refused too. Without this a user types " ashish " and gets a second
    ...                account that reads as identical everywhere the name is shown.
    ...
    ...                Device-verified on current main (app 00aa6d037). ExcludeFromCI STAYS: CI
    ...                pins a build that predates the duplicate-name gate, where this would fail
    ...                for the build's age rather than for a defect. Drop it when CI's pinned
    ...                build moves past that change.
    [Tags]    Onboarding    regression    p2    severity:major    reliability:stable    ExcludeFromCI
    Open Naming Screen For A Second Account
    Name This Account And Finish    ${SECOND_ACCOUNT_NAME}
    Open Naming Screen For Another Account
    Account Name Should Be Refused As Taken    ${SPACE}${SPACE}ashish second${SPACE}${SPACE}

Clear Button Empties The Account Name And Blocks Finish
    [Documentation]    The clear icon empties the name field and Finish goes back to disabled, so
    ...                an account cannot be created nameless.
    ...
    ...                Device-verified on current main (app 00aa6d037). ExcludeFromCI STAYS: CI
    ...                pins a build that predates the duplicate-name gate, where this would fail
    ...                for the build's age rather than for a defect. Drop it when CI's pinned
    ...                build moves past that change.
    [Tags]    Onboarding    regression    p2    severity:minor    reliability:stable    ExcludeFromCI
    Open Naming Screen For A Second Account
    Type Account Name    ${SECOND_ACCOUNT_NAME}
    Wait Until Page Contains Element    ${ACCOUNT_NAME_CLEAR_BUTTON}    timeout=15s
    Click Element    ${ACCOUNT_NAME_CLEAR_BUTTON}
    # The clear icon is rendered only while the field has a value, so its disappearance is the
    # app's own statement that the field is now empty.
    Wait Until Page Does Not Contain Element    ${ACCOUNT_NAME_CLEAR_BUTTON}    timeout=10s
    Expect Element    ${ACCOUNT_NAME_FINISH_BUTTON}    disabled    timeout=10s    retry_interval=1s

Reimporting A Wallet Already In Pera Says So
    [Documentation]    Importing the same seed twice must land on "Already in your wallet" rather
    ...                than offering a list of addresses to add again. Without this the user is
    ...                shown an import they cannot complete, or worse, a duplicate of an account
    ...                they already hold.
    ...
    ...                Asserts the TITLE, which has read the same since long before the build this
    ...                suite runs against — so unlike the button-label case below, this one is live.
    ...                Device-verified on the current build. ExcludeFromCI only because it needs
    ...                SEND_TESTNET_MNEMONICS, which CI does not hold — not because it is unproven.
    [Tags]    Onboarding    regression    p1    severity:major    reliability:stable    ExcludeFromCI    needs-seed
    Import The Seed Wallet From Welcome
    Reimport The Seed Wallet From Add Account
    Wait Until Page Contains Element    ${IMPORT_ALL_IMPORTED_TITLE}    timeout=90s

Nothing Left To Import Offers Go To Wallet Instead
    [Documentation]    On that same screen the action must read "Go to wallet", not "Import
    ...                accounts": there is nothing to import, so an Import button is a dead end.
    ...
    ...                PARKED: ExcludeFromCI until a build carrying the relabel. The build this
    ...                suite runs against still titles the button from import_button, so the case
    ...                would fail for the build's age rather than for a defect. Un-park together
    ...                with the naming cases in OnboardingPart2Test.
    [Tags]    Onboarding    regression    p2    severity:minor    reliability:unverified    ExcludeFromCI    needs-seed
    Import The Seed Wallet From Welcome
    Reimport The Seed Wallet From Add Account
    Wait Until Page Contains Element    ${IMPORT_ALL_IMPORTED_TITLE}    timeout=90s
    Page Should Contain Element    ${IMPORT_GO_TO_WALLET_LABEL}

Two Wallets Make The App Ask Which One To Derive From
    [Documentation]    Holding two HD seeds, asking for another account must open the wallet
    ...                picker. With one wallet the screen auto-selects and renders nothing, so the
    ...                picker appearing is the whole assertion: the alternative is the app quietly
    ...                deriving the account from a seed the user did not choose.
    ...
    ...                PARKED: ExcludeFromCI until a build where Add Account reaches the picker.
    ...                In the build this suite runs against SelectHDWallet is reachable only from
    ...                the Pera Card flow, so this would fail for the route not existing yet.
    [Tags]    Onboarding    regression    p1    severity:major    reliability:unverified    ExcludeFromCI    needs-seed
    Open HD Wallet Picker With Two Wallets
    Wait Until Page Contains Element    ${SELECT_HD_WALLET_CREATE_NEW}    timeout=60s

# ─── Choose networks while naming an account (app 930a30c23, 2026-11-12) ──────

NET-01 Naming An Account Offers The Networks It Will Use
    [Documentation]    The naming screen shows a networks section, and Edit opens the chooser with
    ...                a row per chain.
    ...
    ...                PARKED, and not because it fails: the feature landed in app 930a30c23 on
    ...                2026-11-12 and the build these suites run against is app main 00aa6d037 from
    ...                2026-11-09. It cannot render here. Recording a result against this build
    ...                would be the build/code mismatch the evidence ledger exists to stop.
    ...                Un-park on a build from 2026-11-12 or later.
    [Tags]    Onboarding    networks    regression    p1    severity:major    reliability:unverified    ExcludeFromCI
    Open Naming Screen For A Second Account
    Open The Networks Chooser From The Naming Screen
    ${n}=    Count Enabled Networks
    Should Be True
    ...    ${n} > 1
    ...    The networks chooser opened with ${n} row(s). Its own render gate is networkRows.length > 1, so reaching it with fewer means the gate and the sheet disagree.
    Page Should Contain Element
    ...    ${CHOOSE_NETWORKS_ROW_ALGORAND}
    ...    message=The chooser lists no Algorand row, so the account's own chain is not among the networks it is being offered.

NET-02 The Last Remaining Network Cannot Be Turned Off
    [Documentation]    An account can never be left with zero networks.
    ...
    ...                This is the guarantee worth holding. useChooseNetworksContent refuses the
    ...                toggle when the chain is required, OR when it is the only one still selected
    ...                — `!(isSelected && new Set([...selected, ...required]).size === 1)`. Without
    ...                it a user could finish setup with an account that has no chain at all.
    ...
    ...                PARKED for the same build reason as NET-01, not for failing.
    [Tags]    Onboarding
    ...    networks
    ...    regression
    ...    p1
    ...    severity:critical
    ...    reliability:unverified
    ...    ExcludeFromCI
    Open Naming Screen For A Second Account
    Open The Networks Chooser From The Naming Screen
    # Turn every optional network off, leaving exactly one on.
    @{toggles}=    Get Webelements    ${CHOOSE_NETWORKS_TOGGLE_ANY}
    FOR    ${t}    IN    @{toggles}
        # Not Element Should Be Enabled: it is deprecated, and Expect Element RAISES rather than
        # returning a verdict, so it cannot decide a loop. Element State Is is the one-attempt
        # helper, wrapped because it raises too.
        ${enabled}=    Run Keyword And Return Status
        ...    common.Element State Is    ${t}    enabled
        Run Keyword If    ${enabled}    Call Method    ${t}    click
        Sleep    0.5s
    END
    # Whatever survived must now refuse to switch off.
    Expect Element    ${CHOOSE_NETWORKS_TOGGLE_ALGORAND}    disabled    timeout=10s    retry_interval=1s
