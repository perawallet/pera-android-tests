*** Settings ***
Documentation       Swap (Tier 1 — no funds / no on-chain execution) — Android.
...                 Covers the pre-execution surface: entry, form, quotes, config, providers, history.

Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/swap.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App
Test Setup          Ensure Swap Anchor
Test Teardown       Return To Clean Swap Form


*** Test Cases ***
S-A-01 Swap Screen Loads With Form
    [Tags]    Swap    smoke    p0    severity:critical    reliability:stable    rc
    Swap Screen Loads With Form

S-A-03 Account Dropdown Opens Account List
    [Tags]    Swap    regression    p1    severity:major    reliability:stable
    Open Swap Account Dropdown
    [Teardown]    Reset Swap App By Relaunch

S-A-04 Selected Asset Balance Is Displayed
    [Tags]    Swap    regression    p1    severity:major    reliability:stable
    Verify Swap Balance Displayed

S-B-01 Enter Pay Amount Produces A Quote
    [Tags]    Swap    Quote    p1    severity:major    reliability:stable
    Enter Pay Amount Produces A Quote

S-B-07 Swap Button Appears With Valid Quote
    [Tags]    Swap    Quote    p2    severity:minor    reliability:stable
    Swap Button Appears With Valid Quote

S-B-02 Invalid Amount Shows No Swap CTA
    [Tags]    Swap    Quote    Validation    p2    severity:minor    reliability:stable
    Invalid Amount Shows No Swap CTA
    [Teardown]    Reset Swap App By Relaunch

S-B-03 Max Button Is Interactive
    [Tags]    Swap    Quote    p1    severity:major    reliability:stable
    Max Button Is Interactive

S-B-04 Zero Amount Shows No Swap CTA
    [Tags]    Swap    Quote    Validation    p2    severity:minor    reliability:stable
    Zero Amount Shows No Swap CTA

S-B-05 Clearing Amount Clears Quote
    [Tags]    Swap    Quote    p1    severity:major    reliability:stable
    Clearing Amount Clears Quote

S-C-01 Pay Asset Selector Opens Picker
    [Tags]    Swap    AssetSelection    p2    severity:minor    reliability:stable
    Open Pay Asset Selector

S-C-02 Receive Asset Selector Opens Picker
    [Tags]    Swap    AssetSelection    p2    severity:minor    reliability:stable
    Open Receive Asset Selector

S-C-03 Asset Search Filters The List
    [Tags]    Swap    AssetSelection    p2    severity:minor    reliability:stable
    Asset Search Filters The List

S-C-04 Select Receive Asset Updates Form
    [Tags]    Swap    AssetSelection    p1    severity:major    reliability:stable
    Select Receive Asset Updates Form
    [Teardown]    Reset Swap App By Relaunch

S-C-05 Select Pay Asset Updates Form
    [Tags]    Swap    AssetSelection    p1    severity:major    reliability:stable
    Select Pay Asset Updates Form
    [Teardown]    Reset Swap App By Relaunch

S-C-06 Flip Direction Swaps Pay And Receive
    [Tags]    Swap    AssetSelection    p1    severity:major    reliability:stable
    Flip Direction Swaps Pay And Receive
    [Teardown]    Reset Swap App By Relaunch

S-D-01 Configuration Shows Slippage Presets
    [Tags]    Swap    Config    p2    severity:minor    reliability:stable
    Configuration Shows Slippage Presets

S-D-02 Configuration Slippage Preset Applies
    [Tags]    Swap    Config    p1    severity:major    reliability:stable
    Configuration Slippage Preset Applies

S-D-05 Configuration Valid Custom Slippage Is Accepted
    [Tags]    Swap    Config    p1    severity:major    reliability:stable
    Configuration Valid Custom Slippage Is Accepted

S-D-03 Custom Slippage Out Of Range Shows Error
    [Tags]    Swap    Config    Validation    p2    severity:minor    reliability:stable
    Configuration Custom Slippage Out Of Range Shows Error

S-D-04 Configuration Balance Preset Applies
    [Tags]    Swap    Config    p1    severity:major    reliability:stable
    Configuration Balance Preset Applies

S-E-01 Provider Row Shown With Quote
    [Tags]    Swap    Provider    p1    severity:major    reliability:stable
    Provider Row Shown With Quote

S-E-02 Open Provider Sheet And Apply Auto
    [Tags]    Swap    Provider    p2    severity:minor    reliability:stable
    Open Provider Sheet And Apply Auto

S-F-01 Swap Button Opens Confirmation Sheet
    [Tags]    Swap    Quote    p2    severity:minor    reliability:stable
    Swap Button Opens Confirmation Sheet

S-F-02 High Price Impact Warning For Large Amount
    [Tags]    Swap    Quote    Warning    p1    severity:major    reliability:stable
    High Price Impact Warning For Large Amount

S-H-01 Recent Pairs Widget Renders
    [Tags]    Swap    History    p2    severity:minor    reliability:stable
    Recent Pairs Widget Renders

S-H-02 Swap History Opens From See All
    [Tags]    Swap    History    p2    severity:minor    reliability:stable
    Swap History Opens From See All

S-H-03 Top Pairs Render On Form
    [Tags]    Swap    History    p2    severity:minor    reliability:stable
    Top Pairs Render On Form

S-E-03 Provider Can Be Selected Manually
    [Tags]    Swap    provider    p1    severity:major    reliability:stable
    Select Provider Manually
    [Teardown]    Reset Swap App By Relaunch

S-T-01 Top Pair Populates Swap Form
    [Tags]    Swap    toppairs    p1    severity:major    reliability:stable
    Tap Top Pair Populates Form
    [Teardown]    Reset Swap App By Relaunch

S-A-02 Info Icon Opens Swap Support
    [Tags]    Swap    smoke    p0    severity:critical    reliability:stable    rc
    Open Swap Info Support
    [Teardown]    Reset Swap App By Relaunch

S-D-06 Use Local Currency Toggle Works
    [Tags]    Swap    settings    p1    severity:major    reliability:stable
    Toggle Use Local Currency
    [Teardown]    Reset Swap App By Relaunch

S-B-08 Invalid Amount Shows Quote Error
    [Tags]    Swap    Quote    p2    severity:minor    reliability:stable
    Invalid Amount Shows Quote Error
    [Teardown]    Reset Swap App By Relaunch

S-A-05 Choose An Asset Empty State
    [Tags]    Swap    regression    p1    severity:major    reliability:stable
    Verify Choose An Asset Empty State

S-A-06 Account List Sorted By Balance
    [Tags]    SwapV2    Swap    regression    p2    severity:minor    reliability:stable    ExcludeFromCI
    Verify Account List Sorted By Balance
    [Teardown]    Reset Swap App By Relaunch

S-A-07 Unfunded Asset Shows Swap Empty State
    [Tags]    SwapV2    Swap    regression    p1    severity:major    reliability:stable    ExcludeFromCI
    Verify Swap Empty State For Unfunded Asset

S-C-07 Pay Picker Excludes Unheld Asset
    [Tags]    SwapV2    Swap    AssetSelection    p1    severity:major    reliability:stable    ExcludeFromCI
    Pay Picker Excludes Unheld Asset
    [Teardown]    Reset Swap App By Relaunch

S-C-08 Asset Search Shows No Matching Assets Empty State
    [Tags]    SwapV2    Swap    AssetSelection    p2    severity:minor    reliability:stable    ExcludeFromCI
    Asset Search Shows No Matching Assets Empty State

S-D-07 Custom Balance Percentage Applies
    [Tags]    SwapV2    Swap    Config    p1    severity:major    reliability:stable    ExcludeFromCI
    Configuration Custom Balance Percentage Applies
    [Teardown]    Reset Swap App By Relaunch

S-E-04 Dismissing Provider Sheet Discards Selection
    [Tags]    SwapV2    Swap    Provider    p1    severity:major    reliability:stable    ExcludeFromCI
    Dismissing Provider Sheet Discards Selection
    [Teardown]    Reset Swap App By Relaunch

S-E-05 Selected Provider Persists Across Reopen
    [Tags]    SwapV2    Swap    Provider    p1    severity:major    reliability:stable    ExcludeFromCI
    Selected Provider Persists Across Reopen
    [Teardown]    Reset Swap App By Relaunch

S-H-04 Swap History Back Returns To Form
    [Tags]    SwapV2    Swap    History    p2    severity:minor    reliability:stable    ExcludeFromCI
    Swap History Back Returns To Form

S-T-02 Top Pair Row Shows Rank Label And Volume
    [Tags]    SwapV2    Swap    toppairs    p1    severity:major    reliability:stable    ExcludeFromCI
    Top Pair Row Shows Rank Label And Volume

# ─── Confirmation values — parked until a build carries the swap-confirm-* testIDs ───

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

S-H-05 Swap History Row Opens Summary
    [Tags]    Swap    History    p2    severity:minor    reliability:unverified    ExcludeFromCI
    Open Swap History Row Summary
