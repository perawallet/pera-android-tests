*** Settings ***
Documentation       EVM dApp transaction review — Android (Phase 3). The EVM review sheet appears
...                 when a connected dApp sends an EVM transaction over WalletConnect, so it needs
...                 the wc-harness AND a funded EVM account. Every case calls 'Reach EVM Transaction
...                 Review', which SKIPS (not fails) until that environment exists — the suite is
...                 honest about its precondition while capturing the review surface (#2105/#2125)
...                 so it is ready to run the moment the harness + a funded EVM account are available.
...
...                 PARKED (ExcludeFromCI + needs-harness + needs-funded). Never confirm/sign here —
...                 that would broadcast a real EVM transaction.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/evm.resource
Resource            ../Resources/locators/evm.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close app

Force Tags          Evm    Dapp    ExcludeFromCI    needs-harness    needs-funded


*** Test Cases ***
EVM-R1 Transfer Review Shows Amount From To And Fee
    [Documentation]    An EVM transfer sent by a dApp opens a review sheet with the amount, the from
    ...                and to addresses, and the max fee.
    [Tags]    regression    evm    dapp    p1    severity:critical    reliability:unverified
    Reach EVM Transaction Review
    Page Should Contain Element    ${EVM_REVIEW_AMOUNT}
    Page Should Contain Element    ${EVM_REVIEW_FROM}
    Page Should Contain Element    ${EVM_REVIEW_TO}
    Page Should Contain Element    ${EVM_REVIEW_MAX_FEE}

EVM-R2 Token Approval Review Warns On Unlimited Allowance
    [Documentation]    # 2125: an unlimited or collection-wide approval shows the spender and a
    ...                warning so the user can see what they are granting.
    [Tags]    regression    evm    dapp    p1    severity:critical    reliability:unverified
    Reach EVM Transaction Review
    Page Should Contain Element    ${EVM_APPROVAL_SPENDER}
    Page Should Contain Element    ${EVM_CONTRACT_CALL_WARNING}

EVM-R3 Review Opens Full Transaction Details
    [Documentation]    The review sheet can expand to the full transaction details (preview rows).
    [Tags]    regression    evm    dapp    p2    severity:major    reliability:unverified
    Reach EVM Transaction Review
    Click Element    ${EVM_REVIEW_VIEW_DETAILS}
    Page Should Contain Element    ${EVM_REVIEW_PREVIEW_ROW}
