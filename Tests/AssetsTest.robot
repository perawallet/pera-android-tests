*** Settings ***
Documentation     Assets — Android. Fund-independent asset surface: add-asset global search, the
...               opt-in CONFIRMATION sheet (asserted but NEVER slid — a real opt-in needs ~0.1 ALGO
...               MBR), and the ALGO asset-detail screen. One freshly created (ALGO-only) wallet
...               covers everything here.
...
...               NOTE: the account-list header "Manage" button (sort/filter/remove) is icon-only with
...               no testID, and opt-in/opt-out execution needs funds — those are staged under a
...               needs-assets-testids app PR (see AssetsTest.robot excluded cases / memory).
Library           AppiumLibrary
Resource          ../Resources/keywords/common.resource
Resource          ../Resources/keywords/assets.resource
Suite Setup       Open Application For Tests
Suite Teardown    Close App
Test Teardown     Return To Account Home From Assets
Force Tags        Assets

*** Test Cases ***
AST-01 Add Asset Search Finds USDC
    [Tags]    smoke
    Add Asset Search Finds USDC

AST-02 Opt In Confirmation Sheet Shows Then Cancel
    [Tags]    regression
    Opt In Confirmation Sheet Shows

AST-03 Asset Detail Opens For ALGO
    [Tags]    regression    needs-funded-account    ExcludeFromCI
    [Documentation]    FUND-DEPENDENT: on a 0-balance wallet the account overview shows the deposit
    ...                empty-state ("To get started, deposit ALGO"), NOT a tappable ALGO asset row, so
    ...                there is nothing to open. Runs only against a funded account (e.g. KQB4 on
    ...                Android). Excluded from the default/CI run.
    Open ALGO Asset Detail
