---
name: App bug found by automation
about: A test failure that reproduces a real defect in the Pera app (not a test problem)
title: "[APP BUG] <short summary>"
labels: app-bug
---

<!-- Use this when a test failure is a genuine APP defect. File the canonical bug in Jira
     (app board) and link it here; this issue tracks the automation side. -->

## Summary
<!-- One line: what's broken in the app. -->

## Jira
<!-- PERA-XXXX (the app-side bug ticket). -->

## Evidence
- BrowserStack session (video + device/appium logs):
- Failing test case (suite + case name):
- Build under test (bs:// hash / RC version):

## Steps to reproduce
1.
2.

## Expected vs actual
- Expected:
- Actual:

## Scope
- [ ] Reproduces manually on-device (real defect), not a BrowserStack/automation artifact
- Platform(s): Android / iOS
