*** Settings ***
Documentation       On-device feature-flag overrides - PERA-5848 / PERA-5849 enabler.
...
...                 Cloud Backup (PERA-5849, 18 cases) is gated on enable_cloud_backup, which
...                 useIsCloudBackupEnabled defaults to FALSE. A test cannot set Firebase Remote
...                 Config, so the only way to reach the feature on a device is the Debug Tools
...                 override screen. This suite proves that path works before PERA-5849 depends on
...                 it - otherwise a whole Cloud Backup suite would fail at its first screen and
...                 the real cause (a flag that is off) would be three layers down.
...
...                 Depends on the testIDs from PERA-5848: debug_tools_feature_flags_item,
...                 feature_flag_expand_<key> and feature_flag_override_<key>.

Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/feature_flags.resource
Resource            ../Resources/locators/feature_flags.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App


*** Test Cases ***
FF-01 Debug Tools Unlocks From The App Version Row
    [Documentation]    Ten taps on the app-version row must reveal the Debug Tools entry. If this
    ...                breaks, every flag-gated suite loses its only on-device switch.
    [Tags]    FeatureFlags    p1    severity:major    reliability:stable
    Unlock Debug Tools
    common.Tap Element Onscreen    ${SETTINGS_ITEM_DEVELOPER}
    Wait Until Page Contains Element    ${FF_DEBUG_TOOLS_ITEM}    timeout=20s

FF-02 Feature Flags Screen Is Reachable
    [Documentation]    Debug Tools must offer the Feature Flags entry. areConfigOverridesIgnored()
    ...                is only true for a web production store build, so on mobile it must always
    ...                be present - its absence is a regression, not a configuration difference.
    [Tags]    FeatureFlags    p1    severity:major    reliability:stable
    common.Tap Element Onscreen    ${FF_DEBUG_TOOLS_ITEM}
    Wait Until Page Contains Element    ${FF_FEATURE_FLAGS_ITEM}    timeout=20s
    common.Tap Element Onscreen    ${FF_FEATURE_FLAGS_ITEM}

FF-03 Cloud Backup Flag Exposes An Override Switch
    [Documentation]    The expand switch must reveal a separate override switch. Asserts the
    ...                override row APPEARS rather than assuming the expand tap did something -
    ...                a tap that silently no-ops would otherwise read as success.
    [Tags]    FeatureFlags    p1    severity:major    reliability:stable
    ${expand}=    Set Variable
    ...    xpath=//*[@resource-id='feature_flag_expand_${FF_CLOUD_BACKUP_KEY}' or @content-desc='feature_flag_expand_${FF_CLOUD_BACKUP_KEY}']
    ${override}=    Set Variable
    ...    xpath=//*[@resource-id='feature_flag_override_${FF_CLOUD_BACKUP_KEY}' or @content-desc='feature_flag_override_${FF_CLOUD_BACKUP_KEY}']
    Page Should Not Contain Element    ${override}
    common.Tap Element Onscreen    ${expand}
    Wait Until Page Contains Element    ${override}    timeout=15s

FF-04 Cloud Backup Override Reports Its New Value
    [Documentation]    The value assertion: after toggling, the switch must READ as on. A flag
    ...                helper that flips a control without changing state would let every
    ...                downstream Cloud Backup case fail for an unrelated-looking reason.
    [Tags]    FeatureFlags    p1    severity:blocker    reliability:stable
    ${override}=    Set Variable
    ...    xpath=//*[@resource-id='feature_flag_override_${FF_CLOUD_BACKUP_KEY}' or @content-desc='feature_flag_override_${FF_CLOUD_BACKUP_KEY}']
    common.Tap Element Onscreen    ${override}
    Sleep    1s
    ${checked}=    Get Element Attribute    ${override}    checked
    Should Be Equal
    ...    ${checked}
    ...    true
    ...    msg=The enable_cloud_backup override switch did not read as on after being toggled, so the flag was not actually set and any Cloud Backup suite built on this would fail at its first screen for the wrong reason.
