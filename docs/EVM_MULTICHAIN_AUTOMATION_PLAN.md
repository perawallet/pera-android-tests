# EVM / Multichain automation plan

Pera became a **multichain** wallet (Algorand + Ethereum/EVM). This plan covers the
**fund-free display/interaction surface** — the part automatable on a real device without
funds, a backend, or a dApp peer.

## Why it's fund-free
The EVM UI is gated by **build config** (`chains.enabled` defaults to `['algorand','ethereum']`,
`packages/config/src/main.ts`), **not by funds**. Enabling Ethereum on an account is pure
client-side BIP-44 key derivation — no funds, no backend. So on a standard (multichain) build:

> fresh wallet → account options → Networks → **Add** Ethereum → address derived locally,
> success toast, account now spans 2 chains → the **network filter + multichain layout appear**.

Funds only affect *values* (ETH balance, fiat totals) — those cases are deferred (NEEDS-EVM-FUNDED).

Ground truth: mirrors the app's own integration specs — `account-options-networks.spec.tsx`,
`account-assets-multichain.spec.tsx`, `account-options-single-chain.spec.tsx`,
`account-list-ethereum.spec.tsx`, `add-asset-network-chips.spec.tsx`.

## Phase 1 — fund-free, one fresh HD wallet (this suite: `EvmMultichainTest.robot`)
| Case | What it asserts |
|---|---|
| EVM-01 | Account options sheet shows the **Networks** section heading + the Ethereum **Add** row (Algorand has copy/QR) |
| EVM-02 | Tap **Add** Ethereum → success toast "Ethereum added" → row flips to copy + QR, Add gone |
| EVM-03 | After add, both Algorand and Ethereum rows show copy + QR |
| EVM-04 | After add, **wallet structure** shows the Ethereum chain icon + per-chain Ethereum address |
| EVM-05 | After add (2 chains), the **asset network filter** chips appear: All / Algorand / Ethereum |
| EVM-06 | Expand the Algorand row → min-balance + rekey actions appear |
| EVM-07 | **Account-type info** sheet opens (info button) and offers Learn More |

All Phase-1 cases run on ONE freshly created HD wallet (Suite Setup), no funds.

## Phase 2 — needs special account state (deferred, parked)
- Algo25 account: Networks "unreachable" note + Learn More → info sheet, no Ethereum row
  (needs an Algo25 account; Algo25-create is iOS-only — import/again on Android).
- Watch account: no Ethereum add, no passphrase/rekey.
- Chain kill-switch (remote config / dev toggle): `account_chain_unavailable` + partial portfolio total.

## Phase 3 — NEEDS-EVM-FUNDED (deferred)
- Network-filter value narrowing (ETH-only holdings, grouped totals), unpriced-balance "---",
  portfolio partial total. Needs an Ethereum-funded/holding account on device.

## testIDs — mostly present (no app PR needed for Phase 1)
Present: `account_network_<chain>` + `_add`/`_copy`/`_qr`/`_expand`, `account_networks_title`,
`account_networks_unreachable_note`/`_learn_more`, `account-type-info-button`,
`account-type-info-learn-more-button`, `account_structure_row_<id>`,
`account_structure_address_<chain>`, `chain_icon[_stack]_<chain>`, `asset_network_filter[_all|_<chain>]`,
`account_chain_unavailable`, `account_algorand_min_balance`, `account_option_*`.

Gaps (assert-by-text for now; small testID PR optional): add-network **success toast**,
"Viewing" badge, See-wallet-structure toggle, info-sheet body texts.

## Phase 3 — needs a funded EVM account + a WalletConnect dApp peer (design, not built)
The EVM dApp transaction-review surface (#2105/#2125/#2116/#2104). Reaching it means a connected
dApp sends an EVM transaction over WalletConnect — so it needs the wc-harness (needs-harness) AND a
funded EVM account (needs-funded). Review surface testIDs for when that env exists:
`ethereum_review_amount`, `ethereum_detail_from`/`_to`/`_amount`, `ethereum_max_fee`,
`ethereum_view_details`, `transaction_preview_row`; token-approval review:
`ethereum_approval_asset`/`_spender`/`_revoke_note` + **`ethereum_contract_call_warning`** (the
unlimited-allowance / collection-wide-approval warning, #2125); raw contract call:
`ethereum_contract_call_to`/`_value`/`_data`/`_selector`. Also funded value checks on the network
filter (`asset_group_row_*`, `chain_label_ethereum`) and the portfolio partial-total notice
(`portfolio_total_partial_notice`), and `account_chain_unavailable` via the remote-config kill switch.

## testID gaps (optional app PR — none block Phase 1/2)
Assert-by-text for now; a small testID PR would firm them up: add-network **success toast**,
"Viewing" badge (`AccountStructureTreeRow`), **See-wallet-structure toggle** (`AccountInfoCard` —
blocks a clean multichain-wallet-structure case), info-sheet body texts.

## Status (2026-10-28)
- **Phase 1 SHIPPED** parked — `EvmMultichainTest.robot` (7 cases, incl. EVM-09 add-asset chips).
- **Phase 2 SHIPPED** parked — `EvmMultichainPart2Test.robot` (watch account; iOS also Algo25).
- All `ExcludeFromCI` + `reliability:unverified` + `wip` — dry-run clean, NOT yet device-verified
  (the current nightly build is broken app-side). Un-park after one green device run on a clean
  multichain staging build (`chains.enabled` includes `ethereum`, the default).
- **Phase 3** designed above; deferred behind the wc-harness + a funded EVM account.
