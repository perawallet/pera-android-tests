*** Settings ***
Documentation     Swap (Tier 1 — no funds / no on-chain execution) — Android.
...               Covers the pre-execution surface: entry, form, quotes, config, providers, history.
Resource          ../Resources/keywords/common.resource
Resource          ../Resources/keywords/swap.resource
Suite Setup       Open Application For Tests
Suite Teardown    Close App
Test Teardown     Return To Clean Swap Form

*** Test Cases ***
S-A-01 Swap Screen Loads With Form
    [Tags]    Swap    smoke
    Swap Screen Loads With Form

S-B-01 Enter Pay Amount Produces A Quote
    [Tags]    Swap    Quote
    Enter Pay Amount Produces A Quote

S-B-07 Swap Button Appears With Valid Quote
    [Tags]    Swap    Quote
    Swap Button Appears With Valid Quote

S-B-03 Max Button Is Interactive
    [Tags]    Swap    Quote
    Max Button Is Interactive

S-B-04 Zero Amount Shows No Swap CTA
    [Tags]    Swap    Quote    Validation
    Zero Amount Shows No Swap CTA

S-B-05 Clearing Amount Clears Quote
    [Tags]    Swap    Quote
    Clearing Amount Clears Quote

S-D-02 Configuration Slippage Preset Applies
    [Tags]    Swap    Config
    Configuration Slippage Preset Applies

S-D-03 Custom Slippage Out Of Range Shows Error
    [Tags]    Swap    Config    Validation
    Configuration Custom Slippage Out Of Range Shows Error

S-D-04 Configuration Balance Preset Applies
    [Tags]    Swap    Config
    Configuration Balance Preset Applies

S-E-01 Provider Row Shown With Quote
    [Tags]    Swap    Provider
    Provider Row Shown With Quote

S-E-02 Open Provider Sheet And Apply Auto
    [Tags]    Swap    Provider
    Open Provider Sheet And Apply Auto

S-F-01 Confirmation Sheet Shows Quote Details
    [Tags]    Swap    Quote
    Confirmation Sheet Shows Quote Details

S-F-02 High Price Impact Warning For Large Amount
    [Tags]    Swap    Quote    Warning
    High Price Impact Warning For Large Amount

S-H-01 Recent Pairs Widget Renders
    [Tags]    Swap    History
    Recent Pairs Widget Renders

S-H-02 Swap History Opens From See All
    [Tags]    Swap    History
    Swap History Opens From See All

S-H-03 Top Pairs Render On Form
    [Tags]    Swap    History
    Top Pairs Render On Form
