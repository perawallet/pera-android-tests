# Un-park checklist — pera-android-tests

The exact flips to make the moment CI runs a **current** staging build (and, for Tier B, a
**multichain-enabled** one). Pre-staged so un-parking is mechanical, not a scramble.

Tracking: **PER-3019** (current build) · **PER-3040** (multichain build).

**Why most parked suites are NOT here:** they are blocked by an *independent* reason (funds, a
Ledger, a Baanx sandbox, a dApp harness, a feature flag, a deeplink env limit, or `wip`) that a new
build does not change. Those stay parked — see "STAYS PARKED" below. Only the suites parked *solely*
because the committed CI build is stale belong in Tier A/B.

---

## Tier A — un-park on ANY current staging build

### QuantumTest.robot  (whole suite)
`Force Tags    Quantum    ExcludeFromCI`  →  `Force Tags    Quantum`

⚠️ **CAVEAT:** Quantum cases also need the `enable_quantum_accounts` remote-config flag **ON** in the
build. On a flag-off build they reach Add Account then gate/skip on the flag — so either the build
carries the flag on, or confirm each case skip-guards the flag before calling this green.

### RekeyTest.robot  (drop the SUITE-level park only)
`Force Tags    Rekey    ExcludeFromCI`  →  `Force Tags    Rekey`

This un-parks the fund-free cases **RK-01, RK-02, RK-05, RK-06, RK-07, REK-01, REK-02** (RK-05/06/07
rescan will SKIP honestly on a fresh wallet — correct). The per-case parks STAY (they carry their own
`ExcludeFromCI`): **RK-03/RK-04** (`needs-funded`), **RK-08** (`needs-ledger`), **RK-09**
(`needs-funded`), **RK-10** (`wip`). Do not touch those lines.

### OnboardingPart2Test.robot  — ⛔ PEER'S ACTIVE LANE, defer
Has build-gated cases (`reliability:stable`, doc "ExcludeFromCI STAYS: CI …") that un-park on a current
build, plus `needs-seed` cases that stay. The onboarding suites have a live editor — let that session
own the un-park here; don't edit this file blind.

---

## Tier B — un-park ADDITIONALLY if the build is multichain-enabled (`chains.enabled` incl. `ethereum`)

### EvmMultichainTest.robot / EvmMultichainPart2Test.robot  (whole suite)
`Force Tags    Evm    Multichain    ExcludeFromCI    needs-evm-ci-build`  →  `Force Tags    Evm    Multichain`
(Android EVM mirror is device-verified 9/9 on a local multichain APK; it only needs the CI build to be
multichain.)

### SwapMultichainTest.robot  (per-case)
Drop `ExcludeFromCI    needs-evm-ci-build` on the **AssetSelection** chain-filter cases only. The
`needs-funded-swap` cases STAY.

---

## After un-parking (do NOT skip)
Run the FULL suite against the new build with `--exclude ExcludeFromCI` (natural order, not
cherry-picked) and fix any cascade / `reliability:stable` fallout before declaring done — a case
leaving a sheet open swallows the next tap, which only shows in a full run. Record the device run so the
stable-claim gate (`scripts/stable_claims_baseline.txt`) credits them; drop their baseline lines.

---

## STAYS PARKED — a new build alone does NOT unblock these
| Suite(s) | Reason |
|---|---|
| AssetsExecution, AccountsExecution, TransactionsExecution, SwapExecution, SwapFunded, SendReceive, BackupTest, AST-03, RK-03/04/09 | `needs-funded` (funds / on-chain) |
| RK-08 | `needs-ledger` (hardware) |
| PeraCard, PeraCardMoney, PeraCardDashboard | `needs-sandbox` (Baanx) |
| WalletConnect, EvmDappReview | `needs-harness` (dApp bridge) |
| SwapProviderHistory | `needs-swap-history` (feature flag) |
| MultisigPhase4 | `env-limited:deeplink` |
| SwapMultichain (confirmation) | `needs-funded-swap` |
| various | `wip` |
