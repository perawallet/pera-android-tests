# Gates & checks

Deterministic checks that turn project rules into build-failing gates (not just prose). Dependency-free.

## send-address gate — `check_send_addresses.py`
Enforces the #1 rule: **on-chain sends may only ever target the two known own-accounts (KQB4 / 46BWX).**
Scoped to send-context resources (send/transfer/receive flows) — multisig participant addresses,
watch/import test accounts, and config addresses are NOT sends and are intentionally ignored, so the
gate has no false positives.

```
python3 scripts/check_send_addresses.py     # exit 0 = OK, exit 1 = a disallowed send address found
```

### Fast local gate (run before pushing)
```
robot --dryrun Tests/                        # catches broken locators/keywords (seconds, no device)
python3 scripts/check_send_addresses.py      # enforces the send-only rule
```

### Wire into CI (recommended)
Add a step before the BrowserStack run (fails the build on violation):
```yaml
- name: Gates (dryrun + send-address)
  run: |
    robot --dryrun --output NONE --report NONE --log NONE Tests/
    python3 scripts/check_send_addresses.py
```
Or as a pre-commit hook (lefthook example):
```yaml
pre-commit:
  commands:
    dryrun:        { run: robot --dryrun --output NONE --report NONE --log NONE Tests/ }
    send-address:  { run: python3 scripts/check_send_addresses.py }
```

The heavy gate stays the BrowserStack run (real devices); these are the fast, deterministic gates that
hold the standards regardless of who — human or agent — produced the diff.
