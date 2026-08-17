*** Settings ***
Documentation       Keywords for the Rekey feature — Android. Fund-free: reach the rekey-to-standard
...                 confirm screen and assert the underfunded/blocked state on a zero-balance source
...                 (executing the rekey is an on-chain fee → funded, out of scope), plus open the
...                 rescan-rekeyed screen. Reuses the account-options + add-account keywords.

Library             AppiumLibrary
Resource            ../locators/rekey.resource
Resource            ../keywords/common.resource
Resource            ../keywords/accounts.resource


*** Keywords ***
Return To Account Home From Rekey
    [Documentation]    Test teardown — the rekey/rescan screens are PUSHED (not sheets), so the native
    ...                back key pops them; clear any residual account-options backdrop, then confirm the
    ...                account detail (more_button) is back.
    FOR    ${i}    IN RANGE    5
        ${home}=    Run Keyword And Return Status    Page Should Contain Element    ${ACC_MORE_BUTTON}
        Return From Keyword If    ${home}
        Run Keyword And Ignore Error    common.Robust Back
        Sleep    1s
        Run Keyword And Ignore Error    Click Element    ${ACC_BOTTOM_SHEET_BACKDROP}
    END
    Run Keyword And Ignore Error    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=10s

Rekey To Standard Reaches Underfunded Confirm
    [Documentation]    REK-01: add a 2nd account (an eligible rekey target), open the active account's
    ...                options → account_option_rekey-to-standard → intro → start → select the target →
    ...                confirm. On a zero-balance source the fee preflight blocks it: assert the
    ...                underfunded notice + the confirm CTA is present and DISABLED. Never executes
    ...                (the CTA is disabled; no on-chain rekey). Verifies the rekey UI + the fee guard.
    Add Account To Wallet
    Open Account Options Panel
    Scroll Options Sheet Until Visible    ${REK_OPT_REKEY_TO_STANDARD}
    Click Element    ${REK_OPT_REKEY_TO_STANDARD}
    Wait Until Page Contains Element    ${REK_INTRO_START}    timeout=20s
    Click Element    ${REK_INTRO_START}
    Wait Until Page Contains Element    ${REK_TARGET_ROW_ANY}    timeout=20s
    Click Element    ${REK_TARGET_ROW_ANY}
    Wait Until Page Contains Element    ${REK_CONFIRM_CTA}    timeout=20s
    Wait Until Page Contains Element    ${REK_UNDERFUNDED_NOTICE}    timeout=15s
    ${enabled}=    Get Element Attribute    ${REK_CONFIRM_CTA}    enabled
    Should Be Equal    ${enabled}    false    Confirm CTA should be disabled on a zero-balance (underfunded) source
    Capture Page Screenshot

Rescan Rekeyed Screen Opens
    [Documentation]    REK-02: open the active account's options → account_option_scan-rekeyed → the
    ...                RescanRekeyed screen. On a fresh wallet with no rekeyed accounts this renders the
    ...                empty state (rescan-rekeyed-empty). Fund-free, read-only.
    Open Account Options Panel
    Scroll Options Sheet Until Visible    ${REK_OPT_SCAN_REKEYED}
    Click Element    ${REK_OPT_SCAN_REKEYED}
    Wait Until Page Contains Element    ${REK_RESCAN_ANY}    timeout=20s
    Capture Page Screenshot
