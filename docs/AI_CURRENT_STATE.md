# AI — current state (audit, 2026-09-25)

This is the truthful state of the code **before** the audit fixes, verified by reading
`lib/core/ai/`, `lib/features/ai/ai_assistant_screen.dart`, `lib/core/config/app_config.dart` and the
tool registry. It is kept up to date at the bottom ("After the fix pass").

## Before the fix pass

| Question | Answer |
|---|---|
| **Current provider** | **None.** No AI company/model is connected. |
| **Current model** | **None.** No model id exists anywhere in the app. |
| **Local or cloud** | Only local, non-AI text processing ran. |
| **API configured** | No. The app never shipped an API key (by design). |
| **Backend configured** | No. `PAPERLY_API_BASE_URL` was empty in every build (debug, release, the test APK). |
| Client code for a backend | `RemoteAiService` (`lib/core/ai/ai_service.dart`) posted to `{PAPERLY_API_BASE_URL}/v1/ai/{ask,summary,study,translate}`; it was never reachable because no URL was set. No backend was ever written. |

### What each "AI" feature actually did

| Feature (UI label) | What really happened | Real AI? |
|---|---|---|
| Summarize document / Summarize PDF | `DocIndex.keySentences()` picked the 7 highest TF-IDF sentences and showed them **verbatim**. This is why the "summary" looked like the document's own text. | **No** (extractive sentence picking) |
| Find action items (Home) | Opened the same assistant screen (`/ai/summary?focus=actions`) and listed sentences containing words like *must/shall/deadline/doit/يجب*, rendered in the same bullet-list card as the summary. It looked identical to the summary. | **No** (keyword filter) |
| Ask PDF | BM25 keyword search over ~700-character passages; showed the best passages with real page numbers. No answer was written. | **No** (lexical retrieval) |
| Find dates / Find amounts | Regex matches with page numbers. | **No** |
| Translate | Disabled: tool availability `needsBackend` → greyed row "Needs the Paperly cloud service". | Not implemented beyond the HTTP client |
| AI Study tools | Disabled the same way. | Not implemented |
| Ask across PDFs | Disabled the same way (the screen itself could index up to 5 PDFs locally). | Not implemented |
| Settings → "AI engine: Not configured — on-device passage finder only" | Accurate but unclear wording; "passage finder" = the BM25 keyword search above. | — |

### Why the cloud features said "Needs cloud service"
`tool_registry.dart` gives Translate, AI Study and Ask Across `availability: _backend`, which returns
`needsBackend` whenever `AppConfig.aiBaseUrl` (`--dart-define=PAPERLY_API_BASE_URL`) is empty — which it always
was. `launchTool` then shows the "needs cloud service" sheet instead of opening the screen.

### Fallback behaviour
With no backend, every AI entry either showed local extractive output (labelled "On-device") or was disabled.
Nothing fabricated answers, but the *Summarize* label promised more than extractive sentence picking delivers.

## After the fix pass
See the "Status" section at the end of this file (updated as fixes land) and `docs/AI_SETUP_REQUIRED.md`
for exactly what is needed to switch real cloud AI on.
