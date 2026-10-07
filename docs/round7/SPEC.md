# Round 7 — auth + cloud providers for real (owner request 2026-10-07 ~04:15, verbatim summary of every requirement)

Owner instruction on pacing: "go full speed and when hit 99% just stop and continue when usage refresh".
Screenshots: OneDrive "Configuration required" dead-end modal with both Close and Cancel; profile sheet signed in
(balrogmt@gmail.com, PDF NOVA Pro on the QA build) — so Firebase sign-in works on the phone.

Rules: modify the EXISTING app, don't redesign unrelated screens, fix real auth/cloud behaviour (not labels only).
Never claim Google/Facebook/Dropbox/OneDrive work unless tested end to end.

1. **Email verification without logout.** Create account → verify in the browser → return → profile shows Verified
   automatically (reload user, refresh token, refetch backend profile, drop stale state). On resume, if signed in and
   showing Unverified: one lightweight refresh. Manual "Refresh verification status". Resend verification with a cooldown.
2. **Provider buttons:** separate rows: [G] Continue with Google / [f] Continue with Facebook / [MS] Continue with Microsoft /
   ──── OR ──── / [mail] Continue with Email. Official icons and brand rules. No Google icon beside email sign-up.
3. **Facebook sign-in (real)** on Create Account and Sign In: OAuth → back to the app → session → profile updates at once.
4. **Account linking:** no duplicate accounts across Email / Google / Facebook / Microsoft for the same real user. Secure
   linking only. Never merge just because an unverified e-mail string matches. Protect against takeover.
5. **Dropbox end to end:** connect (official OAuth, PKCE, state) → deep link back → Connected → browse → import → open →
   save/export back → refresh → disconnect → reconnect. Audit app key, redirect URI, Android deep link/intent filter,
   callback, PKCE, state, scopes, token exchange/refresh, secure storage, listing, upload, download. No client secret in the APK.
6. **OneDrive end to end** with Microsoft auth + Graph: same flow; audit client id, redirect URI, package/deep link,
   MSAL/OAuth config, PKCE, scopes, Graph permissions, tokens, refresh, storage, listing, upload/download, revoke. No secret.
7. **Configuration required state:** no dead-end modal. Concise "OneDrive · Configuration required"; technical detail only
   in developer diagnostics. With config present: "Connect". Same for Dropbox.
8. **Cloud states:** Connect / Connecting… / Connected / Refreshing… / Authentication expired / Connection failed /
   Configuration required. No fake success. OAuth failure → useful error + Retry. Never Close AND Cancel doing the same thing.
9. **Cloud access is FREE:** Google Drive / Dropbox / OneDrive connect, browse, import, export for Free users. Pro unrelated.
10. **Security:** OAuth 2.0 / OIDC, PKCE, state/nonce, secure deep links, Keystore-backed token storage, expiry handling,
    logout/revoke, callback validation. Never store passwords, client secrets, refresh tokens in SharedPreferences, tokens in logs.
11. **Test exact flows:** email verify-without-logout; Google and Facebook sign-in refresh the UI at once; Dropbox and
    OneDrive connect → browse → import → export → disconnect → reconnect; plus OAuth cancel, network failure, expired
    token, revoked permission, app restart while connected, app resume, dark/light.
12. **Missing credentials:** don't stop at "configuration required": finish all app-side code, then list EXACTLY what the
    owner must provide (Dropbox app key, redirect URI, scopes, console settings; Microsoft client id, account type,
    redirect URI, Graph permissions, app-registration settings; Facebook App ID, callback URI, key hash, settings).
    Don't ask for client secrets a public mobile client must not use.

FINAL REPORT (concise, 12 points): 1 email verification refresh fixed; 2 logout/login no longer required yes/no; 3 Google
button/icon corrected; 4 Facebook status; 5 Dropbox status; 6 Dropbox import/export tested yes/no; 7 OneDrive status;
8 OneDrive import/export tested yes/no; 9 account linking behaviour; 10 remaining credentials/configuration; 11 flutter
analyze/test status; 12 remaining blockers.

## Values already known (for item 12)
- Android key hashes (Facebook "Key Hashes"): upload/release+QA `12tsfJp3M5hIefFW6V5vuxfCPWs=`, debug `Rh9GJYHqIZHh1U7b79xqW1jAdbw=`.
- SHA-1 upload `D7:6B:6C:7C:9A:77:33:98:48:79:F1:56:E9:5E:6F:BB:17:C2:3D:6B`, debug `46:1F:46:25:81:EA:21:91:E1:D5:4E:DB:EF:DC:6A:5B:58:C0:75:BC`.
- Firebase project `pdf-nova-2e8ae`; Firebase auth handler (Facebook/Microsoft redirect): `https://pdf-nova-2e8ae.firebaseapp.com/__/auth/handler`.
- App OAuth redirect for Dropbox / Microsoft drives: `com.pdfnova.app.oauth:/callback` (same scheme for prod and QA flavors — see progress notes).
