*** Settings ***
Library     AppiumLibrary
Library     Process
Resource    ../locators/onboarding.resource
Resource    ../locators/send_receive.resource
Resource    ../variables/common.resource


*** Keywords ***
Resolve App Package
    [Documentation]    Returns the package this build actually installs, caching it for the run.
    ...
    ...                The package is not stable across builds: the staging nightly installs
    ...                com.algorand.perarn.staging while the earlier rc/prod builds installed
    ...                com.algorand.android. Every relaunch used to name the latter inside
    ...                Run Keyword And Ignore Error, so on the other build Terminate and Activate
    ...                both threw, the error was swallowed, and the relaunch quietly did nothing.
    ...                Nothing failed there — it surfaced later as a sheet that would not open or a
    ...                Home that never came back, which is a much more expensive thing to debug.
    ${cached}=    Get Variable Value    ${RESOLVED_APP_PACKAGE}    ${EMPTY}
    Return From Keyword If    "${cached}" != ""    ${cached}
    @{candidates}=    Create List
    ...    %{APP_PACKAGE=com.algorand.perarn.staging}
    ...    com.algorand.perarn.staging
    ...    com.algorand.android
    FOR    ${candidate}    IN    @{candidates}
        ${ok}=    Run Keyword And Return Status    Activate Application    ${candidate}
        IF    ${ok}
            Set Global Variable    ${RESOLVED_APP_PACKAGE}    ${candidate}
            # Point the per-feature aliases at the same value. They are plain variables with a
            # build-time default, so a suite that relaunches or fires a deeplink through one of
            # them would otherwise still name whichever package the default was written for —
            # which is how the RC (com.algorand.android) failed suites that the nightly
            # (com.algorand.perarn.staging) passed.
            Set Global Variable    ${APP_PACKAGE}    ${candidate}
            Set Global Variable    ${STAGING_BUNDLE_ID}    ${candidate}
            Set Global Variable    ${SWAP_STAGING_BUNDLE_ID}    ${candidate}
            Set Global Variable    ${ACC_APP_PACKAGE}    ${candidate}
            Set Global Variable    ${AST_APP_PACKAGE}    ${candidate}
            Log    Resolved app package: ${candidate}
            Return From Keyword    ${candidate}
        END
    END
    Fail
    ...    None of the candidate packages could be activated (@{candidates}). The build under test installs something else — set APP_PACKAGE.

Relaunch App
    [Documentation]    Terminate and reactivate the app under the package this build installs.
    ...                Fails loudly if the app cannot be brought back, rather than leaving the
    ...                suite to time out on whatever screen it was on.
    ${package}=    Resolve App Package
    Run Keyword And Ignore Error    Terminate Application    ${package}
    Sleep    2s
    ${ok}=    Run Keyword And Return Status    Activate Application    ${package}
    Run Keyword If    not ${ok}    Fail    Could not reactivate the app under '${package}'.
    Sleep    5s
    Run Keyword And Ignore Error    Dismiss PIN Prompt If Present
    Run Keyword And Ignore Error    Dismiss Analytics Consent If Present
    Run Keyword And Ignore Error    Dismiss Blocking Overlays
    Run Keyword And Ignore Error    Dismiss Banners Carousel Modal If Present
    Run Keyword And Ignore Error    Dismiss Analytics Consent If Present
    Run Keyword And Ignore Error    Dismiss Blocking Overlays

Open Application For Tests
    [Documentation]    Opens the app and sets up a test account (create or import).
    ...                Routes through Launch App Session so TEST_TARGET=local reaches a connected
    ...                device instead of BrowserStack.
    ...
    ...                Does NOT wipe by default, even though the suites were written against
    ...                BrowserStack where every session began on a fresh install. Wiping locally
    ...                means re-running first-install onboarding against a DEVELOPMENT CLIENT, and
    ...                that path is buried under dev-only obstacles — the dev-launcher intro, the RN
    ...                dev menu, a LogBox overlay from a bootstrap console.error, the T&C gate and
    ...                the notification permission — each of which has to be stepped through before
    ...                the app is even reachable. Measured: no wipe gives 53 passing tests and six
    ...                fully green suites; wiping gives zero, blocked in onboarding.
    ...
    ...                Consequence: suites that assert a pristine state (Contacts' empty state,
    ...                Assets expecting USDC to still need an opt-in) are not hermetic on a device
    ...                that has been used before. Those need in-app cleanup, or a release build
    ...                where reset=${True} is cheap. Pass reset=${True} once that holds.
    [Arguments]    ${account_type}=create    ${reset}=${False}
    Launch App Session    reset=${reset}
    Run Keyword And Ignore Error    Resolve App Package
    Setup Test Account    ${account_type}

Open Application For Onboarding
    [Documentation]    Opens the app with NO wallet — for suites that must start on the welcome
    ...                screen. Forces a data wipe: local runs otherwise keep the wallet between
    ...                suites, so welcome never appears and the whole suite fails in setup.
    Launch App Session    reset=${True}
    Run Keyword And Ignore Error    Resolve App Package
    Wait For App Ready
    Wait For Welcome Screen

Launch App Session
    [Documentation]    Opens BrowserStack by default, or a connected Android device when
    ...                TEST_TARGET=local. `reset` wipes app data first (onboarding suites).
    [Arguments]    ${reset}=${False}
    IF    '${TEST_TARGET}' == 'local'
        Open Local Session    reset=${reset}
    ELSE
        Open Application    ${BROWSERSTACK_URL}
    END

Assert Device Can Reach Pera Api
    [Documentation]    Fails the run up front when the DEVICE cannot resolve the Pera API hosts.
    ...
    ...                A device on a network whose resolver does not answer for these hosts still
    ...                looks entirely healthy: the app launches, every screen renders, and only the
    ...                calls that need the chain fail — surfacing as a PeraNetworkError deep inside
    ...                a test, or a panel that never leaves its loading state. That reads as a
    ...                broken test rather than a broken device, and it cost days of chasing the
    ...                multisig suites on a Pixel whose router answered "unknown host" for the API
    ...                while the host machine resolved it fine. So the check has to run ON THE
    ...                DEVICE — a host-side lookup is exactly what made this invisible.
    ...
    ...                Resolution is judged on POSITIVE evidence — `ping` echoes the address it
    ...                resolved ("PING host (1.2.3.4)") before it sends anything, so requiring that
    ...                line accepts a resolved host whose replies are dropped (ICMP is filtered on
    ...                plenty of networks) while still catching the one fault that silently breaks
    ...                every chain-backed suite. Matching known error strings instead would pass
    ...                anything unexpected, which is how the first version of this quietly passed
    ...                when adb could not reach the device at all.
    ...
    ...                Local runs only — a BrowserStack device is not reachable over adb.
    IF    not ${NETWORK_PREFLIGHT}    RETURN
    # Separate check so "device is gone" cannot be reported as a DNS fault, and so a probe that
    # never reached the device cannot be read as a healthy one.
    ${state}=    Run Process    ${ANDROID_ADB}    -s    ${ANDROID_DEVICE_UDID}    get-state
    ...    stderr=STDOUT
    IF    ${state.rc} != 0
        ${adb_hint}=    Catenate
        ...    adb cannot reach device '${ANDROID_DEVICE_UDID}', so the device's DNS could not be
        ...    checked and the session is about to fail anyway. Connect the device (or fix
        ...    ANDROID_DEVICE_UDID) and re-run. adb said: ${state.stdout}
        Fail    ${adb_hint}
    END
    FOR    ${host}    IN    @{NETWORK_PREFLIGHT_HOSTS}
        ${probe}=    Run Process    ${ANDROID_ADB}    -s    ${ANDROID_DEVICE_UDID}    shell
        ...    ping    -c    1    -W    2    ${host}    stderr=STDOUT
        ${resolved}=    Run Keyword And Return Status
        ...    Should Match Regexp    ${probe.stdout}    (?im)^PING .*\\(
        IF    not ${resolved}
            ${hint}=    Catenate
            ...    The device cannot resolve ${host}, so every chain-backed test will fail with a
            ...    network error while the app still looks fine. Point the device at a working
            ...    resolver, e.g.
            ...    `adb shell settings put global private_dns_mode hostname` and
            ...    `adb shell settings put global private_dns_specifier dns.google`,
            ...    then re-run. Set NETWORK_PREFLIGHT=0 to skip this check.
            ...    adb said: ${probe.stdout}
            Fail    ${hint}
        END
    END

Open Local Session
    [Documentation]    Opens a local UiAutomator2 session against a connected device.
    ...
    ...                State is managed HERE via adb, not by Appium: an Expo development client
    ...                boots to its launcher rather than the app unless the launch intent carries
    ...                the Metro URL, and letting Appium reset/relaunch loses that URL. So we wipe
    ...                (when asked), re-apply the dev-client preferences, launch on the Metro URL
    ...                ourselves, and have Appium simply ATTACH (noReset + autoLaunch=false).
    [Arguments]    ${reset}=${False}
    Assert Device Can Reach Pera Api
    Launch Expo Dev Client At Metro    reset=${reset}
    Open Application    ${APPIUM_SERVER_URL}
    ...    platformName=Android
    ...    automationName=UiAutomator2
    ...    deviceName=${ANDROID_DEVICE_NAME}
    ...    udid=${ANDROID_DEVICE_UDID}
    ...    appPackage=${APP_PACKAGE}
    ...    appActivity=${APP_ACTIVITY}
    ...    autoLaunch=${EXPO_AUTO_LAUNCH}
    ...    autoGrantPermissions=${True}
    ...    noReset=${True}
    ...    fullReset=${False}
    ...    newCommandTimeout=${300}
    ...    adbExecTimeout=${60000}
    ...    uiautomator2ServerInstallTimeout=${120000}
    ...    skipDeviceInitialization=${SKIP_APPIUM_INIT}
    ...    skipServerInstallation=${SKIP_APPIUM_INIT}
    ...    disableWindowAnimation=${True}
    ...    ignoreHiddenApiPolicyError=${True}
    Set Global Variable    ${SESSION_OPEN}    ${True}
    Prepare Expo Dev Client If Present

Prepare Expo Dev Client If Present
    [Documentation]    Local installs are often Expo development clients. Connect to Metro,
    ...                dismiss the first-run developer-menu intro, then return to the app UI.
    IF    '${TEST_TARGET}' != 'local'    RETURN
    ${on_launcher}=    Run Keyword And Return Status
    ...    Wait Until Page Contains    Development Build    timeout=10s
    Return From Keyword If    not ${on_launcher}
    Click Element    xpath=//android.widget.EditText
    Clear Text    xpath=//android.widget.EditText
    Input Text    xpath=//android.widget.EditText    ${EXPO_DEV_SERVER_URL}
    Click Element    xpath=//*[@text='Connect']
    Wait Until Page Contains    developer menu    timeout=120s
    ${continue}=    Run Keyword And Return Status
    ...    Wait Until Page Contains    Continue    timeout=15s
    Run Keyword If    ${continue}    Click Element    xpath=//*[@text='Continue']
    Run Keyword If    ${continue}    Sleep    2s
    Robust Back
    Sleep    3s

Wait For Welcome Screen
    [Documentation]    Cold app launch on a loaded CI device can take well over 30s to render the
    ...                welcome screen (native start + JS bundle + first paint), which intermittently
    ...                failed "onboarding_create_wallet_button did not appear in 30s". Wait
    ...                generously for either welcome CTA; if it still hasn't appeared, relaunch once
    ...                (a cold start can occasionally fail to foreground) and wait again. This is a
    ...                launch-timing safeguard, not a genuine app assertion.
    ${ready}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${CREATE_WALLET_BUTTON}    timeout=60s
    Return From Keyword If    ${ready}
    Run Keyword And Ignore Error    Terminate Application    ${STAGING_BUNDLE_ID}
    Sleep    2s
    Run Keyword And Ignore Error    Activate Application    ${STAGING_BUNDLE_ID}
    Wait Until Page Contains Element    ${CREATE_WALLET_BUTTON}    timeout=60s

Handle Terms Gate If Present
    [Documentation]    Tapping Create/Import on a fresh install opens a Terms & Conditions bottom
    ...                sheet that must be accepted before the flow proceeds. Tolerant no-op once the
    ...                current terms version is already accepted.
    ...
    ...                ${timeout} is an argument, not a constant, because this keyword is called in
    ...                two very different places. Right after a Create/Import tap the sheet is
    ...                genuinely expected, and on a cold, freshly wiped install it renders the full
    ...                legal document and can take well over 8s to appear — so those callers pass a
    ...                generous value. But it is ALSO called on every pass of the welcome/home
    ...                overlay sweep, where the gate is NOT up; there a 30s wait per pass turned a
    ...                60-pass sweep into a 30-minute hang that was SIGTERMed and read as a product
    ...                crash. Those callers take the short default so an absent gate costs seconds.
    [Arguments]    ${timeout}=4s
    ${shown}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${TERMS_AGREE_BUTTON}    timeout=${timeout}
    Return From Keyword If    not ${shown}
    # Let the sheet finish animating in before tapping. The element enters the tree while it is
    # still sliding up, so a tap at its final coordinates lands on the BACKDROP instead — which
    # dismisses the gate without accepting it and silently drops you back on welcome.
    Sleep    3s
    FOR    ${i}    IN RANGE    3
        Run Keyword And Ignore Error    Click Element Center    ${TERMS_AGREE_BUTTON}
        Sleep    2s
        ${still_up}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${TERMS_AGREE_BUTTON}
        Return From Keyword If    not ${still_up}
        Sleep    1s
    END

Grant Runtime Permissions
    [Documentation]    Pre-grants the runtime permissions the app asks for on a first launch.
    ...
    ...                appium:autoGrantPermissions only runs when the session starts; the app asks
    ...                for POST_NOTIFICATIONS a moment later, and on a freshly wiped install the
    ...                system dialog then sits on top of onboarding and blocks every suite. Granting
    ...                up front removes the dialog instead of racing it. Best-effort: a permission
    ...                the manifest doesn't declare simply fails and is ignored.
    FOR    ${perm}    IN
    ...    android.permission.POST_NOTIFICATIONS
    ...    android.permission.CAMERA
    ...    android.permission.READ_MEDIA_IMAGES
        Run Keyword And Ignore Error    Run Process    ${ANDROID_ADB}    -s    ${ANDROID_DEVICE_UDID}
        ...    shell    pm    grant    ${APP_PACKAGE}    ${perm}    stderr=STDOUT
    END

Hide Dev Menu Fab
    [Documentation]    Turns off expo-dev-menu's floating "Tools" bubble.
    ...
    ...                The bubble is an overlay drawn above the app, and it sits exactly on top of
    ...                the Menu tab's header gear (menu_settings_button, bounds [954,176][1017,239]
    ...                vs the bubble's [937,209][1005,277]). Tapping the gear then opens the React
    ...                Native dev menu instead of app Settings, so the test fails on a locator that
    ...                is genuinely present. Writing showFab=false is possible without root because
    ...                a dev client is debuggable, so `run-as` can reach its shared_prefs.
    ...                Best-effort: a release build has no such prefs file and needs no fix.
    ${prefs}=    Set Variable
    ...    /data/data/${APP_PACKAGE}/shared_prefs/expo.modules.devmenu.sharedpreferences.xml
    ${xml}=    Catenate    SEPARATOR=
    ...    <?xml version='1.0' encoding='utf-8' standalone='yes' ?>
    ...    <map>
    ...    <boolean name="isOnboardingFinished" value="true" />
    ...    <boolean name="showsAtLaunch" value="false" />
    ...    <boolean name="showFab" value="false" />
    ...    </map>
    # After `pm clear` the data dir is empty and shared_prefs/ does not exist yet, so the write
    # silently failed and the bubble came back on exactly the runs that needed it gone.
    Run Keyword And Ignore Error    Run Process    ${ANDROID_ADB}    -s    ${ANDROID_DEVICE_UDID}
    ...    shell    run-as ${APP_PACKAGE} mkdir -p /data/data/${APP_PACKAGE}/shared_prefs
    ...    stderr=STDOUT
    Run Keyword And Ignore Error    Run Process    ${ANDROID_ADB}    -s    ${ANDROID_DEVICE_UDID}
    ...    shell    run-as ${APP_PACKAGE} sh -c 'cat > ${prefs}'    stdin=${xml}    stderr=STDOUT

Launch Expo Dev Client At Metro
    [Documentation]    Starts the dev client already pointed at Metro, before the Appium session.
    ...
    ...                This cannot be done with appium:optionalIntentArguments: Appium builds
    ...                `am start -n <pkg>/<activity> -a MAIN -c LAUNCHER` and appends the extra
    ...                args, so the pinned component and LAUNCHER category win and the dev-client
    ...                VIEW url is ignored — the app opens on the launcher's project list instead.
    ...                Launching it ourselves and attaching with autoLaunch=false is what actually
    ...                lands in the JS app. No-op unless EXPO_DEV_CLIENT_SCHEME is set.
    ...
    ...                `reset` wipes app data first. That is safe here precisely because the URL is
    ...                supplied by the intent rather than read from the client's saved state — which
    ...                is why the wipe has to be paired with this launch and not left to Appium.
    [Arguments]    ${reset}=${False}
    IF    '${EXPO_DEV_CLIENT_SCHEME}' == ''    RETURN
    Run Process    ${ANDROID_ADB}    -s    ${ANDROID_DEVICE_UDID}    shell    am    force-stop
    ...    ${APP_PACKAGE}    stderr=STDOUT
    IF    ${reset}
        Run Process    ${ANDROID_ADB}    -s    ${ANDROID_DEVICE_UDID}    shell    pm    clear
        ...    ${APP_PACKAGE}    stderr=STDOUT
        Sleep    2s
    END
    # Every launch, not only after a reset: the data may have been wiped by something other than
    # this keyword (a previous suite, or by hand), and an ungranted POST_NOTIFICATIONS puts a SYSTEM
    # dialog in front of the app. No app locator can see past it, so the readiness wait just times
    # out with the app apparently blank. Granting is idempotent and costs nothing.
    Grant Runtime Permissions
    Sleep    1s
    # After a wipe the dev-menu preferences are gone too, so re-apply them before launching.
    Hide Dev Menu Fab
    Run Process    ${ANDROID_ADB}    -s    ${ANDROID_DEVICE_UDID}    shell    am    start
    ...    -a    android.intent.action.VIEW    -d    ${EXPO_DEV_CLIENT_URL}    stderr=STDOUT
    # The dev client fetches and evaluates the whole bundle before the first RN view exists.
    Sleep    ${EXPO_DEV_CLIENT_BOOT_WAIT}

Click Element Center
    [Documentation]    Taps the centre of an element by coordinates.
    ...
    ...                Some RN nodes accept a raw tap but not AppiumLibrary's Click Element: on the
    ...                T&C gate the agree button is a clickable ViewGroup that Click Element reports
    ...                as clicked while nothing happens, whereas an `input tap` on the same centre
    ...                advances the flow immediately. Use where a click is silently swallowed.
    [Arguments]    ${locator}
    Wait Until Page Contains Element    ${locator}    timeout=30s
    ${loc}=    Get Element Location    ${locator}
    ${size}=    Get Element Size    ${locator}
    # $loc / $size (no braces) pass the Python objects into Evaluate. With ${loc}['x'] Robot does
    # its OWN item lookup first and the key becomes the literal "'x'" including quotes, which fails
    # with "Dictionary has no key ''x''" — silently, when wrapped in Run Keyword And Ignore Error.
    ${x}=    Evaluate    int($loc['x']) + int($size['width']) // 2
    ${y}=    Evaluate    int($loc['y']) + int($size['height']) // 2
    # Tap With Positions, not Click Element At Coordinates: the latter does not exist in
    # AppiumLibrary 3.x. Positions are passed as a single (x, y) tuple.
    ${point}=    Evaluate    [(${x}, ${y})]
    Tap With Positions    ${300}    @{point}

Dismiss Dev Launcher Overlays If Present
    [Documentation]    Steps past expo-dev-launcher's first-run screens.
    ...
    ...                `pm clear` wipes the dev client's own preferences along with the app's, so a
    ...                wiped install replays its intro ("Continue") and then opens the React Native
    ...                dev menu ("Close") before the app is reachable. Writing the preferences back
    ...                does not help: the wipe happens after, and the shared_prefs directory does
    ...                not exist until the client has run once. Stepping through the two screens is
    ...                deterministic and needs no root. No-op on a release build.
    ...
    ...                Gated on a launcher-only marker: the app has its own "Continue" and "Close"
    ...                controls, and clicking those mid-flow derails whatever screen the suite is
    ...                actually on — which is worse than the overlay this is meant to clear.
    FOR    ${i}    IN RANGE    3
        ${on_launcher}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${DEV_LAUNCHER_MARKER}
        Return From Keyword If    not ${on_launcher}
        ${intro}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${DEV_LAUNCHER_CONTINUE}
        IF    ${intro}
            common.Click If Present    ${DEV_LAUNCHER_CONTINUE}
            Sleep    5s
        END
        ${menu}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${DEV_MENU_CLOSE}
        IF    ${menu}
            common.Click If Present    ${DEV_MENU_CLOSE}
            Sleep    3s
        END
        Return From Keyword If    not ${intro} and not ${menu}
    END

Dismiss LogBox If Present
    [Documentation]    Closes React Native's full-screen LogBox error overlay.
    ...
    ...                A development build renders any console.error as a full-screen overlay, and
    ...                a freshly wiped install reliably produces one (bootstrapPasskeyAutofill logs
    ...                "Master key not found" when there is no keystore yet). It covers onboarding,
    ...                so every suite fails in setup on an element that is simply behind it.
    ...                Release builds have no LogBox and this is a no-op.
    FOR    ${i}    IN RANGE    3
        ${shown}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${LOGBOX_DISMISS}
        Return From Keyword If    not ${shown}
        common.Click If Present    ${LOGBOX_DISMISS}
        Sleep    1s
    END

Navigate To Known State
    [Documentation]    Bounded recovery from a screen or sheet left behind by an earlier test.
    ...                Local runs keep app data between suites (see Open Local Session), so a suite
    ...                can otherwise start on whatever screen the previous one stranded — which
    ...                shows up as "account_selection_button did not appear" in Suite Setup rather
    ...                than as a failure in the suite that actually caused it.
    ...                Android analog of the iOS keyword of the same name.
    FOR    ${i}    IN RANGE    12
        # Retried inside the loop, not once up front: the overlay is raised by an async bootstrap
        # error, so it can appear a second or two AFTER the app is launched.
        Dismiss LogBox If Present
        ${home}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${ACCOUNT_SELECTION_BUTTON}
        ${welcome}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${CREATE_WALLET_BUTTON}
        IF    ${home} or ${welcome}    RETURN
        Run Keyword And Ignore Error    Robust Back
        Sleep    1s
    END
    # Back-stepping alone is not enough: if the previous suite stranded the app somewhere
    # Back cannot leave (a stuck full-screen layer, a crashed JS bundle), 12 presses
    # change nothing and this keyword used to return quietly - the caller then failed 30s
    # later with "account_selection_button did not appear", blaming the innocent suite.
    # That is exactly how SwapTest lost all 33 tests to one Suite Setup on 2026-08-20.
    # Relaunching is the one recovery that always yields a known state.
    Log    Navigate To Known State: back-stepping failed; relaunching the app    level=WARN
    Run Keyword And Ignore Error    Terminate Application    ${STAGING_BUNDLE_ID}
    Sleep    2s
    Run Keyword And Ignore Error    Activate Application    ${STAGING_BUNDLE_ID}
    Sleep    5s
    Run Keyword And Ignore Error    Dismiss LogBox If Present
    FOR    ${j}    IN RANGE    8
        ${home2}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${ACCOUNT_SELECTION_BUTTON}
        ${welcome2}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${CREATE_WALLET_BUTTON}
        IF    ${home2} or ${welcome2}    RETURN
        Sleep    3s
    END

Dismiss System Permission Dialog If Present
    [Documentation]    Accepts an Android runtime-permission dialog if one is up.
    ...                Backstop for Grant Runtime Permissions: a dialog raised before the grant
    ...                landed is a SYSTEM window, so no app locator can see past it.
    ${shown}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${SYSTEM_PERMISSION_ALLOW}
    Return From Keyword If    not ${shown}
    common.Click If Present    ${SYSTEM_PERMISSION_ALLOW}
    Sleep    2s

Wait For Element Tolerating LogBox
    [Documentation]    Waits for an element, clearing LogBox overlays that appear while waiting.
    ...
    ...                A development build turns any logger.error into a full-screen overlay, and
    ...                the app logs HANDLED errors — a failed mainnet request during multisig
    ...                creation, for instance. The screen transition happens behind the overlay, so
    ...                the wait fails on an element that did in fact arrive. Release builds have no
    ...                LogBox and this behaves like a plain wait.
    [Arguments]    ${locator}    ${timeout}=20s    ${passes}=10
    FOR    ${i}    IN RANGE    ${passes}
        Dismiss LogBox If Present
        ${found}=    Run Keyword And Return Status
        ...    Page Should Contain Element    ${locator}
        Return From Keyword If    ${found}
        Sleep    2s
    END
    Wait Until Page Contains Element    ${locator}    timeout=${timeout}

Wait For App Ready
    [Documentation]    Waits until the app is showing a state we recognise: welcome or home.
    ...
    ...                A fixed sleep after launch is not enough on a development client. After a
    ...                data wipe it has no cached bundle, so the first load fetches and evaluates
    ...                the whole thing — minutes, not the ~35s the launch step allows — and the
    ...                welcome wait then expires before the app has painted anything. Overlays are
    ...                cleared on every pass because the dev-launcher intro, the RN dev menu and a
    ...                LogBox error can each appear part-way through that load.
    [Arguments]    ${timeout_passes}=60
    ${miss}=    Set Variable    ${0}
    FOR    ${i}    IN RANGE    ${timeout_passes}
        # Check first whether the app is even running. A clean-install startup crash leaves the
        # BrowserStack wrapper (or the launcher) in front, and running the whole dismiss-and-locate
        # pass against that dead screen just burns each keyword's timeout — roughly 80s a pass — so a
        # crash took ten minutes to surface as a vague "never reached welcome". Detecting it up front
        # lets a crashed build fail in well under a minute with a message that names the cause, and
        # costs a healthy launch only one extra Get Source per pass until welcome appears. Three
        # CONSECUTIVE misses are required (the counter resets below on any live pass), so a one-off
        # transient — a relaunch flicker, a Get Source that catches the home screen mid-swap — never
        # trips it. A clean-install startup crash is precisely what the release gate exists to catch.
        ${crashed}=    App Appears To Have Crashed
        IF    ${crashed}
            ${miss}=    Evaluate    $miss + 1
            IF    ${miss} >= 3
                Fail
                ...    App under test (${APP_PACKAGE}) is not running after launch — the device fell back to the BrowserStack wrapper/launcher, so the app crashed on a clean install before drawing any UI. This is an app startup crash, not a locator miss: pull the session devicelogs and search for 'FATAL EXCEPTION'.
            END
        ELSE
            ${miss}=    Set Variable    ${0}
            Dismiss System Permission Dialog If Present
            Dismiss Dev Launcher Overlays If Present
            Dismiss LogBox If Present
            # The PIN prompt, the banners carousel and the T&C gate each cover both landmarks, so
            # without clearing them this polls for three minutes against a screen it can never
            # recognise and then fails as though the app never started — the whole of RekeyTest and
            # OnrampTest went down that way in one run.
            Run Keyword And Ignore Error    Dismiss PIN Prompt If Present
            Run Keyword And Ignore Error    Dismiss Analytics Consent If Present
            Run Keyword And Ignore Error    Dismiss Blocking Overlays
            Run Keyword And Ignore Error    Dismiss Banners Carousel Modal If Present
            Run Keyword And Ignore Error    Dismiss Analytics Consent If Present
            Run Keyword And Ignore Error    Dismiss Blocking Overlays
            Run Keyword And Ignore Error    Handle Terms Gate If Present
            ${welcome}=    Run Keyword And Return Status
            ...    Page Should Contain Element    ${CREATE_WALLET_BUTTON}
            ${home}=    Run Keyword And Return Status
            ...    Page Should Contain Element    ${ACCOUNT_SELECTION_BUTTON}
            Return From Keyword If    ${welcome} or ${home}
        END
        # A wedged app never recovers by waiting; relaunch once, halfway through the budget.
        ${halfway}=    Evaluate    int(${timeout_passes} / 2)
        IF    ${i} == ${halfway}
            Run Keyword And Ignore Error    Terminate Application    %{APP_PACKAGE=com.algorand.perarn.staging}
            Sleep    2s
            Run Keyword And Ignore Error    Activate Application    %{APP_PACKAGE=com.algorand.perarn.staging}
            Sleep    3s
        END
        Sleep    3s
    END
    Fail    App did not reach welcome or home within ${timeout_passes} passes

App Appears To Have Crashed
    [Documentation]    True only when the app under test is gone AND the device has fallen back to the
    ...                BrowserStack wrapper or the launcher — the signature of a startup crash that
    ...                left no UI. Uses Get Source, the one introspection that works on every
    ...                BrowserStack Appium node (mobile: queryAppState is rejected as unknown on some).
    ...                Deliberately conservative: a missing app package alone is NOT a crash, because a
    ...                system permission dialog or a slow splash also hides it — the wrapper or the
    ...                launcher must be in front before we call it a crash, so a live-but-busy app is
    ...                never failed by mistake.
    ${status}    ${src}=    Run Keyword And Ignore Error    Get Source
    Return From Keyword If    '${status}' != 'PASS'    ${False}
    ${alive}=    Evaluate    "com.algorand" in $src
    ${gone_to_shell}=    Evaluate    ("com.android.browserstack" in $src) or ("launcher" in $src.lower())
    ${crashed}=    Evaluate    (not $alive) and $gone_to_shell
    RETURN    ${crashed}

Setup Test Account
    [Documentation]    Creates or imports a test account and lands on the account screen.
    [Arguments]    ${account_type}=create
    Wait For App Ready
    Navigate To Known State
    # Cold app launch on a loaded CI device can take >10s to render the welcome screen; a too-short
    # detect window would wrongly conclude "not on welcome" and take the else branch. 40s tolerates
    # cold start on a fresh install (welcome always appears); an already-onboarded relaunch simply
    # waits it out then falls through to the else.
    ${on_welcome}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${CREATE_WALLET_BUTTON}    timeout=40s
    IF    ${on_welcome} and '${account_type}' == 'create'
        Create New Test Account
    ELSE IF    ${on_welcome} and '${account_type}' == 'import'
        Import Test Account
    ELSE
        Reach Home Or Relaunch
    END

Reach Home Or Relaunch
    [Documentation]    Land on Home, recovering once by relaunch if the first attempt misses.
    ...
    ...                This runs in Suite Setup, so a bare wait that throws fails every case in the
    ...                suite rather than one: a single slow Home render took SettingsTest to 0/20
    ...                while the identical setup passed in four other suites the same run. A residual
    ...                sheet or overlay covering Home produces the same miss, and a relaunch clears
    ...                both — the recovery the swap teardown already relies on.
    Run Keyword And Ignore Error    Dismiss PIN Prompt If Present
    Run Keyword And Ignore Error    Dismiss Analytics Consent If Present
    Run Keyword And Ignore Error    Dismiss Blocking Overlays
    Run Keyword And Ignore Error    Dismiss Banners Carousel Modal If Present
    Run Keyword And Ignore Error    Dismiss Analytics Consent If Present
    Run Keyword And Ignore Error    Dismiss Blocking Overlays
    ${ok}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=30s
    # A late prompt can cover Home after it renders; sweep and re-check before paying for a
    # relaunch, which costs minutes and loses the wallet state the suite just built.
    IF    not ${ok}
        Run Keyword And Ignore Error    Dismiss Blocking Overlays
        ${ok}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=10s
    END
    IF    not ${ok}
        Run Keyword And Ignore Error    Terminate Application    %{APP_PACKAGE=com.algorand.perarn.staging}
        Sleep    2s
        Run Keyword And Ignore Error    Activate Application    %{APP_PACKAGE=com.algorand.perarn.staging}
        Sleep    3s
        Run Keyword And Ignore Error    Dismiss PIN Prompt If Present
        Run Keyword And Ignore Error    Dismiss Analytics Consent If Present
        Run Keyword And Ignore Error    Dismiss Blocking Overlays
        Run Keyword And Ignore Error    Dismiss Banners Carousel Modal If Present
        Run Keyword And Ignore Error    Dismiss Analytics Consent If Present
        Run Keyword And Ignore Error    Dismiss Blocking Overlays
        Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=40s
    END

Create New Test Account
    [Documentation]    Creates a new wallet and lands on Home. account_screen is a PWScreen
    ...                (accessible:false) — invisible to the Android accessibility tree — so we
    ...                dismiss the PIN prompt (it covers Home ~3s after creation) and confirm
    ...                Home via account_selection_button (accessible:true) instead.
    # Retried as a unit: the T&C gate is animated, and a tap that lands on its backdrop dismisses
    # it without accepting — leaving us back on welcome with nothing to wait for. Re-tapping Create
    # re-raises the gate, so one more pass recovers instead of failing the whole suite.
    FOR    ${attempt}    IN RANGE    3
        Wait Until Page Contains Element    ${CREATE_WALLET_BUTTON}    timeout=30s
        Click Element    ${CREATE_WALLET_BUTTON}
        Handle Terms Gate If Present    timeout=30s
        Dismiss LogBox If Present
        ${reached}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${ACCOUNT_NAME_INPUT}    timeout=25s
        IF    ${reached}    BREAK
        Log    Create-wallet attempt ${attempt} did not reach the name screen; retrying    WARN
    END
    Wait Until Page Contains Element    ${ACCOUNT_NAME_INPUT}    timeout=30s
    Input Text    ${ACCOUNT_NAME_INPUT}    Test Account
    Wait Until Page Contains Element    ${ACCOUNT_NAME_FINISH_BUTTON}    timeout=30s
    # Not a bare Click: the naming form grew a networks section below the input
    # (isChoosingNetworks = networkRows.length > 1, true for any multi-chain wallet), so
    # Finish can sit below the fold. Appium calls a below-viewport element clickable and the
    # tap lands on the system nav bar, pressing HOME.
    Tap Element Onscreen    ${ACCOUNT_NAME_FINISH_BUTTON}
    Dismiss PIN Prompt If Present
    Dismiss Banners Carousel Modal If Present
    # Not a bare wait any more. On alpha.2 a device probe showed Home rendering four seconds after
    # Finish WITH the analytics consent prompt already over it, and this keyword never declined that
    # prompt - so a single 30s wait that lost the race failed SUITE SETUP and took all ten cases of
    # CloudBackupTest with it. Sweep whatever arrived late, then re-check; only then give up.
    FOR    ${i}    IN RANGE    3
        ${home}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=15s
        IF    ${home}    RETURN
        Log    Home not up after wallet creation (pass ${i}); sweeping late prompts    level=WARN
        Run Keyword And Ignore Error    Dismiss Analytics Consent If Present
        Run Keyword And Ignore Error    Dismiss PIN Prompt If Present
        Run Keyword And Ignore Error    Dismiss Banners Carousel Modal If Present
        Run Keyword And Ignore Error    Dismiss Blocking Overlays
    END
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=20s

Import Test Account
    [Documentation]    Imports an account using the 25-word mnemonic from environment.
    Wait Until Page Contains Element    ${IMPORT_WALLET_BUTTON}    timeout=30s
    Click Element    ${IMPORT_WALLET_BUTTON}
    Handle Terms Gate If Present    timeout=30s
    # Recent builds insert an ImportAccountOptions screen (choose "recover wallet") between the
    # Import button and the algo25/universal option sheet. Tolerant: click it if shown, then
    # re-check the terms gate (it can surface here instead), else proceed straight to algo25.
    ${recover_shown}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${IMPORT_OPTION_RECOVER_WALLET}    timeout=15s
    IF    ${recover_shown}
        Click Element    ${IMPORT_OPTION_RECOVER_WALLET}
        Handle Terms Gate If Present    timeout=30s
    END
    Wait Until Page Contains Element    ${IMPORT_OPTIONS_ALGO25_BUTTON}    timeout=30s
    Click Element    ${IMPORT_OPTIONS_ALGO25_BUTTON}
    # Recent builds route through an ImportInfo screen (a "Recover" CTA) before the word-entry
    # screen. Tolerant: click it if shown, else proceed straight to the passphrase fields.
    ${info_shown}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${IMPORT_INFO_RECOVER_BUTTON}    timeout=15s
    IF    ${info_shown}    Click Element    ${IMPORT_INFO_RECOVER_BUTTON}
    Wait Until Page Contains Element    ${PASSPHRASE_INPUT_0}    timeout=30s
    Input Text    ${PASSPHRASE_INPUT_0}    ${MNEMONIC_25_WORD}
    Wait Until Page Contains Element    ${IMPORT_BUTTON}    timeout=30s
    Click Element    ${IMPORT_BUTTON}
    Wait Until Page Contains Element    ${ACCOUNT_NAME_FINISH_BUTTON}    timeout=30s
    # Not a bare Click: the naming form grew a networks section below the input
    # (isChoosingNetworks = networkRows.length > 1, true for any multi-chain wallet), so
    # Finish can sit below the fold. Appium calls a below-viewport element clickable and the
    # tap lands on the system nav bar, pressing HOME.
    Tap Element Onscreen    ${ACCOUNT_NAME_FINISH_BUTTON}
    Dismiss PIN Prompt If Present
    Dismiss Banners Carousel Modal If Present
    # Not a bare wait any more. On alpha.2 a device probe showed Home rendering four seconds after
    # Finish WITH the analytics consent prompt already over it, and this keyword never declined that
    # prompt - so a single 30s wait that lost the race failed SUITE SETUP and took all ten cases of
    # CloudBackupTest with it. Sweep whatever arrived late, then re-check; only then give up.
    FOR    ${i}    IN RANGE    3
        ${home}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=15s
        IF    ${home}    RETURN
        Log    Home not up after wallet creation (pass ${i}); sweeping late prompts    level=WARN
        Run Keyword And Ignore Error    Dismiss Analytics Consent If Present
        Run Keyword And Ignore Error    Dismiss PIN Prompt If Present
        Run Keyword And Ignore Error    Dismiss Banners Carousel Modal If Present
        Run Keyword And Ignore Error    Dismiss Blocking Overlays
    END
    Wait Until Page Contains Element    ${ACCOUNT_SELECTION_BUTTON}    timeout=20s

Dismiss PIN Prompt If Present
    [Documentation]    Dismisses the "Increase your security with a PIN" prompt that appears
    ...                ~3s after wallet creation/import. Taps "Don't ask again" (persists
    ...                suppression). No-op if not shown.
    # Polled, not waited on. A blocking 20s wait is paid IN FULL on the build where the prompt
    # never appears at all (alpha.2 raises no PIN prompt), and this keyword runs in the setup of
    # every suite - so the common case was the expensive one. The poll returns the instant the
    # prompt shows and costs ~8s at worst instead of 20s.
    FOR    ${i}    IN RANGE    8
        ${shown}=    common.Element Is Present    ${PIN_DONT_ASK_BUTTON}
        IF    ${shown}    BREAK
        Sleep    1s
    END
    IF    ${shown}
        # Tolerate the click: the prompt can auto-dismiss between the check above and the tap,
        # and a vanished prompt is the outcome this keyword wanted anyway.
        common.Click If Present    ${PIN_DONT_ASK_BUTTON}
        Sleep    1s
    END

Dismiss Banners Carousel Modal If Present
    [Documentation]    v7.0.2+ pops a full-screen promo "banners carousel" modal over Home after the
    ...                first wallet creation (remote-config announcement, e.g. "This is a test"). It
    ...                covers account_selection_button, so the Home wait times out unless it is closed.
    ...                Tap the X if present; no-op when absent (later launches / suppressed).
    # Polled for the same reason as the PIN prompt: on builds that never raise the carousel the
    # blocking wait was pure cost in every suite setup.
    FOR    ${i}    IN RANGE    5
        ${shown}=    common.Element Is Present    ${BANNERS_CAROUSEL_MODAL_CLOSE}
        IF    ${shown}    BREAK
        Sleep    1s
    END
    IF    ${shown}
        Run Keyword And Ignore Error    Click Element    ${BANNERS_CAROUSEL_MODAL_CLOSE}
        Sleep    1s
    END
    # v7.1.0-rc.2 replaced/【supplemented】 the carousel with an in-page banner strip on Home:
    # home_banners_strip -> banner_card (banner_card_dismiss) and banner_prompt
    # (banner_prompt_close). Neither matches the old carousel close id, so nothing was
    # dismissed and the strip sat over account_selection_button - the account switcher then
    # never opened and account_menu_add_account_button timed out. That single gap accounted
    # for 25 failures in the 2026-08-20 rc.2 run. Dismiss each if present; no-op otherwise.
    FOR    ${closer}    IN    ${BANNER_PROMPT_CLOSE}    ${BANNER_CARD_DISMISS}
        ${present}=    common.Element Is Present    ${closer}
        IF    ${present}
            Run Keyword And Ignore Error    Click Element    ${closer}
            Sleep    1s
        END
    END

Robust Back
    [Documentation]    Android back navigation that survives BrowserStack's Appium-node variance.
    ...                AppiumLibrary's `Press Keycode 4` now routes through `mobile: pressKey`, which
    ...                older uiautomator2 driver nodes don't expose -> intermittent
    ...                `UnknownMethodException: Unknown mobile command "pressKey"` (a real CI flake:
    ...                back-nav in setups/teardowns silently no-ops, so the next Home-surface wait
    ...                times out and the whole shared-session suite cascades). `Go Back` uses
    ...                driver.back() (the always-supported endpoint). Try it first; only if it errors
    ...                fall back to Press Keycode 4 — so this is a strict superset of the old behaviour
    ...                (never worse, and fixes the flake wherever Go Back is available).
    ${ok}=    Run Keyword And Return Status    Go Back
    Run Keyword If    not ${ok}    Run Keyword And Ignore Error    Press Keycode    4

App Is In Foreground
    [Documentation]    True when the app - not the launcher - owns the screen.
    ...
    ...                Reads the package out of the page source rather than probing for some known
    ...                element. Element sentinels are unreliable for this: add_account_close_button
    ...                lives in the top toolbar, so ONE upward swipe scrolls it away and a check
    ...                built on it reports the app as gone while it is plainly still in front.
    ${src}=    Get Source
    ${fg}=    Evaluate    "com.algorand" in """${src}"""
    RETURN    ${fg}

Bring Element Onscreen
    [Documentation]    Scrolls ${locator} into the viewport and reports whether it got there.
    ...
    ...                Appium reports displayed=true and clickable=true for elements that lie
    ...                BELOW the screen: on the AddAccount screen
    ...                add_account_see_other_options_button measured bounds [0,2139][1080,2340]
    ...                on a 1080x2109 device - entirely off-screen. Click Element then taps its
    ...                centre at y=2239, which lands on the system navigation area and presses
    ...                HOME, so the app drops to the launcher and every later assertion fails as
    ...                if the app had crashed or the option had never rendered.
    ...
    ...                Presence and even `displayed` are therefore NOT enough to tap something.
    ...                Compare the element's own bounds against the window height instead.
    [Arguments]    ${locator}    ${max_swipes}=5
    ${h}=    Get Window Height
    FOR    ${i}    IN RANGE    ${max_swipes}
        ${present}=    Run Keyword And Return Status    Page Should Contain Element    ${locator}
        IF    not ${present}    RETURN    ${False}
        ${loc}=    Get Element Location    ${locator}
        ${size}=    Get Element Size    ${locator}
        ${bottom}=    Evaluate    ${loc}[y] + ${size}[height]
        ${onscreen}=    Evaluate    ${loc}[y] >= 0 and ${bottom} <= ${h}
        IF    ${onscreen}    RETURN    ${True}
        Log    ${locator} sits at y=${loc}[y]..${bottom} on a ${h}px screen; scrolling    level=WARN
        Swipe By Percent    50    75    50    45
        Sleep    1s
    END
    RETURN    ${False}

Tap Element Onscreen
    [Documentation]    Scrolls ${locator} fully into view, then taps it. Fails naming the geometry
    ...                rather than letting an off-screen tap hit the system nav bar - see
    ...                Bring Element Onscreen.
    [Arguments]    ${locator}    ${max_swipes}=5
    # Separate "absent" from "present but off-screen" BEFORE reporting. Bring Element Onscreen
    # returns False for both, and the single geometry message sent a real investigation down the
    # wrong path on 2026-10-06: a banner that the app had correctly chosen not to render at all was
    # reported as a scrolling problem, which cost a device run to disprove.
    ${present}=    Run Keyword And Return Status    Page Should Contain Element    ${locator}
    # One recovery attempt before declaring it absent: a first-run prompt may have appeared AFTER
    # the launch-time sweep and be covering the target. v7.2.0's analytics consent dialog does
    # exactly that - it is not on screen when the launch path checks for it, and arrives a few
    # seconds later, so a dismissal wired only into launch misses it and 154 cases then report
    # whichever element they wanted as missing. Sweeping here catches whatever arrives late,
    # including prompts that do not exist yet.
    IF    not ${present}
        Run Keyword And Ignore Error    Dismiss Blocking Overlays
        ${present}=    Element Is Present    ${locator}    3
    END
    Should Be True
    ...    ${present}
    ...    msg=${locator} is not present on this screen at all, and no dismissable overlay was covering it. This is NOT a scrolling problem - the element was never rendered, so check whether the app is meant to show it in this state before touching the test's geometry handling.
    ${ready}=    Bring Element Onscreen    ${locator}    ${max_swipes}
    Should Be True
    ...    ${ready}
    ...    msg=${locator} is present but could not be scrolled fully on-screen after ${max_swipes} swipes, so tapping it would hit the system navigation bar instead of the element
    Click Element    ${locator}

Swipe By Percent
    [Documentation]    Swipes between two points expressed as % of screen width/height —
    ...                device-independent. AppiumLibrary 3.x Swipe uses keyword-only args.
    [Arguments]    ${start_x_pct}    ${start_y_pct}    ${end_x_pct}    ${end_y_pct}    ${duration}=800
    ${w}=    Get Window Width
    ${h}=    Get Window Height
    ${sx}=    Evaluate    int(${w} * ${start_x_pct} / 100)
    ${sy}=    Evaluate    int(${h} * ${start_y_pct} / 100)
    ${ex}=    Evaluate    int(${w} * ${end_x_pct} / 100)
    ${ey}=    Evaluate    int(${h} * ${end_y_pct} / 100)
    Swipe    start_x=${sx}    start_y=${sy}    end_x=${ex}    end_y=${ey}    duration=${duration}

Close App
    [Documentation]    Closes the current application session.
    Close Application

Safe Screenshot
    [Documentation]    Capture a screenshot for diagnostics ONLY - never able to fail a test.
    ...
    ...                `Capture Page Screenshot` is instrumented by browserstack-sdk, whose
    ...                observability hook posts to collector-observability.browserstack.com. When
    ...                that endpoint blips the keyword raises
    ...                "Exception in function post_data -> HTTPSConnectionPool(...)" and, because
    ...                these calls sat unguarded, the failure propagated. On 2026-08-21 that took
    ...                out ContactsTest's Suite Setup and all 13 of its tests in the full run -
    ...                a suite that passes 13/13 standalone. A diagnostic aid must never decide
    ...                whether a test passes.
    Run Keyword And Ignore Error    Capture Page Screenshot

Tap Until Element Appears
    [Documentation]    Tap ${locator} and VERIFY ${expected} actually appears, retrying the pair.
    ...
    ...                A single unverified Click Element is the most common cause of a confusing
    ...                failure in this suite: the tap is reported as successful, nothing happens,
    ...                and the test then dies on a bare "did not appear" for an element that was
    ...                never going to arrive. Scrolls between attempts because several lists
    ...                (AddAccount's other-options) render the target below the fold.
    [Arguments]    ${locator}    ${expected}    ${attempts}=3    ${timeout}=10s
    Wait Until Page Contains Element    ${locator}    timeout=30s
    FOR    ${i}    IN RANGE    ${attempts}
        Run Keyword And Ignore Error    Click Element    ${locator}
        ${ok}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${expected}    timeout=${timeout}
        IF    ${ok}    RETURN
        Log    Tap ${i} on ${locator} did not reveal ${expected}; scrolling and retrying    level=WARN
        Run Keyword And Ignore Error    Swipe By Percent    50    70    50    40
        Sleep    1s
    END
    Safe Screenshot
    Fail
    ...    Tapped ${locator} ${attempts}x and ${expected} never appeared - not a bare timeout: the tap is landing but the UI is not responding, or ${expected} is genuinely absent on this build.

Scroll Until Element Present
    [Documentation]    Swipes up a scrollable screen until ${locator} ENTERS the accessibility tree,
    ...                then brings it fully on-screen and returns.
    ...
    ...                Different problem from Bring Element Onscreen, and the distinction cost a
    ...                device run on 2026-10-06. Bring Element Onscreen starts from
    ...                `Page Should Contain Element` and gives up immediately when the element is
    ...                absent - correct for a long screen that is fully rendered, useless for a
    ...                virtualised list where rows below the fold are not in the tree AT ALL until
    ...                scrolled. `settings_app_version` sits at the bottom of Settings and is
    ...                exactly that: FF-01 failed with "did not match any elements" on a row that
    ...                was simply not rendered yet.
    ...
    ...                Ends by putting the element genuinely on-screen, because presence is still
    ...                not enough to tap safely - a below-viewport row reports
    ...                displayed=true clickable=true and a tap on it hits the system navigation bar.
    [Arguments]    ${locator}    ${max_swipes}=8
    FOR    ${i}    IN RANGE    ${max_swipes}
        ${found}=    Run Keyword And Return Status    Page Should Contain Element    ${locator}
        IF    ${found}
            ${onscreen}=    Bring Element Onscreen    ${locator}    2
            IF    ${onscreen}    RETURN    ${True}
        END
        Swipe By Percent    50    75    50    35
        Sleep    0.6s
    END
    ${found}=    Run Keyword And Return Status    Page Should Contain Element    ${locator}
    Should Be True
    ...    ${found}
    ...    msg=${locator} never entered the accessibility tree after ${max_swipes} upward swipes. On a virtualised screen that means the row does not exist on this build, not that it is merely off-screen.
    ${onscreen}=    Bring Element Onscreen    ${locator}    3
    Should Be True
    ...    ${onscreen}
    ...    msg=${locator} is present but could not be scrolled fully on-screen; tapping it would hit the system navigation bar instead.
    RETURN    ${True}

Dismiss Analytics Consent If Present
    [Documentation]    v7.2.0 raises an analytics consent prompt ("Help improve Pera") over Home on
    ...                a fresh install. It covers the tab bar, so every later tap misses and the
    ...                suite reports whichever element it wanted - on v7.2.0-alpha.1 that was 154
    ...                failures naming menu_contacts_button, menu_settings_button and
    ...                swap-pay-input, none of which had changed.
    ...
    ...                DECLINE, not allow: a test run must not opt a device into analytics, and the
    ...                decline path is the one that leaves no state behind.
    ...
    ...                Tolerant by design - builds before v7.2.0 never show it.
    FOR    ${i}    IN RANGE    5
        ${shown}=    common.Element Is Present
        ...    xpath=//*[@resource-id='analytics_consent_prompt_decline_button' or @content-desc='analytics_consent_prompt_decline_button']
        IF    ${shown}    BREAK
        Sleep    1s
    END
    IF    not ${shown}    RETURN    ${False}
    Run Keyword And Ignore Error
    ...    Click Element
    ...    xpath=//*[@resource-id='analytics_consent_prompt_decline_button' or @content-desc='analytics_consent_prompt_decline_button']
    Sleep    1s
    RETURN    ${True}

Dismiss Blocking Overlays
    [Documentation]    Dismiss ANY first-run overlay sitting over Home, including ones that do not
    ...                exist yet.
    ...
    ...                Why generic. Every release has added a new one - the banners carousel in
    ...                v7.0, the T&C gate in PERA-4468, the analytics consent prompt in v7.2.0 -
    ...                and each time the whole suite broke until someone added another bespoke
    ...                keyword. v7.2.0-alpha.1 cost 154 failures naming menu_contacts_button,
    ...                menu_settings_button and swap-pay-input, none of which had changed: the
    ...                consent dialog was simply covering them.
    ...
    ...                So this matches on the SHAPE of a dismissal rather than on one known id.
    ...                Anything whose id ends in _decline_button, _close, _dismiss or _skip is a
    ...                way out of a prompt, whatever the prompt is called. Declining is chosen over
    ...                accepting on purpose: a test run must never opt a device into analytics or
    ...                marketing, and decline leaves no state behind.
    ...
    ...                Bounded: overlays can stack, but three rounds with nothing dismissed means
    ...                whatever is on screen is not a prompt and the caller should look at it.
    [Arguments]    ${rounds}=3
    FOR    ${i}    IN RANGE    ${rounds}
        ${hit}=    Set Variable    ${False}
        # ONE query, not four. Each substring() xpath is a full tree scan, and four of them per
        # round turned a cheap guard into the most expensive keyword in the suite - measured when
        # a 21-test validation took 38 minutes. Combined into a single expression.
        # The suffix list is the whole point - it must cover how this app says "no", not how one
        # prompt happened to say it. Measured misses: the v7.2.0 analytics dialog uses
        # _decline_button, the PIN prompt uses _dont_ask_button AND _not_now_button, carousels use
        # _close. A list that covers only the prompt in front of you is a list that breaks on the
        # next release, which is exactly what this keyword exists to stop.
        ${loc}=    Set Variable
        ...    xpath=//*[contains(@resource-id,'_decline_button') or contains(@resource-id,'_dont_ask_button') or contains(@resource-id,'_not_now_button') or contains(@resource-id,'_dismiss') or contains(@content-desc,'_decline_button') or contains(@content-desc,'_dont_ask_button') or contains(@content-desc,'_not_now_button') or contains(@content-desc,'_dismiss')]
        ${found}=    Element Is Present    ${loc}
        IF    ${found}
            ${tapped}=    Run Keyword And Return Status    Click Element    ${loc}
            IF    ${tapped}
                ${hit}=    Set Variable    ${True}
                Sleep    1s
            END
        END
        IF    not ${hit}    BREAK
    END

Assert Home Is Interactive
    [Documentation]    Fail ONCE, naming what is covering Home, instead of letting every later tap
    ...                miss and report a different missing element.
    ...
    ...                This is the guard that would have turned v7.2.0-alpha.1's 154 failures into
    ...                one line. The tab bar is the thing every suite needs; if it is absent after
    ...                the overlay sweep, something is on top of it, and the message says what.
    ...
    ...                The locator is LITERAL, not ${MENU_TAB}. That variable is defined in
    ...                locators/settings.resource and locators/stake.resource, neither of which
    ...                this file imports - so in any suite that imports common.resource without
    ...                one of those (AccountsExecutionTest, for one) the guard resolved to nothing
    ...                and failed on an undefined variable instead of reporting what it was built
    ...                to report. check_variable_scope.py has been naming it; a guard that fails on
    ...                its own variable is worse than no guard.
    [Arguments]    ${timeout}=30s
    ${menu_tab}=    Set Variable
    ...    xpath=//*[@resource-id='tab_menu_button' or @content-desc='tab_menu_button']
    ${ok}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${menu_tab}    timeout=${timeout}
    IF    ${ok}    RETURN    ${True}
    Dismiss Blocking Overlays
    ${ok}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${menu_tab}    timeout=10s
    IF    ${ok}    RETURN    ${True}
    ${src}=    Get Source
    ${prompts}=    Evaluate
    ...    sorted(set(__import__('re').findall(r'resource-id="([a-z_]*(?:prompt|consent|modal|sheet|banner|dialog)[a-z_]*)"', """${src}""")))[:6]
    Fail
    ...    The tab bar is not reachable after dismissing known overlays. Something is covering Home - candidates found on screen: ${prompts}. This is NOT a missing testID: add a dismissal for whichever of these is new, rather than changing the locator the failing case asked for.

Click If Present
    [Documentation]    Click ${locator} only when it is already in the tree, and never wait for it.
    ...
    ...                `Run Keyword And Ignore Error  Click Element` on a missing element is NOT
    ...                free: Click Element honours the Appium implicit timeout, so every blind
    ...                click on an absent element costs the full wait before being ignored.
    ...
    ...                Measured 2026-10-12: Return To Account Home makes three such calls per
    ...                teardown and accounted for 1855 of ~2300 seconds in a 21-test run - about
    ...                80% of the wall clock spent waiting for things that were deliberately
    ...                optional. Page Should Contain Element returns immediately, so the same
    ...                tolerance costs nothing when the element is absent.
    [Arguments]    ${locator}
    # Fast probe: Page Should Contain Element pays the full implicit timeout when the element is
    # absent, which is the common case here and the whole reason this keyword exists.
    ${present}=    Element Is Present    ${locator}
    IF    not ${present}    RETURN    ${False}
    # Same reason as the probe: a click that loses a race to a disappearing prompt is a TOLERATED
    # failure, and AppiumLibrary still takes an on-failure screenshot on the way out - about four
    # seconds each on BrowserStack.
    ${prev_failure_kw}=    Register Keyword To Run On Failure    No Operation
    ${ok}=    Run Keyword And Return Status    Click Element    ${locator}
    Register Keyword To Run On Failure    ${prev_failure_kw}
    RETURN    ${ok}

Element State Is
    [Documentation]    One immediate check of whether ${locator} is ${state}, with no retrying.
    ...
    ...                Expect Element replaces the deprecated Element Should Be * keywords, but it
    ...                is not a drop-in for a probe: it retries until its timeout, while the old
    ...                keywords answered once. A probe's caller is already deciding what to do with
    ...                a False, so retrying inside it only delays that decision.
    ...
    ...                retry_interval is deliberately EQUAL to timeout, and must stay >= it. The
    ...                retry loop sleeps the interval and only THEN re-checks the elapsed time, so
    ...                an interval of 0 does not mean "do not retry" - it spins, re-finding the
    ...                element until the timeout is up. Measured at 151032 finds in 0.1s against an
    ...                instant finder. Equal values give exactly one attempt, which is what the
    ...                keyword this replaced did, at a cost of ~10ms of dead time on a negative and
    ...                nothing at all when the state matches.
    ...
    ...                This does NOT make a negative answer cheap: the element finder still pays the
    ...                implicit Appium timeout, so a "no" costs the full wait. Element Is Visible Now
    ...                is the keyword that drops the timeout for the probe and restores it after.
    ...
    ...                ${state} is visible, not visible, enabled or disabled.
    [Arguments]    ${locator}    ${state}
    Expect Element    ${locator}    ${state}    timeout=0.01s    retry_interval=0.01s

Element Is Present
    [Documentation]    Fast presence probe: True/False in about a second, whatever the answer.
    ...
    ...                Both AppiumLibrary assertions pay the implicit timeout on the UNWANTED
    ...                outcome. `Page Should Contain Element` waits the full timeout when the
    ...                element is absent; `Page Should Not Contain Element` waits it when the
    ...                element is present. Wrapping either in Run Keyword And Return Status hides
    ...                the error, never the wait - which is why "cheap" probes dominate the clock.
    ...
    ...                Measured 2026-10-12, one 21-test run: Close Account Switcher 1009s over 9
    ...                calls (112s each, three negative probes per call), Page Should Contain
    ...                Element 496s over 128 calls. Dropping the timeout to 1s for the probe and
    ...                restoring it afterwards makes the answer cost the same either way.
    ...
    ...                Restores the previous timeout even when the probe throws, so a missing
    ...                element can never leave the suite running on a 1s timeout.
    ...
    ...                Also suppresses the on-failure screenshot for the duration of the probe.
    ...                AppiumLibrary runs `Capture Page Screenshot` on EVERY keyword failure, and a
    ...                probe whose answer is "no" IS a failure - caught by Run Keyword And Return
    ...                Status, but only after the screenshot has been taken. Measured on the 18-case
    ...                Cloud Backup run of 2026-10-14: 161 screenshots, 613 seconds, 37% of a
    ...                27-minute run, almost none of them from a case that actually failed. Making
    ...                probes cheap in query time while leaving this on simply moved the cost.
    [Arguments]    ${locator}    ${probe_timeout}=1
    ${old}=    Get Appium Timeout
    ${prev_failure_kw}=    Register Keyword To Run On Failure    No Operation
    Set Appium Timeout    ${probe_timeout}
    ${found}=    Run Keyword And Return Status    Page Should Contain Element    ${locator}
    Set Appium Timeout    ${old}
    Register Keyword To Run On Failure    ${prev_failure_kw}
    RETURN    ${found}

Element Is Absent
    [Documentation]    Inverse of Element Is Present, and just as fast. Prefer this over
    ...                `Page Should Not Contain Element` in loops: that assertion pays the full
    ...                implicit timeout every time the element is still there, which is exactly the
    ...                case a dismissal loop keeps hitting.
    [Arguments]    ${locator}    ${probe_timeout}=1
    ${found}=    Element Is Present    ${locator}    ${probe_timeout}
    ${absent}=    Evaluate    not ${found}
    RETURN    ${absent}

Wait For Element Clearing Overlays
    [Documentation]    Wait for ${locator}, and if it does not arrive, clear any prompt that may be
    ...                covering it and wait once more.
    ...
    ...                Plain `Wait Until Page Contains Element` cannot recover: it waits the full
    ...                timeout against a screen that a late prompt has covered, then fails naming
    ...                the element it wanted. On v7.2.0 that produced "menu_contacts_button did not
    ...                appear in 30 seconds" while the real blocker was the PIN security prompt,
    ...                which only appears AFTER the menu tab is tapped.
    ...
    ...                Use this in navigation keywords, where the tap that moves the app is exactly
    ...                what triggers the prompt.
    [Arguments]    ${locator}    ${timeout}=30s
    ${ok}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element    ${locator}    timeout=${timeout}
    IF    ${ok}    RETURN    ${True}
    Run Keyword And Ignore Error    Dismiss Blocking Overlays
    Wait Until Page Contains Element    ${locator}    timeout=15s
    RETURN    ${True}

Tap Until Screen Changes
    [Documentation]    Tap ${trigger} until ${expected} appears, clearing prompts between attempts.
    ...
    ...                Clearing an overlay is not enough on its own: the tap that happened WHILE
    ...                the prompt was up did nothing, so dismissing it afterwards and waiting again
    ...                waits on a screen the app never left. Measured on v7.2.0 - the PIN security
    ...                prompt appears right after the menu tab is tapped, swallows that tap, and
    ...                menu_contacts_button then never arrives however long the wait or however
    ...                thoroughly the prompt is dismissed. The tap has to be REPEATED once the way
    ...                is clear.
    [Arguments]    ${trigger}    ${expected}    ${attempts}=3    ${timeout}=12s
    FOR    ${i}    IN RANGE    ${attempts}
        Run Keyword And Ignore Error    Dismiss Blocking Overlays
        Run Keyword And Ignore Error    Tap Element Onscreen    ${trigger}
        ${ok}=    Run Keyword And Return Status
        ...    Wait Until Page Contains Element    ${expected}    timeout=${timeout}
        IF    ${ok}    RETURN    ${True}
    END
    Wait Until Page Contains Element    ${expected}    timeout=10s
    RETURN    ${True}

Extract First Number
    [Documentation]    Pull the first number out of a display string, tolerating thousands
    ...                separators and a currency prefix. Returns None when there is none.
    ...
    ...                Lives here rather than beside the swap keywords that first needed it: the
    ...                send flow has to read the figure it is about to sign, and importing swap
    ...                from send_receive to borrow one string helper would be a nonsense dependency.
    [Arguments]    ${raw}
    # [.] rather than \. — a backslash does not survive the trip into Evaluate, and an
    # unescaped dot matches a SPACE, so "Vestige V4 0.09" yielded "4 0" and crashed float().
    ${num}=    Evaluate
    ...    (lambda m: float(m.group(0).replace(',', '')) if m else None)(__import__('re').search(r'[0-9][0-9,]*(?:[.][0-9]+)?', r'''${raw}'''))
    RETURN    ${num}
