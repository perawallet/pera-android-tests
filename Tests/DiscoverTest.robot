*** Settings ***
Documentation       Discover — Android. Discover is a chrome-less full-screen WebView loading the remote
...                 Pera discover site (discover-mobile[-staging].perawallet.app); it is account-
...                 independent (only age-gated). This suite covers the natively-assertable surface:
...                 the tab opens the WebView, the age-gate flow, and reload-on-return. In-page content
...                 (search/dApps/tokens) is remote HTML → would need brittle webview-context automation,
...                 intentionally out of this stable suite.

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/discover.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App


*** Test Cases ***
D-01 Discover Tab Loads Web Content
    [Tags]    Discover    smoke    p0    severity:critical    reliability:stable    rc
    Verify Discover WebView Loaded

D-02 Age Gate Declaration Accept
    [Tags]    Discover    regression    p1    severity:major    reliability:stable
    Verify Discover Age Declaration Flow

D-03 Discover Reloads After Tab Switch
    [Tags]    Discover    regression    p1    severity:major    reliability:stable
    Verify Discover Reloads After Tab Switch
