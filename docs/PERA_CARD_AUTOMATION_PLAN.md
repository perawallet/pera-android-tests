# Pera Card — Test Automation Plan

Scope: the `card` module in the app (`apps/mobile/src/modules/card`) — a full debit-card
product (Baanx issuer + Veriff KYC): activation entry, onboarding/KYC funnel, card dashboard,
card management, money flows (fund/withdraw/swap), rewards/credits wallets, sign-in and
password recovery, and on-chain card creation. Applies to both device repos
(`pera-android-tests`, `pera-ios-tests`) and to a testID-only PR in the app repo.

There is **no Pera Card coverage today** in either repo — this is greenfield.

---

## 1. The one fact that shapes everything

The card is **almost entirely backend-gated**. Three independent walls stand between a clean
install and any meaningful card screen:

1. **Feature flag.** The entry is hidden unless `enable_pera_card` (Firebase Remote Config) is
   on. It defaults ON in **debug/staging** builds, OFF in production. Plus a capability check
   (`platform: peraCard` + a chain with the `card` capability).
2. **Baked keys.** Direct Baanx calls need `TESTNET_BAANX_CLIENT_KEY` baked at build time
   (default empty). The escrow-card creation proxy (`/api/v3/baanx/*`) additionally needs
   `BACKEND_API_KEY` + successful device registration — the **same dependency that blocks
   multisig** (see the 401/deviceId note in the multisig plan).
3. **A real identity.** The onboarding funnel needs a real **email OTP**, a real **SMS OTP**,
   and a **Veriff KYC** session (external browser + document scan). The dashboard sits behind
   an authenticated Baanx session (a session guard bounces to sign-in without one). Money and
   signing flows additionally need a funded account, PIN entry, and on-device ARC-60 signing.

So a naive "automate Pera Card end-to-end" is **not drivable on BrowserStack** without a
staging Baanx sandbox that issues deterministic OTP/KYC and a build with the keys baked in.
What we CAN automate splits cleanly into three tiers.

---

## 2. Three-tier strategy

| Tier | What | Where it runs | Needs |
|------|------|---------------|-------|
| **T1 — Device E2E (backend-free)** | Entry/activation visibility, intro navigation, and every empty / error / not-found / disabled-CTA state that renders without a live card | BrowserStack, our repos | A debug/staging build with `enable_pera_card` on. No account, no funds. |
| **T2 — Client-side validation (hook unit tests)** | All form/validation logic: password rules, email/phone/address schemas, OTP-length gating, amount validation, CTA-enable rules | App repo unit tests (`.spec.ts` next to each `useXxx`) | Nothing — pure logic. **This is where most "test cases" realistically live.** |
| **T3 — Full E2E (parked until unblocked)** | The real journeys: sign-in, onboarding→KYC→card creation, fund/withdraw/swap, freeze/report, reveal PAN | BrowserStack, our repos | Staging Baanx **sandbox** account with OTP/KYC bypass + baked `*_BAANX_CLIENT_KEY` + `BACKEND_API_KEY` + device reg. |

T1 ships now (small but real). T2 is the biggest bucket and belongs in the app repo as hook
unit tests. T3 is specced here and parked behind an explicit precondition list (§7) so it is
ready the moment a sandbox exists — exactly how multisig was handled.

**Hard rules that apply throughout**
- **Never execute any deposit / swap / withdraw / card-creation confirm action.** Every one
  moves real funds to/from the card escrow or owner account — these are **not** KQB4↔46BWX
  transfers, so they violate the sends-only-between-the-two-known-accounts rule. T1/T3 assert
  up to, but never past, the confirm button.
- **Android locators = dual `xpath=//*[@resource-id='X' or @content-desc='X']`.** Card testIDs
  land as resource-id with empty content-desc on Android, so bare `accessibility_id` is blind
  (the same gotcha that broke the smoke gate). iOS uses accessibility_id normally.
- **Amounts are entered only via the shared NumberPad** (`numpad_key_0..9`, `numpad_key_decimal`,
  `numpad_key_delete`) — there is no text field, MAX, or preset button anywhere in the card
  money flows. USDC displays at 2 decimals.
- **Mail-composer actions** (report flows, transaction report) open the OS mail client and are
  **not verifiable** on BrowserStack — assert the trigger, not the email.

---

## 3. Flow map (what reaches what)

```
AccountScreen ─ account switcher (gated by enable_pera_card)
  └─ PeraCardActivateRow  [pera_card_activate_button]  ── not activated
  └─ PeraCardConnectedRow [pera_card_connected_row]    ── activated
        → CardSignIn  |  CardOnboardingStatus  |  PeraCardAccount (dashboard)

ONBOARDING (CardOnboarding stack):
  PeraCardIntro → Email → EmailVerify → Password → Phone → PhoneVerify
    → Verification (Veriff, external) → Status (hub)
        → PersonalDetails → Address → [MailingAddress, US only] → Status
        → connect funding account → funding type (Auto/Manual) → Create Pera Card
            → CardOnboardingSigning (ARC-60 on-chain)  [Auto adds AutoFundingSigning]

DASHBOARD (PeraCardAccount, keeps tab bar):
  Overview tab: balance, funding-type row, Add Funds / Withdraw, Rewards/Refunds, recent txns
  Card Details tab: card visual + reveal PAN, funding account, options
     (Accounts Details, Add to Wallet, Set PIN, Freeze/Unfreeze, Report Lost, Report Suspicious)
  → CardTransactions (full list) → CardTransactionDetail
  → CardWalletBalance{kind} → CardWalletBalanceWithdraw

MONEY FLOWS (root stack, cover tab bar):
  CardAddFunds → (swap) CardConfirmSwap
  CardWithdraw → CardWithdrawConfirmationSheet → CardWithdrawStatus
  CardWalletBalanceWithdraw → WalletWithdrawConfirmationSheet

AUTH:
  CardSignIn (+OTP 2FA) ; CardForgotPassword → …Verify → …NewPassword → CardSignIn
```

---

## 4. Test cases

IDs: `PCARD-<tier>-NN`. Tier tags map to §2. "Assert" = the observable the case proves.

### Tier 1 — Device E2E, backend-free (ship now)

| ID | Case | Steps / assert | Key locators |
|----|------|----------------|--------------|
| PCARD-T1-01 | Activation row visible when flag on | Open account switcher on a staging build → Pera Card activate row shows | `pera_card_activate_button` |
| PCARD-T1-02 | Activate opens Intro | Tap activate → Intro screen renders | `pera_card_intro_create_button`, `pera_card_intro_login_button` |
| PCARD-T1-03 | Intro → Create goes to Email | Tap Create account → email screen | `card-onboarding-email`, `card-onboarding-email-input` |
| PCARD-T1-04 | Intro → Login goes to Sign In | Tap "already have account" → sign-in | `card-sign-in`, `card-sign-in-email-input` |
| PCARD-T1-05 | Intro Learn-more opens link | Tap Learn more → external URL invoked (assert no crash / returns) | `pera_card_intro_learn_more` |
| PCARD-T1-06 | Sign-in validation gates submit | Empty/invalid email+password → submit disabled; valid format → enabled (do NOT submit) | `card-sign-in-submit` |
| PCARD-T1-07 | Sign-in → Forgot password nav | Tap forgot → forgot-password screen | `card-sign-in-forgot-password`, `card-forgot-password` |
| PCARD-T1-08 | Forgot-password validation | Invalid email → submit disabled; valid → enabled | `card-forgot-password-submit` |
| PCARD-T1-09 | Email-screen country picker opens | Tap country field → picker list renders (needs settings; if empty, assert the sheet opened) | `card-onboarding-country-field` |
| PCARD-T1-10 | Email submit disabled until valid | No email / no country → Confirm disabled | `card-onboarding-email-confirm` |
| PCARD-T1-11 | Transactions empty state | Reach full list with no history → empty renders + retry on error | `card_transactions_empty`*, `card_transactions_retry` |
| PCARD-T1-12 | Transaction-detail not-found | Navigate detail with a bogus id → not-found + retry | `card_transaction_detail_retry` |
| PCARD-T1-13 | Withdraw-status no-pending empty | Reach status with no open request → "none" state | `card-withdraw-status-none` |
| PCARD-T1-14 | Wallet-balance zero/empty state | Open a rewards wallet with zero balance → empty + disabled Claim | `card-wallet-balance-claim-cta` |
| PCARD-T1-15 | Wallet instructions sheet (static) | Open add-to-wallet instructions → steps + Done | `wallet_instructions_sheet`, `wallet_instructions_done` |

\* flag = a testID that must be added (see §5). T1-11..15 need the dashboard, which needs a
session — if no sandbox session is available, T1-11..15 move to T3; T1-01..10 are the firm
backend-free set (entry + intro + auth-entry + onboarding-entry validation).

### Tier 2 — Client-side validation (app-repo hook unit tests; recommend to RN team / own if in scope)

| ID | Case | Rule proven |
|----|------|-------------|
| PCARD-T2-01 | Email schema | trimmed valid email required (`emailSendSchema`) |
| PCARD-T2-02 | Password rules | ≥15 chars, ≥1 upper, ≥1 lower, ≥1 digit, ≥1 special; confirm==password (`passwordSetSchema`, `PASSWORD_RULES`) |
| PCARD-T2-03 | Password SMS-consent gate | Confirm requires SMS consent checked |
| PCARD-T2-04 | OTP length gate | email/phone/sign-in OTP enable only at length==`CARD_VERIFICATION_CODE_LENGTH` (6) |
| PCARD-T2-05 | Phone schema | calling code digits≥1, number digits≥4 (`phoneSendSchema`) |
| PCARD-T2-06 | Personal details | names≥1, DOB real past date ≥1900 DD/MM/YYYY, ISO nationality/birth-country, US SSN `XXX-XX-XXXX` |
| PCARD-T2-07 | Address schema | city/zip/line1 required, line2 optional, US state conditional, both T&C boxes mandatory |
| PCARD-T2-08 | Mailing address | city/zip/line1 + state always required (US-only) |
| PCARD-T2-09 | Add-funds amount | `amount>0 && amount<=sourceBalance`; deposit disabled otherwise / while quote fetching |
| PCARD-T2-10 | Withdraw amount | `amount>0 && amount<=cardBalance`; disabled when pending exists |
| PCARD-T2-11 | Wallet-balance withdraw | `amount>0 && amount<=balance && wallet.isWithdrawable` |
| PCARD-T2-12 | Confirm-swap enable | disabled while no quote / fetching / busy |
| PCARD-T2-13 | Resend cooldown | 60s countdown arms, resend hidden until elapsed |
| PCARD-T2-14 | Sign-in branch logic | token+escrow→dashboard; token+no-escrow→status; otp-required→otp; phase→resume (test `performLogin`/`getOnboardingResumeRoute`) |
| PCARD-T2-15 | DOB mask / SSN mask | `formatDobInput`, SSN formatting helpers |

### Tier 3 — Full E2E, parked until a Baanx sandbox exists (specced, not yet runnable)

Onboarding happy path: PCARD-T3-01 create-account → email OTP → password → phone OTP →
KYC → status checklist → personal details → address → (mailing) → connect funding → funding
type → **stop before Create** (card creation is on-chain signing — assert the Create button is
reached and enabled, do not sign). Sign-in happy path (with 2FA bypass): PCARD-T3-02.
Forgot-password full reset: PCARD-T3-03. Dashboard render with an active card (balance,
tabs, txn list populated, reveal PAN gated by PIN): PCARD-T3-04..07. Freeze/unfreeze +
frozen banner: PCARD-T3-08..09. Report lost / suspicious (assert sheet + freeze, not email):
PCARD-T3-10..11. Money flows — reach each confirm screen with assertable fee/rate/amount,
assert disabled/enabled states, **never confirm**: PCARD-T3-12..16. Rewards/refunds wallet
populated + claim-to-confirm (no confirm): PCARD-T3-17..18.

Every T3 money/signing case ends at the confirm boundary by rule. Value assertions (fees,
rates, balances) are mandatory per the repo's value-assertion gate — which is exactly why the
money-value testIDs in §5 must be added.

---

## 5. testIDs to add (app-repo, testID-only PR)

All low-risk (static text / state anchors / missing containers). Grouped by area. Android
exposes these as resource-id; keep names consistent (the module currently mixes `pera_card_`,
`card_`, and `card-` — worth standardizing, but at minimum add these).

**Onboarding / entry**
- `pera-card-intro` (screen root), `pera-card-intro-title`
- `card-onboarding-email` (screen root)
- Inline input errors (`<input-id>-error`) for: email, country field, phone number, first/last
  name, DOB, SSN, nationality, birth-country, address city/zip/line1/state, mailing fields, and
  both OTP code inputs
- Countdowns: `card-onboarding-verify-countdown`, `card-onboarding-phone-verify-countdown`
- Pickers: `card-country-search-input`, `card-country-error-retry`, `card-us-state-search-input`,
  `card-us-state-error-retry`
- Status hub: `card-onboarding-status-funding-type-info`; state-suffixed testIDs for the
  connect-funds and funding-type rows (they reuse one id across locked/active/connected)

**Dashboard / management**
- `pera_card_account_selection`, `pera_card_tab_overview`, `pera_card_tab_details`
- `pera_card_overview_balance`, `pera_card_credits_title`, `pera_card_transactions_title`
- `pera_card_visual`, `pera_card_masked_pan`, `pera_card_options_label`

**Transactions**
- `card_transactions_empty`, `card_transactions_section_header`, `card_transactions_loading_more`
- `card_transaction_detail_title`, `card_transaction_detail_amount`, `card_transaction_detail_status`
- `card_tx_detail_tab_transaction`, `card_tx_detail_tab_merchant`
- `card_transaction_detail_processed_on`, `card_transaction_detail_fees`, `card_transaction_detail_merchant_type`
- `CardWalletHistoryItem`: give each row a unique id `card_wallet_history_item_<id>` (today every
  row shares one kebab id)
- `card_account_details_sheet`, `card_account_details_kyc`

**Money flows (money values — required for value-assertion gate)**
- Add funds: `card-add-funds-receive`, `card-add-funds-balance`; root already `card-add-funds`
- Confirm swap: `card-confirm-swap` (root), `card-confirm-swap-loading`, `card-confirm-swap-pay`,
  `-receive`, `-price`, `-slippage`, `-price-impact`, `-minimum-received`, `-exchange-fee`, `-pera-fee`
- Withdraw: `card-withdraw` (root), `card-withdraw-balance`, `card-withdraw-confirm-amount`
- Wallet balance: `card-wallet-balance-currency`, `card-wallet-balance-withdraw-balance`,
  `wallet-withdraw-confirm-amount`

**Auth / signing**
- `card-sign-in-otp-description`, `card-sign-in-otp-countdown`
- `card-forgot-password-description`, `card-forgot-password-verify-description`, `card-forgot-password-verify-countdown`
- `card-create-signing-title`, `card-create-signing-body`
- `card-auto-funding-signing-title`, `card-auto-funding-signing-body`, `card-auto-funding-signing-error`

(Interactive elements — inputs, buttons, pickers, checkboxes, step rows, confirmation sheets —
are **already** well tagged; the list above is almost entirely static-text/state anchors and a
few missing screen roots.)

---

## 6. How we build it (harness)

- **Suite files**: `Tests/PeraCardTest.robot` (T1) in each repo; split onboarding vs dashboard
  if it grows past ~15 cases to stay under the per-process hour.
- **Locators**: new `Resources/locators/card.resource` — dual resource-id/content-desc xpath on
  Android, accessibility_id on iOS. NumberPad keys reused from the shared component.
- **Setup**: reuse `Open Application For Onboarding` (fresh install → welcome). Add a
  `Open Pera Card Activation` keyword: open account switcher, assert the activate row (skip with a
  clear message if `enable_pera_card` is off on the build under test), tap through to Intro.
- **Feature-flag guard**: a suite-setup probe that fails fast and legibly if the card entry is
  absent (flag off / wrong build), rather than timing out — same philosophy as the crash-fast-fail
  we added to the smoke gate.
- **No-confirm guard**: card money/signing cases must never reach a confirm tap; add a
  send-address-gate-style check scoped to card confirm keywords so a stray confirm can't ship.
- **Value assertions**: every money screen we reach asserts its displayed amount/fee/rate (once
  the §5 testIDs land), satisfying the value-assertion gate.
- **Validation**: dryrun under the repo's pinned RF, run per-suite on a real staging build,
  re-run like CI, fix to stable before un-parking into CI — standard workflow.

---

## 7. Preconditions to unblock Tier 3 (the ask)

To run the real journeys we need, from the app/platform team:
1. A **debug/staging build** with `enable_pera_card` on (default) — confirm Firebase isn't
   delivering `false`.
2. `TESTNET_BAANX_CLIENT_KEY` (+ `TESTNET_BAANX_TENANT_ID`, base URL) baked into that build.
3. `BACKEND_API_KEY` + working device registration (the `/api/v3/baanx/*` proxy and escrow-card
   creation need it — same gate as multisig).
4. A **Baanx sandbox test identity** with **deterministic email + SMS OTP** and a **KYC bypass**
   (or a pre-verified account) — otherwise the funnel is not drivable on a device.
5. Confirmation of whether a **funded** sandbox card is available (for money-flow value
   assertions) or whether we assert only disabled/empty states.

Without 1–4, Pera Card automation = Tier 1 (small device slice) + the §5 testID PR + Tier 2
recommended to the RN team. That is still a worthwhile, shippable first delivery.

---

## 8. Sequencing

1. **Now**: land the §5 testID PR (testID-only, app repo) — unblocks every tier's locators and
   the value-assertion gate.
2. **Now**: build Tier 1 (`PeraCardTest.robot`, entry + intro + auth-entry + onboarding-entry
   validation) on a staging build; verify both platforms; un-park into CI once stable.
3. **Parallel**: hand Tier 2 (hook unit tests) to the RN team, or own it if in scope.
4. **When §7 lands**: build Tier 3 onboarding/dashboard/money journeys against the sandbox,
   confirm-boundary-respecting, value-asserting.

**Acceptance**: Tier 1 green on both platforms in CI; §5 testIDs merged; Tier 3 specced cases
either passing (sandbox available) or parked with the precondition each one waits on named
explicitly.
