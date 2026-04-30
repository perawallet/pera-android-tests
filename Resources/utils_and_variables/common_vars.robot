*** Settings ***
Library    OperatingSystem
Variables    ../../env_handler.py
Resource    ../locators/send_receive_locators.robot
Resource    ../locators/onboarding_locators.robot

*** Variables ***

${24_WORD_MNEMONIC}    %{MNEMONIC_24_WORD}
${25_WORD_MNEMONIC}    %{MNEMONIC_25_WORD}


${SHORTER_DELAY}    30s
${SHORT DELAY}    60s
${MEDIUM DELAY}    90s
${LONG DELAY}    120s
${EXTRA LONG DELAY}    180s
${EXTRA EXTRA LONG DELAY}    300s
${EXTRA EXTRA EXTRA LONG DELAY}    500s