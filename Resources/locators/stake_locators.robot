*** Settings ***
Library    AppiumLibrary

*** Variables ***

# Staking Navigation Elements (Bottom tab menu -> menu screen -> staking)
${MENU_BUTTON}                          xpath=//android.widget.TextView[@text='menu']
${STAKING_BUTTON}                        accessibility_id=menu_staking_button

# Staking Screen Elements (from app code)
${STAKING_SCREEN}                        accessibility_id=staking-screen
${STAKING_SUBTITLE}                       accessibility_id=staking-subtitle
${STAKING_LOADING_CONTAINER}              accessibility_id=staking-loading-container
${STAKING_SKELETON}                      accessibility_id=staking-skeleton
${STAKING_ERROR_CONTAINER}                accessibility_id=staking-error-container
${STAKING_ERROR_TITLE}                   accessibility_id=staking-error-title
${STAKING_ERROR_DESCRIPTION}             accessibility_id=staking-error-description
${STAKING_RETRY_BUTTON}                  accessibility_id=staking-retry-button
${STAKING_PROJECTS_LIST}                  accessibility_id=staking-projects-list
${STAKING_HELP_BUTTON}                    accessibility_id=staking-help-button

# Staking Project Card Elements (dynamic from app code)
${STAKING_PROJECT_CARD_PREFIX}             accessibility_id=staking-project-card-
${STAKING_PROJECT_TITLE_PREFIX}             accessibility_id=staking-project-title-
${STAKING_PROJECT_DESCRIPTION_PREFIX}      accessibility_id=staking-project-description-

# Staking Help Sheet Elements
${STAKING_HELP_SHEET}                     accessibility_id=staking-help-sheet
${STAKING_HELP_TITLE}                      accessibility_id=staking-help-title
${STAKING_HELP_CLOSE_BUTTON}               accessibility_id=staking-help-close-button

# Staking Disclaimer Sheet Elements
${STAKING_DISCLAIMER_SHEET}               accessibility_id=staking-disclaimer-sheet
${STAKING_DISCLAIMER_TITLE}                accessibility_id=staking-disclaimer-title
${STAKING_DISCLAIMER_CONTENT}             accessibility_id=staking-disclaimer-content
${STAKING_DISCLAIMER_ACCEPT_BUTTON}        accessibility_id=staking-disclaimer-accept-button
${STAKING_DISCLAIMER_CLOSE_BUTTON}         accessibility_id=staking-disclaimer-close-button
