# Pera Card — Tier 2 unit-test spec (for the app team)

Companion to PERA_CARD_AUTOMATION_PLAN.md. Tier 2 is the **client-side validation** layer — the
rules that gate every card CTA. None of it needs a device, a backend, or a sandbox: it is pure
logic in the screen hooks and the `@perawallet/wallet-core-card` schemas, so it belongs in the app
repo as Vitest hook/unit tests (QA owns the device E2E repos and does not add app-repo tests, so
this is written as a spec for the app team to implement).

Per the app's testing rules: test the `useXxx` hook (and the shared zod schemas / `PASSWORD_RULES`
directly), not the rendered screen — the rendered flow is covered by the `__integration__` specs.
Use `renderHook` from `@testing-library/react`, AAA, colocated `__tests__/`.

Pattern:

```ts
import { renderHook, act } from '@testing-library/react'
import { useCardOnboardingPasswordScreen } from '../useCardOnboardingPasswordScreen'

it('disables confirm until all password rules pass and SMS consent is checked', () => {
  const { result } = renderHook(() => useCardOnboardingPasswordScreen())
  act(() => result.current.form.setValue('password', 'short'))
  expect(result.current.isConfirmDisabled).toBe(true)
  // ...meet every rule + check consent, then expect false
})
```

Where a rule lives in a shared zod schema or `PASSWORD_RULES` (`packages/card/src/models/...`),
prefer a direct schema/unit test in `packages/card` over the hook — it is faster and owns the rule.

## Cases

Each row: the hook/file, the rule to pin, and the key assertions. IDs continue the plan's PCARD-T2.

| ID | Hook / unit (file) | Rule to assert |
|----|--------------------|----------------|
| T2-01 | `useCardOnboardingEmailScreen` (+ `emailSendSchema`) | trimmed valid email required; `countryIso` is a 2-char ISO; Confirm enabled only when `isValid && !isSubmitting` |
| T2-02 | `PASSWORD_RULES` + `passwordSetSchema` (`packages/card`) | ≥15 chars, ≥1 upper, ≥1 lower, ≥1 digit, ≥1 special `[^A-Za-z0-9]`; confirm === password. Table-test one failing + one passing case per rule |
| T2-03 | `useCardOnboardingPasswordScreen` | Confirm requires SMS consent checked (marketing optional); gated even when the password is valid |
| T2-04 | `useCardOnboardingEmailVerifyScreen`, `...PhoneVerifyScreen`, `useCardSignInScreen` | OTP enable only when trimmed length === `CARD_VERIFICATION_CODE_LENGTH` (6); auto-submit fires at length 6 |
| T2-05 | `useCardOnboardingPhoneScreen` (+ `phoneSendSchema`) | calling-code digits ≥1; number digits-only, ≥4; Send enabled on `isValid` |
| T2-06 | `useCardOnboardingPersonalDetailsScreen` (+ `createPersonalDetailsSchema`) | first/last ≥1; DOB a real past date ≥1900 in DD/MM/YYYY (`formatDobInput`); nationality + birth-country 2-char ISO; US resident → SSN required `XXX-XX-XXXX` |
| T2-07 | `useCardOnboardingAddressScreen` (+ `addressSchema`) | city/zip/line1 required, line2 optional; US → state required; both card + platform T&C mandatory; consent opt-ins gate on resumed sign-in |
| T2-08 | `useCardOnboardingMailingAddressScreen` (+ `mailingAddressSchema`) | city/zip/line1 + state always required (US-only screen) |
| T2-09 | `useCardAddFundsScreen` | `isValidAmount = amount>0 && amount<=sourceBalance`; `isDepositDisabled` also true while a non-USDC quote is missing/fetching |
| T2-10 | `useCardWithdrawScreen` | `amount>0 && amount<=cardBalance`; disabled when `hasPendingWithdrawal` or no destination |
| T2-11 | `useCardWalletBalanceWithdrawScreen` | `amount>0 && amount<=balance && wallet.isWithdrawable` |
| T2-12 | `useCardConfirmSwapScreen` | `isConfirmDisabled` while no quote / fetching / busy; `isConfirming` tracks swap+deposit steps |
| T2-13 | resend countdown (`useCountdown` usage in the verify / sign-in hooks) | 60s cooldown arms on entry; resend hidden until elapsed |
| T2-14 | `useCardSignInScreen` + `getOnboardingResumeRoute` | branch map: token+escrow → dashboard; token+no-escrow → status; `isOtpRequired` → OTP step; `phase` → resume route. Plus `signInSchema` validity |
| T2-15 | `useCardForgotPasswordScreen` / `...VerifyScreen` / `...NewPasswordScreen` | `forgotPasswordEmailSchema`; reset screen always advances on 2xx (no account enumeration); new-password reuses `passwordSetSchema` + confirm match |

## Why this is worth doing without a device

Tier 1 (device) only proves the entry + a handful of states; Tier 3 is sandbox-blocked. Tier 2 is
where the **bulk of card correctness** can be pinned today — every gate that stops a user
submitting a bad email, a weak password, an over-balance amount, or an unaccepted T&C. It also
guards the schemas in `@perawallet/wallet-core-card` against drift, which the device suites can
never reach. Recommended to land alongside the testID PR so the card module has real coverage
before its backend journeys are automatable.
