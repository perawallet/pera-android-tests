*** Settings ***
Library         OperatingSystem
Variables       config.py


*** Variables ***
${MNEMONIC_25_WORD}         %{MNEMONIC_25_WORD=}
${MNEMONIC_24_WORD}         %{MNEMONIC_24_WORD=}
${MNEMONIC_24_REKEYED}      %{MNEMONIC_24_REKEYED_ACCOUNT=}

# App package id used for relaunch (Terminate/Activate Application) and deeplinks.
# The package is not stable across builds: the staging nightly installs
# com.algorand.perarn.staging, while earlier rc/prod builds installed com.algorand.android.
# Naming the wrong one makes Activate/Terminate throw and mobile:deepLink fail, and because the
# call sites wrap those in Run Keyword And Ignore Error the relaunch silently does nothing —
# surfacing much later as a sheet that will not open or a Home that never comes back.
# CI can override APP_PACKAGE for a differently-packaged build, and Relaunch App falls back
# through the known packages when the configured one is not installed.
# Every per-feature package variable (STAGING_BUNDLE_ID, *_APP_PACKAGE, STAGING_PACKAGE)
# reads the same env var with the same default, so they all switch together.
${APP_PACKAGE}              %{APP_PACKAGE=com.algorand.perarn.staging}

${SHORT_DELAY}              30s
${MEDIUM_DELAY}             60s
${LONG_DELAY}               90s
${EXTRA_LONG_DELAY}         120s
