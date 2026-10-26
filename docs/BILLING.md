# Billing (PDF NOVA Pro)

## Plans

| Plan | Play Console product id | Type | List price (USD) |
|---|---|---|---|
| Monthly | `pdf_nova_pro_monthly` | Subscription, auto-renewing, base plan P1M | $2.99 / month |
| Yearly (BEST VALUE, selected by default) | `pdf_nova_pro_yearly` | Subscription, auto-renewing, base plan P1Y | $19.99 / year |
| Lifetime (LAUNCH OFFER, optional) | `pdf_nova_pro_lifetime` | One-time product, **non-consumable** | $39.99 |

The ids are compiled in as defaults (`AppConfig.proMonthlyId` / `proYearlyId` / `proLifetimeId`) and can be
overridden per build with `--dart-define=PDFNOVA_PRO_*_ID=…`. Lifetime can be hidden with
`--dart-define=PDFNOVA_OFFER_LIFETIME=false`. It also disappears on its own if Play doesn't return that product.

**Prices:** whenever Google Play answers, the screen shows Play's localized price (`ProductDetails.price`), and the
"≈ per month" and "SAVE %" figures are computed from Play's raw prices in the same currency. The USD list prices
above appear **only** while Play can't be reached (e.g. before the app is on Play), with a note saying so, and the
buy button is then disabled. Nothing can be "bought" without Google Play, and there are no fake purchases.

## Free vs Pro (what the code does)

| | Free | Pro |
|---|---|---|
| Interstitial ads | yes (session + count rules, docs/ADS.md) | none |
| Rewarded ads | to unlock more operations | never |
| PDF operations (every tool through `ToolScaffold`: sign, OCR, scan export, convert, edit, merge…) | operation credits (3 on install, +2 per rewarded ad) | unlimited, credits untouched |
| Cloud AI (summaries, tasks, insights, translation, Ask Across PDFs) | each use unlocks after 2 rewarded ads ("Ad 1 / 2", "Ad 2 / 2"; only the SDK reward counts) | unlimited, no ads |
| Ask PDF (cloud answers) and AI Study | Pro offer, nothing sent | included |
| On-device features (open, read, search, bookmarks, local AI analysis) | unlimited | unlimited |

All of it reads **one** entitlement: `entitlementProvider` → `Entitlement(isPremium, productId)`, with
`isPremiumProvider` as its boolean. Consumers: `MonetizationCoordinator` (interstitials), `ToolScaffold` (credits +
rewarded gate), `requireCloud` (Pro-only AI tools, 2-ad unlock), `PdfNovaApp._initAds` (the ads SDK and consent form are never
started for Pro), the top bar (UPGRADE vs PRO badge), Settings and the profile sheet.

**When Pro ends** (expired, cancelled, refunded, account hold): the next check with Play turns `isPremium` off. Ads
are initialised again, and credits and the AI allowance apply again from their current values. **No file, document,
signature or setting is touched.** Nothing in the code deletes content based on entitlement.

## EntitlementService (`core/billing/entitlement_service.dart`)

- `start()`: listens to Play's purchase stream for the whole session (pending payments can complete later).
- `refresh()`: at launch and on resume (at most every 10 minutes), `queryPastPurchases` asks Play what is owned
  **now**: active subscriptions (grace period included) and the lifetime product. The strongest wins (lifetime >
  yearly > monthly); nothing owned means Free. Unacknowledged purchases are acknowledged (Play refunds them after
  3 days otherwise). Offline, without Play, or on error, the cached state is kept **for 14 days** from Play's last
  answer (`offlineGrace`); after that Pro pauses ("not confirmed") until Play answers again.
- `loadProducts()`: base plans only. Play returns one entry per offer, so a free-trial offer's "Free" is never
  shown as the plan price.
- `buy()`: `buyNonConsumable` for all three (Play Billing's way for subscriptions and non-consumables).
- `restore()`: **Restore Purchases** (top bar and bottom of the Premium screen); "No previous purchase was
  found" when Play returns none.
- The `PremiumState` table only caches Play's last answer. It is never trusted alone: a row naming a product that
  is not a Pro product, a row Play has not confirmed within the grace, or the developer row outside debug builds
  all read as Free (`test/core/entitlement_state_test.dart`).
- Purchase states on the Premium screen: sheet open ("Processing…"), payment pending (Play accepted the order;
  Pro starts when the payment settles, even after a restart), cancelled, failed, nothing to restore, welcome on
  success / restore, "Pro has ended" (expired, cancelled, refunded) and "Pro is paused" (no Play answer for 14 days).
- `isPremiumProvider` is the one gate every Pro feature reads (ads, rewarded unlocks, credits, AI, Pro templates,
  My designs). Sources: this Play cache, the account's server-verified entitlement, or the QA flavor.
- `debugSetPremium` (debug builds only): Settings → "Developer: simulate Pro"; `refresh()` leaves it alone.

## What you need to create in Google Play Console

**Status 2026-10-24: steps 1-6 done, all three products ACTIVE** (base plan ids `monthly` / `yearly`; the lifetime
product is a new-style one-time product, purchase option `lifetime`, backward compatible. The legacy `inappproducts`
API refuses it: "Please migrate to the new publishing API").

1. **Developer account** ($25 once) → **Create app** with package name **`com.pdfnova.android`** (`com.pdfnova.app` was taken on Play).
2. **Payments profile** (Setup → Payments profile), required to sell anything. Also set up a merchant account.
3. **Upload a build first:** Play only lets you create products once an APK/AAB with the billing permission is
   uploaded (Testing → Internal testing → create release → upload the `.aab`). `in_app_purchase` adds
   `com.android.vending.BILLING`.
4. **Monetize → Products → Subscriptions → Create subscription**:
   - Product id `pdf_nova_pro_monthly`, name "PDF NOVA Pro Monthly" → add a **base plan**: auto-renewing, billing
     period **1 month**, price **$2.99** (Play converts it to other countries; adjust if you like) → **Activate**.
   - Product id `pdf_nova_pro_yearly`, name "PDF NOVA Pro Yearly" → base plan: auto-renewing, **1 year**,
     **$19.99** → **Activate**.
   - Optional (2026-10-27): an introductory *offer* on the yearly base plan, eligibility "new customer
     acquisition": a free trial (N days or weeks) or one discounted year. The plan card then shows "7-day free trial
     / then €19.99 / year" (or "€9.99 for the first year") and the buy button sells that offer; users Play doesn't
     list it for (returning subscribers) see the base plan. Other offer shapes are ignored (`introOffers`).
   - Monthly → Yearly: a Monthly subscriber sees "Switch to Yearly" on the Pro card; Play replaces the subscription
     (`withTimeProration`: the unused month becomes extra time), never a second subscription.
5. **Monetize → Products → In-app products → Create product**: product id `pdf_nova_pro_lifetime`, name
   "PDF NOVA Pro Lifetime", price **$39.99** → **Activate**. Leave it out if you don't want Lifetime now.
6. The ids must match **exactly** (they can never be reused or renamed once created).
7. **Server-side verification (built, needs the owner's key):** the Worker checks purchase tokens with the Play
   Developer API (`backend/worker/src/play.ts`): account linking (`/v1/account/entitlement`) and AI Study
   (`study`, `study_assess` answer 402 unless this device's Play purchase or the signed-in account is verified
   Pro; `account.ts proOf`). It needs the Worker secret `PLAY_SERVICE_ACCOUNT_JSON` (a service account with
   "View financial data" in Play Console) and the var `PLAY_PACKAGE_NAME=com.pdfnova.android`; without them the server
   cannot ask Play and AI Study stays gated in the app only. Ask PDF shares the `ask` task with the free follow-up
   questions, so it stays gated in the app. Still recommended at scale: Real-time developer notifications (Pub/Sub).

## How to test purchases (no real money)

1. Play Console → **Setup → License testing**: add your Google account(s), license response `RESPOND_NORMALLY`.
   Testers' purchases use test cards ("Test card, always approves", "…always declines", "…slow") and are never
   charged.
2. **Testing → Internal testing**: add the same accounts as testers, open the opt-in link on the phone, and
   **install PDF NOVA from Play** (the build must come from Play or have the same package, version code and
   signing key as a Play build. A sideloaded debug build signed with another key can't buy).
3. In the app: ✦ UPGRADE → Premium screen. Prices now come from Play (localized; the USD note disappears).
   - **Monthly**: select → Get PDF NOVA Pro → test card "always approves". PRO badge, no ads, unlimited tools,
     "You're Pro · Monthly", Manage subscription opens Play. **Test subscriptions renew every 5 minutes** (a
     month = 5 min; up to 6 renewals, then they expire).
   - **Yearly**: same flow; a test year renews every **30 minutes**.
   - **Lifetime**: select → buy → "You're Pro · Lifetime", no Manage subscription.
   - **Expiry**: cancel a test subscription in Play (Manage subscription) and wait for the period to end. Reopen
     the app (or come back to it after 10+ minutes): the UPGRADE button, ads and limits return, and every
     document is still there.
   - **Restore**: clear the app's data (or reinstall), open Premium → Restore Purchases → Pro comes back.
   - **Declined card / cancel**: "The purchase didn't go through. You were not charged." / "Purchase cancelled."
   - **Pending payment** ("slow" test card): the button shows Processing…, and Pro turns on when Play confirms.
4. Play Console → Order management lists test orders and can refund them (refund → Pro turns off at the next
   check).
