# Coverage Matrix — Android

Generated from the suite tags (`docs/CLASSIFICATION.md`). **20 suites · 190 cases · 164 run in CI · 21 in the RC mandatory set.**

| Suite | Total | p0 | p1 | p2 | rc | In CI |
|---|---:|---:|---:|---:|---:|---:|
| AccountsExecutionTest | 1 | 1 | 0 | 0 | 0 | 0 |
| AccountsTest | 13 | 5 | 8 | 0 | 4 | 8 |
| AssetsExecutionTest | 6 | 6 | 0 | 0 | 0 | 5 |
| AssetsTest | 9 | 2 | 7 | 0 | 1 | 2 |
| ContactsTest | 13 | 0 | 5 | 8 | 0 | 13 |
| DiscoverTest | 3 | 1 | 2 | 0 | 1 | 3 |
| MultisigPhase2Test | 10 | 1 | 5 | 4 | 1 | 10 |
| MultisigPhase4Test | 7 | 1 | 4 | 2 | 1 | 7 |
| MultisigTest | 18 | 1 | 15 | 2 | 1 | 18 |
| OnboardingTest | 18 | 6 | 12 | 0 | 4 | 18 |
| OnrampTest | 3 | 1 | 2 | 0 | 1 | 3 |
| RekeyTest | 2 | 0 | 2 | 0 | 0 | 2 |
| SendReceiveTest | 10 | 3 | 7 | 0 | 2 | 10 |
| SettingsTest | 20 | 1 | 12 | 7 | 1 | 20 |
| StakeTest | 6 | 0 | 1 | 5 | 0 | 6 |
| SwapExecutionTest | 2 | 2 | 0 | 0 | 0 | 2 |
| SwapTest | 33 | 2 | 17 | 14 | 2 | 33 |
| TransactionsExecutionTest | 4 | 4 | 0 | 0 | 0 | 0 |
| TransactionsTest | 4 | 2 | 2 | 0 | 2 | 4 |
| WalletConnectTest | 8 | 1 | 7 | 0 | 0 | 0 |
| **Total** | **190** | | | | **21** | **164** |

## Excluded-from-CI by reason

| Reason | Count | Meaning |
|---|---:|---|
| `needs-testid` | 11 | blocked on app testIDs (PERA-4686) |
| `needs-harness` | 4 | needs the local wc-harness bridge |
| `needs-funded` | 7 | needs a funded account / on-chain fees |
| `env-limited` | 2 | BrowserStack automation artifact (not an app bug) |
| `wip` | 2 | coverage not finished |

## Traceability

Test-case → Jira links live in each case's `[Documentation]` (e.g. PERA-4686 app-testID work, PERA-4441/4442 swap, PERA-4740/4741 WalletConnect, PERA-4786 rekey). App-testID PRs auto-sync to PERA-4686; QA-automation suite stories are logged on the Pera QA board.
