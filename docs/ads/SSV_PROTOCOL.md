# Rewarded ads — server-side verification (SSV) protocol

Shared contract between the app (`lib/core/ads`, `lib/core/credits`) and the Worker (`backend/worker`, base URL
`https://pdf-nova-api.paperly-api-worker.workers.dev`). The backend is the authority: the app grants a reward only after
the server says the AdMob callback for that ad was verified.

## Identity (who earns the reward)
- Signed in: `Authorization: Bearer <Firebase ID token>` (verified with `verifyFirebaseIdToken`) → subject `u:<uid>`.
- Guest: `POST /v1/rewards/guest` (no body, rate-limited per IP) → `{ guestToken }`. Token = `base64url(json{g,iat}).base64url(HMAC-SHA256)`
  with the Worker secret `GUEST_TOKEN_SECRET`; `g` = 128-bit random id. App keeps it in secure storage and sends
  `Authorization: Guest <guestToken>` → subject `g:<g>`. The server never trusts a user id sent by the app.
- `userId` given to AdMob = opaque `base64url(HMAC-SHA256(GUEST_TOKEN_SECRET, "admob:" + subject))[0..22]` — no uid, no e-mail.

## Flow
1. **Intent** — `POST /v1/rewards/intent` `{ "kind": "documents" | "ai" }` (auth) → `{ nonce, userId, expiresAt }`.
   nonce = 128-bit random base64url, valid 30 min. Row in `reward_intents` (status `pending`).
2. **Ad** — the app loads the rewarded unit for that kind, sets
   `ServerSideVerificationOptions(userId: userId, customData: nonce)` before `show()`.
3. **Callback** — AdMob calls `GET /v1/admob/ssv?ad_network=…&ad_unit=…&custom_data=<nonce>&reward_amount=…&reward_item=…&timestamp=…&transaction_id=…&user_id=…&signature=…&key_id=…`
   - Message = the raw query string up to (not including) `&signature=`; `signature` is web-safe base64 DER ECDSA
     P-256/SHA-256; keys from `https://www.gstatic.com/admob/reward/verifier-keys.json` (cached, refetched on an unknown
     `key_id`). Bad / missing signature → `403`, nothing stored.
   - `ad_unit` (numeric id after `/`) must be in var `ADMOB_REWARDED_UNITS` (`{"<id>":"documents","<id>":"ai"}`);
     `reward_item` / `reward_amount` must match var `ADMOB_REWARDS` for that kind; `timestamp` not more than 10 min in the future.
   - `INSERT OR IGNORE` into `ad_reward_transactions` (`transaction_id` PRIMARY KEY). Already there → `200`, nothing granted again.
   - Intent check: nonce exists, `pending`, not expired, same `userId`, same kind → `status = 'verified'` (single
     conditional UPDATE). Otherwise the transaction is stored `rejected` with a reason. A valid signature always gets
     `200` (AdMob's console test callback has no intent: stored as `test`).
4. **Claim** — `POST /v1/rewards/claim` `{ nonce }` (auth, same subject) →
   - `{ status: "pending" }` until the callback arrives (app polls ~every 1.5 s, up to 30 s, then "still verifying").
   - documents: `{ status: "granted", kind: "documents", credits: 3 }` exactly once (`verified → claimed`, conditional UPDATE).
   - ai: `{ status: "granted", kind: "ai", step: 1 | 2, unlocked: bool }`; the 2nd claimed AI ad within 60 min creates
     one AI unlock (`ai_unlocks`, 1 use, 60 min). `rejected` / `expired` → `{ status: "rejected" }`.
   - A repeated claim by the same subject (the app lost the answer) replays the original `granted` answer and grants
     nothing more (an AI unlock's id is the claimed nonce, so the replay knows step 2); another subject gets `rejected`.
     Older Workers answered `{ status: "claimed" }`: the app still treats that as earned for documents.
5. **AI use** — Free AI calls send the same identity as the claims (`Bearer` when signed in, else `Guest`). `/v1/ai/:task`
   for Free users takes one unlock for the request's subject per action: taking it opens a 10-min window in which that
   subject's further requests (summary chunks, translate chunks, regenerate) pass; only the request that took it gives
   it back on an upstream failure. Enforced only when var
   `REQUIRE_AI_UNLOCK = "true"` AND Play credentials exist (Pro must be provable server-side first, otherwise Pro users
   would be blocked).

## Storage (D1 `pdfnova-vault`, migration `backend/worker/rewards_schema.sql`)
`reward_intents(nonce PK, subject, user_id, kind, status, created_at, expires_at, transaction_id)`
`ad_reward_transactions(transaction_id PK, nonce, user_id, ad_unit, reward_item, reward_amount, kind, status, reason, created_at, verified_at)`
`ai_progress(subject PK, steps, window_start)` · `ai_unlocks(id PK, subject, uses_left, expires_at)` · `rate_limits(key PK, window, count)`

## Rules
- Logs: path, status, duration, transaction id prefix only — never tokens, documents or e-mails.
- Rate limits: guest creation 10/h per IP; intents 30/h per subject.
- App offline / server unreachable → "Internet connection is required to unlock this operation." and nothing granted.
- Dev builds (`kDebugMode`, Google sample ad units, no SSV possible) may grant on the client callback; QA and production never do.
