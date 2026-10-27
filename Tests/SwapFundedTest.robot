*** Settings ***
Documentation       Swap — funded account, NO on-chain execution (Android).
...
...                 These cases cannot pass on an unfunded wallet: the confirmation sheet only opens
...                 for an account that can actually afford the swap, and swap history only exists
...                 after a real swap has been made. Kept out of SwapTest.robot so the always-run
...                 suite contains no case that is structurally incapable of asserting anything.
...
...                 Read-only: nothing here slides to confirm, so no run spends funds. The actual
...                 on-chain journey lives in SwapExecutionTest.robot (`mainnet-exec`).
...
...                 Run: `browserstack-sdk robot --include funded Tests/SwapFundedTest.robot`

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/swap.resource
Resource            ../Resources/keywords/swap_execution.resource

Suite Setup         Reach Funded Mainnet Account For Swap
Suite Teardown      Close App
Test Setup          Ensure Swap Anchor
Test Teardown       Return To Clean Swap Form

Force Tags          Swap    Tier2    funded    ExcludeFromCI    needs-funded


*** Test Cases ***
S-F-01 Swap Button Opens Confirmation Sheet
    [Tags]    Swap    Quote    p2    severity:minor    reliability:stable
    Swap Button Opens Confirmation Sheet

S-F-02 High Price Impact Warning For Large Amount
    [Tags]    Swap    Quote    Warning    p1    severity:major    reliability:stable
    High Price Impact Warning For Large Amount

S-F-03 Confirmation Shows Rate Provider And Slippage
    [Tags]    Swap    Confirm    p1    severity:major    reliability:unverified    ExcludeFromCI
    Confirmation Shows Rate Provider And Slippage

S-F-04 Confirmation Shows Price Impact And Minimum Received
    [Tags]    Swap    Confirm    p1    severity:major    reliability:unverified    ExcludeFromCI
    Confirmation Shows Price Impact And Minimum Received

S-F-05 Confirmation Shows Pera Fee
    [Tags]    Swap    Confirm    p1    severity:major    reliability:unverified    ExcludeFromCI
    Confirmation Shows Pera Fee

S-F-06 Confirmation Minimum Received Respects Slippage
    [Tags]    Swap    Confirm    p0    severity:critical    reliability:unverified    ExcludeFromCI
    Confirmation Minimum Received Respects Slippage

S-H-01 Recent Pairs Widget Renders
    [Tags]    Swap    History    p2    severity:minor    reliability:stable
    Recent Pairs Widget Renders

S-H-02 Swap History Opens From See All
    [Tags]    Swap    History    p2    severity:minor    reliability:stable
    Swap History Opens From See All

S-H-04 Swap History Back Returns To Form
    [Tags]    SwapV2    Swap    History    p2    severity:minor    reliability:stable    ExcludeFromCI
    Swap History Back Returns To Form

S-H-05 Swap History Row Opens Summary
    [Tags]    Swap    History    p2    severity:minor    reliability:unverified    ExcludeFromCI
    Open Swap History Row Summary
