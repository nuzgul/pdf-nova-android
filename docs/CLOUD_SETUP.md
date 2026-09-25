# Paperly Cloud: backend contract and setup

Everything that needs a server goes through one HTTPS base URL, set at build time with
`--dart-define=PAPERLY_API_BASE_URL=https://api.example.com`. There's a reference implementation in `backend/`
(Node 23.6+, no framework, official Anthropic SDK, Gotenberg for Office → PDF).

```
Paperly app ──HTTPS──▶ Paperly backend ──▶ Anthropic / OpenAI / Gemini     (AI tasks)
                                       └─▶ Gotenberg (LibreOffice)        (Office → PDF)
```

## Key placement (non-negotiable)

- Provider keys (`ANTHROPIC_API_KEY`, `OPENAI_API_KEY`, `GEMINI_API_KEY`) live **only** in the backend's
  environment or secret manager. They are never in the app, the repository, logs, or a response.
- The app has no secret. `PAPERLY_APP_TOKEN` (optional) is compiled into the app and **is extractable**. It only
  keeps casual scripts away and is not authentication.
- Developer-only direct keys (`PAPERLY_DEV_AI_*`) work in debug builds only and are compiled out of release.

## Environment variables (backend)

| Variable | Required | Default | Meaning |
|---|---|---|---|
| `AI_PROVIDER` | no | `anthropic` | `anthropic`, `openai` or `gemini` |
| `ANTHROPIC_API_KEY` | when provider = anthropic | — | Anthropic API key (console.anthropic.com → API keys) |
| `OPENAI_API_KEY` | when provider = openai | — | OpenAI API key |
| `GEMINI_API_KEY` | when provider = gemini | — | Google AI Studio API key |
| `AI_MODEL` | no | `claude-opus-5` / `gpt-4.1-mini` / `gemini-2.5-flash` | Model id for the chosen provider |
| `GOTENBERG_URL` | for Office → PDF | — (disabled) | e.g. `http://gotenberg:3000` |
| `PAPERLY_APP_TOKEN` | no | — | If set, requests must send `x-paperly-app-token` with this value |
| `RATE_LIMIT_PER_MINUTE` | no | `20` | Per client IP (in memory; use a shared store for several instances) |
| `MAX_AI_BODY_BYTES` | no | `1000000` | Largest AI request body |
| `MAX_UPLOAD_BYTES` | no | `52428800` (50 MB) | Largest file for conversion |
| `AI_TIMEOUT_MS` | no | `120000` | Model call timeout |
| `PORT` | no | `8080` | Listen port (put TLS in front) |

## App build flags

| `--dart-define` | Meaning |
|---|---|
| `PAPERLY_API_BASE_URL` | HTTPS base URL of the backend. Empty = cloud features show "not configured" |
| `PAPERLY_APP_TOKEN` | Optional, must match the backend's `PAPERLY_APP_TOKEN` |

## Endpoints

All responses carry `cache-control: no-store`. Errors are `{"error": "..."}` with these statuses:
400 bad input · 401 token mismatch · 404 unknown task · 413 too large · 415 unsupported file ·
422 model refused · 429 rate limited · 501 feature not configured · 502 upstream failure · 504 timeout.
The app maps them to its own messages ("network unavailable", "file too large", "AI unavailable"…).

### `POST /v1/ai/{task}`: `summarize` · `tasks` · `ask` · `ask_across` · `translate` · `study`

Request (`application/json`). Pages are **1-based**, and chunk ids index the `chunks` array of this request:

```json
{
  "locale": "fr",
  "documents": [{"id": 0, "name": "contract.pdf"}],
  "chunks": [{"id": 0, "doc": 0, "page": 3, "text": "…about 700 characters of page text…"}],
  "question": "What is the notice period?",
  "history": [{"q": "…", "a": "…"}],
  "typeHint": "contract",
  "partials": [{"overview": "…", "fields": [{"key": "parties", "value": "…", "page": 1}]}],
  "kind": "flashcards",
  "text": "…",
  "targetLanguage": "de"
}
```

`question`/`history` are for `ask`/`ask_across`, `typeHint`/`partials` for `summarize` (partials only in the
merge step of a long document), `kind` for `study`, and `text`/`targetLanguage` for `translate` (which has no
chunks). The app never sends a whole file: at most ~60,000 characters of passages per request. Longer
documents are split into parts and merged (map → reduce).

Response: exactly one JSON object per task (schemas in `backend/prompts.json`, generated from the app):

| Task | Shape |
|---|---|
| summarize | `{"documentType", "fields": [{"key", "value"\|null, "chunk"\|null}], "overview", "keyPoints": [{"text", "chunk"}]}` |
| tasks | `{"tasks": [{"task", "responsible", "deadline", "amount", "chunk", "quote"}]}` |
| ask, ask_across | `{"answer", "citations": [{"id", "quote"}]}` |
| translate | `{"translation"}` |
| study | `{"items": [{"front", "back", "options": [], "answer", "chunk"}]}` |

The app validates every reference: a `chunk`/`id` not sent in that request is dropped, and a quote that
doesn't occur in the chunk is removed, so a page number shown to the user always exists.

### `POST /v1/convert?to=pdf`

`multipart/form-data` with one field **`files`** (DOC, DOCX, ODT, RTF, XLS, XLSX, ODS, PPT, PPTX, ODP).
Returns `application/pdf`. The reference backend streams it to Gotenberg's LibreOffice route and back. Nothing
is written to disk. PDF → Office is **not** offered by the cloud path; see `CONVERSION_ARCHITECTURE.md`.

### `GET /healthz`

`{"ok": true}`

## Limits and timeouts

| | App | Backend |
|---|---|---|
| AI request size | ~60k chars of text per request (split beyond) | `MAX_AI_BODY_BYTES` (1 MB) |
| AI timeout | 90 s per request (developer path: 5 min) | `AI_TIMEOUT_MS` (120 s) |
| Upload size | 512 MB import cap | `MAX_UPLOAD_BYTES` (50 MB) |
| Conversion timeout | 3 min | 3 min to Gotenberg |
| Rate | — | `RATE_LIMIT_PER_MINUTE` per IP |

## Privacy

- Nothing is sent until the user agrees. Cloud AI and cloud conversion each have their own consent sheet, and
  either can be revoked in Settings.
- AI requests carry only the passages a task needs. Conversion uploads the one file the user chose.
- The reference backend is stateless: no database and no disk writes. It logs method, path, status and
  duration only, never bodies, document text, file names or IPs beyond the in-memory rate limiter.
- Provider data policies apply to what the backend forwards. With Anthropic's API, inputs aren't used for
  training by default. Configure retention with your provider account, and state it in your privacy policy.

## Hardening before production

1. TLS in front of the backend (the app refuses cleartext in release builds).
2. Real client attestation: Google Play Integrity or Firebase App Check tokens, verified on the backend.
   `PAPERLY_APP_TOKEN` is not enough on its own.
3. Spend control: per-install quotas and provider-side spending limits; alerts on 429/5xx rates.
4. Shared rate limiting (Redis or similar) when running more than one instance.
5. Keep Gotenberg private (not exposed to the internet), with its own CPU/memory limits.
