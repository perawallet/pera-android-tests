*** Settings ***
Documentation       Multichain swap (PERA-5921..5924) — Android.
...
...                 Swap moved onto the multi-chain router: the asset pickers gained a chain filter,
...                 the confirmation gained a route and a per-provider fee breakdown, and a swap can
...                 now settle into the user's own account on another chain.
...
...                 Only the first two cases can run on a single-network build. toChainFilterOptions
...                 returns [] below two chains, so the filter is absent by design there, and that
...                 absence is what SW-CF-01/02 assert. The rest need a multichain build (PERA-6321)
...                 or a funded account for a priced quote, and are parked on those rather than
...                 written as probes that Skip and report green.
...
...                 Every case here is parked. SW-CF-01/02 need nothing but a current build and a
...                 single device run to un-park; they are held back only because no build carrying
...                 the chain filter has been available to validate them on, and an unvalidated case
...                 in CI is a coin toss on the gate rather than coverage.

Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/swap.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App
Test Setup          Ensure Swap Anchor
Test Teardown       Return To Clean Swap Form

Force Tags          Swap    Multichain


*** Test Cases ***
SW-CF-01 Pay Asset Picker Offers No Chain Filter On A Single Network
    [Tags]    AssetSelection    p2    severity:minor    reliability:unverified    ExcludeFromCI    needs-device-verify
    Pay Asset Picker Offers No Chain Filter On A Single Network

SW-CF-02 Receive Asset Picker Offers No Chain Filter On A Single Network
    [Tags]    AssetSelection    p2    severity:minor    reliability:unverified    ExcludeFromCI    needs-device-verify
    Receive Asset Picker Offers No Chain Filter On A Single Network

SW-CF-03 Pay Asset Picker Chain Filter Lists All And Each Network
    [Tags]    AssetSelection    p1    severity:major    reliability:unverified    ExcludeFromCI    needs-evm-ci-build
    Pay Asset Picker Chain Filter Lists All And Each Network

SW-CF-04 Receive Asset Picker Chain Filter Lists All And Each Network
    [Tags]    AssetSelection    p1    severity:major    reliability:unverified    ExcludeFromCI    needs-evm-ci-build
    Receive Asset Picker Chain Filter Lists All And Each Network

SW-CF-05 Confirmation Shows Route And Both Fee Lines
    [Tags]    Confirmation    p1    severity:major    reliability:unverified    ExcludeFromCI    needs-funded-swap
    Confirmation Shows Route And Both Fee Lines

SW-CF-06 Cross Chain Confirmation Names The Receiving Account
    [Tags]    Confirmation    p1    severity:major    reliability:unverified    ExcludeFromCI    needs-funded-swap
    Cross Chain Confirmation Names The Receiving Account

SW-CF-07 Ethereum Swap Confirmation Warns About The Spend Approval
    [Tags]    Confirmation    p1    severity:major    reliability:unverified    ExcludeFromCI    needs-funded-swap
    Ethereum Swap Confirmation Warns About The Spend Approval
