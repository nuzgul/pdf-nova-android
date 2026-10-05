# AI: what you need to provide

PDF NOVA's on-device features need nothing: structured summaries (document type + key facts with pages), Tasks &
Deadlines, "Found in the document" answers, passage search across documents, OCR. The features below need a
cloud model:

- written summaries (overview and key points in plain language)
- written answers to questions, for one document or across several
- translation (text, page or whole document; EN/FR/AR/ES/DE/IT)
- AI Study (notes, flashcards, quiz, Q&A, glossary, explanations)

## Current setup: free, done

Cloud AI is **on**, at no cost and with no card: a Cloudflare Worker (`backend/worker/`) calls **Groq** (free
gpt-oss-120b), and falls back to **Cloudflare Workers AI** when Groq's free per-minute budget is used up. Details
and limits: `docs/CLOUD_SETUP.md` → "Live free deployment". The only credential is the `GROQ_API_KEY` Worker
secret. To move to a paid model later, change the provider on the server; the app doesn't change.

## Production with a paid provider: deploy the PDF NOVA backend

1. **Get a provider key.** Recommended: an **Anthropic API key** (console.anthropic.com → API keys). The backend
   defaults to `claude-opus-5`. OpenAI or Google Gemini also work (`AI_PROVIDER=openai|gemini`).
2. **Deploy `backend/`** (see `backend/README.md`) with these environment variables:
   - `ANTHROPIC_API_KEY=sk-ant-…` (or `AI_PROVIDER=openai` + `OPENAI_API_KEY`, or `AI_PROVIDER=gemini` + `GEMINI_API_KEY`)
   - optional: `AI_MODEL`, `PDFNOVA_APP_TOKEN`, `RATE_LIMIT_PER_MINUTE`
   - for Office → PDF of legacy formats / high fidelity: `GOTENBERG_URL` (docker-compose includes Gotenberg)
3. **Serve it over HTTPS**, e.g. `https://api.your-domain.com`.
4. **Build the app** with:
   ```
   --dart-define=PDFNOVA_API_BASE_URL=https://api.your-domain.com
   --dart-define=PDFNOVA_APP_TOKEN=<same value as the backend, if you set one>
   ```
5. **Check** in a debug build: Settings → Developer diagnostics → "Cloud AI (production)" shows the URL. In the app,
   Settings → AI features → Cloud AI reads "Configured".

Users still have to agree before anything is sent (consent sheet on first use; they can turn it off in Settings).

## Development only (insecure): direct provider key

For trying features on your own device without a backend, **debug builds only**:

```
flutter run \
  --dart-define=PDFNOVA_DEV_AI_PROVIDER=anthropic \
  --dart-define=PDFNOVA_DEV_AI_KEY=sk-ant-… \
  --dart-define=PDFNOVA_DEV_AI_MODEL=claude-opus-5   # optional
```

`PDFNOVA_DEV_AI_PROVIDER` can be `anthropic`, `openai` or `gemini`. Settings shows "Developer key (insecure)".
Release builds ignore these values completely (they are compile-time constants that are empty in release),
but never pass a real key to a build you distribute.

## Exact credential and configuration fields

| Where | Name | Example | Needed for |
|---|---|---|---|
| Backend env | `ANTHROPIC_API_KEY` | `sk-ant-api03-…` | Cloud AI (default provider) |
| Backend env | `AI_PROVIDER` | `anthropic` / `openai` / `gemini` | Choosing a provider |
| Backend env | `OPENAI_API_KEY` | `sk-…` | Cloud AI via OpenAI |
| Backend env | `GEMINI_API_KEY` | `AIza…` | Cloud AI via Gemini |
| Backend env | `AI_MODEL` | `claude-opus-5` | Optional model override |
| Backend env | `GOTENBERG_URL` | `http://gotenberg:3000` | Office → PDF on the cloud (legacy DOC/XLS/PPT, ODF, RTF, high fidelity) |
| Backend env | `PDFNOVA_APP_TOKEN` | random string | Optional light client check |
| App build | `PDFNOVA_API_BASE_URL` | `https://api.your-domain.com` | Turns on every cloud feature |
| App build | `PDFNOVA_APP_TOKEN` | same as backend | Only if the backend sets one |
| App build (debug only) | `PDFNOVA_DEV_AI_PROVIDER`, `PDFNOVA_DEV_AI_KEY`, `PDFNOVA_DEV_AI_MODEL` | see above | Local testing without a backend |
