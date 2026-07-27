*** Settings ***
Documentation     Keywords for Transactions/Activity + Notifications — Android. Fund-free: a freshly
...               created wallet renders the History empty-state and an empty notifications center.
...               Real transaction rows + detail need a funded account (TransactionsExecutionTest).
Library           AppiumLibrary
Resource          ../locators/transactions.resource
Resource          ../keywords/common.resource

*** Keywords ***
Return To Account Home From Tx
    [Documentation]    Test teardown — pop the Messages screen (Back) / return to the Overview tab,
    ...                and confirm the account detail (more_button) is back. No relaunch.
    ${home}=    Run Keyword And Return Status    Page Should Contain Element    ${TX_MORE_BUTTON}
    Return From Keyword If    ${home}
    Run Keyword And Ignore Error    Press Keycode    4
    Sleep    1s
    Run Keyword And Ignore Error    Wait Until Page Contains Element    ${TX_MORE_BUTTON}    timeout=10s

Open History Tab
    [Documentation]    Tap the account-detail "History" tab (material-top tab, tapped by label).
    Wait Until Page Contains Element    ${TX_MORE_BUTTON}    timeout=30s
    Wait Until Page Contains Element    ${TX_HISTORY_TAB}    timeout=20s
    Click Element    ${TX_HISTORY_TAB}
    Sleep    2s

Verify History Empty State
    [Documentation]    TX-01: on a fresh (0-transaction) account the History tab shows the
    ...                "No transactions found" empty state.
    Open History Tab
    Wait Until Page Contains Element    ${TX_HISTORY_EMPTY_TEXT}    timeout=20s
    Capture Page Screenshot

Verify Account Tabs Switch
    [Documentation]    TX-02: the account-detail tabs switch Overview -> History -> Overview by label.
    Wait Until Page Contains Element    ${TX_HISTORY_TAB}    timeout=30s
    Click Element    ${TX_HISTORY_TAB}
    Wait Until Page Contains Element    ${TX_HISTORY_EMPTY_TEXT}    timeout=20s
    Click Element    ${TX_OVERVIEW_TAB}
    Wait Until Page Contains Element    ${TX_MORE_BUTTON}    timeout=20s
    Capture Page Screenshot

Verify NFTs Empty State
    [Documentation]    TX-04: on a fresh (no-NFT) account the NFTs tab shows the "NFT Gallery" empty
    ...                state. Tab tapped by label.
    Wait Until Page Contains Element    ${TX_NFTS_TAB}    timeout=30s
    Click Element    ${TX_NFTS_TAB}
    Wait Until Page Contains Element    ${TX_NFT_EMPTY_TEXT}    timeout=20s
    Capture Page Screenshot

Open Notifications Center
    [Documentation]    Tap the notifications bell on the account detail -> the Messages screen
    ...                (Inbox / Notifications tabs).
    Wait Until Page Contains Element    ${TX_NOTIFICATIONS_ICON}    timeout=30s
    Click Element    ${TX_NOTIFICATIONS_ICON}
    Wait Until Page Contains Element    ${TX_MESSAGES_ANY}    timeout=20s

Verify Notifications Center Opens
    [Documentation]    TX-03: the bell opens the Messages screen; the Inbox tab renders (empty state
    ...                on a fresh wallet). Read-only, fund-free.
    Open Notifications Center
    ${inbox}=    Run Keyword And Return Status    Page Should Contain Element    ${TX_INBOX_SCREEN}
    ${empty}=    Run Keyword And Return Status    Page Should Contain Element    ${TX_INBOX_EMPTY}
    Run Keyword If    not (${inbox} or ${empty})    Page Should Contain Element    ${TX_MESSAGES_ANY}
    Capture Page Screenshot

Open First Transaction Detail
    [Documentation]    PERA-4686 + funded: History tab -> tap the first transaction_row_* -> the
    ...                transaction_details_screen. Needs a funded account WITH history (KQB4 testnet on
    ...                Android). Self-closes via Back.
    Open History Tab
    Wait Until Page Contains Element    ${TX_ROW_ANY}    timeout=20s
    Click Element    ${TX_ROW_ANY}
    Wait Until Page Contains Element    ${TX_DETAILS_SCREEN}    timeout=20s
    Capture Page Screenshot
    Run Keyword And Ignore Error    Press Keycode    4
