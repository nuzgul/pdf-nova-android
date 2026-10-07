# Round 7 progress (spec: SPEC.md). Tick steps as they land; one commit per step.

1. [x] Email verification without logout (507330f): refreshVerification on resume + manual refresh, resend cooldown 60 s, test.
2. [x] Cloud drives free for every user (item 9): remove the Pro gate on connect/browse/import/export; tests (cloud_states_test
       "free users see the Pro offer" must change).
3. [x] Configuration required (items 7-8): concise state, one action, technical text only in developer diagnostics; with config
       present → Connect; OAuth failure → error + Retry.
4. [x] Sign-in provider buttons (item 2): Google / Facebook / Microsoft rows, "OR" divider, "Continue with Email"; official marks.
5. [~] Facebook sign-in (item 3): Firebase `signInWithProvider(FacebookAuthProvider())` (hosted handler, no SDK, no secret in the
       APK) behind a `PDFNOVA_FACEBOOK_ENABLED`-style flag like Microsoft; Firebase console needs the Facebook App ID + secret.
6. [~] Account linking (item 4): on `account-exists-with-different-credential` ask the user to sign in with the existing method,
       then `linkWithCredential` the pending one; never link on an unverified e-mail match; tests.
7. [x] Dropbox audit (item 5): redirect scheme collision prod/QA (`com.pdfnova.app.oauth` in both), intent filter, PKCE + state,
       token refresh/revoke, secure storage; fake-server flow test exists (cloud_flow_test).
8. [x] OneDrive audit (item 6): same for Graph (authority /common, scopes, refresh, revoke).
9. [x] analyze, full test, QA APK, 12-point report (only claim what was tested end to end; real providers need the owner's keys).

## Log
- 2026-10-07 04:20 step 1 done, account_profile_sheet_test 8/8.
- step 2 done: ensureCloudPro removed (open, import, save-to-drive), PRO pills/upgrade gone from cloud screens; cloud_states_test 11/11.
- step 3 partly: configuration required = status + one-line snack (no dialog, no technical text; debug log only); "Learn more" removed.
  Still to do: OAuth failure → error + Retry check, single action audit of other cloud dialogs.
- steps 4-6: provider rows with official marks drawn natively (brand_marks.dart: Google G, Facebook f #0866FF, Microsoft squares),
  OR divider, "Continue with Email" reveals the form; Microsoft/Facebook buttons only when PDFNOVA_MICROSOFT_SIGNIN /
  PDFNOVA_FACEBOOK_SIGNIN are set (provider enabled in Firebase) — no button that cannot work. Facebook = Firebase
  signInWithProvider(FacebookAuthProvider) (hosted handler, no SDK/secret in APK). Linking: account-exists-with-different-credential
  keeps the pending credential, linked only after the user signs in with the existing method AND the account e-mail matches.
  Tests: layout + Facebook tap (account_profile_sheet_test 10/10), svg path parser. NOT tested: real Facebook OAuth and real
  linking (need the Meta app + provider enabled in Firebase; FirebaseAuth is not injectable for a unit test).
- steps 7-8 (code audit): flutter_appauth does PKCE S256 + state check; tokens in Keystore-backed FlutterSecureStorage; refresh on 401,
  Microsoft rotates refresh tokens, revoke on disconnect; no client secret anywhere. FIXED: prod and QA shared one redirect scheme
  (login could land in the other app) -> com.pdfnova.app.oauth (prod) / com.pdfnova.app.qa.oauth (QA), docs/CLOUD_STORAGE.md updated.
  Failed/refused login now offers Try again. Cloud tests 44/44 (fake servers). Brand marks rendered and checked (build/brand_marks.png).
  "Dropbox/OneDrive broken" on the phone = the QA build has no PDFNOVA_DROPBOX_APP_KEY / PDFNOVA_MS_CLIENT_ID: owner must register the apps.
  NOT tested against real Dropbox/Microsoft servers (no app keys).
- step 9: flutter analyze clean; full suite 704 passed / 24 skipped / 1 failed (phase4 test still expected the old Pro gate) ->
  updated to the free rule, 9/9 green; QA APK rebuilt 04:38 (Firebase defines; no Microsoft/Facebook flags, so those buttons stay hidden).
  Owner setup list: docs/round7/OWNER_SETUP.md. NEXT (needs the owner): Dropbox app key, Microsoft client id, Facebook app
  + Firebase providers -> then real end-to-end tests on emulator + phone (connect/browse/import/export/disconnect/reconnect,
  cancel, offline, expired token, revoked, restart, resume, dark/light) and the account-linking check with two real providers.
