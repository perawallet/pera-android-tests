*** Settings ***
Documentation       Rekey — Android. Fund-free slice of the rekey module (previously ZERO coverage): the
...                 rekey-to-standard flow reaches the confirm screen and correctly shows the
...                 underfunded/blocked state on a zero-balance source (executing a rekey needs an
...                 on-chain fee → funded, out of scope), and the rescan-rekeyed screen opens. One fresh
...                 wallet; REK-01 adds a 2nd account as the rekey target. No app change (testIDs exist).

Library             AppiumLibrary
Resource            ../Resources/keywords/common.resource
Resource            ../Resources/keywords/accounts.resource
Resource            ../Resources/keywords/rekey.resource

Suite Setup         Open Application For Tests
Suite Teardown      Close App
Test Teardown       Return To Account Home From Rekey

Force Tags          Rekey


*** Test Cases ***
REK-01 Rekey To Standard Reaches Underfunded Confirm
    [Tags]    regression    rekey    p1    severity:blocker    reliability:stable
    Rekey To Standard Reaches Underfunded Confirm

REK-02 Rescan Rekeyed Screen Opens
    [Tags]    regression    rekey    p1    severity:blocker    reliability:stable
    Rescan Rekeyed Screen Opens
