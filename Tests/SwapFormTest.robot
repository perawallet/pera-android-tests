*** Settings ***
Documentation       Swap Tier-1 (entry, account, balance, amount and quote) — Android.
...
...                 S-A entry/account plus S-B amount/quote.
...
...                 Split out of a single SwapTest suite: a BrowserStack session ends
...                 around the 60-minute mark, which one combined Tier-1 run now exceeds.
...                 Each slice here finishes well inside that, so a run reports real
...                 results instead of a session death partway through.

Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/swap.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App
Test Setup          Ensure Swap Anchor
Test Teardown       Return To Clean Swap Form


*** Test Cases ***
S-A-01 Swap Screen Loads With Form
    [Tags]    Swap    smoke    p0    severity:critical    reliability:stable    rc
    Swap Screen Loads With Form

S-A-03 Account Dropdown Opens Account List
    [Tags]    Swap    regression    p1    severity:major    reliability:stable
    Open Swap Account Dropdown

S-A-04 Selected Asset Balance Is Displayed
    [Tags]    Swap    regression    p1    severity:major    reliability:stable
    Verify Swap Balance Displayed

S-B-01 Enter Pay Amount Produces A Quote
    [Tags]    Swap    Quote    p1    severity:major    reliability:stable
    Enter Pay Amount Produces A Quote

S-B-07 Swap Button Appears With Valid Quote
    [Tags]    Swap    Quote    p2    severity:minor    reliability:stable
    Swap Button Appears With Valid Quote

S-B-02 Invalid Amount Shows No Swap CTA
    [Tags]    Swap    Quote    Validation    p2    severity:minor    reliability:stable
    Invalid Amount Shows No Swap CTA

S-B-03 Max Button Is Interactive
    [Tags]    Swap    Quote    p1    severity:major    reliability:stable
    Max Button Is Interactive

S-B-04 Zero Amount Shows No Swap CTA
    [Tags]    Swap    Quote    Validation    p2    severity:minor    reliability:stable
    Zero Amount Shows No Swap CTA

S-B-05 Clearing Amount Clears Quote
    [Tags]    Swap    Quote    p1    severity:major    reliability:stable
    Clearing Amount Clears Quote

S-A-02 Info Icon Opens Swap Support
    [Tags]    Swap    smoke    p0    severity:critical    reliability:stable    rc
    Open Swap Info Support

S-B-08 Invalid Amount Shows Quote Error
    [Tags]    Swap    Quote    p2    severity:minor    reliability:stable
    Invalid Amount Shows Quote Error

S-A-05 Choose An Asset Empty State
    [Tags]    Swap    regression    p1    severity:major    reliability:stable
    Verify Choose An Asset Empty State

S-A-06 Account List Sorted By Balance
    [Tags]    SwapV2    Swap    regression    p2    severity:minor    reliability:stable
    Verify Account List Sorted By Balance

S-A-07 Unfunded Asset Shows Swap Empty State
    [Tags]    SwapV2    Swap    regression    p1    severity:major    reliability:stable
    Verify Swap Empty State For Unfunded Asset

S-B-09 Receive Amount Renders Decimal Precision
    [Tags]    SwapV2    Swap    Quote    p1    severity:major    reliability:stable
    Receive Amount Renders Decimal Precision
