*** Settings ***
Library         OperatingSystem
Variables       config.py


*** Variables ***
${MNEMONIC_25_WORD}         %{MNEMONIC_25_WORD=}
${MNEMONIC_24_WORD}         %{MNEMONIC_24_WORD=}
${MNEMONIC_24_REKEYED}      %{MNEMONIC_24_REKEYED_ACCOUNT=}

# App package id used for relaunch (Terminate/Activate Application) and deeplinks.
# Defaults to com.algorand.android (the package the current rc/prod builds actually install —
# the old com.algorand.perarn.staging default no longer matches any shipped build, so relaunch
# Activate/Terminate and mobile:deepLink failed with 'monkey exit 252'/WebDriverException).
# CI can still override APP_PACKAGE for a differently-packaged build.
# Every per-feature package variable (STAGING_BUNDLE_ID, *_APP_PACKAGE, STAGING_PACKAGE)
# reads the same env var with the same default, so they all switch together.
${APP_PACKAGE}              %{APP_PACKAGE=com.algorand.android}

${SHORT_DELAY}              30s
${MEDIUM_DELAY}             60s
${LONG_DELAY}               90s
${EXTRA_LONG_DELAY}         120s
