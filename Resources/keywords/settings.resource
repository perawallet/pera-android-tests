*** Settings ***
Library     AppiumLibrary
Resource    ../locators/settings.resource
Resource    ../keywords/common.resource


*** Keywords ***
Ensure On Settings Anchor
    [Documentation]    Guarantees a test starts on the Settings list, scrolled to the top.
    ...
    ...                The suite documents that "each test starts from and returns to the Settings
    ...                anchor", but enforced it only by asking every test to clean up after itself.
    ...                One test that leaves the list scrolled — or a bottom sheet half-dismissed —
    ...                then cascades into every test after it: four consecutive cases failed on
    ...                items that were verifiably present in the tree, and all four pass when run
    ...                in isolation. Restoring the anchor here makes the order-dependence
    ...                impossible instead of merely unlikely, and costs one page check when the
    ...                previous test did leave things tidy.
    Run Keyword And Ignore Error    Dismiss LogBox If Present
    Run Keyword And Ignore Error    Dismiss Banners Carousel Modal If Present
    FOR    ${attempt}    IN RANGE    3
        # Scroll up first: the common case is a tidy list left scrolled somewhere else, which
        # needs no navigation at all.
        Run Keyword And Ignore Error    Swipe By Percent    50    30    50    80
        Run Keyword And Ignore Error    Swipe By Percent    50    30    50    80
        ${ok}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${SETTINGS_ITEM_SECURITY}
        Return From Keyword If    ${ok}
        # Not on the Settings list at all — back out of whatever is on top, then re-enter.
        Run Keyword And Ignore Error    common.Robust Back
        Sleep    1s
        Run Keyword And Ignore Error    Navigate To Settings Screen
    END
    Wait Until Page Contains Element    ${SETTINGS_ITEM_SECURITY}    timeout=30s

Navigate To Settings Screen
    [Documentation]    Menu tab → Settings. Waits for the Security item (accessible:true);
    ...                settings_screen is a PWScreen (accessible:false) and is not used.
    common.Tap Until Screen Changes    ${MENU_TAB}    ${MENU_SETTINGS_BUTTON}
    common.Wait For Element Clearing Overlays    ${MENU_SETTINGS_BUTTON}
    common.Tap Element Onscreen    ${MENU_SETTINGS_BUTTON}
    Wait Until Page Contains Element    ${SETTINGS_ITEM_SECURITY}    timeout=30s
    Safe Screenshot

Verify Settings Screen Elements
    [Documentation]    Section containers are accessible:false — verify via accessible items.
    Wait Until Page Contains Element    ${SETTINGS_ITEM_SECURITY}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_ITEM_NOTIFICATIONS}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_ITEM_THEME}    timeout=30s
    Safe Screenshot

Return To Settings Root
    [Documentation]    Cascade guard (see reference_full_suite_cascade): after EVERY case, hard-reset to
    ...                the Settings root so a mid-case failure can't leave a sub-screen, sheet, or webview
    ...                open and knock out the following cases. Unconditional relaunch — a presence check
    ...                can't be trusted here (Android keeps settings_item_security in the page source even
    ...                on sub-screens, so it false-positives). The wallet persists across the relaunch.
    Relaunch App
    # v7 raises the promo banners carousel over Home on a cold start, and it covers the Menu tab.
    # Suite setup only got away without this because it routes through onboarding, which dismisses
    # the carousel itself - so case 1 passed and every case after it failed on the anchor.
    Run Keyword And Ignore Error    Dismiss Banners Carousel Modal If Present
    # A relaunch can RESUME a pushed sub-screen (Currency/Security/webview) where the Menu tab is
    # hidden, so Navigate To Settings Screen can't find it. Step Back until a tabbed screen (Menu tab
    # visible) is reached, then go to Settings. Visibility check (not presence) so it stops on the
    # real tabbed screen and never Back-presses off Home (which would exit the app).
    FOR    ${i}    IN RANGE    3
        ${tabbed}=    Run Keyword And Return Status
        ...    Wait Until Element Is Visible    ${MENU_TAB}    timeout=3s
        IF    ${tabbed}    BREAK
        Run Keyword And Ignore Error    common.Robust Back
        Sleep    1s
    END
    Run Keyword And Ignore Error    Navigate To Settings Screen

Go Back To Settings Screen
    [Documentation]    Back one level; scroll list to top so the Security item is rendered.
    Wait Until Page Contains Element    ${SETTINGS_BACK_BUTTON}    timeout=30s
    Click Element    ${SETTINGS_BACK_BUTTON}
    Sleep    0.5s
    Swipe By Percent    50    30    50    80
    Swipe By Percent    50    30    50    80
    Wait Until Page Contains Element    ${SETTINGS_ITEM_SECURITY}    timeout=30s
    Safe Screenshot

Navigate To Security Settings
    Wait Until Page Contains Element    ${SETTINGS_ITEM_SECURITY}    timeout=30s
    Click Element    ${SETTINGS_ITEM_SECURITY}
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_PIN_TOGGLE}    timeout=30s
    Safe Screenshot

Verify Security Settings Elements
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_PIN_TOGGLE}    timeout=30s
    Safe Screenshot

Toggle PIN Security And Dismiss
    [Documentation]    Tap PIN toggle → opens PIN setup sheet → dismiss via close (X) button
    ...                (pan-down-to-close is disabled on this sheet by design).
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_PIN_TOGGLE}    timeout=30s
    Click Element    ${SETTINGS_SECURITY_PIN_TOGGLE}
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_PIN_EDIT_CLOSE}    timeout=30s
    Click Element    ${SETTINGS_SECURITY_PIN_EDIT_CLOSE}
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_PIN_TOGGLE}    timeout=30s
    Safe Screenshot

Expand Advanced Security Panel
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_ADVANCED_PANEL_HEADER}    timeout=30s
    # The panel defaults to EXPANDED (startExpanded when advanced security is enabled), so the toggles
    # are usually already on screen. Tapping the header when it's already open COLLAPSES it and hides
    # the toggles (this was the real failure — not a missing testID). Only tap to expand when the rekey
    # toggle is not already present, and scroll it into view if it lands below the fold.
    ${already}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${SETTINGS_SECURITY_REKEY_TOGGLE}
    IF    not ${already}
        Click Element    ${SETTINGS_SECURITY_ADVANCED_PANEL_HEADER}
        Sleep    1.5s
        FOR    ${i}    IN RANGE    4
            ${seen}=    Run Keyword And Return Status
            ...    Page Should Contain Element    ${SETTINGS_SECURITY_REKEY_TOGGLE}
            IF    ${seen}    BREAK
            Run Keyword And Ignore Error    Swipe By Percent    50    75    50    35
            Sleep    0.5s
        END
    END
    Safe Screenshot

Toggle Rekey Support And Restore
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_REKEY_TOGGLE}    timeout=15s
    Click Element    ${SETTINGS_SECURITY_REKEY_TOGGLE}
    Safe Screenshot
    Click Element    ${SETTINGS_SECURITY_REKEY_TOGGLE}
    Safe Screenshot

Toggle Asset Freeze Support And Restore
    Wait Until Page Contains Element    ${SETTINGS_SECURITY_ASSET_FREEZE_TOGGLE}    timeout=15s
    Click Element    ${SETTINGS_SECURITY_ASSET_FREEZE_TOGGLE}
    Safe Screenshot
    Click Element    ${SETTINGS_SECURITY_ASSET_FREEZE_TOGGLE}
    Safe Screenshot

Navigate To Theme Settings
    Wait Until Page Contains Element    ${SETTINGS_ITEM_THEME}    timeout=30s
    Click Element    ${SETTINGS_ITEM_THEME}
    Wait Until Page Contains Element    ${SETTINGS_THEME_SYSTEM_RADIO}    timeout=30s
    Safe Screenshot

Verify Theme Settings Elements
    Wait Until Page Contains Element    ${SETTINGS_THEME_SYSTEM_RADIO}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_THEME_LIGHT_RADIO}    timeout=30s
    Wait Until Page Contains Element    ${SETTINGS_THEME_DARK_RADIO}    timeout=30s
    Safe Screenshot

Select Light Theme
    Wait Until Page Contains Element    ${SETTINGS_THEME_LIGHT_RADIO}    timeout=30s
    Click Element    ${SETTINGS_THEME_LIGHT_RADIO}
    Safe Screenshot

Select Dark Theme
    Wait Until Page Contains Element    ${SETTINGS_THEME_DARK_RADIO}    timeout=30s
    Click Element    ${SETTINGS_THEME_DARK_RADIO}
    Safe Screenshot

Select System Theme
    Wait Until Page Contains Element    ${SETTINGS_THEME_SYSTEM_RADIO}    timeout=30s
    Click Element    ${SETTINGS_THEME_SYSTEM_RADIO}
    Safe Screenshot

Navigate To Notifications Settings
    [Documentation]    notifications screen is accessible:false — settle with a sleep.
    Wait Until Page Contains Element    ${SETTINGS_ITEM_NOTIFICATIONS}    timeout=30s
    Click Element    ${SETTINGS_ITEM_NOTIFICATIONS}
    Sleep    2s
    Safe Screenshot

Navigate To Passkeys Settings
    Wait Until Page Contains Element    ${SETTINGS_ITEM_PASSKEYS}    timeout=30s
    Click Element    ${SETTINGS_ITEM_PASSKEYS}
    Sleep    2s
    Safe Screenshot

Verify Passkeys Screen State
    [Documentation]    State containers are accessible:false on Android — capture only.
    Safe Screenshot

Navigate To Currency Settings
    Wait Until Page Contains Element    ${SETTINGS_ITEM_CURRENCY}    timeout=30s
    Click Element    ${SETTINGS_ITEM_CURRENCY}
    Wait Until Page Contains Element    ${SETTINGS_CURRENCY_SEARCH_INPUT}    timeout=30s
    Safe Screenshot

Search Currency
    [Arguments]    ${search_term}
    Wait Until Page Contains Element    ${SETTINGS_CURRENCY_SEARCH_INPUT}    timeout=30s
    Input Text    ${SETTINGS_CURRENCY_SEARCH_INPUT}    ${search_term}
    Sleep    0.5s
    Safe Screenshot

Select Currency By ID
    [Arguments]    ${currency_id}
    ${locator}=    Set Variable
    ...    xpath=//*[@resource-id='settings_currency_item_${currency_id}' or @content-desc='settings_currency_item_${currency_id}']
    Wait Until Page Contains Element    ${locator}    timeout=30s
    Click Element    ${locator}
    Safe Screenshot

Navigate To Developer Settings
    [Documentation]    Developer Settings is near the bottom — scroll up first.
    Swipe By Percent    50    75    50    25
    Wait Until Page Contains Element    ${SETTINGS_ITEM_DEVELOPER}    timeout=30s
    Click Element    ${SETTINGS_ITEM_DEVELOPER}
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_NODE_ITEM}    timeout=30s
    Safe Screenshot

Verify Developer Settings Elements
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_NODE_ITEM}    timeout=30s
    Safe Screenshot

Navigate To Node Settings
    [Documentation]    Opens Node Settings and anchors on the SCREEN, not on a network radio.
    ...
    ...                The radios are gated: SettingsDeveloperNodeSettingsScreen renders the
    ...                network list as {isDeveloperMode && (<NodeSettingsChainNetworks />)}, so on
    ...                a fresh wallet there are no radios at all until Developer Mode is switched
    ...                on. Waiting on a radio here made arriving at the screen indistinguishable
    ...                from the screen being broken.
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_NODE_ITEM}    timeout=30s
    Click Element    ${DEVELOPER_SETTINGS_NODE_ITEM}
    Wait Until Page Contains Element    ${NODE_SETTINGS_SCREEN}    timeout=30s
    Safe Screenshot

Enable Developer Mode In Node Settings
    [Documentation]    Switches Developer Mode on so the per-chain network rows render, and waits
    ...                for the container rather than assuming the toggle took effect.
    ...                Idempotent: returns early when the rows are already showing.
    ${already}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${NODE_SETTINGS_CHAIN_NETWORKS}
    IF    ${already}    RETURN
    # Scroll it into the TREE first. The switch is not always rendered on arrival - this passed
    # on one run and failed the next with "not present on this screen at all", which is the
    # signature of a virtualised row rather than a missing feature.
    common.Scroll Until Element Present    ${NODE_SETTINGS_DEV_MODE_SWITCH}
    common.Tap Element Onscreen    ${NODE_SETTINGS_DEV_MODE_SWITCH}
    Wait Until Page Contains Element    ${NODE_SETTINGS_CHAIN_NETWORKS}    timeout=20s
    Safe Screenshot

Go Back To Developer Settings Screen
    Wait Until Page Contains Element    ${SETTINGS_BACK_BUTTON}    timeout=30s
    Click Element    ${SETTINGS_BACK_BUTTON}
    Wait Until Page Contains Element    ${DEVELOPER_SETTINGS_NODE_ITEM}    timeout=30s
    Safe Screenshot

Navigate To Wallet Connect Settings
    Wait Until Page Contains Element    ${SETTINGS_ITEM_WALLET_CONNECT}    timeout=30s
    Click Element    ${SETTINGS_ITEM_WALLET_CONNECT}
    Wait Until Page Contains Element    ${WALLET_CONNECT_CONNECT_BUTTON}    timeout=30s
    Safe Screenshot

Verify Wallet Connect Empty State
    Wait Until Page Contains Element    ${WALLET_CONNECT_CONNECT_BUTTON}    timeout=30s
    Safe Screenshot

Open Rate App Bottom Sheet
    Swipe By Percent    50    75    50    25
    Wait Until Page Contains Element    ${SETTINGS_ITEM_RATE_APP}    timeout=30s
    Click Element    ${SETTINGS_ITEM_RATE_APP}
    Sleep    2s
    Safe Screenshot

Dismiss Bottom Sheet By Swipe
    [Documentation]    Dismiss the small Rate App sheet (drag handle ~y=72%), then scroll
    ...                the Settings list back to top.
    Swipe By Percent    50    72    50    98
    Sleep    1s
    Swipe By Percent    50    30    50    80
    Swipe By Percent    50    30    50    80
    Wait Until Page Contains Element    ${SETTINGS_ITEM_SECURITY}    timeout=30s
    Safe Screenshot

Open Remove All Accounts Confirmation
    Swipe By Percent    50    75    50    25
    Swipe By Percent    50    75    50    25
    Wait Until Page Contains Element    ${SETTINGS_REMOVE_ALL_ACCOUNTS_BUTTON}    timeout=30s
    Sleep    0.5s
    Click Element    ${SETTINGS_REMOVE_ALL_ACCOUNTS_BUTTON}
    Sleep    1s
    Wait Until Page Contains Element    ${SETTINGS_DELETE_ALL_CANCEL_BUTTON}    timeout=45s
    Safe Screenshot

Cancel Remove All Accounts
    Wait Until Page Contains Element    ${SETTINGS_DELETE_ALL_CANCEL_BUTTON}    timeout=30s
    Click Element    ${SETTINGS_DELETE_ALL_CANCEL_BUTTON}
    Sleep    0.5s
    Swipe By Percent    50    30    50    80
    Swipe By Percent    50    30    50    80
    Wait Until Page Contains Element    ${SETTINGS_ITEM_SECURITY}    timeout=30s
    Safe Screenshot

Open Terms Of Service
    Swipe By Percent    50    75    50    25
    Wait Until Page Contains Element    ${SETTINGS_ITEM_TERMS}    timeout=30s
    Click Element    ${SETTINGS_ITEM_TERMS}
    Sleep    2s
    Safe Screenshot

Open Privacy Policy
    Swipe By Percent    50    75    50    25
    Wait Until Page Contains Element    ${SETTINGS_ITEM_PRIVACY}    timeout=30s
    Click Element    ${SETTINGS_ITEM_PRIVACY}
    Sleep    2s
    Safe Screenshot

Close WebView
    [Documentation]    Close the WebView sheet via the accessible close (X) button, then scroll
    ...                the Settings list back to top.
    Wait Until Page Contains Element    ${WEBVIEW_CLOSE_BUTTON}    timeout=15s
    Click Element    ${WEBVIEW_CLOSE_BUTTON}
    Sleep    1s
    Swipe By Percent    50    30    50    80
    Swipe By Percent    50    30    50    80
    Wait Until Page Contains Element    ${SETTINGS_ITEM_SECURITY}    timeout=30s
    Safe Screenshot
