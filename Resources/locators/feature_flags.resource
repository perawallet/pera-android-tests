*** Settings ***
Documentation       Locators for the on-device feature-flag override path (PERA-5848 / PERA-5849).
...
...                 Cloud Backup is gated on enable_cloud_backup, which useIsCloudBackupEnabled
...                 defaults to FALSE. Firebase Remote Config is not something a test can set, so
...                 the only on-device way in is the Debug Tools override screen. This file is the
...                 address book for that chain:
...
...                 settings_app_version    x10 taps unlock Debug Tools
...                 settings_item_developer_settings
...                 developer_settings_debug_tools_item
...                 debug_tools_feature_flags_item
...                 feature_flag_expand_<key>    reveals the override row
...                 feature_flag_override_<key>    sets the value
...
...                 areConfigOverridesIgnored() is only true for a web production store build, so
...                 on mobile the Feature Flags entry is always offered.


*** Variables ***
${FF_DEBUG_TOOLS_ITEM}      xpath=//*[@resource-id='developer_settings_debug_tools_item' or @content-desc='developer_settings_debug_tools_item']
${FF_DEBUG_TOOLS_SCREEN}    xpath=//*[@resource-id='debug_tools_screen' or @content-desc='debug_tools_screen']
${FF_FEATURE_FLAGS_ITEM}    xpath=//*[@resource-id='debug_tools_feature_flags_item' or @content-desc='debug_tools_feature_flags_item']
${FF_CLOUD_BACKUP_KEY}      enable_cloud_backup
