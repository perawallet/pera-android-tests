*** Settings ***
Documentation       Onramp / Buy (the "Fund" tab) — Android. Mirrors iOS. The Fund tab opens the
...                 withAgeGate-wrapped onramp screen: a one-time intro, then (on Mainnet, the default)
...                 the buy form with a region chip and Fund/History header tabs.
...
...                 Fund-free surface only: opening the Buy screen, switching the Fund/History header
...                 tabs, and the region chip. Completing a purchase is KYC- + payment-gated (real
...                 fiat->crypto) and intentionally out of this stable suite. Testnet placeholder is a
...                 separate node-switch case (see OnboardingTest for the node-switch pattern).

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/onramp.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App
Test Teardown       Return To Home From Fund

Force Tags          Onramp


*** Test Cases ***
ONR-01 Fund Tab Opens The Buy Screen
    [Tags]    smoke    p0    severity:critical    reliability:stable    rc
    Verify Onramp Buy Screen Loads

ONR-02 Buy Screen Switches Fund And History Tabs
    [Tags]    regression    p1    severity:major    reliability:stable
    Verify Onramp Buy Screen Loads
    Verify Onramp Header Tabs Switch

ONR-03 Buy Screen Shows Region Chip
    [Tags]    regression    p1    severity:major    reliability:stable
    Verify Onramp Buy Screen Loads
    Verify Onramp Region Chip Shown
