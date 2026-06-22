*** Settings ***
Library       AppiumLibrary
Resource      ../locators/swap.resource
Resource      ../keywords/common.resource

*** Keywords ***
Dismiss Swap Age Gate If Present
    [Documentation]    Swap is age-gated on fresh devices — tap "I am 18 or older" if shown.
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_AGE_GATE_CONFIRM}    timeout=8s
    Run Keyword If    ${present}    Click Element    ${SWAP_AGE_GATE_CONFIRM}
    Run Keyword If    ${present}    Sleep    1s

Dismiss Swap Introduction If Present
    [Documentation]    First-time Swap shows an introduction sheet — tap "Start Swapping".
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${SWAP_INTRO_START_BUTTON}    timeout=12s
    Run Keyword If    ${present}    Click Element    ${SWAP_INTRO_START_BUTTON}
    Run Keyword If    ${present}    Sleep    1s

Navigate To Swap
    [Documentation]    Home → Swap tab; clear age gate + first-time intro; land on the swap form.
    Wait Until Page Contains Element    ${SWAP_ACCOUNT_SELECTION_BUTTON}    timeout=30s
    Wait Until Page Contains Element    ${SWAP_TAB}    timeout=20s
    Click Element    ${SWAP_TAB}
    Dismiss Swap Age Gate If Present
    Dismiss Swap Introduction If Present
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=30s
    Capture Page Screenshot

# ─── S-A Entry ───────────────────────────────────────────────────────────────
Swap Screen Loads With Form
    [Documentation]    S-A-01: Swap tab opens the swap form (pay-amount input present). The Swap
    ...                CTA only renders once a valid amount/quote exists, so it's not asserted here.
    Navigate To Swap
    Page Should Contain Element    ${SWAP_PAY_INPUT}
    Capture Page Screenshot

# ─── S-B Form & amount ───────────────────────────────────────────────────────
Enter Pay Amount Produces A Quote
    [Documentation]    S-B-01: entering a pay amount fetches a quote and populates the receive
    ...                amount (read-only). Quote is read-only — no funds required.
    Navigate To Swap
    Input Text    ${SWAP_PAY_INPUT}    1
    Sleep    3s
    Wait Until Page Contains Element    ${SWAP_RECEIVE_AMOUNT}    timeout=30s
    Capture Page Screenshot

Swap Button Appears With Valid Quote
    [Documentation]    S-B-07: once a quote is present, the Swap CTA renders/enables.
    Navigate To Swap
    Input Text    ${SWAP_PAY_INPUT}    1
    Sleep    3s
    Wait Until Page Contains Element    ${SWAP_RECEIVE_AMOUNT}    timeout=30s
    Wait Until Page Contains Element    ${SWAP_BUTTON}    timeout=20s
    Capture Page Screenshot

# ─── S-D Configuration & slippage ────────────────────────────────────────────
Open Swap Configuration Sheet
    [Documentation]    Opens the configuration sheet from the form (gear/configure button).
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_CONFIGURE_BUTTON}    timeout=20s
    Click Element    ${SWAP_CONFIGURE_BUTTON}
    Wait Until Page Contains Element    ${SWAP_CONFIG_APPLY}    timeout=15s
    Capture Page Screenshot

Configuration Slippage Preset Applies
    [Documentation]    S-D-02: a slippage preset chip is selectable and Apply closes the sheet.
    Open Swap Configuration Sheet
    Wait Until Page Contains Element    accessibility_id=swap-config-slippage-chip-1    timeout=10s
    Click Element    accessibility_id=swap-config-slippage-chip-1
    Sleep    1s
    Click Element    ${SWAP_CONFIG_APPLY}
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Capture Page Screenshot

Configuration Balance Preset Applies
    [Documentation]    S-D-04: a balance-% preset chip is selectable; Apply closes the sheet.
    Open Swap Configuration Sheet
    Wait Until Page Contains Element    accessibility_id=swap-config-balance-chip-50    timeout=10s
    Click Element    accessibility_id=swap-config-balance-chip-50
    Sleep    1s
    Click Element    ${SWAP_CONFIG_APPLY}
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Capture Page Screenshot

Configuration Custom Slippage Out Of Range Shows Error
    [Documentation]    S-D-03: a custom slippage value out of range is rejected (Apply guarded or
    ...                error shown). Enters an invalid value and asserts Apply does not advance.
    Open Swap Configuration Sheet
    Click Element    ${SWAP_CONFIG_SLIPPAGE_CUSTOM}
    Wait Until Page Contains Element    ${SWAP_CONFIG_SLIPPAGE_INPUT}    timeout=10s
    Input Text    ${SWAP_CONFIG_SLIPPAGE_INPUT}    99
    Sleep    1s
    Element Should Be Disabled    ${SWAP_CONFIG_APPLY}
    Capture Page Screenshot

# ─── S-E Provider selection ──────────────────────────────────────────────────
Provider Row Shown With Quote
    [Documentation]    S-E-01: after a quote, the provider row (auto-selected best) is shown.
    Navigate To Swap
    Input Text    ${SWAP_PAY_INPUT}    1
    Sleep    3s
    Wait Until Page Contains Element    ${SWAP_PROVIDER_ROW}    timeout=30s
    Capture Page Screenshot

Open Provider Sheet And Apply Auto
    [Documentation]    S-E-02/E-03: open provider sheet, choose Auto, apply.
    Navigate To Swap
    Input Text    ${SWAP_PAY_INPUT}    1
    Sleep    3s
    Wait Until Page Contains Element    ${SWAP_PROVIDER_ROW}    timeout=30s
    Click Element    ${SWAP_PROVIDER_ROW}
    Wait Until Page Contains Element    ${SWAP_PROVIDER_OPTION_AUTO}    timeout=15s
    Click Element    ${SWAP_PROVIDER_OPTION_AUTO}
    Click Element    ${SWAP_PROVIDER_APPLY}
    Wait Until Page Contains Element    ${SWAP_PAY_INPUT}    timeout=20s
    Capture Page Screenshot

# ─── S-H History & pairs ─────────────────────────────────────────────────────
Top Pairs Render On Form
    [Documentation]    S-H-03: the trending/top-pairs section renders on the swap form.
    Navigate To Swap
    Wait Until Page Contains Element    ${SWAP_TOP_PAIRS}    timeout=30s
    Capture Page Screenshot
