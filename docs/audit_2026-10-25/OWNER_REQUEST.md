# Audit 2026-10-25 — owner request (pasted in chat; condensed by section, wording kept)

FULL APPLICATION AUDIT — ARCHITECTURE, SECURITY, APIS, FEATURES, BUILD & PRODUCTION READINESS.
Act as a Principal Software Architect, Senior Mobile App Engineer, Application Security Specialist, API Engineer, QA
Lead, DevOps Engineer, and Product Strategist. Conduct a complete, evidence-based audit of the entire application.
Determine whether it uses the best architecture, technologies, practices, security, integrations and build
configuration for its purpose. Do not assume the existing implementation is correct because it works.

1. Operating rules — investigate first: framework, languages, architecture, build system; full project structure;
   feature status (implemented / partial / mocked / broken / missing / unused); trace UI → logic → API → storage →
   auth → backend; docs, TODOs, logs, test results; verify findings against code; baseline + prioritized report before
   significant modifications. The first phase is an audit, not permission to rewrite.
2. Architecture and technology audit — separation of concerns, module boundaries, state, navigation, DI, errors and
   logging, config/environments, data models and migrations, offline/caching/background, concurrency and lifecycle,
   duplication/dead code, naming, testability. Compare alternatives (Flutter, React Native, Kotlin, Swift) only where
   relevant; for each significant recommendation give current state, weakness, alternative, benefit, migration cost,
   and whether a rewrite, partial refactor or no change is justified. Use the simplest architecture that fits.
3. Complete functionality audit — inventory every feature and flow (onboarding, auth, profile, settings, main and
   secondary features, forms, permissions, network failures, empty/loading states, background/foreground, offline,
   payments/ads/premium, notifications/deep links, account deletion, admin/support). Find dead buttons, incomplete
   screens, misleading success messages. Feature completeness matrix; never mark a feature working because a screen exists.
4. API and backend audit — endpoints, auth, keys/secrets, validation, timeouts/retries/rate limits, pagination,
   cancellation, error mapping, tokens, versioning, webhooks, DB efficiency, sync, third-party quotas, environments,
   logging of personal data. Distinguish public identifiers from secrets. No destructive production calls. API inventory.
5. Security and privacy audit — OWASP MASVS/MSTG for mobile; authn/authz, secrets, local storage, TLS, input/output
   handling, injection, files, WebView/deep links/exported components, permissions, DB rules, dependency
   vulnerabilities, debug/test leftovers, logging, consent/retention/deletion, abuse prevention. Per finding: severity,
   evidence, impact, remediation, verification, local vs backend/owner. Never print secrets.
6. Build system and release audit — debug/release configs, reproducibility, versions, SDKs, app id, versioning,
   signing, secrets, permissions, shrinking/obfuscation/symbols, crash reporting, tests/lint, CI/CD, store compliance;
   Android: Gradle, manifests, AAB, Play App Signing. Genuine production artifact? No uploads, signing or distribution
   changes without explicit confirmation.
7. Performance, stability, resource efficiency — startup, rendering, memory, CPU/battery/network, assets, DB, caching,
   lists, background work, crashes, low-end devices, artifact size. Separate measured from theoretical.
8. Testing and QA — run applicable unit/integration/contract/UI/regression/static/security/build/a11y/perf checks;
   report what actually ran and passed; add tests for critical defects; never fabricate results.
9. UX and product completeness — consistency, navigation, states, accessibility and localization, permissions,
   onboarding, help/feedback/support, friction, expected features; essential vs optional.
10. Monetization and business logic — free/paid boundary, purchase verification, entitlements, subscription
    lifecycle, restore, ads and consent, failures, fraud, store policy; no deceptive patterns.
11. Dependencies and external services — vulnerabilities, compatibility, maintenance, pinning, licences, duplicates,
    lock-in, pricing/limits, reliability, permissions. Targeted upgrades only.
12. Recommendations — P0 critical / P1 high / P2 improvement / P3 optional; each with problem, evidence, current vs
    proposed, benefits, risks, complexity (S/M/L/XL), prerequisites, tests, acceptance criteria, needed before release.
    No rewrite unless targeted remediation is shown insufficient; name what to preserve.
13. Gap analysis — correct / needs improvement / broken or insecure / incomplete / missing / remove or simplify /
    redesign or replace / valuable additions / release blockers / remaining work / post-release monitoring; concrete
    roadmap with dependencies, acceptance criteria, effort.
14. Deliverables — audit report in the docs directory (e.g. `APP_AUDIT_REPORT.md`) with: executive summary, verified
    stack, architecture, feature matrix, API inventory, security findings, build/release, performance, tests and
    results, UX/a11y, dependencies, missing features, recommendations incl. what to preserve, roadmap, readiness
    checklist, limitations. Distinguish verified facts, observed defects, risks needing testing, recommendations,
    unverifiable items.
15. Execution and change management — preserve the working app; no user-data deletion, no credential exposure, no
    production changes, no release, no destructive migration, no new framework without clear advantage, no large
    changes before the baseline. After the report: list fixes safe here vs needing permissions/credentials/decisions;
    implementation plan; reversible low-risk fixes allowed after a recoverable checkpoint; high-risk or irreversible
    work needs confirmation. Per task: what/why changed, tests and builds run, actual results, remaining issues,
    report updated.
16. Final response — A overall verdict, B top critical findings, C architecture verdict, D functionality verdict,
    E security verdict, F build/release verdict, G roadmap, H remaining blockers, I verification report, J audit
    documentation paths.
Final instruction: rigorous, independent, evidence-driven; not reassuring; no unnecessary work; best practical
solution for this app, not the most complicated one.
