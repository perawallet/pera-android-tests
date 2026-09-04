*** Settings ***
Documentation       Swap Tier-1 (asset selection and swap configuration) — Android.
...
...                 S-C asset pickers plus S-D configuration/slippage/balance.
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

S-D-06 Use Local Currency Toggle Works
    [Tags]    Swap    settings    p1    severity:major    reliability:stable
    Toggle Use Local Currency
    [Teardown]    Reset Swap App By Relaunch

S-C-07 Pay Picker Excludes Unheld Asset
    [Tags]    SwapV2    Swap    AssetSelection    p1    severity:major    reliability:stable
    Pay Picker Excludes Unheld Asset

S-C-08 Asset Search Shows No Matching Assets Empty State
    [Tags]    SwapV2    Swap    AssetSelection    p2    severity:minor    reliability:stable
    Asset Search Shows No Matching Assets Empty State

S-D-07 Custom Balance Percentage Applies
    [Tags]    SwapV2    Swap    Config    p1    severity:major    reliability:stable
    Configuration Custom Balance Percentage Applies
    [Teardown]    Reset Swap App By Relaunch

S-C-09 Receive Picker Lists A Verified Pool Asset
    [Tags]    SwapV2    Swap    AssetSelection    p1    severity:major    reliability:stable
    Receive Picker Lists A Verified Pool Asset
    [Teardown]    Reset Swap App By Relaunch

S-D-08 Local Currency Toggle Reverts
    [Tags]    SwapV2    Swap    settings    p1    severity:major    reliability:stable
    Local Currency Toggle Reverts
    [Teardown]    Reset Swap App By Relaunch
