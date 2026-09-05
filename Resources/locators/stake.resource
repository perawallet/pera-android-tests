*** Settings ***
Library     AppiumLibrary


*** Variables ***
# ── Navigation ──────────────────────────────────────────────────────────────
# The Menu tab's tappable button is resource-id=tab_menu_button (tabBarButtonTestID).
# The label 'Menu' (content-desc / TextView) is NOT the touch target - tapping it
# reports success but never navigates, which silently killed this whole suite on
# v7.1.0-rc.2. Mirrors ${ACC_MENU_TAB} in accounts.resource.
${MENU_TAB}                             xpath=//*[@resource-id='tab_menu_button' or @content-desc='tab_menu_button']
${MENU_STAKING_BUTTON}                  accessibility_id=menu_staking_button
${STAKING_BACK_BUTTON}                  accessibility_id=navigation_back_button

# ── Staking screen (screen container is accessible:false — use subtitle) ─────
${STAKING_SUBTITLE}                     accessibility_id=staking-subtitle
${STAKING_HELP_BUTTON}                  accessibility_id=staking-help-button
${STAKING_RETRY_BUTTON}                 accessibility_id=staking-retry-button
# Project cards have dynamic ids — match any (Android @content-desc / iOS @name)
${STAKING_FIRST_PROJECT_CARD}           xpath=//*[starts-with(@content-desc, 'staking-project-card-') or starts-with(@name, 'staking-project-card-')]

# ── Help sheet ──────────────────────────────────────────────────────────────
${STAKING_HELP_SHEET}                   accessibility_id=staking-help-sheet

# ── Disclaimer sheet ────────────────────────────────────────────────────────
${STAKING_DISCLAIMER_CONTENT}           accessibility_id=staking-disclaimer-content
${STAKING_DISCLAIMER_ACCEPT_BUTTON}     accessibility_id=staking-disclaimer-accept-button

# ── Age gate (fresh devices) — button matched by text ───────────────────────
${AGE_GATE_CONFIRM_BUTTON}              xpath=//*[@text='I am 18 or older' or @label='I am 18 or older']
