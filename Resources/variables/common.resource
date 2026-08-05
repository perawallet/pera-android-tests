*** Settings ***
Library         OperatingSystem
Variables       config.py


*** Variables ***
${MNEMONIC_25_WORD}         %{MNEMONIC_25_WORD=}
${MNEMONIC_24_WORD}         %{MNEMONIC_24_WORD=}
${MNEMONIC_24_REKEYED}      %{MNEMONIC_24_REKEYED_ACCOUNT=}

${SHORT_DELAY}              30s
${MEDIUM_DELAY}             60s
${LONG_DELAY}               90s
${EXTRA_LONG_DELAY}         120s
