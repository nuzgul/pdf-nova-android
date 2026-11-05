# Owner request 2026-11-05 — universal Android production audit (pasted prompt, reused across 5 projects)

Mid-run addition: "Leave anything needs chrome to last step".

Summary of the 16 sections (the owner's headings, condensed; the prompt is generic, not PDF NOVA-specific):
0. Choose model / reasoning effort per task autonomously (Opus high for architecture, security, crypto, hard
   debugging, final audit; Sonnet medium for cleanup, deps, UI, tests, Play config); never ask; don't fake switching.
1. Identify the app from the code (name, id, purpose, users, framework, architecture, features, state, backend, auth,
   storage, permissions, monetization, build, tests, readiness); classify issues P0–P3; initial assessment.
2. Safe cleanup: dead code, unused files / deps / assets / permissions, debug code, fake data, logging, deprecated
   APIs, old branding — check reflection, manifest, channels, generated code before deleting; then analyze, lint,
   tests, build, critical workflows.
3. Security audit and hardening (top priority; OWASP MASVS/MASTG): auth, sessions, tokens, storage, crypto, Keystore,
   DB, backend rules, API, TLS, exported components, deep links, intents, providers, WebViews, SDKs, backup, clipboard,
   notifications, logging, permissions, dependency CVEs; secrets in the APK; never risk existing encrypted data;
   document residual risk honestly.
4. Performance: baseline, then fix measured bottlenecks (startup, frames, CPU, RAM, leaks, battery, I/O, size);
   never invent numbers.
5. Existing features and UX: works, persists, errors, restart, network failures, first-time users, data loss,
   navigation, accessibility; improve before adding.
6. Product recommendations: competitors, strengths, weaknesses, up to 5 improvements (value, differentiation,
   complexity, risk, privacy, cost, monetization, priority); choose A (one standout feature), B (make one feature
   best-in-class) or C (add nothing; launch); don't implement speculative features.
7. Backend / production services actually used: config, auth, permissions, endpoints, retries, offline, privacy,
   monitoring, cost controls; no fake connected states.
8. AdMob and Play Billing where used: PBL version, products, acknowledgement, server verification, entitlements,
   renewals, refunds, restore, disclosures; ad ids, test separation, frequency, rewarded verification, consent,
   app-ads.txt, Pro ad removal; never click live ads; no client-only Pro unlock.
9. Play Console: release config (ids, versions, SDKs, AAB, signing, 16 KB, devices, permissions), store listing TEXT
   only — **do not touch screenshots, feature graphics or any promotional visuals** —, policy declarations (Data
   safety, ads, audience, rating, permissions, account deletion, privacy, app access, subscriptions) from real
   behaviour, operational config (tracks, vitals, products, pre-launch reports); distinguish configured in code /
   in console / tested / production-verified / owner-only; never claim 100 % unless true.
10. Automated QA matrix and regression testing (static analysis, unit, UI, integration, security, release build);
    no invented results.
11. Stop with "PHYSICAL DEVICE REQUIRED — Please connect your Android phone to continue final production testing."
    when the phone is needed; save the checkpoint; never call emulator testing physical-device testing.
12. Final GO / NO-GO with BLOCKER / HIGH / MEDIUM / LOW; no public publication without authorization; closed-testing
    process as the final release-access milestone.
13. Standing authorization for routine, reversible engineering work; stop only for owner-only approvals, legal
    declarations, money, destructive data operations, public publication, unsupported permissions.
14. Communication: first response = identification, maturity, health, security, performance, features,
    recommendations, Play readiness, roadmap; then updates only for phases, critical findings, blockers, device needs,
    owner actions.
15. Docs: `docs/PRODUCTION_AUDIT_AND_OPTIMIZATION.md` (identity, audit, cleanup, security, benchmarks, fixes,
    recommendations, Play readiness, monetization, tests, blockers, GO / NO-GO) + a concise HANDOFF.
16. Completion criteria: all of the above verified, device testing done or explicitly pending, blockers listed,
    justified GO / NO-GO. "DO NOT REBUILD IT."
