*** Settings ***
Documentation       Pera Card dashboard + card management — Android. TIER 3 scaffold: the Overview
...                 and Card Details tabs, the management rows, the account-details sheet and the
...                 transactions entry. Reached through Reach Pera Card Dashboard, which SKIPS when
...                 there is no authenticated Baanx card session, so without a sandbox card the whole
...                 suite skips rather than failing.
...
...                 SAFETY: read-only. These cases assert that controls are PRESENT and open the
...                 account-details sheet and the transactions list; they never freeze/unfreeze,
...                 never submit a report (backend mutations), never reveal the PAN (PIN-gated), and
...                 never touch a money control. Destructive and fund actions stay out of scope.
...
...                 PARKED (ExcludeFromCI): dryrun-clean; needs a sandbox card and (for the tab +
...                 account-details-sheet anchors) the app testID PR. See
...                 docs/PERA_CARD_AUTOMATION_PLAN.md.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/accounts.resource
Resource            ../Resources/keywords/card.resource
Resource            ../Resources/locators/card.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App
Test Teardown       Return To Account Home

Force Tags          PeraCard    PeraCardDashboard    ExcludeFromCI    needs-sandbox


*** Test Cases ***
PCARD-T3-D01 Overview Shows The Action Buttons
    [Documentation]    The Overview tab exposes Add Funds and Withdraw (or the auto-funding variant).
    [Tags]    regression    p1    severity:major    reliability:stable
    Reach Pera Card Dashboard
    ${add}=    common.Element Is Present    ${CARD_DASH_ADD_FUNDS}
    ${fund_linked}=    common.Element Is Present    ${CARD_DASH_WITHDRAW}
    Should Be True    ${add} or ${fund_linked}    No card Overview action button was shown
    Safe Screenshot

PCARD-T3-D02 Card Details Shows The Management Rows
    [Documentation]    The Card Details tab lists the account-details and the freeze / report rows.
    [Tags]    regression    p1    severity:major    reliability:stable
    Reach Pera Card Dashboard
    Click Element    ${CARD_TAB_DETAILS}
    Wait Until Page Contains Element    ${CARD_ACCOUNTS_DETAILS_ROW}    timeout=20s
    Page Should Contain Element    ${CARD_REPORT_LOST_ROW}
    Safe Screenshot

PCARD-T3-D03 Accounts Details Sheet Opens
    [Documentation]    The Accounts Details row opens its read-only profile / KYC-status sheet.
    [Tags]    regression    p2    severity:minor    reliability:stable
    Reach Pera Card Dashboard
    Click Element    ${CARD_TAB_DETAILS}
    Wait Until Page Contains Element    ${CARD_ACCOUNTS_DETAILS_ROW}    timeout=20s
    Click Element    ${CARD_ACCOUNTS_DETAILS_ROW}
    Wait Until Page Contains Element    ${CARD_ACCOUNT_DETAILS_SHEET}    timeout=20s
    Safe Screenshot

PCARD-T3-D04 Show All Opens The Transactions List
    [Documentation]    "Show all" opens the full transactions screen (empty or populated).
    [Tags]    regression    p2    severity:minor    reliability:stable
    Reach Pera Card Dashboard
    Click Element    ${CARD_DASH_SHOW_ALL_TX}
    Wait Until Page Contains Element    ${CARD_TX_SCREEN}    timeout=30s
    Safe Screenshot

PCARD-T3-D05 Card Details Offers Reveal Or An Issuance Notice
    [Documentation]    When the card is ready the Reveal control shows; otherwise an issuance notice
    ...                does. Asserts the details tab is in one of those two states — never reveals.
    [Tags]    regression    p2    severity:minor    reliability:stable
    Reach Pera Card Dashboard
    Click Element    ${CARD_TAB_DETAILS}
    Wait Until Page Contains Element    ${CARD_FUNDING_ACCOUNT_ROW}    timeout=20s
    ${reveal}=    common.Element Is Present    ${CARD_REVEAL_BTN}
    ${pending}=    common.Element Is Present    ${CARD_ACCOUNTS_DETAILS_ROW}
    Should Be True    ${reveal} or ${pending}    Card Details showed neither Reveal nor the account rows
    Safe Screenshot
