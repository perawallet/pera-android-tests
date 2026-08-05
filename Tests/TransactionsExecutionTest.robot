*** Settings ***
Documentation       Transactions Tier-2 — funded TESTNET transaction DETAIL on Android. The fund-free
...                 TransactionsTest covers History empty-state + tab switching + notifications; this
...                 suite covers what needs a funded account WITH history: tapping a real
...                 transaction_row_* (PERA-4686 testID) opens the transaction_details_screen.
...
...                 Uses the funded KQB4 account (SEND_TESTNET_MNEMONICS, ~1058 testnet ALGO) imported +
...                 switched to Testnet via the send/receive funded setup. Read-only — opens a detail
...                 screen; no on-chain transaction is sent (the send-only-between-KQB4/46BWX rule is
...                 unaffected). Tagged testnet-exec + ExcludeFromCI (needs the funded secret + a build
...                 carrying transaction_row_*). Run with `--include testnet-exec`.
...                 Validated on device (BrowserStack, KQB4 testnet) against a build carrying the
...                 transaction_row_* testID (pera-react-native test/transaction-row-testid).

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/send_receive.resource
Resource            ../Resources/keywords/transactions.resource

Suite Setup         Reach Funded Account Overview
Suite Teardown      Close App
Test Teardown       Return To Account Home From Tx

Force Tags          Transactions    testnet-exec


*** Test Cases ***
TX-D1 Transaction Detail Opens From History
    [Documentation]    PERA-4686 + funded: History tab -> tap the first transaction_row_* -> the
    ...                transaction_details_screen (exists in the signing module). Self-closes via Back.
    [Tags]    regression
    ...    testnet-exec
    ...    ExcludeFromCI
    ...    p0
    ...    severity:blocker
    ...    reliability:stable
    ...    needs-funded
    Open First Transaction Detail

TX-D2 Payment Transaction Detail Shows Fields
    [Documentation]    PERA-4686 + funded: open the first (payment) tx detail and assert the payment
    ...                fields render — amount / from / to / fee + View-in-Explorer (transaction_detail_*
    ...                testIDs). Read-only; verifies detail CONTENT, not just that the screen opens.
    [Tags]    regression
    ...    testnet-exec
    ...    ExcludeFromCI
    ...    p0
    ...    severity:blocker
    ...    reliability:stable
    ...    needs-funded
    Verify Payment Transaction Detail Fields

TX-D3 Funded History Shows Real Transaction Rows
    [Documentation]    PERA-4686 + funded: the funded account's History tab renders real
    ...                transaction_row_* rows (>=2) — the populated counterpart to TX-01's empty state.
    [Tags]    regression
    ...    testnet-exec
    ...    ExcludeFromCI
    ...    p0
    ...    severity:blocker
    ...    reliability:stable
    ...    needs-funded
    Verify Funded History Shows Real Rows

TX-D4 Notification And Inbox Rows Render
    [Documentation]    PERA-4686 Phase-2: notifications center on the funded account renders a
    ...                notification_row_<id> (Notifications tab) / asa_inbox_item (Inbox tab).
    ...                SKIP-guarded — notifications are server-driven, so a quiet account may have none.
    ...                Needs a build carrying the notification_row_/asa_inbox_item testIDs.
    [Tags]    regression
    ...    testnet-exec
    ...    ExcludeFromCI
    ...    p0
    ...    severity:blocker
    ...    reliability:stable
    ...    needs-funded
    Verify Funded Notification Rows
