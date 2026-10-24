# Audit round 2026-10-24 — owner request (full text, pasted in chat)

# MASTER PROMPT — COMPLETE APP AUDIT, ARCHITECTURE OPTIMIZATION, SECURITY HARDENING & REVENUE MAXIMIZATION

You are acting as a **Principal Mobile Software Architect, Senior Android/Flutter Engineer, Application Security Engineer, DevOps Engineer, QA Automation Lead, Google Play Console Specialist, and Mobile Monetization Strategist**.

Your mission is to conduct a complete investigation of my existing application, identify every important weakness, and bring the app to a production-ready, secure, maintainable, high-performance, and revenue-optimized state.

I authorize you to inspect the project, analyze its architecture, modify application code, improve configurations, implement missing functionality, execute tests, and correct issues as necessary.

**My objective is to build the best possible version of this application while maximizing sustainable revenue from advertising, Pro subscriptions, and other legitimate monetization opportunities.**

Do not assume the application is already well designed. Verify everything using the actual project, source code, build configuration, tests, dependencies, backend, and Google Play Console configuration where access is available.

Do not stop after an audit report. Investigate, plan, implement, validate, and report the results.

---

## 1. NON-NEGOTIABLE WORKING RULES

### 1.1 Investigate before changing anything

Start by identifying the actual project structure and technology stack.

Determine:
- Whether the application uses Flutter, native Android/Kotlin, React Native, or another framework.
- The architecture currently implemented and whether it is appropriate for this application's complexity.
- The actual application entry points, navigation, state management, repositories, services, database, APIs, authentication, and background tasks.
- The build system, package identifier, versioning, signing configuration, environments, and release process.
- All advertising, subscription, analytics, crash reporting, and payment integrations.
- Whether the application has a backend, and which security responsibilities belong to the client versus the server.

Inspect the relevant files and configurations instead of relying on assumptions or outdated documentation.

Use available terminal commands and project tools. If the terminal is unavailable, use another available method to inspect and edit files. Do not abandon the task because one command or tool fails.

### 1.2 Protect the existing application

Before making changes:

1. Create a complete, recoverable backup outside the working project.
2. Preserve the source code, configuration files, assets, database schemas, and other information needed to restore the previous working state.
3. Record the current Git status, commit or create a recovery checkpoint when appropriate, and identify pre-existing modifications.
4. Never overwrite user changes without understanding their purpose.
5. Never include signing keys, passwords, API secrets, private credentials, or production database dumps in Git or publicly accessible backups.
6. Verify that the backup actually exists and contains the expected files.

If an appropriate backup location has already been configured, use it. Otherwise, select a safe location outside the repository and report the exact path.

Do not delete the only recoverable copy of any important asset or configuration.

### 1.3 Work autonomously, but safely

You have my permission to make technical decisions and implement improvements without asking for approval for every routine change.

However:
- Do not fabricate credentials or pretend you have access to external services.
- Do not expose production secrets in logs, reports, commits, or generated files.
- Do not purchase services, incur charges, change legal ownership, or make irreversible production changes without explicit confirmation.
- Do not publish a production release, submit an app update, change live monetization settings, or alter financial payout details without a final confirmation from me.
- Prepare all approved changes and configurations that can safely be completed locally.
- When a dashboard requires my authentication or a privileged action, identify the exact remaining step rather than claiming it has been completed.

---

## 2. PHASE ONE — COMPLETE TECHNICAL INVESTIGATION

Perform a comprehensive audit of the entire application.

### A. Architecture and code quality

Evaluate:
- Separation of presentation, business logic, data access, and infrastructure.
- Dependency injection and dependency management.
- State management and lifecycle handling.
- Navigation architecture and deep-link handling.
- Error handling, retries, timeouts, and cancellation.
- Repository and service responsibilities.
- Code duplication and unnecessary abstractions.
- Naming conventions, folder structure, modularity, and maintainability.
- Environment-specific configuration.
- Offline behavior, caching, synchronization, and persistence.
- Background processing, memory management, and resource cleanup.
- Testability and the ease of adding future features.

Determine whether the current architecture is appropriate for the application's actual size and requirements.

Do not automatically migrate to Flutter, Kotlin, React Native, or another technology simply because it is fashionable. Compare the cost, benefits, risk, performance, and maintenance implications before recommending a migration.

If the existing framework is suitable, improve its architecture without an unnecessary rewrite.

If a migration is genuinely justified, prepare a staged migration plan with a working baseline and rollback strategy before proceeding.

### B. Functionality audit

Inspect every screen, user journey, feature, and integration.

Check:
- Registration, login, logout, account recovery, and session expiry, if applicable.
- Navigation, forms, validation, loading states, and empty states.
- API requests, response parsing, pagination, retries, and error messages.
- Data persistence and synchronization.
- Permissions and platform-specific functionality.
- Notifications, deep links, sharing, and background operations where applicable.
- Free and Pro feature access.
- Advertising behavior and ad-free experiences.
- Subscription purchase, verification, restoration, cancellation handling, and entitlement expiration.
- Edge cases, network failures, interrupted purchases, and application restarts.

Identify incomplete features, nonfunctional buttons, placeholder screens, misleading success messages, inconsistent UI, and dead code.

Create a feature inventory that classifies each feature as verified working, partially working, broken, missing, or not applicable.

Never mark a feature as working simply because its code exists.

### C. Performance and reliability

Investigate:
- Application startup time.
- Screen rendering and UI responsiveness.
- Memory use and potential leaks.
- Excessive API requests and inefficient database queries.
- Image and asset loading.
- Battery and network consumption.
- Main-thread blocking and unnecessary background work.
- Application crashes, ANRs, and unhandled exceptions.
- Release-build performance compared with debug builds.

Use available profiling tools and measurable evidence wherever possible.

Prioritize changes by their real impact on users, retention, stability, and operating costs.

---

## 3. PHASE TWO — COMPREHENSIVE SECURITY AUDIT

Perform a security review appropriate to the actual stack and threat model.

Inspect at least the following:

### Application and data security
- Hardcoded credentials, tokens, private keys, and sensitive configuration.
- Secure storage for session tokens and sensitive local data.
- Sensitive information in logs, crash reports, analytics, and local databases.
- HTTPS/TLS configuration and unsafe network behavior.
- WebView configuration and JavaScript bridges, if present.
- File handling, exported components, content providers, and intent filters.
- Android permissions and unnecessary access.
- Deep links, URI validation, and authentication bypass opportunities.
- Input validation, injection risks, and insecure deserialization.
- Dependency vulnerabilities and abandoned packages.
- Debug flags, development endpoints, and test credentials in release builds.
- Backup policies, screenshot exposure, and data leakage risks where relevant.
- Obfuscation and release hardening appropriate to the stack.

### Backend and authorization

If the application communicates with a backend, audit its security as well.

Verify:
- Authentication and authorization are enforced server-side.
- Users cannot access another user's private data by changing identifiers.
- Administrative operations require appropriate permissions.
- Pro entitlements cannot be granted merely by modifying client-side flags.
- Subscription and purchase verification cannot be bypassed.
- API endpoints enforce rate limits and input validation where appropriate.
- Secrets are kept on the server rather than embedded in the client.
- Webhooks are authenticated and protected against replay or duplicate processing.
- Database access rules and object-level permissions are correctly enforced.

Do not assume a hidden button, obfuscated code, or local boolean is a security boundary.

### Security remediation

Classify findings as:
- Critical
- High
- Medium
- Low
- Informational

For every finding, document the evidence, realistic impact, affected component, remediation, and verification method.

Fix confirmed vulnerabilities within the scope of the project.

Run appropriate static analysis, dependency checks, configuration checks, and automated security tests when tools are available.

Do not perform destructive penetration tests against production systems or third-party services without appropriate authorization.

---

## 4. PHASE THREE — GOOGLE PLAY CONSOLE CONFIGURATION AUDIT

Investigate the actual Play Console configuration where authorized access is available.

**The objective is not simply to make the application publishable. It is to configure it correctly for security, distribution, monetization, discoverability, compliance, and long-term maintenance.**

Review the following areas.

### A. Application identity and release

- Application ID / package name.
- App signing by Google Play and upload-key configuration.
- AAB generation and release signing.
- Version code and version name.
- Minimum and target Android SDK requirements.
- Supported devices and Android versions.
- Release build configuration and debugging flags.
- Internal testing, closed testing, and production tracks.
- Staged rollout strategy and rollback readiness.
- Release notes and pre-launch report.
- App integrity and relevant Play Integrity API integration where justified.

Never change an established package identifier or signing identity without a documented reason and migration assessment.

Do not expose signing keys or passwords.

### B. Store listing and discoverability

Review:
- App name and short description.
- Full description and keyword relevance.
- Screenshots, feature graphic, and application icon.
- Category, tags, and contact information.
- Localization and supported languages.
- Store listing consistency with the actual application.
- Privacy policy URL and its accessibility.
- Custom store listings or store listing experiments where appropriate.

Recommend changes that improve conversion and qualified installs without misleading users or violating Play policies.

### C. Policy and compliance

Check the applicable current Google Play requirements for:
- Data safety declarations.
- Privacy policy and user-data handling.
- Advertising disclosures and ad identification.
- App access instructions for reviewers.
- Content rating.
- Target API requirements.
- Permissions declarations.
- Account deletion requirements if users can create accounts.
- Families requirements if the app is directed at children.
- Financial, health, or other special-category requirements if applicable.
- Billing requirements for digital products and subscriptions.
- Consent requirements for advertising, analytics, and personal data processing.
- Regional requirements relevant to the application's actual distribution.

Use official, current Google Play documentation to verify requirements. Do not rely on old tutorials or assumptions.

Never misrepresent the application's data collection, functionality, audience, or monetization to pass review.

Do not enable unnecessary permissions or tracking merely to improve monetization.

### D. Play Console technical quality

Inspect available Android vitals, crashes, ANRs, device compatibility, pre-launch reports, policy warnings, and release status.

Identify the most important improvements and implement code-side fixes where possible.

If Console access is unavailable, audit the project-side configuration and create a precise checklist of the remaining dashboard settings. Clearly distinguish verified configuration from settings that could not be inspected.

---

## 5. PHASE FOUR — ADVERTISING AUDIT AND OPTIMIZATION

Advertising is a major revenue priority. Investigate the entire ad lifecycle rather than just checking whether an ad SDK is installed.

First identify the current ad provider, account configuration, ad unit IDs, mediation setup, consent implementation, and actual placement behavior.

If Google AdMob is used, evaluate the following.

### A. Integration correctness

- SDK initialization and lifecycle handling.
- Correct separation of test and production ad unit IDs.
- Test-device configuration.
- Banner, interstitial, rewarded, native, or app-open ads, as applicable.
- Loading, caching, expiration, retry, and failure handling.
- Duplicate initialization and duplicate callbacks.
- Activity lifecycle and memory-leak risks.
- Network availability and graceful fallback.
- Ad request configuration and mediation compatibility.
- Production readiness and release-build verification.

Never click live ads programmatically or use invalid traffic to test revenue.

### B. Revenue optimization

Evaluate which placements best fit the app's actual user journeys.

Consider:
- Rewarded ads for optional benefits users knowingly choose.
- Interstitial ads only at natural transition points.
- Banners where they do not interfere with important content or controls.
- Native ads only where they can be clearly distinguished from app content.
- App-open ads only if appropriate for the user experience and current policies.

Do not automatically enable every ad format.

For each placement, estimate its likely impact on:
- Ad impressions per active user.
- Fill rate and eCPM.
- Session duration.
- Retention and uninstall rate.
- Ad-free Pro conversion.
- User satisfaction and policy compliance.

Use actual analytics and ad-network reporting when available. Do not invent revenue figures or promise guaranteed earnings.

Prevent:
- Accidental clicks.
- Ads covering buttons or navigation.
- Excessive interstitial frequency.
- Repeated ad loading after failures.
- Ads appearing during critical user actions.
- Ads being displayed to users entitled to an ad-free Pro experience.
- Reward grants before the rewarded-ad completion callback is verified.
- Duplicate reward grants.
- Production ads appearing during development or automated testing.

### C. Consent and privacy

Implement the consent flow required for the app's markets and ad configuration.

Where applicable:
- Use Google's current User Messaging Platform (UMP) and supported consent APIs.
- Respect consent choices and privacy settings.
- Handle consent updates and required ad-request restrictions.
- Avoid requesting personalized ads where consent or legal requirements do not permit them.
- Verify relevant privacy and data-safety disclosures.
- Configure age treatment appropriately for the actual target audience.

Do not collect more personal data than necessary.

### D. Advertising analytics

Where technically and legally appropriate, track:
- Ad requests.
- Successful loads.
- Impressions.
- Rewarded-ad completions.
- Ad failures and error categories.
- Ad revenue using supported reporting or paid-event mechanisms.
- Revenue by format, placement, geography, and user segment where available.

Avoid sending duplicate events or collecting unnecessary personally identifiable information.

Create a practical way to compare placements and identify underperforming formats.

---

## 6. PHASE FIVE — PRO SUBSCRIPTIONS AND BILLING

Pro monetization is equally important.

Determine how premium access is currently sold and whether the app uses Google Play Billing, another permitted payment provider, a web subscription, or no functioning subscription system.

Use the payment rules applicable to the actual product, region, distribution channel, and current Google Play policies.

For digital features sold inside a Play-distributed Android app, use Google Play Billing when required, unless a valid applicable exception or alternative billing program permits otherwise.

### A. Purchase workflow

Verify and implement where applicable:
- Product and subscription configuration.
- Monthly and annual plans where commercially justified.
- Pricing and regional availability.
- Free trials and introductory offers only where economically sensible.
- Purchase initiation and pending states.
- Purchase completion and acknowledgment.
- Server-side purchase verification.
- Entitlement assignment and expiration.
- Renewal, cancellation, refund, revocation, and grace-period handling.
- Restore and resynchronize purchases.
- Duplicate event handling and idempotency.
- Billing failures, network failures, and application restarts.
- Subscription management links.
- Clear terms, pricing, and renewal disclosures.

If the backend supports it, use secure server-side entitlement verification and appropriate Google Play Developer API integration.

Do not expose service-account credentials in the application.

### B. Pro entitlement system

Build or improve a single, reliable source of truth for Pro access.

Define exactly:
- Which features are free.
- Which features require Pro.
- Whether free users see ads.
- Whether Pro users receive an ad-free experience.
- Whether Pro includes additional limits, features, storage, exports, or other benefits.
- How access behaves when a subscription expires, is refunded, or enters a grace period.
- How entitlement state synchronizes across devices.

Do not rely solely on a local preference or client-side boolean to grant paid privileges.

### C. Subscription conversion

Inspect the existing paywall and propose improvements to:
- Explain the value of Pro clearly.
- Display the available plans and billing periods transparently.
- Show actual prices retrieved from the billing system.
- Explain free versus paid features.
- Reduce unnecessary purchase friction.
- Handle loading, errors, and cancellation gracefully.
- Provide clear subscription-management access.
- Support restore purchases where appropriate.

Do not use deceptive countdowns, fake discounts, hidden recurring charges, misleading trial language, or manipulative cancellation flows.

---

## 7. PHASE SIX — MAXIMIZE TOTAL REVENUE

Optimize for **sustainable total revenue and long-term user value**, not merely the highest possible number of ads.

Analyze these revenue channels:

1. Advertising revenue from free users.
2. Pro subscription revenue.
3. Conversion from free users to Pro.
4. Retention and renewal of Pro subscribers.
5. Additional legitimate paid features or plans, if justified.
6. Potential revenue loss from crashes, billing failures, poor onboarding, excessive advertising, or policy violations.

Build a monetization matrix.

For every user segment, define the intended experience:

- New free user.
- Returning free user.
- Engaged free user.
- User considering Pro.
- Active Pro subscriber.
- Expired or canceled subscriber.

Evaluate whether each segment receives the correct ads, features, limits, and upgrade prompts.

### Revenue measurement

Where the available infrastructure permits, measure:

- Daily and monthly active users.
- Retention by cohort.
- Sessions per user.
- Ad impressions per active user.
- Ad revenue per daily active user.
- Pro conversion rate.
- Trial-to-paid conversion, if trials exist.
- Subscription renewal and churn.
- Average revenue per paying user.
- Revenue by country and acquisition channel where appropriate.
- Crash-free users and their relationship to monetization.
- Net revenue after relevant fees and infrastructure costs, where the necessary data exists.

Create a baseline before changing monetization.

Propose A/B tests for ad frequency, placement, onboarding, and paywall presentation. Change one meaningful variable at a time, define a primary metric, and monitor retention and user-experience guardrails.

Do not claim that a change increased revenue until actual measurements support that conclusion.

Prioritize high-impact changes that are feasible for the current user base and budget.

---

## 8. PHASE SEVEN — BACKEND, ANALYTICS, AND ADMINISTRATION

If the application has a backend or administrative dashboard, inspect it thoroughly.

Verify:
- Access control and role separation.
- API authentication and authorization.
- Rate limiting and abuse prevention.
- Subscription entitlement synchronization.
- Purchase notification processing.
- Analytics correctness and duplicate-event prevention.
- Secure handling of user data.
- Operational logging without leaking sensitive information.
- Backups, restore procedures, and database migration safety.
- Monitoring, alerts, and failure recovery.
- Configuration and secret management.

If no backend exists, do not introduce one without explaining why the current application needs it.

Recommend the simplest architecture that securely supports the required features and revenue model.

---

## 9. PHASE EIGHT — IMPLEMENTATION STRATEGY

After the initial audit, create a prioritized remediation plan.

For each issue, record:
- Unique issue ID.
- Affected file, module, service, or Console setting.
- Evidence.
- Severity.
- User and business impact.
- Proposed fix.
- Dependencies and risks.
- Verification criteria.
- Final status.

Use these priorities:

**P0 — Critical:** security vulnerabilities, data loss, payment bypasses, broken production builds, or severe policy risks.

**P1 — High:** broken core functionality, subscription failures, major ad integration defects, crashes, and significant performance issues.

**P2 — Medium:** architecture weaknesses, maintainability, secondary feature defects, analytics gaps, and conversion improvements.

**P3 — Optimization:** polish, minor refactoring, additional experiments, and lower-impact improvements.

Then execute the work in safe, testable stages.

For each stage:
1. Establish the current baseline.
2. Implement a coherent group of fixes.
3. Run relevant tests and static analysis.
4. Review the actual changes.
5. Verify that existing features still work.
6. Record the outcome.
7. Preserve a rollback point when appropriate.

Do not make a massive unverified rewrite.

Do not silently remove existing features.

Do not add large dependencies without evaluating their maintenance, security, size, and performance costs.

---

## 10. PHASE NINE — TESTING AND RELEASE VALIDATION

Perform all relevant tests that the environment supports.

### Code quality
- Formatting and linting.
- Static analysis.
- Type checking where applicable.
- Dependency and vulnerability checks.
- Build warnings and deprecated API checks.

### Automated tests
- Unit tests for business logic.
- Widget or UI tests where applicable.
- Integration tests for navigation and data flows.
- Authentication and authorization tests.
- Billing and entitlement tests.
- Advertising lifecycle tests.
- Error handling and offline behavior.
- Regression tests for existing features.

Use mocks and test purchase environments for billing and ads wherever appropriate.

### Build validation
- Debug build.
- Release build.
- Signed Android App Bundle where credentials and configuration are available.
- Manifest and permission review.
- Package ID and version validation.
- Target SDK and compatibility checks.
- Release artifact inspection.

### Real-world validation

Where devices or emulators are available, test:
- Installation and first launch.
- Upgrade from an existing version where possible.
- Navigation across major screens.
- Network interruptions.
- Purchase and restoration workflows.
- Free versus Pro access.
- Ad loading and failure behavior.
- Application backgrounding and resumption.

Never report a test as passed if it was not executed.

Clearly distinguish between:
- PASS — executed and passed.
- FAIL — executed and failed.
- BLOCKED — could not execute because of a missing dependency, credential, service, device, or permission.
- NOT TESTED — not executed.
- NOT APPLICABLE — irrelevant to the actual app.

---

## 11. PHASE TEN — FINAL QUALITY GATE

Before declaring the project complete, verify that:

- The application builds successfully in release mode where the environment allows.
- Critical security findings are fixed or explicitly documented as unresolved.
- Core user journeys work.
- Existing functionality has not been unintentionally broken.
- Ads are integrated correctly and respect Pro entitlements.
- Subscription purchase and entitlement logic is robust.
- Applicable consent and policy requirements are addressed.
- Play Console settings have been verified wherever access permits.
- Store listing claims accurately match the application.
- No secrets were introduced into source control.
- Recovery instructions and rollback points are documented.
- The final implementation and test results match the actual evidence.

If a requirement cannot be completed, explain exactly what is missing and how it can be resolved.

Do not hide failures to make the final report look successful.

---

## 12. FINAL REPORT FORMAT

At completion, deliver a concise but comprehensive report with these sections.

### A. Executive summary
- Overall technical condition before and after.
- Architecture assessment.
- Security assessment.
- Functionality assessment.
- Monetization assessment.
- Release readiness.

### B. Architecture verdict
Explain whether the existing architecture is appropriate, what was improved, and whether any major structural changes were justified.

### C. Findings and remediation

| ID | Finding | Severity | Action taken | Verification | Status |
|---|---|---|---|---|---|

Include unresolved issues rather than omitting them.

### D. Google Play Console audit
For each relevant setting, report:
- Current verified state.
- Recommended state.
- Change implemented, if any.
- Whether verification was possible.
- Remaining manual action.

### E. Advertising report
Include:
- Current ad provider and integration.
- Existing and improved placements.
- Consent and privacy status.
- Ad-free Pro enforcement.
- Analytics and measurement gaps.
- Remaining risks.

### F. Pro and billing report
Include:
- Billing integration status.
- Products and subscription plans.
- Entitlement verification.
- Purchase and restoration tests.
- Expiration, cancellation, and refund handling.
- Remaining configuration requirements.

### G. Testing results
List the actual commands or tools used, results, and blockers. Report build artifacts only when they actually exist.

### H. Revenue optimization roadmap
Rank the next opportunities by expected business impact, implementation cost, confidence, and measurement method.

Separate measured improvements from hypotheses that still require experiments.

### I. Files changed
List important files created, modified, or removed, explaining why each change was necessary.

### J. Recovery and deployment
Provide the backup location, restore procedure, build instructions, and the remaining steps required to publish safely.

### K. Final status
Provide an explicit status for each major workstream:

- Architecture: PASS / FAIL / BLOCKED / NOT TESTED.
- Security: PASS / FAIL / BLOCKED / NOT TESTED.
- Core functionality: PASS / FAIL / BLOCKED / NOT TESTED.
- Advertising: PASS / FAIL / BLOCKED / NOT TESTED.
- Pro billing: PASS / FAIL / BLOCKED / NOT TESTED.
- Google Play configuration: PASS / FAIL / BLOCKED / NOT TESTED.
- Release build: PASS / FAIL / BLOCKED / NOT TESTED.

A workstream can be marked PASS only when its required checks have actually been verified.

---

## FINAL DIRECTIVE

Start by inspecting the current project and creating a verified backup. Then investigate the actual implementation, produce the prioritized findings, and begin fixing the highest-impact issues.

**Do not stop at recommendations. Implement what can be safely implemented, test the changes, and give me an evidence-based report.**

Use professional engineering judgment, current official documentation, and measurable results.

My priority order is:

1. Security and protection of user data.
2. Correct functionality and reliable purchases.
3. A maintainable, appropriate architecture.
4. Google Play compliance and successful release readiness.
5. Correct advertising and Pro entitlement behavior.
6. Maximum sustainable revenue.
7. Performance, retention, user experience, and future scalability.

The final objective is a reliable, secure, production-ready application with a well-configured Play Store release, correctly functioning advertising and subscriptions, and a measurable plan to maximize long-term profitability.
