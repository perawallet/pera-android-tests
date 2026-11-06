*** Settings ***
Documentation       Swap Tier-1 (provider selection, history and top pairs) — Android.
...
...                 S-E provider plus S-H history and S-T top pairs.
...
...                 Split out of a single SwapTest suite: a BrowserStack session ends
...                 around the 60-minute mark, which one combined Tier-1 run now exceeds.
...                 Each slice here finishes well inside that, so a run reports real
...                 results instead of a session death partway through.

Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/swap.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App
Test Setup          Ensure Swap Anchor
Test Teardown       Return To Clean Swap Form


*** Test Cases ***
S-E-01 Provider Row Shown With Quote
    [Tags]    Swap    Provider    p1    severity:major    reliability:stable
    Provider Row Shown With Quote

S-E-02 Open Provider Sheet And Apply Auto
    [Tags]    Swap    Provider    p2    severity:minor    reliability:stable
    Open Provider Sheet And Apply Auto

S-H-03 Swap History Pair Strip Is Absent Without Swap History
    [Tags]    Swap    History    p2    severity:minor    reliability:stable
    Swap History Pair Strip Is Absent Without Swap History

S-E-03 Provider Can Be Selected Manually
    [Tags]    Swap    provider    p1    severity:major    reliability:stable
    Select Provider Manually
    [Teardown]    Reset Swap App By Relaunch

S-T-01 Swap History Pair Populates Swap Form
    [Tags]    Swap    p1    severity:major    reliability:unverified    ExcludeFromCI    needs-swap-history
    Tap Swap History Pair Populates Form
    [Teardown]    Reset Swap App By Relaunch

S-E-04 Dismissing Provider Sheet Discards Selection
    [Tags]    SwapV2    Swap    Provider    p1    severity:major    reliability:stable
    Dismissing Provider Sheet Discards Selection

S-E-05 Selected Provider Persists Across Reopen
    [Tags]    SwapV2    Swap    Provider    p1    severity:major    reliability:stable
    Selected Provider Persists Across Reopen
    [Teardown]    Reset Swap App By Relaunch

S-T-02 Swap History Pair Chip Shows Its Pair Label
    [Tags]    SwapV2    Swap    p1    severity:major    reliability:unverified    ExcludeFromCI    needs-swap-history
    Swap History Pair Chip Shows Its Pair Label

S-E-06 Provider Sheet Lists A Price Per Provider
    [Tags]    SwapV2    Swap    Provider    p1    severity:major    reliability:stable
    Provider Sheet Lists A Price Per Provider
    [Teardown]    Reset Swap App By Relaunch
