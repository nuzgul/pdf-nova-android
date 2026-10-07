# Round 7 progress (spec: SPEC.md). Tick steps as they land; one commit per step.

1. [x] Email verification without logout (507330f): refreshVerification on resume + manual refresh, resend cooldown 60 s, test.
2. [x] Cloud drives free for every user (item 9): remove the Pro gate on connect/browse/import/export; tests (cloud_states_test
       "free users see the Pro offer" must change).
3. [~] Configuration required (items 7-8): concise state, one action, technical text only in developer diagnostics; with config
       present → Connect; OAuth failure → error + Retry.
4. [x] Sign-in provider buttons (item 2): Google / Facebook / Microsoft rows, "OR" divider, "Continue with Email"; official marks.
5. [~] Facebook sign-in (item 3): Firebase `signInWithProvider(FacebookAuthProvider())` (hosted handler, no SDK, no secret in the
       APK) behind a `PDFNOVA_FACEBOOK_ENABLED`-style flag like Microsoft; Firebase console needs the Facebook App ID + secret.
6. [~] Account linking (item 4): on `account-exists-with-different-credential` ask the user to sign in with the existing method,
       then `linkWithCredential` the pending one; never link on an unverified e-mail match; tests.
7. [ ] Dropbox audit (item 5): redirect scheme collision prod/QA (`com.pdfnova.app.oauth` in both), intent filter, PKCE + state,
       token refresh/revoke, secure storage; fake-server flow test exists (cloud_flow_test).
8. [ ] OneDrive audit (item 6): same for Graph (authority /common, scopes, refresh, revoke).
9. [ ] analyze, full test, QA APK, 12-point report (only claim what was tested end to end; real providers need the owner's keys).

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
