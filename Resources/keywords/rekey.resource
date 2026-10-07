*** Settings ***
Documentation       Keywords for the Rekey feature — Android. Fund-free: reach the rekey-to-standard
...                 confirm screen and assert the underfunded/blocked state on a zero-balance source
...                 (executing the rekey is an on-chain fee → funded, out of scope), plus open the
...                 rescan-rekeyed screen. Reuses the account-options + add-account keywords.

Library             AppiumLibrary
Resource            ../locators/rekey.resource
Resource            ../keywords/common.resource
Resource            ../keywords/accounts.resource
Resource            ../keywords/quantum.resource


*** Keywords ***
Open Rekey Option
    [Documentation]    Opens the account-options sheet and taps a rekey entry, scrolling the sheet
    ...                because the rekey rows sit below the fold.
    ...
    ...                Which rekey entries exist depends on the wallet: rekey-to-shared is only
    ...                offered when a shared (multisig) account exists, and rekey-to-ledger needs a
    ...                paired device. Skip rather than fail when the entry the case needs is not
    ...                offered — the absence is correct app behaviour, not a regression.
    [Arguments]    ${option_locator}    ${target_type}=${EMPTY}
    Open Account Options Panel
    # Newer builds (PERA-4971, 2026-08-25) replaced the per-target rows with ONE
    # 'rekey-account' entry that opens a target-type sheet. Prefer it when present and fall
    # back to the legacy row, so these cases work on the build under test (v7.1.0-rc.2, which
    # predates the change) AND on anything newer. Without this the suite would not fail when
    # the app changed — it would SKIP, blaming wallet composition.
    ${unified}=    Run Keyword And Return Status
    ...    Scroll Options Sheet Until Visible    ${RK_OPT_REKEY_ACCOUNT}
    IF    ${unified} and '${target_type}' != '${EMPTY}'
        # Sheet rows sit low and Appium reports a below-viewport row as displayed/clickable, so a
        # plain tap lands on the system navigation bar and presses HOME. RK-12 failed exactly that
        # way in the full-suite rc.3 run: RK-11 taps a target row, the app dropped to the launcher,
        # and RK-12 then waited 40s for more_button that could never appear.
        common.Tap Element Onscreen    ${RK_OPT_REKEY_ACCOUNT}
        ${offered}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${target_type}    timeout=15s
        Skip If    not ${offered}
        ...    msg=Rekey target sheet does not offer ${target_type} (quantum is gated on enable_quantum_accounts)
        common.Tap Element Onscreen    ${target_type}
        RETURN
    END
    ${available}=    Run Keyword And Return Status
    ...    Scroll Options Sheet Until Visible    ${option_locator}
    # Distinguish "this wallet is not offered this target" from "the rekey entry is gone".
    # The first is correct app behaviour; the second is a regression the old blanket skip hid.
    IF    not ${available}
        # Work out WHY it is absent before deciding. On the legacy menu a specific target is
        # legitimately missing when the wallet cannot use it — rekey-to-shared needs a multisig
        # account, rekey-to-ledger a paired device — so a skip is right. What must NOT pass
        # quietly is the whole menu having moved: no unified entry AND no other legacy rekey row.
        ${unified_entry}=    Run Keyword And Return Status
        ...    Scroll Options Sheet Until Visible    ${RK_OPT_REKEY_ACCOUNT}
        ${legacy_menu}=    Run Keyword And Return Status
        ...    Scroll Options Sheet Until Visible    ${RK_OPT_TO_STANDARD}
        ${scan_entry}=    Run Keyword And Return Status
        ...    Scroll Options Sheet Until Visible    ${RK_OPT_SCAN_REKEYED}
        Run Keyword If
        ...    not ${unified_entry} and not ${legacy_menu} and not ${scan_entry}
        ...    Fail
        ...    Account options expose no rekey entry at all — not ${option_locator}, not the unified rekey-account entry, not any other rekey row. The menu changed.
        Skip    Account options do not offer ${option_locator} for this wallet composition
    END
    common.Tap Element Onscreen    ${option_locator}

Open Rekey Target Sheet
    [Documentation]    Opens the unified rekey entry and its target-type sheet. Skips, naming the
    ...                reason, on a build that still shows the per-target rows — the sheet landed
    ...                2026-08-25, so an older build genuinely has nothing to open.
    Open Account Options Panel
    ${unified}=    Run Keyword And Return Status
    ...    Scroll Options Sheet Until Visible    ${RK_OPT_REKEY_ACCOUNT}
    ${why}=    Catenate
    ...    This build has no unified rekey entry (account_option_rekey-account): the target sheet
    ...    landed in the app on 2026-08-25 and this build predates it.
    Skip If    not ${unified}    msg=${why}
    Click Element    ${RK_OPT_REKEY_ACCOUNT}
    Wait Until Page Contains Element    ${RK_TYPE_STANDARD}    timeout=20s

Open Quantum Rekey Or Skip
    [Documentation]    Opens the quantum rekey flow, or skips saying why it is unreachable.
    ...
    ...                Quantum exists ONLY behind the unified target sheet. Routing it through
    ...                Open Rekey Option with a legacy fallback was wrong: on a build without the
    ...                sheet it fell back to the rekey-to-standard row and ran that flow instead,
    ...                then failed waiting for a quantum screen that was never coming. A case that
    ...                silently exercises the wrong flow is worse than one that skips.
    Open Rekey Target Sheet
    ${offered}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${RK_TYPE_QUANTUM}    timeout=15s
    ${why}=    Catenate
    ...    The rekey target sheet does not offer Quantum: it is gated on the
    ...    enable_quantum_accounts remote-config flag, whose built-in default is false.
    ...    Standard and Ledger are present, so this is the flag, not a stale locator.
    Skip If    not ${offered}    msg=${why}
    Click Element    ${RK_TYPE_QUANTUM}

Verify Rekey Intro Screen
    [Documentation]    The intro screen explains what rekeying does and offers the start CTA.
    [Arguments]    ${screen_locator}    ${start_locator}
    Wait Until Page Contains Element    ${screen_locator}    timeout=20s
    Page Should Contain Element    ${start_locator}
    Safe Screenshot

Start Rekey From Intro
    [Documentation]    Taps the intro CTA and waits for the target-selection screen.
    [Arguments]    ${start_locator}    ${target_screen_locator}
    Click Element    ${start_locator}
    Wait Until Page Contains Element    ${target_screen_locator}    timeout=20s
    Safe Screenshot

Verify Rekey Select Target Screen
    [Documentation]    The target picker lists the accounts this account may be rekeyed to.
    [Arguments]    ${screen_locator}
    Wait Until Page Contains Element    ${screen_locator}    timeout=20s
    Safe Screenshot

Leave Rekey Flow
    [Documentation]    Returns to the account home from anywhere in a rekey flow. Rekey screens are
    ...                pushed, so pop with the system back button until Home is back.
    FOR    ${i}    IN RANGE    4
        ${home}=    Account Home Is Foreground
        Return From Keyword If    ${home}
        Run Keyword And Ignore Error    Go Back
        Sleep    1s
    END
    # Back cannot recover from the LAUNCHER, and an off-screen tap that pressed HOME puts us there.
    # Without this backstop the teardown swallowed its own failure and handed the next case an app
    # that was not on screen at all — RK-12's 40s wait for more_button was that, not a slow render.
    ${home}=    Account Home Is Foreground
    IF    not ${home}
        Run Keyword And Ignore Error    common.Relaunch App
        Run Keyword And Ignore Error    common.Dismiss PIN Prompt If Present
        Run Keyword And Ignore Error    common.Dismiss Banners Carousel Modal If Present
    END
    Run Keyword And Ignore Error    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=10s

Open Rescan Rekeyed Flow
    [Documentation]    Opens "Scan for rekeyed accounts" from the account options sheet. The result
    ...                is data-dependent: a select list, an empty state, or an error — accept any,
    ...                because a fresh wallet legitimately has nothing to discover.
    Open Rekey Option    ${RK_OPT_SCAN_REKEYED}
    ${found}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${RK_SCAN_SELECT_SCREEN}    timeout=25s
    IF    not ${found}
        ${empty}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${RK_SCAN_EMPTY}
        ${error}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${RK_SCAN_ERROR}
        Should Be True    ${empty} or ${error}
        ...    msg=Rescan produced neither a select list, an empty state, nor an error state
    END
    Safe Screenshot

Verify Rescan Select Controls
    [Documentation]    The select list offers select-all plus the add/skip actions.
    ...                Requires discovery to have found something; on a wallet with nothing rekeyed
    ...                to it the empty state is correct, so skip instead of failing.
    ${found}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${RK_SCAN_SELECT_SCREEN}
    Skip If    not ${found}    msg=No rekeyed accounts discovered for this wallet
    Wait Until Page Contains Element    ${RK_SCAN_SELECT_SCREEN}    timeout=20s
    Page Should Contain Element    ${RK_SCAN_SELECT_ALL}
    Page Should Contain Element    ${RK_SCAN_ADD}
    Page Should Contain Element    ${RK_SCAN_SKIP}
    Safe Screenshot

Skip Rescan Rekeyed
    [Documentation]    Dismisses the rescan flow via Skip and confirms Home is back.
    ...                Only reachable when discovery returned a select list — see above.
    ${found}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${RK_SCAN_SKIP}
    Skip If    not ${found}    msg=No rekeyed accounts discovered for this wallet
    Wait Until Page Contains Element    ${RK_SCAN_SKIP}    timeout=20s
    Click Element    ${RK_SCAN_SKIP}
    Leave Rekey Flow

# ── Upstream fund-free slice (REK-*) — no name overlap with the keywords above ──

Return To Account Home From Rekey
    [Documentation]    Test teardown — the rekey/rescan screens are PUSHED (not sheets), so the native
    ...                back key pops them; clear any residual account-options backdrop, then confirm the
    ...                account detail is back.
    ...
    ...                Home is judged by Account Home Is Foreground, not by more_button being present:
    ...                Android keeps the screen underneath a pushed screen in the page source, so that
    ...                check returned true while a pushed screen was still on top and this teardown
    ...                returned without clearing anything.
    FOR    ${i}    IN RANGE    6
        ${home}=    Account Home Is Foreground
        Return From Keyword If    ${home}
        # The passphrase acknowledgement sheet has no backdrop and owns its dismissal, so neither
        # the backdrop tap nor Back reaches it. Left up by a view-passphrase case it swallowed
        # every later sheet-open tap, which is what failed this suite wholesale.
        Run Keyword And Ignore Error    Click Element    ${ACC_PASSPHRASE_ACK_CANCEL}
        # Close an OPEN bottom sheet next (a case that Skip-ped inside Open Rekey Option leaves the
        # scrolled account-options sheet up; Robust Back alone doesn't reliably dismiss it).
        Run Keyword And Ignore Error    Click Element    ${ACC_BOTTOM_SHEET_BACKDROP}
        Sleep    0.5s
        Leave Receive QR If Open
        ${home}=    Account Home Is Foreground
        Return From Keyword If    ${home}
        Run Keyword And Ignore Error    common.Robust Back
        Sleep    1s
    END
    Run Keyword And Ignore Error    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=10s

Rekey To Standard Reaches Underfunded Confirm
    [Documentation]    REK-01: add a 2nd account (an eligible rekey target), open the active account's
    ...                options → account_option_rekey-to-standard → intro → start → select the target →
    ...                confirm. On a zero-balance source the fee preflight blocks it: assert the
    ...                underfunded notice + the confirm CTA is present and DISABLED. Never executes
    ...                (the CTA is disabled; no on-chain rekey). Verifies the rekey UI + the fee guard.
    Add Account To Wallet
    # Route through Open Rekey Option rather than tapping the legacy row directly. This build
    # replaced the per-target rows with the unified rekey entry plus a target sheet, so the row
    # this used to tap no longer exists and the case failed on a build that is behaving correctly.
    # Passing the standard target keeps it real coverage here instead of a skip.
    Open Rekey Option    ${REK_OPT_REKEY_TO_STANDARD}    ${RK_TYPE_STANDARD}
    Wait Until Page Contains Element    ${REK_INTRO_START}    timeout=20s
    Click Element    ${REK_INTRO_START}
    Wait Until Page Contains Element    ${REK_TARGET_ROW_ANY}    timeout=20s
    Click Element    ${REK_TARGET_ROW_ANY}
    Wait Until Page Contains Element    ${REK_CONFIRM_CTA}    timeout=20s
    Wait Until Page Contains Element    ${REK_UNDERFUNDED_NOTICE}    timeout=15s
    ${enabled}=    Get Element Attribute    ${REK_CONFIRM_CTA}    enabled
    Should Be Equal    ${enabled}    false    Confirm CTA should be disabled on a zero-balance (underfunded) source
    Safe Screenshot

Rescan Rekeyed Screen Opens
    [Documentation]    REK-02: open the active account's options → account_option_scan-rekeyed → the
    ...                RescanRekeyed screen. On a fresh wallet with no rekeyed accounts this renders the
    ...                empty state (rescan-rekeyed-empty). Fund-free, read-only.
    Open Account Options Panel
    Scroll Options Sheet Until Visible    ${REK_OPT_SCAN_REKEYED}
    Click Element    ${REK_OPT_SCAN_REKEYED}
    # Wait on any terminal branch (error included) so a slow-but-fine fetch is not mistaken for a
    # failure, then name the outcome. Waiting only on empty/select made an errored rescan time out
    # as "element not found", which hid the fact that the fetch itself had failed.
    Wait Until Page Contains Element    ${REK_RESCAN_TERMINAL}    timeout=20s
    ${errored}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${RK_SCAN_ERROR}
    Safe Screenshot
    Should Not Be True
    ...    ${errored}
    ...    msg=Rescan rekeyed reached its ERROR state (rescan-rekeyed-error) — discovery failed rather than returning an empty or populated list

Ensure Wallet Has A Quantum Rekey Target
    [Documentation]    Precondition for the rekey-TO-QUANTUM cases: the wallet needs a second
    ...                account that is itself QUANTUM, because the quantum target list is built
    ...                from eligible accounts only and an ordinary HD account is not eligible.
    ...
    ...                Why this exists. RK-14 was written with an honest guard that skips when the
    ...                select-target screen offers no eligible rows, to tell "correct app behaviour
    ...                on a one-account wallet" apart from "the screen is gone". That guard is
    ...                right, but the suite setup is `Open Application For Tests`, which creates ONE
    ...                account and nothing in the suite ever added another - so the skip could never
    ...                NOT fire. A severity:blocker case had never once executed.
    ...
    ...                Measured, not assumed: a first attempt added a STANDARD account via
    ...                `Add Account To Wallet` and RK-14 STILL skipped on device, because the target
    ...                list filters to quantum-eligible accounts. Creating a quantum account is the
    ...                fix, and it is still fund-free - key generation only, no balance and no
    ...                on-chain transaction. Falcon-1024 keygen is slow, which `Create Quantum
    ...                Account` already allows for.
    ...
    ...                Scoped to the case that needs it via [Setup], deliberately NOT added to the
    ...                suite setup: the other cases pass on a one-account wallet and must not pay
    ...                the keygen cost. Same reasoning as the ContactsTest teardown note.
    Skip Unless Quantum Is Enabled
    # One probe, not two: `Count Switcher Rows` OPENS the switcher, so calling it twice (once for
    # a status, once for the value) would leave a second drawer open over the first.
    ${status}    ${n}=    Run Keyword And Ignore Error    Count Switcher Rows
    Run Keyword And Ignore Error    Close Account Switcher
    IF    '${status}' == 'PASS' and ${n} >= 2
        Log    Wallet already has ${n} accounts - assuming one is a quantum target.
        RETURN
    END
    # Retried, and the OUTCOME is verified rather than the keyword's own waits trusted.
    # Falcon-1024 keygen is slow, and on a loaded device pool it overran Create Quantum Account's
    # internal 90s home wait on 2026-10-06 - the setup then failed on a Home locator, which reads
    # as "the app never came back" rather than "keygen was still running". Verifying the account
    # count afterwards says what actually happened.
    FOR    ${attempt}    IN RANGE    2
        ${made}=    Run Keyword And Return Status    Create Quantum Account
        IF    ${made}    BREAK
        Log    Quantum account creation attempt ${attempt} did not land on Home; recovering.    level=WARN
        Run Keyword And Ignore Error    Reach Home Or Relaunch
    END
    ${status2}    ${n2}=    Run Keyword And Ignore Error    Count Switcher Rows
    Run Keyword And Ignore Error    Close Account Switcher
    Should Be True
    ...    '${status2}' == 'PASS' and ${n2} >= 2
    ...    msg=A quantum rekey target could not be created, so RK-14 has no eligible account to rekey to. The wallet still has ${n2} account(s). Falcon-1024 keygen is slow and this is the usual symptom of it overrunning on a loaded device - check the pool before treating it as a product defect.
