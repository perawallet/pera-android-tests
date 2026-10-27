*** Settings ***
Documentation       Pera Card money flows — Android. TIER 3 scaffold: Add Funds, Confirm Swap,
...                 Withdraw, Withdraw-Status and Wallet Balance. Every case reaches the dashboard
...                 through Reach Pera Card Dashboard, which SKIPS when there is no authenticated
...                 Baanx card session — so without a sandbox card the whole suite skips rather than
...                 failing.
...
...                 SAFETY (hard rule): these cases assert disabled / empty states and displayed
...                 values ONLY. They NEVER tap a deposit, withdraw, swap-confirm or claim control —
...                 each of those moves real funds to or from the card escrow / owner account, which
...                 is NOT a KQB4<->46BWX send. The confirm boundary is where every case stops.
...
...                 PARKED (ExcludeFromCI): authored and dryrun-clean, but it needs BOTH a Baanx
...                 sandbox card AND the money-value testIDs from the app testID PR before it runs
...                 for real. See docs/PERA_CARD_AUTOMATION_PLAN.md.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/accounts.resource
Resource            ../Resources/keywords/card.resource
Resource            ../Resources/locators/card.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App
Test Teardown       Return To Account Home

Force Tags          PeraCard    PeraCardMoney    ExcludeFromCI    needs-sandbox


*** Test Cases ***
PCARD-T3-M01 Add Funds Opens From Dashboard
    [Documentation]    The dashboard Add Funds button opens the Add Funds screen.
    [Tags]    regression    p1    severity:major    reliability:stable
    Reach Pera Card Dashboard
    Click Element    ${CARD_DASH_ADD_FUNDS}
    Wait Until Page Contains Element    ${CARD_ADD_FUNDS_SCREEN}    timeout=30s
    Safe Screenshot

PCARD-T3-M02 Add Funds Deposit Is Disabled At Zero Amount
    [Documentation]    With no amount entered, Deposit is disabled — proven without moving funds.
    [Tags]    regression    p1    severity:major    reliability:stable
    Reach Pera Card Dashboard
    Click Element    ${CARD_DASH_ADD_FUNDS}
    Wait Until Page Contains Element    ${CARD_ADD_FUNDS_SCREEN}    timeout=30s
    Element Should Be Interactable    ${CARD_ADD_FUNDS_DEPOSIT_BTN}    false
    Safe Screenshot

PCARD-T3-M03 Add Funds Asset Selector Opens
    [Documentation]    The asset chip opens the swappable-asset picker. Selecting only sets state;
    ...                no funds move.
    [Tags]    regression    p2    severity:minor    reliability:stable
    Reach Pera Card Dashboard
    Click Element    ${CARD_DASH_ADD_FUNDS}
    Wait Until Page Contains Element    ${CARD_ADD_FUNDS_ASSET_SEL}    timeout=30s
    Click Element    ${CARD_ADD_FUNDS_ASSET_SEL}
    Sleep    1s
    Safe Screenshot

PCARD-T3-M04 Withdraw Button Opens Withdraw Or Status
    [Documentation]    The dashboard Withdraw button opens the withdraw form (no pending request)
    ...                or the status screen (a request already exists). Asserts whichever is shown.
    [Tags]    regression    p1    severity:major    reliability:stable
    Reach Pera Card Dashboard
    Click Element    ${CARD_DASH_WITHDRAW}
    ${form}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${CARD_WD_BUTTON}    timeout=20s
    ${status}=    Run Keyword And Return Status
    ...    common.Element Is Present    ${CARD_WD_STATUS_SCREEN}
    Should Be True    ${form} or ${status}    Neither the withdraw form nor the status screen appeared
    Safe Screenshot

PCARD-T3-M05 Withdraw Is Disabled At Zero Amount
    [Documentation]    With no amount, Withdraw is disabled — proven without moving funds. Skips
    ...                cleanly when the account is already on the status screen (a pending request).
    [Tags]    regression    p2    severity:minor    reliability:stable
    Reach Pera Card Dashboard
    Click Element    ${CARD_DASH_WITHDRAW}
    ${form}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${CARD_WD_BUTTON}    timeout=20s
    IF    not ${form}
        Skip
        ...    A withdrawal is already pending — the withdraw form is not shown, so the zero-amount disabled state is not reachable this run.
    END
    Element Should Be Interactable    ${CARD_WD_BUTTON}    false
    Safe Screenshot

PCARD-T3-M06 Rewards Wallet Opens From Dashboard
    [Documentation]    The Rewards credit row opens its wallet balance screen (claim stays disabled
    ...                on a zero balance; never claimed here).
    [Tags]    regression    p2    severity:minor    reliability:stable
    Reach Pera Card Dashboard
    Click Element    ${CARD_DASH_REWARDS_ROW}
    Wait Until Page Contains Element    ${CARD_WALLET_CLAIM_CTA}    timeout=30s
    Safe Screenshot
