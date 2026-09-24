# Billing (Paperly Pro)

## Products
Two auto-renewing subscriptions configured in Play Console; their ids are passed at build time
(`PAPERLY_PRO_MONTHLY_ID`, `PAPERLY_PRO_YEARLY_ID`). Prices, currency, trial and "save %" come **only** from
`ProductDetails` returned by Google Play — the Premium screen never shows a hard-coded price.

## EntitlementService (`core/billing/entitlement_service.dart`)
- `start()` listens to `InAppPurchase.purchaseStream`, queries product details, and restores past purchases.
- `buy(product)` launches the Play purchase flow; the UI shows `PurchaseFlowState` (pending / purchased / error /
  cancelled) and never marks Pro active on its own.
- On `purchased` / `restored`: the purchase is completed (`completePurchase`) and Pro is cached in the
  `PremiumState` table so the app works offline. `premiumProvider` streams that row.
- `restore()` → "Restore Purchases"; "No previous purchase was found" when Play returns none.
- Billing unavailable (no Play Store, unsupported device, ids missing) → the honest "Subscriptions aren't available
  yet" state; the free app remains fully usable.

## What Pro changes
No rewarded gate, no interstitials, no credit consumption (`ToolScaffold` checks `isPremiumProvider`), and — when a
backend is configured — generative AI features. Everything else is identical; free users are never degraded.

## Server-side verification (recommended before scale)
Client-side acknowledgement is enough for Play's rules, but for fraud resistance deploy the backend endpoint
`POST /v1/billing/verify {purchaseToken, productId}` that calls the Google Play Developer API
(`purchases.subscriptionsv2.get`) and only then unlocks cloud AI quotas. The app never trusts a local flag for
server-side resources.

## Debug
Debug builds show "Developer: simulate Pro" in Settings (`debugSetPremium`), compiled out of release builds.
Use license testers for real purchase-flow testing — never fake a successful purchase in production code.
