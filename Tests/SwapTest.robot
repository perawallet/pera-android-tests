*** Settings ***
Documentation       Swap (Tier 1 — no funds / no on-chain execution) — Android.
...                 Covers the pre-execution surface: entry, form, quotes, config, providers, history.

Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/swap.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App
Test Teardown       Return To Clean Swap Form


*** Test Cases ***
S-A-01 Swap Screen Loads With Form
    [Tags]    Swap    smoke
    Swap Screen Loads With Form

S-A-03 Account Dropdown Opens Account List
    [Tags]    Swap    regression
    Open Swap Account Dropdown
    [Teardown]    Reset Swap App By Relaunch

S-A-04 Selected Asset Balance Is Displayed
    [Tags]    Swap    regression
    Verify Swap Balance Displayed

S-B-01 Enter Pay Amount Produces A Quote
    [Tags]    Swap    Quote
    Enter Pay Amount Produces A Quote

S-B-07 Swap Button Appears With Valid Quote
    [Tags]    Swap    Quote
    Swap Button Appears With Valid Quote

S-B-02 Invalid Amount Shows No Swap CTA
    [Tags]    Swap    Quote    Validation
    Invalid Amount Shows No Swap CTA
    [Teardown]    Reset Swap App By Relaunch

S-B-03 Max Button Is Interactive
    [Tags]    Swap    Quote
    Max Button Is Interactive

S-B-04 Zero Amount Shows No Swap CTA
    [Tags]    Swap    Quote    Validation
    Zero Amount Shows No Swap CTA

S-B-05 Clearing Amount Clears Quote
    [Tags]    Swap    Quote
    Clearing Amount Clears Quote

S-C-01 Pay Asset Selector Opens Picker
    [Tags]    Swap    AssetSelection
    Open Pay Asset Selector

S-C-02 Receive Asset Selector Opens Picker
    [Tags]    Swap    AssetSelection
    Open Receive Asset Selector

S-C-03 Asset Search Filters The List
    [Tags]    Swap    AssetSelection
    Asset Search Filters The List

S-C-04 Select Receive Asset Updates Form
    [Tags]    Swap    AssetSelection
    Select Receive Asset Updates Form
    [Teardown]    Reset Swap App By Relaunch

S-C-05 Select Pay Asset Updates Form
    [Tags]    Swap    AssetSelection
    Select Pay Asset Updates Form
    [Teardown]    Reset Swap App By Relaunch

S-C-06 Flip Direction Swaps Pay And Receive
    [Tags]    Swap    AssetSelection
    Flip Direction Swaps Pay And Receive
    [Teardown]    Reset Swap App By Relaunch

S-D-01 Configuration Shows Slippage Presets
    [Tags]    Swap    Config
    Configuration Shows Slippage Presets

S-D-02 Configuration Slippage Preset Applies
    [Tags]    Swap    Config
    Configuration Slippage Preset Applies

S-D-05 Configuration Valid Custom Slippage Is Accepted
    [Tags]    Swap    Config
    Configuration Valid Custom Slippage Is Accepted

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

S-F-01 Swap Button Opens Confirmation Sheet
    [Tags]    Swap    Quote
    Swap Button Opens Confirmation Sheet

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

S-E-03 Provider Can Be Selected Manually
    [Tags]    Swap    provider
    Select Provider Manually
    [Teardown]    Reset Swap App By Relaunch

S-T-01 Top Pair Populates Swap Form
    [Tags]    Swap    toppairs
    Tap Top Pair Populates Form
    [Teardown]    Reset Swap App By Relaunch

S-A-02 Info Icon Opens Swap Support
    [Tags]    Swap    smoke
    Open Swap Info Support
    [Teardown]    Reset Swap App By Relaunch

S-D-06 Use Local Currency Toggle Works
    [Tags]    Swap    settings
    Toggle Use Local Currency
    [Teardown]    Reset Swap App By Relaunch

S-B-08 Invalid Amount Shows Quote Error
    [Tags]    Swap    Quote
    Invalid Amount Shows Quote Error
    [Teardown]    Reset Swap App By Relaunch

S-A-05 Choose An Asset Empty State
    [Tags]    Swap    regression
    Verify Choose An Asset Empty State
