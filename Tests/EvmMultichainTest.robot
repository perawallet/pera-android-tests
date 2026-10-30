*** Settings ***
Documentation       EVM / multichain — Android. Fund-free slice of the new multichain surface: the
...                 account-options Networks section, adding Ethereum (client-side key derivation —
...                 no funds, no backend), the per-network copy/QR actions, the asset network filter,
...                 and the account-type info sheet. Mirrors the app's own integration specs
...                 (account-options-networks / account-assets-multichain).
...
...                 One fresh HD wallet (Suite Setup) covers everything. Cases are HERMETIC on a
...                 device that is not wiped between runs: adding Ethereum is one-way, so they assert
...                 the end state (Ethereum present) rather than "addable", and the add helper is a
...                 no-op once the account is already on Ethereum.
...
...                 PARKED (ExcludeFromCI, reliability:unverified): dry-run clean but NOT yet
...                 device-verified — needs a green device run on a clean multichain staging build
...                 (requires config chains.enabled to include 'ethereum', which is the default).

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/accounts.resource
Resource            ../Resources/keywords/assets.resource
Resource            ../Resources/keywords/evm.resource
Resource            ../Resources/locators/evm.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close app
Test Teardown       Run Keyword And Ignore Error    Close Account Options Panel

Force Tags          Evm    Multichain    ExcludeFromCI    wip


*** Test Cases ***
EVM-00 Multichain Network Filter Renders On Home
    [Documentation]    DEVICE-VERIFIED (2026-10-30, Samsung S24, staging build off main 31d045056):
    ...                on a multichain build the Home assets list shows the network filter with
    ...                All / Algorand / Ethereum chips for a fresh wallet — driven by build config
    ...                (chains.enabled includes ethereum), with NO account-options interaction. This
    ...                is the one EVM surface reachable without tapping the account screen, which the
    ...                # 2175 redesign currently makes non-interactive to synthetic input (see the
    ...                suite note / EVM memory). Presence-only: no taps, so it is immune to that
    ...                blocker and runs green today.
    [Tags]    smoke    evm    p1    severity:major    reliability:verified
    Wait Until Page Contains Element    ${EVM_ASSET_FILTER}    timeout=30s
    Page Should Contain Element    ${EVM_ASSET_FILTER_ALL}
    Page Should Contain Element    ${EVM_ASSET_FILTER_ALGO}
    Page Should Contain Element    ${EVM_ASSET_FILTER_ETH}

EVM-01 Networks Section Lists Algorand And Ethereum
    [Documentation]    The account-options sheet has a "Networks" section listing the account on
    ...                Algorand (copy/QR) and offering Ethereum as a network (add or, once added,
    ...                copy/QR).
    [Tags]    regression    evm    p1    severity:major    reliability:unverified
    accounts.Open Account Options Panel
    Wait Until Page Contains Element    ${EVM_NETWORKS_TITLE}    timeout=30s
    Page Should Contain Element    ${EVM_NET_ALGO_COPY}
    Page Should Contain Element    ${EVM_NET_ETH_ROW}

EVM-02 Add Ethereum Enables Copy And QR
    [Documentation]    Adding Ethereum derives the address client-side and flips the row from the
    ...                Add button to copy + QR, with the Add button gone.
    [Tags]    smoke    evm    p1    severity:major    reliability:unverified
    Ensure Ethereum Network Added
    Page Should Contain Element    ${EVM_NET_ETH_COPY}
    Page Should Contain Element    ${EVM_NET_ETH_QR}
    Page Should Not Contain Element    ${EVM_NET_ETH_ADD}

EVM-03 Both Networks Offer Copy And QR
    [Documentation]    With Ethereum added, both the Algorand and Ethereum rows expose copy + QR.
    [Tags]    regression    evm    p2    severity:minor    reliability:unverified
    Ensure Ethereum Network Added
    Page Should Contain Element    ${EVM_NET_ALGO_COPY}
    Page Should Contain Element    ${EVM_NET_ALGO_QR}
    Page Should Contain Element    ${EVM_NET_ETH_COPY}
    Page Should Contain Element    ${EVM_NET_ETH_QR}

EVM-04 Asset Network Filter Shows Chain Chips
    [Documentation]    Once the account is on two chains, the home assets list shows the network
    ...                filter with All / Algorand / Ethereum chips.
    [Tags]    regression    evm    p1    severity:major    reliability:unverified
    Ensure Ethereum Network Added
    Close Account Options Panel
    Wait Until Page Contains Element    ${EVM_ASSET_FILTER}    timeout=30s
    Page Should Contain Element    ${EVM_ASSET_FILTER_ALL}
    Page Should Contain Element    ${EVM_ASSET_FILTER_ALGO}
    Page Should Contain Element    ${EVM_ASSET_FILTER_ETH}

EVM-05 Algorand Row Expands To Min Balance And Rekey
    [Documentation]    Expanding the Algorand network row reveals the minimum balance and the rekey
    ...                actions (Algorand-only features).
    [Tags]    regression    evm    p2    severity:minor    reliability:unverified
    accounts.Open Account Options Panel
    Wait Until Page Contains Element    ${EVM_NET_ALGO_EXPAND}    timeout=30s
    Tap Element Onscreen    ${EVM_NET_ALGO_EXPAND}
    Wait Until Page Contains Element    ${EVM_ALGO_MIN_BALANCE}    timeout=15s
    Page Should Contain Element    ${EVM_OPT_REKEY}

EVM-06 Account Type Info Sheet Opens
    [Documentation]    The account-type info button opens the info sheet, which offers a Learn More
    ...                row (external webview — not followed here).
    [Tags]    regression    evm    p2    severity:minor    reliability:unverified
    accounts.Open Account Options Panel
    Wait Until Page Contains Element    ${EVM_TYPE_INFO_BUTTON}    timeout=30s
    Tap Element Onscreen    ${EVM_TYPE_INFO_BUTTON}
    Wait Until Page Contains Element    ${EVM_TYPE_INFO_LEARN_MORE}    timeout=15s

EVM-09 Add Asset Shows Network Chips
    [Documentation]    On a multichain build the Add Asset search shows network chips (Algorand /
    ...                Ethereum) — driven by build config (which chains can search assets), not by
    ...                funds or the account's own chains.
    [Tags]    regression    evm    p2    severity:minor    reliability:unverified
    Open Add Asset Search
    Page Should Contain Element    ${EVM_ADD_ASSET_FILTER_ALGO}
    Page Should Contain Element    ${EVM_ADD_ASSET_FILTER_ETH}
    Robust Back

EVM-10 Wallet Structure Shows Chain Icons After Adding Ethereum
    [Documentation]    With the account on two chains, "See wallet structure" reveals the structure
    ...                tree — member rows with a chain-icon stack that includes the Ethereum icon.
    ...                (#2121 multichain display. The toggle has no testID, so it is tapped by label.)
    [Tags]    regression    evm    p2    severity:minor    reliability:unverified
    Ensure Ethereum Network Added
    Wait Until Page Contains Element    ${EVM_SEE_WALLET_STRUCTURE}    timeout=15s
    Tap Element Onscreen    ${EVM_SEE_WALLET_STRUCTURE}
    Wait Until Page Contains Element    ${EVM_STRUCTURE_ROW_ANY}    timeout=15s
    Page Should Contain Element    ${EVM_CHAIN_ICON_ETH}
