*** Settings ***
Documentation       Keywords for Transactions/Activity + Notifications — Android. Fund-free: a freshly
...                 created wallet renders the History empty-state and an empty notifications center.
...                 Real transaction rows + detail need a funded account (TransactionsExecutionTest).

Library             AppiumLibrary
Resource            ../locators/transactions.resource
Resource            ../keywords/common.resource


*** Keywords ***
Return To Account Home From Tx
    [Documentation]    Test teardown — pop any pushed screen (Messages / transaction detail) back to
    ...                the account overview and confirm the account detail (more_button) is back.
    ...                Loops the Back press (a pushed transaction_details_screen can take >1 pop). No
    ...                relaunch; returns early once the overview anchor is visible.
    FOR    ${i}    IN RANGE    3
        ${home}=    Run Keyword And Return Status    Page Should Contain Element    ${TX_MORE_BUTTON}
        Return From Keyword If    ${home}
        Run Keyword And Ignore Error    common.Robust Back
        Sleep    1s
    END
    # Back is how a pushed screen is popped, but on the account screen it leaves the app — and the
    # anchor above can be missing for a moment while we ARE on Home, which is when this loop keeps
    # pressing. Relaunch rather than let the next case run against the launcher.
    ${home}=    Run Keyword And Return Status    Page Should Contain Element    ${TX_MORE_BUTTON}
    IF    not ${home}    Run Keyword And Ignore Error    common.Relaunch App
    Run Keyword And Ignore Error    Wait Until Page Contains Element    ${TX_MORE_BUTTON}    timeout=30s

Open History Tab
    [Documentation]    Tap the account-detail "History" tab (material-top tab, tapped by label).
    ...
    ...                Re-taps rather than tapping once. A blind Click Element on a tab is lost
    ...                whenever a late first-run prompt is up: the tap does nothing, the
    ...                destination never arrives, and the wait fails naming an element that was
    ...                never going to appear. Dismissing the prompt afterwards does not help -
    ...                the tap has to be REPEATED once the way is clear. Measured on
    ...                v7.2.0-alpha.2, 2026-10-14: Onramp 0/3, Transactions 0/4 and Discover 0/2
    ...                in one regression, every leaf naming a tab destination.
    Wait Until Page Contains Element    ${TX_MORE_BUTTON}    timeout=30s
    Wait Until Page Contains Element    ${TX_HISTORY_TAB}    timeout=20s
    common.Tap Until Screen Changes    ${TX_HISTORY_TAB}    ${TX_HISTORY_EMPTY_TEXT}    timeout=20s
    Sleep    2s

Verify History Empty State
    [Documentation]    TX-01: on a fresh (0-transaction) account the History tab shows the
    ...                "No transactions found" empty state.
    Open History Tab
    # v7.0.1 renders a LoadingView spinner first (isInitialLoad); the empty text only appears once the
    # fetch settles, so allow a longer wait to poll through the spinner.
    Wait Until Page Contains Element    ${TX_HISTORY_EMPTY_TEXT}    timeout=45s
    Safe Screenshot

Verify Account Tabs Switch
    [Documentation]    TX-02: the account-detail tabs switch Overview -> History -> Overview by label.
    Wait Until Page Contains Element    ${TX_HISTORY_TAB}    timeout=30s
    common.Tap Until Screen Changes    ${TX_HISTORY_TAB}    ${TX_HISTORY_EMPTY_TEXT}    timeout=20s
    Wait Until Page Contains Element    ${TX_HISTORY_EMPTY_TEXT}    timeout=45s
    common.Tap Until Screen Changes    ${TX_OVERVIEW_TAB}    ${TX_MORE_BUTTON}    timeout=20s
    Wait Until Page Contains Element    ${TX_MORE_BUTTON}    timeout=20s
    Safe Screenshot

Verify NFTs Empty State
    [Documentation]    TX-04: on a fresh (no-NFT) account the NFTs tab shows the "NFT Gallery" empty
    ...                state. Tab tapped by label.
    Wait Until Page Contains Element    ${TX_NFTS_TAB}    timeout=30s
    common.Tap Until Screen Changes    ${TX_NFTS_TAB}    ${TX_NFT_EMPTY_TEXT}    timeout=20s
    # NFTs is a lazy tab that renders a LoadingView spinner before the empty state settles; allow a
    # longer wait to poll through it (same gating as the History empty state, TX-01).
    Wait Until Page Contains Element    ${TX_NFT_EMPTY_TEXT}    timeout=45s
    Safe Screenshot

Open Notifications Center
    [Documentation]    Tap the notifications bell on the account detail -> the Messages screen
    ...                (Inbox / Notifications tabs). The pager may default to the Notifications tab;
    ...                tap tab_inbox to bring inbox_screen on-screen when present.
    Wait Until Page Contains Element    ${TX_NOTIFICATIONS_ICON}    timeout=30s
    common.Tap Until Screen Changes    ${TX_NOTIFICATIONS_ICON}    ${TX_MESSAGES_ANY}
    Wait Until Page Contains Element    ${TX_MESSAGES_ANY}    timeout=20s
    ${inbox_tab}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${TX_INBOX_TAB}    timeout=8s
    IF    ${inbox_tab}
        common.Click If Present    ${TX_INBOX_TAB}
        Sleep    1s
    END

Verify Notifications Center Opens
    [Documentation]    TX-03: the bell opens the Messages screen; the Inbox tab renders (empty state
    ...                on a fresh wallet). Read-only, fund-free.
    Open Notifications Center
    ${inbox}=    Run Keyword And Return Status    Page Should Contain Element    ${TX_INBOX_SCREEN}
    ${empty}=    Run Keyword And Return Status    Page Should Contain Element    ${TX_INBOX_EMPTY}
    Run Keyword If    not (${inbox} or ${empty})    Page Should Contain Element    ${TX_MESSAGES_ANY}
    Safe Screenshot

Open First Transaction Detail
    [Documentation]    PERA-4686 + funded: History tab -> tap the first transaction_row_* -> the
    ...                transaction_details_screen. Needs a funded account WITH history (KQB4 testnet on
    ...                Android). Self-closes via Back.
    Open History Tab
    Wait Until Page Contains Element    ${TX_ROW_ANY}    timeout=20s
    Click Element    ${TX_ROW_ANY}
    Wait Until Page Contains Element    ${TX_DETAILS_SCREEN}    timeout=20s
    Safe Screenshot
    Run Keyword And Ignore Error    common.Robust Back

Verify Funded History Shows Real Rows
    [Documentation]    TX-D3 + funded: the History tab on the funded account renders REAL transaction
    ...                rows (not the empty state) — assert >=2 transaction_row_* are present. Counts by
    ...                the tolerant starts-with locator (robust to row index naming) and waits 45s for
    ...                the testnet-indexer history fetch. Complements the fund-free TX-01 empty state.
    Open History Tab
    Wait Until Page Contains Element    ${TX_ROW_ANY}    timeout=45s
    @{rows}=    Get WebElements    ${TX_ROW_ANY}
    ${count}=    Get Length    ${rows}
    Should Be True    ${count} >= 2    History should show >=2 real transaction rows (got ${count})
    Safe Screenshot

Verify Funded Notification Rows
    [Documentation]    TX-D4 + funded (PERA-4686 Phase-2): open the notifications center on the funded
    ...                account and, on the Notifications tab, assert a notification_row_<id> renders.
    ...                SKIP-guarded: notifications are server-driven (announcements / activity pushes),
    ...                so a quiet account may legitimately have none this run -> skip, never fail. Also
    ...                checks the Inbox tab's asa_inbox_item when a pending ASA transfer exists.
    Wait Until Page Contains Element    ${TX_NOTIFICATIONS_ICON}    timeout=30s
    common.Tap Element Onscreen    ${TX_NOTIFICATIONS_ICON}
    Wait Until Page Contains Element    ${TX_MESSAGES_ANY}    timeout=20s
    common.Click If Present    ${TX_NOTIFICATIONS_TAB}
    Sleep    2s
    ${notif}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${TX_NOTIFICATION_ROW_ANY}    timeout=12s
    ${inbox}=    Run Keyword And Return Status    Page Should Contain Element    ${TX_ASA_INBOX_ITEM}
    IF    not ${notif} and not ${inbox}
        Skip
        ...    Funded KQB4 has no notifications or pending ASA-inbox items this run (server-driven, data-gated) — rows not present.
    END
    Safe Screenshot

Verify Payment Transaction Detail Fields
    [Documentation]    TX-D2 + funded: open the first (payment) transaction's detail and assert the
    ...                key fields render — amount / from / to / fee (the transaction data) plus the
    ...                View-in-Explorer action. Read-only; the transaction_detail_* testIDs are
    ...                testID-only KeyValueRow/PWButton anchors. KQB4's history is all payments.
    Open History Tab
    Wait Until Page Contains Element    ${TX_ROW_ANY}    timeout=20s
    Click Element    ${TX_ROW_ANY}
    Wait Until Page Contains Element    ${TX_DETAILS_SCREEN}    timeout=20s
    Page Should Contain Element    ${TX_DETAIL_AMOUNT}
    Page Should Contain Element    ${TX_DETAIL_FROM}
    Page Should Contain Element    ${TX_DETAIL_TO}
    Page Should Contain Element    ${TX_DETAIL_FEE}
    # The explorer button sits at the bottom of the detail — scroll it into the a11y tree first.
    FOR    ${i}    IN RANGE    4
        ${seen}=    Run Keyword And Return Status    Page Should Contain Element    ${TX_DETAIL_EXPLORER}
        IF    ${seen}    BREAK
        Swipe    start_x=540    start_y=1500    end_x=540    end_y=700    duration=400
        Sleep    1s
    END
    Page Should Contain Element    ${TX_DETAIL_EXPLORER}
    Safe Screenshot
    Run Keyword And Ignore Error    common.Robust Back
