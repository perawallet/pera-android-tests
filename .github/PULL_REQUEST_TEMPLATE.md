<!-- Keep PRs small and focused. Delete sections that don't apply. -->

## What & why
<!-- What does this change and why. Link the Jira ticket, e.g. PERA-XXXX. -->

## Type
- [ ] New test coverage
- [ ] Test fix (flaky / broken selector / assertion)
- [ ] Keyword / locator refactor
- [ ] CI / tooling / docs
- [ ] Dependency update

## Classification (for new/changed test cases)
- [ ] Tags set per the taxonomy: `priority:P0|P1|P2`, `severity:*`, `reliability:*`, module tag, and a control tag if excluded (`ExcludeFromCI` + a reason tag such as `needs-testid`/`needs-harness`/`needs-funded`/`env-limited`/`wip`)
- [ ] Locators use `accessibility_id` (cross-platform) where possible

## Verification
- [ ] `robot --dryrun Tests/` passes (no keyword/variable resolution errors)
- [ ] `robocop` / `robotidy --check` clean (pre-commit passes)
- [ ] Device-validated on BrowserStack — paste the build/session link, **or** state why not (e.g. needs a build carrying new testIDs) and how it was verified
- [ ] Full suite run like CI (`--exclude ExcludeFromCI`) where the change could affect ordering/teardown

## Safety
- [ ] On-chain sends (if any) are self-sends between the two known accounts only (KQB4 ↔ 46BWX) — never a third address
- [ ] No secrets, mnemonics, wallet backups, or QR-recover images committed
