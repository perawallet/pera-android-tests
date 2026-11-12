*** Settings ***
Documentation       Turning a remote-config flag on from the device, for suites whose feature is
...                 flag-gated off by default.

Library             AppiumLibrary
Library             ../libraries/FastTap.py
Resource            ../locators/feature_flags.resource
Resource            ../locators/settings.resource
Resource            ../keywords/common.resource
Resource            ../keywords/settings.resource


*** Keywords ***
Unlock Debug Tools
    [Documentation]    Debug Tools is hidden until the app-version row is tapped REQUIRED_TAPS (10)
    ...                times - the standard Android easter-egg unlock. The preference persists, so
    ...                tapping again on an already-unlocked build is harmless.
    ...
    ...                TAPPED BY COORDINATE, DELIBERATELY. AppVersion.tsx enforces
    ...                TAP_TIMEOUT = 1000ms between taps and RESETS the counter to 1 when a gap
    ...                exceeds it. `Click Element` re-locates the element on every call, which is a
    ...                300-800ms round trip on a loaded device - so the gap can exceed a second and
    ...                the count never reaches 10. Measured: FF-01 reached the row fine and still
    ...                never unlocked. Resolving the centre ONCE and tapping that point keeps the
    ...                gap far below the limit.
    ...
    ...                A toast also appears from NOTIFY_FROM_TAP_COUNT = 7 onward. Coordinate taps
    ...                keep landing on the same point rather than re-resolving against a tree the
    ...                toast has changed.
    Settings.Navigate To Settings Screen
    common.Scroll Until Element Present    ${SETTINGS_APP_VERSION}
    # Lift it clear of the bottom edge before reading coordinates. Bring Element Onscreen is
    # satisfied by bottom <= screen height, which on one run left the row spanning 2094-2109 on a
    # 2109-high screen: the tap centre landed 8px from the bottom, inside the system navigation
    # bar, and none of the ten taps reached the app. The unlock then "failed" with a missing
    # Debug Tools entry, which looks like the easter egg not working.
    ${h}=    Get Window Height
    FOR    ${i}    IN RANGE    3
        ${loc}=    Get Element Location    ${SETTINGS_APP_VERSION}
        ${size}=    Get Element Size    ${SETTINGS_APP_VERSION}
        ${bottom}=    Evaluate    int($loc['y']) + int($size['height'])
        ${clear}=    Evaluate    ${bottom} < int(${h} * 0.92)
        IF    ${clear}    BREAK
        Swipe By Percent    50    70    50    50
        Sleep    0.6s
    END
    ${loc}=    Get Element Location    ${SETTINGS_APP_VERSION}
    ${size}=    Get Element Size    ${SETTINGS_APP_VERSION}
    # $loc / $size without braces: with ${loc}[x] Robot does its own item lookup first and the key
    # becomes the literal "'x'". Same trap documented in common.Click Element Center.
    ${x}=    Evaluate    int($loc['x']) + int($size['width']) // 2
    ${y}=    Evaluate    int($loc['y']) + int($size['height']) // 2
    # The tuple must be EXPANDED with @{...}; passing the list as one argument makes AppiumLibrary
    # read locations[0] off an empty vararg tuple and raise IndexError.
    # ONE round trip for all ten taps. A Robot loop cannot meet the 1000ms window against a remote
    # grid: measured on BrowserStack each tap was 0.73s-1.94s and 2 of 10 gaps exceeded a second,
    # which resets the counter and makes the unlock impossible however many times it is retried.
    # The same loop passes on a local emulator (~50ms round trip), so this is harness latency
    # wearing an app bug's clothes. See Resources/libraries/FastTap.py.
    Rapid Tap    ${x}    ${y}    taps=10    interval_ms=120
    Sleep    2s
    Safe Screenshot

Open Feature Flags Screen
    [Documentation]    Settings -> Developer -> Debug Tools -> Feature Flags.
    Unlock Debug Tools
    common.Tap Element Onscreen    ${SETTINGS_ITEM_DEVELOPER}
    common.Tap Element Onscreen    ${FF_DEBUG_TOOLS_ITEM}
    Wait Until Page Contains Element    ${FF_FEATURE_FLAGS_ITEM}    timeout=20s
    common.Tap Element Onscreen    ${FF_FEATURE_FLAGS_ITEM}
    Safe Screenshot

Enable Feature Flag
    [Documentation]    Expands a boolean flag's row and switches its override on.
    ...
    ...                Two switches, not one. The first (feature_flag_expand_<key>) only REVEALS the
    ...                override row; the second (feature_flag_override_<key>) is the value. Tapping
    ...                only the first looks like it worked and changes nothing - which is exactly
    ...                the kind of silent no-op a flag test must not have.
    [Arguments]    ${key}
    ${expand}=    Set Variable
    ...    xpath=//*[@resource-id='feature_flag_expand_${key}' or @content-desc='feature_flag_expand_${key}']
    ${override}=    Set Variable
    ...    xpath=//*[@resource-id='feature_flag_override_${key}' or @content-desc='feature_flag_override_${key}']
    common.Tap Element Onscreen    ${expand}
    Wait Until Page Contains Element    ${override}    timeout=15s
    common.Tap Element Onscreen    ${override}
    Sleep    1s
    Safe Screenshot
