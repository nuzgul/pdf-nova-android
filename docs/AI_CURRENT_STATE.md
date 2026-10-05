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
| **Backend configured** | No. `PDFNOVA_API_BASE_URL` was empty in every build (debug, release, the test APK). |
| Client code for a backend | `RemoteAiService` (`lib/core/ai/ai_service.dart`) posted to `{PDFNOVA_API_BASE_URL}/v1/ai/{ask,summary,study,translate}`; it was never reachable because no URL was set. No backend was ever written. |

### What each "AI" feature actually did

| Feature (UI label) | What really happened | Real AI? |
|---|---|---|
| Summarize document / Summarize PDF | `DocIndex.keySentences()` picked the 7 highest TF-IDF sentences and showed them **verbatim**. This is why the "summary" looked like the document's own text. | **No** (extractive sentence picking) |
| Find action items (Home) | Opened the same assistant screen (`/ai/summary?focus=actions`) and listed sentences containing words like *must/shall/deadline/doit/يجب*, rendered in the same bullet-list card as the summary. It looked identical to the summary. | **No** (keyword filter) |
| Ask PDF | BM25 keyword search over ~700-character passages; showed the best passages with real page numbers. No answer was written. | **No** (lexical retrieval) |
| Find dates / Find amounts | Regex matches with page numbers. | **No** |
| Translate | Disabled: tool availability `needsBackend` → greyed row "Needs the PDF NOVA cloud service". | Not implemented beyond the HTTP client |
| AI Study tools | Disabled the same way. | Not implemented |
| Ask across PDFs | Disabled the same way (the screen itself could index up to 5 PDFs locally). | Not implemented |
| Settings → "AI engine: Not configured — on-device passage finder only" | Accurate but unclear wording; "passage finder" = the BM25 keyword search above. | — |

### Why the cloud features said "Needs cloud service"
`tool_registry.dart` gives Translate, AI Study and Ask Across `availability: _backend`, which returns
`needsBackend` whenever `AppConfig.aiBaseUrl` (`--dart-define=PDFNOVA_API_BASE_URL`) is empty — which it always
was. `launchTool` then shows the "needs cloud service" sheet instead of opening the screen.

### Fallback behaviour
With no backend, every AI entry either showed local extractive output (labelled "On-device") or was disabled.
Nothing fabricated answers, but the *Summarize* label promised more than extractive sentence picking delivers.

## After the fix pass (2026-09-25)

Still **no model is configured** in this repository and **no key is in the app**. What changed is that
the app now has a real provider layer, a much more useful on-device mode, and one switch to turn cloud AI on.

### Architecture

```
AiProvider (summarize · extractTasks · askDocument · translate · generateStudyMaterial · askAcrossDocuments)
├── LocalAnalysisProvider: on-device, offline, always available
│     DocumentAnalyzer (type classifier + fields with pages) · extractTasks · BM25 retrieval
└── CloudAiProvider: chunking, map→reduce for long documents, citation validation
      └── AiTransport
            ├── BackendTransport: production. App → HTTPS → PDF NOVA backend → Anthropic / OpenAI / Gemini
            ├── DirectDevTransport: debug builds only, developer key, INSECURE (compiled out of release)
            └── MockAiTransport: tests
```

The task contract (prompts plus JSON schemas) lives in `lib/core/ai/ai_prompts.dart` and `ai_models.dart`. Every page
reference shown to the user is built from a chunk that was actually sent (`refFor`): unknown ids are dropped,
and a quote is kept only if it appears in that chunk.

### What each feature does now

| Feature | Without Cloud AI (default) | With Cloud AI configured + user consent |
|---|---|---|
| Summarize | Structured, type-aware card: document type (12 kinds), key facts for that type with pages ("Not specified" when absent), key sentences quoted with pages. Labelled "read on your device" | Same card plus an overview and key points written by the model, fields filled by the model, all cited |
| Tasks & Deadlines | Obligations, requests and deadlines found in the text: Task / Responsible / Deadline / Amount / Source page. Empty state: "No explicit tasks or deadlines were found in this document." | Model-extracted tasks with the same fields and validated sources |
| Ask PDF | "Found in the document" fact for common questions (total, due date, parties…) plus the best passages with pages | Written answer from the retrieved passages, with citations and conversation history |
| Ask Across Documents | Best passages from each document, labelled with document name and page | Written comparison/answer citing document and page |
| Translate | Clickable; says "Cloud translation isn't configured yet." and sends nothing | Text, one page or whole document → EN/FR/AR/ES/DE/IT; copy, share, save as PDF |
| AI Study | Clickable; says Cloud AI isn't configured | Notes, flashcards, quiz (scored), Q&A, glossary, explanations, from this page, a page range or the whole document, each with its page |

Nothing is uploaded until the user agrees (consent sheet), and only the passages a task needs are sent, never
the file. See `docs/AI_SETUP_REQUIRED.md` for the exact credentials and `docs/CLOUD_SETUP.md` for the
backend contract.

## Round 6 state (2026-10-03)

- Provider in use: the PDF NOVA Worker `https://pdf-nova-api.paperly-api-worker.workers.dev` → **Cloudflare Workers AI**
  `@cf/openai/gpt-oss-120b` (Groq is not configured on this Worker until the owner sets `GROQ_API_KEY`). No key in the app.
- Every AI tool was run against it with real PDFs and checked for grounding and page references: see
  `docs/AI_ARCHITECTURE.md` → "Round 6" (test `test/core/ai_live_test.dart`). Free-tier note: Workers AI's free
  allowance is about 10,000 neurons a day; one summary of a long document costs several requests.
- On-device tools (Find dates, Find amounts, on-device Summarize / Tasks / Ask / Ask across) and the unavailable states
  are tested without network in the same file.
