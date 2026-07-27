*** Settings ***
Documentation     Keywords for the Accounts feature — account detail, account switcher, add-account
...               entry, account-options sheet, receive QR, and the Menu tab. Fund-independent: a
...               freshly created wallet is enough for everything here.
...
...               Android testID exposure: touchable buttons (account_selection_button,
...               account_menu_add_account_button, more_button, receive_button, menu_*_button) expose
...               as accessibility_id; ICON/CONTAINER testIDs (account_screen, menu_screen, the
...               menu search/close icons, add-account close icon) expose as resource-id ONLY — those
...               are matched via xpath=resource-id in the locators. Each case self-closes what it
...               opens so the teardown never has to relaunch (a relaunch re-triggers the PIN prompt).
Library           AppiumLibrary
Resource          ../locators/accounts.resource
Resource          ../keywords/common.resource

*** Keywords ***
Return To Account Home
    [Documentation]    Test teardown — deterministic navigation back to the account detail (Home),
    ...                NO app relaunch (Terminate is unreliable on this device — "still running after
    ...                500ms" — and a relaunch re-triggers the PIN prompt, which cascades). Order:
    ...                clear a stray PIN prompt, dismiss any bottom sheet (backdrop), and if not on
    ...                Home yet, pop a pushed screen with Back and/or tap the Home tab. Never taps a
    ...                remove-confirm — dismissal is backdrop/Back only.
    ${pin}=    Run Keyword And Return Status    Page Should Contain Element    ${PIN_DONT_ASK_BUTTON}
    Run Keyword If    ${pin}    Run Keyword And Ignore Error    Click Element    ${PIN_DONT_ASK_BUTTON}
    # A remove/backup confirm sub-view (from ACC-R1) blocks the backdrop; cancel it first.
    Run Keyword And Ignore Error    Click Element    ${ACC_REMOVE_CANCEL_LABEL}
    Run Keyword And Ignore Error    Click Element    ${ACC_BOTTOM_SHEET_BACKDROP}
    Sleep    1s
    ${home}=    Run Keyword And Return Status    Page Should Contain Element    ${ACC_MORE_BUTTON}
    Return From Keyword If    ${home}
    Run Keyword And Ignore Error    Press Keycode    4
    Sleep    1s
    ${home_tab}=    Run Keyword And Return Status    Page Should Contain Element    ${ACC_HOME_TAB}
    Run Keyword If    ${home_tab}    Run Keyword And Ignore Error    Click Element    ${ACC_HOME_TAB}
    Sleep    1s
    Run Keyword And Ignore Error    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=10s

Verify Account Detail Screen
    [Documentation]    ACC-01: the account detail (Home) renders with the account selector + action
    ...                buttons. receive_button + more_button are present even on a no-funds account.
    Wait Until Page Contains Element    ${ACC_SELECTION_BUTTON}    timeout=30s
    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=20s
    Page Should Contain Element    ${ACC_RECEIVE_BUTTON}
    Capture Page Screenshot

Open Account Switcher
    [Documentation]    Tap the top-left account selector to open the account menu bottom sheet.
    Wait Until Page Contains Element    ${ACC_SELECTION_BUTTON}    timeout=30s
    Click Element    ${ACC_SELECTION_BUTTON}
    Wait Until Page Contains Element    ${ACC_MENU_ADD_BUTTON}    timeout=15s

Verify Account Switcher Controls
    [Documentation]    ACC-02: the open switcher exposes the add-account, search and close controls.
    ...                Self-closes via the backdrop.
    Open Account Switcher
    Page Should Contain Element    ${ACC_MENU_ADD_BUTTON}
    Page Should Contain Element    ${ACC_MENU_SEARCH_BUTTON}
    Page Should Contain Element    ${ACC_MENU_CLOSE_BUTTON}
    Capture Page Screenshot
    Run Keyword And Ignore Error    Click Element    ${ACC_BOTTOM_SHEET_BACKDROP}

Close Account Switcher Returns Home
    [Documentation]    ACC-03: the close control dismisses the switcher (the add-account control, a
    ...                switcher-only element, disappears) and the account detail action panel is back.
    Open Account Switcher
    Click Element    ${ACC_MENU_CLOSE_BUTTON}
    Wait Until Page Does Not Contain Element    ${ACC_MENU_ADD_BUTTON}    timeout=15s
    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=15s
    Capture Page Screenshot

Open Add Account From Switcher
    [Documentation]    ACC-04: the switcher "+" opens the Add Account options (create / import / watch).
    ...                Self-closes: close the Add Account screen, then the switcher.
    Open Account Switcher
    Click Element    ${ACC_MENU_ADD_BUTTON}
    Wait Until Page Contains Element    ${ACC_ADD_SEE_OTHER_BUTTON}    timeout=20s
    Capture Page Screenshot
    Run Keyword And Ignore Error    Click Element    ${ACC_ADD_CLOSE_BUTTON}
    Sleep    1s
    Run Keyword And Ignore Error    Click Element    ${ACC_BOTTOM_SHEET_BACKDROP}

Open Account Options Sheet
    [Documentation]    ACC-05: the account-detail "more" opens the account-options sheet (the
    ...                account-type-info header is a reliable anchor). Self-closes via the backdrop.
    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=30s
    Click Element    ${ACC_MORE_BUTTON}
    Wait Until Page Contains Element    ${ACC_TYPE_INFO_BUTTON}    timeout=15s
    Capture Page Screenshot
    Run Keyword And Ignore Error    Click Element    ${ACC_BOTTOM_SHEET_BACKDROP}

Open Receive QR From Panel
    [Documentation]    ACC-06: the Receive action on the button panel opens the receive QR view
    ...                (copy + share address controls). The QR view is a PUSHED screen, not a
    ...                backdrop sheet, so it self-closes with the Android back key (matches the
    ...                send/receive suite) and we confirm Home is back before the next test.
    Wait Until Page Contains Element    ${ACC_RECEIVE_BUTTON}    timeout=30s
    Click Element    ${ACC_RECEIVE_BUTTON}
    Wait Until Page Contains Element    ${ACC_RECEIVE_COPY_ADDRESS}    timeout=20s
    Page Should Contain Element    ${ACC_RECEIVE_SHARE_ADDRESS}
    Capture Page Screenshot
    Run Keyword And Ignore Error    Press Keycode    4
    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=15s

Open Menu Tab
    [Documentation]    Tap the Menu bottom tab (tab_menu_button — the label 'Menu' doesn't navigate).
    ...                A lingering bottom-sheet backdrop from a prior test can swallow the tab tap, so
    ...                clear any backdrop and let it settle first. Anchors on menu_settings_button (a
    ...                touchable -> accessibility_id); menu_screen is a container -> resource-id only.
    Run Keyword And Ignore Error    Click Element    ${ACC_BOTTOM_SHEET_BACKDROP}
    Sleep    1s
    Wait Until Page Contains Element    ${ACC_MENU_TAB}    timeout=30s
    Click Element    ${ACC_MENU_TAB}
    Wait Until Page Contains Element    ${ACC_MENU_SETTINGS_BUTTON}    timeout=30s

Verify Menu Tab Entries
    [Documentation]    ACC-07: the Menu tab renders its core entries (Settings / Staking / Contacts).
    Open Menu Tab
    Page Should Contain Element    ${ACC_MENU_SETTINGS_BUTTON}
    Page Should Contain Element    ${ACC_MENU_STAKING_BUTTON}
    Page Should Contain Element    ${ACC_MENU_CONTACTS_BUTTON}
    Capture Page Screenshot

Menu Navigates To Settings
    [Documentation]    ACC-08: Menu -> Settings reaches the Settings screen (Security item).
    Open Menu Tab
    Click Element    ${ACC_MENU_SETTINGS_BUTTON}
    Wait Until Page Contains Element    ${ACC_SETTINGS_SECURITY_ITEM}    timeout=20s
    Capture Page Screenshot

Open Account Options Panel
    [Documentation]    PERA-4686: open the account-options sheet and LEAVE it open (unlike
    ...                'Open Account Options Sheet', which self-closes via the backdrop for ACC-05).
    ...                Anchors on the always-present top option (copy-address).
    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=40s
    Click Element    ${ACC_MORE_BUTTON}
    Wait Until Page Contains Element    ${ACC_OPT_COPY_ADDRESS}    timeout=20s
    Capture Page Screenshot

Scroll Options Sheet Until Visible
    [Documentation]    The options sheet is scrollable; management rows (rename/remove) sit below the
    ...                fold and aren't in the a11y tree until scrolled in. Swipe up until present.
    [Arguments]    ${locator}    ${max_swipes}=6
    FOR    ${i}    IN RANGE    ${max_swipes}
        ${found}=    Run Keyword And Return Status    Page Should Contain Element    ${locator}
        Return From Keyword If    ${found}
        common.Swipe By Percent    50    75    50    35
        Sleep    1s
    END
    Wait Until Page Contains Element    ${locator}    timeout=10s

Remove Account Shows Confirmation
    [Documentation]    PERA-4686 activation: open Remove Account via its row testID
    ...                (account_option_remove-account), assert the testID'd remove CONFIRMATION button
    ...                appears, then dismiss WITHOUT executing (removing the only account wipes the
    ...                wallet). Tolerates the optional backup-warning "Continue" step first.
    Open Account Options Panel
    Scroll Options Sheet Until Visible    ${ACC_OPT_REMOVE}
    Click Element    ${ACC_OPT_REMOVE}
    # A not-yet-backed-up account shows a backup-warning sub-view first ("Yes, continue"),
    # then the remove-confirm view with the testID'd confirm button.
    ${confirm}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${ACC_REMOVE_CONFIRM_BUTTON}    timeout=8s
    IF    not ${confirm}
        Wait Until Page Contains Element    ${ACC_REMOVE_CONTINUE_LABEL}    timeout=10s
        Click Element    ${ACC_REMOVE_CONTINUE_LABEL}
        Wait Until Page Contains Element    ${ACC_REMOVE_CONFIRM_BUTTON}    timeout=10s
    END
    Page Should Contain Element    ${ACC_REMOVE_CONFIRM_BUTTON}
    Capture Page Screenshot
    # Cancel WITHOUT executing (removing the only account wipes the wallet) and leave the sheet clean.
    Run Keyword And Ignore Error    Click Element    ${ACC_REMOVE_CANCEL_LABEL}
    Sleep    1s
    Run Keyword And Ignore Error    Click Element    ${ACC_BOTTOM_SHEET_BACKDROP}

Rename Account Updates Name
    [Documentation]    PERA-4686 activation: open Rename via account_option_rename-account, clear the
    ...                input (rename_account_input), type a new name, Save (rename_account_save_button),
    ...                and assert the account selector reflects the new name. Non-destructive (reversible).
    Open Account Options Panel
    Scroll Options Sheet Until Visible    ${ACC_OPT_RENAME}
    Click Element    ${ACC_OPT_RENAME}
    Wait Until Page Contains Element    ${ACC_RENAME_INPUT}    timeout=15s
    Clear Text    ${ACC_RENAME_INPUT}
    Input Text    ${ACC_RENAME_INPUT}    ${ACC_RENAME_NEW_NAME}
    Click Element    ${ACC_RENAME_SAVE}
    Wait Until Page Contains Element    ${ACC_MORE_BUTTON}    timeout=15s
    Page Should Contain Element    xpath=//*[contains(@text,'${ACC_RENAME_NEW_NAME}') or contains(@content-desc,'${ACC_RENAME_NEW_NAME}')]
    Capture Page Screenshot

View Passphrase Reveal
    [Documentation]    PERA-4686 activation: account options → account_option_view-passphrase. On a
    ...                fresh wallet no PIN is set so the PIN gate is skipped. Acknowledge all 4 rows,
    ...                tap reveal, and assert the passphrase grid renders. Read-only — reveals the
    ...                THROWAWAY test wallet's mnemonic only (never a funded/real account); safe.
    Open Account Options Panel
    Scroll Options Sheet Until Visible    ${ACC_OPT_VIEW_PASSPHRASE}
    Click Element    ${ACC_OPT_VIEW_PASSPHRASE}
    Wait Until Page Contains Element    ${ACC_PASSPHRASE_ACK_REVEAL}    timeout=20s
    Click Element    ${ACC_PASSPHRASE_ACK_ROW0}
    Click Element    ${ACC_PASSPHRASE_ACK_ROW1}
    Click Element    ${ACC_PASSPHRASE_ACK_ROW2}
    Click Element    ${ACC_PASSPHRASE_ACK_ROW3}
    Click Element    ${ACC_PASSPHRASE_ACK_REVEAL}
    Wait Until Page Contains Element    ${ACC_PASSPHRASE_GRID}    timeout=20s
    Capture Page Screenshot
