# Test Classification & Tagging

Every test case carries tags on four axes so we can select, prioritise, and reason about reliability.
Robot Framework matches tags **case-insensitively** (and ignores spaces/underscores), so `p0` and `P0`
are equivalent; we write all tags **lowercase** for consistency.

## Axes

### 1. Module (what it covers)
The feature area: `onboarding`, `accounts`, `assets`, `sendreceive`, `swap`, `transactions`,
`settings`, `walletconnect`, `multisig`, `contacts`, `staking`, `discover`, `rekey`, `onramp`,
plus sub-area tags (`creation`, `quote`, `import`, `currency`, …).

### 2. Priority (how urgently a failure must be looked at)
| Tag | Meaning | Rule of thumb |
|-----|---------|---------------|
| `p0` | Critical path / money / security. Blocks a release. | `smoke` or `critical` cases, on-chain execution, and the core money/onboarding/WC-connect happy paths. |
| `p1` | Important — validation, negative paths, state changes. | `regression` cases that assert a rule (slippage range, threshold bounds, underfunded guard, duplicate/empty handling, disclaimer gate). |
| `p2` | Secondary — navigation, presence, display. | Screen-loads, list/empty-state, settings-display. |

### 3. Severity (impact if the covered behaviour breaks)
`blocker` (can't use the app: onboarding, security, on-chain execution) >
`critical` (money surfaces, WC connect, multisig) >
`major` (validation/negative, state-changing settings, contacts) >
`minor` (pure navigation/presence/display).

### 4. Reliability (how much to trust a red)
| Tag | Meaning |
|-----|---------|
| `reliability:stable` | Deterministic on BrowserStack; a red is a real signal. |
| `reliability:env-limited` | Passes on-device manually but flaky under Appium/BrowserStack automation (e.g. the WC sign-sheet renders ~1/7). A red may be an environment artifact, not an app bug. |
| `reliability:unverified` | Scaffolded and dry-run clean, but not yet run on a real device. A red is not yet a trustworthy signal; these cases stay `ExcludeFromCI` and out of the `rc` set until a first green device run promotes them to `stable`. |

## Control tags (why a case is / isn't in CI)
CI runs `--exclude ExcludeFromCI`. Every excluded case also carries a **reason** tag so the exclusion is
machine-readable, not buried in docstrings:

| Reason tag | Why excluded |
|-----------|--------------|
| `needs-testid` | Blocked on app testIDs (PERA-4686) — un-park when a build carries them. |
| `needs-harness` | Needs the local `wc-harness` dApp bridge (WC connect/session cases). |
| `needs-funded` | Needs a funded account / on-chain execution (fees). Also covers an account fixture that must be provisioned on chain. |
| `needs-rekeyed-account` | Needs a pre-rekeyed account fixture already present in the wallet. |
| `needs-ledger` | Needs a paired hardware Ledger over BLE — not automatable on BrowserStack. |
| `needs-sandbox` | Needs a flag-on Pera Card build plus a Baanx sandbox backend. |
| `needs-tx-testids` | Blocked specifically on transaction-row / detail testIDs. |
| `env-limited` | BrowserStack automation artifact (not an app bug). |
| `wip` | Coverage not finished yet. |

## RC / mandatory suite
The `rc` tag marks the mandatory smoke set run on every RC build (`robot --include rc`): the stable
`p0` happy-path per module. Selection rule: `smoke` **and not** `ExcludeFromCI` **and** `reliability:stable`.

## Reliability of the suite overall (2026-08 assessment)
The suite is a strong **navigation + input-validation** net but a lighter **correctness** net: money-path
*values* (amounts, balances, quotes, fees) are asserted present but not yet asserted *correct*. Raising
that (value assertions on send/swap/balance, derived-address-after-recovery, state-change checks) is the
main reliability investment — tracked separately from tagging.
