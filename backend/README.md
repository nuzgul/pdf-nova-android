# PDF NOVA backend (reference)

The only component that holds AI provider keys. The app never contains one.

Two ways to run it:
- **`worker/`: Cloudflare Worker, free (live).** Groq free with Workers AI as fallback; `npx wrangler deploy` there.
- **`src/server.ts`: Node + Docker** (Anthropic/OpenAI/Gemini, plus Gotenberg for Office → PDF), for a paid setup.

```
App ──HTTPS──▶ this server ──▶ Anthropic (default) / OpenAI / Gemini       POST /v1/ai/{task}
                           └─▶ Gotenberg (LibreOffice)                     POST /v1/convert?to=pdf
```

Run locally:

```bash
cd backend
npm install
ANTHROPIC_API_KEY=sk-ant-... node src/server.ts
```

Or with Docker (includes Gotenberg for Office → PDF):

```bash
ANTHROPIC_API_KEY=sk-ant-... docker compose up --build
```

Then build the app against it:

```bash
flutter build apk --release --dart-define=PDFNOVA_API_BASE_URL=https://api.your-domain.com
```

The full contract (endpoints, JSON schemas, limits, privacy, hardening) is in `../docs/CLOUD_SETUP.md`.
`prompts.json` is generated from the app (`lib/core/ai/ai_prompts.dart`). A Dart test fails if they drift;
regenerate it with `PDFNOVA_UPDATE_PROMPTS=1 flutter test test/core/ai_prompts_sync_test.dart`.

Status: the HTTP layer, validation, token check, rate limiting and error mapping were smoke-tested locally on
Node 24. The model calls weren't exercised because no provider key was available when this was written.
