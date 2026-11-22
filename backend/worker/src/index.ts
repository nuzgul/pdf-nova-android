// PDF NOVA backend on Cloudflare Workers (free plan, no card).
//   App → HTTPS → this Worker → Groq (primary, free) → Cloudflare Workers AI (automatic fallback, same account).
// Same contract as backend/src/server.ts (docs/CLOUD_SETUP.md): POST /v1/ai/{task}, GET /healthz,
// GET /v1/convert/capabilities, POST /v1/convert?to=pdf|docx|xlsx|pptx (Adobe PDF Services, when configured).
// Keys: GROQ_API_KEY is a Worker secret (`wrangler secret put GROQ_API_KEY`); Workers AI needs no key (binding).
// Conversion (docs/CONVERSION_ARCHITECTURE.md), each optional:
//   Office → PDF: a self-hosted Gotenberg (LibreOffice, MIT/MPL, no per-document quota): GOTENBERG_URL, and
//     GOTENBERG_USER + GOTENBERG_PASSWORD when its basic auth is on. Preferred when set.
//   PDF → Office (and Office → PDF without Gotenberg): Adobe PDF Services, ADOBE_CLIENT_ID + ADOBE_CLIENT_SECRET
//     (free tier: 500 documents/month); ADOBE_REGION "eu" keeps files in Adobe's EU region.
// AI and conversion store nothing; request bodies and document text are never logged. Vault Sync (src/vault.ts)
// stores only ciphertext encrypted on the user's devices, in D1 (binding VAULT_DB). Account routes (src/account.ts,
// docs/ACCOUNTS.md) verify Firebase ID tokens and keep only the Play entitlement + small prefs per uid in the same D1.
import contract from "../../prompts.json" with { type: "json" };
import { vault, purgeStaleChunks, type VaultEnv } from "./vault.ts";
import { handleAccount, proOf, type AccountEnv } from "./account.ts";
import { handleRewards, aiUnlockRequired, aiBudget, convertBudget, consumeAiUnlock, refundAiUnlock, purgeRewardRows, type RewardsEnv } from "./rewards.ts";
import { allow, ipKey, routeLimit, type LimitsEnv } from "./limits.ts";
import { handleEvents, type EventsEnv } from "./events.ts";
import { appCheck, type AppCheckEnv } from "./app_check.ts";

interface Env extends VaultEnv, AccountEnv, RewardsEnv, LimitsEnv, EventsEnv, AppCheckEnv {
  AI: { run(model: string, input: unknown): Promise<unknown> };
  GROQ_API_KEY?: string;
  GROQ_MODEL?: string; // default openai/gpt-oss-120b
  WORKERS_AI_MODEL?: string; // default @cf/openai/gpt-oss-120b
  PDFNOVA_APP_TOKEN?: string;
  MAX_AI_BODY_BYTES?: string;
  ADOBE_CLIENT_ID?: string;
  ADOBE_CLIENT_SECRET?: string;
  ADOBE_REGION?: string; // "us" (default) | "eu"
  MAX_CONVERT_BYTES?: string; // default 50 MB
  GOTENBERG_URL?: string; // e.g. https://convert.example.com (no trailing slash)
  GOTENBERG_USER?: string;
  GOTENBERG_PASSWORD?: string;
}

const prompts = (contract as { prompts: Record<string, string> }).prompts;
const schemas = (contract as { schemas: Record<string, unknown> }).schemas;
const PRO_TASKS = new Set(["study", "study_assess"]);
const SCHEMA_FOR: Record<string, string> = { summarize: "summarize", tasks: "tasks", ask: "ask", ask_across: "ask", translate: "translate", study: "study", study_assess: "study_assess", insights: "insights" };

class Refused extends Error {}
class Upstream extends Error {
  readonly status: number;
  readonly retryAfter: number;
  readonly code: string; // the provider's short error code (e.g. Groq's "json_validate_failed"), for the log
  constructor(status: number, retryAfter = 0, code = "") {
    super(`upstream ${status}`);
    this.status = status;
    this.retryAfter = retryAfter;
    this.code = code;
  }
}

const json = (status: number, body: unknown) => new Response(JSON.stringify(body), { status, headers: { "content-type": "application/json", "cache-control": "no-store" } });

/** First {...} in model text (reasoning models occasionally add prose or fences). */
function extractJson(text: string): unknown {
  const start = text.indexOf("{");
  const end = text.lastIndexOf("}");
  if (start < 0 || end <= start) throw new Error("no json object");
  return JSON.parse(text.slice(start, end + 1));
}

// --------------------------------------------------------------------------------------------- Groq (OpenAI-compatible)

async function groq(env: Env, task: string, system: string, user: string, strict: boolean, deadline: number): Promise<string> {
  const schema = schemas[SCHEMA_FOR[task]];
  // What is left before the Workers AI fallback's own share of the task's deadline.
  const left = deadline - Date.now() - WORKERS_AI_RESERVE_MS;
  if (left < 3_000) throw new Upstream(504);
  const r = await fetch("https://api.groq.com/openai/v1/chat/completions", {
    method: "POST",
    headers: { "content-type": "application/json", authorization: `Bearer ${env.GROQ_API_KEY}` },
    body: JSON.stringify({
      model: env.GROQ_MODEL || "openai/gpt-oss-120b",
      messages: [
        { role: "system", content: system },
        { role: "user", content: user },
      ],
      // Reasoning tokens count against the free 8K tokens/minute: keep reasoning short.
      reasoning_effort: "low",
      max_completion_tokens: 2500,
      temperature: 0.2,
      response_format: strict && schema ? { type: "json_schema", json_schema: { name: task, strict: true, schema } } : { type: "json_object" },
    }),
    // A stalled provider must not hold the request: the app gives up after 90 s (groq + one 429 wait + Workers AI fit).
    signal: AbortSignal.timeout(Math.min(GROQ_TIMEOUT_MS, left)),
  });
  if (r.status === 400 && strict) return groq(env, task, system, user, false, deadline); // schema not accepted → plain JSON mode
  if (!r.ok) {
    // Groq's error code and short message go to the log, never its failed_generation (that can quote the document).
    const text = await r.text().catch(() => "");
    let code = `${r.headers.get("content-type") ?? "?"} ${text.length}B`;
    try {
      const e = (JSON.parse(text) as { error?: { code?: string; type?: string; message?: string } }).error;
      code = `${e?.code ?? e?.type ?? ""}: ${(e?.message ?? "").slice(0, 160)}`;
    } catch {
      // not JSON (a proxy page): content type and size only
    }
    throw new Upstream(r.status, Number(r.headers.get("retry-after") ?? 0), code);
  }
  const j = (await r.json()) as { choices?: { message?: { content?: string; refusal?: string } }[] };
  const m = j.choices?.[0]?.message;
  if (m?.refusal) throw new Refused();
  if (!m?.content) throw new Upstream(502);
  return m.content;
}

// --------------------------------------------------------------------------------------------- Workers AI (fallback)

function textFromWorkersAi(r: unknown): string {
  const o = r as Record<string, any>;
  if (typeof o?.response === "string") return o.response;
  if (o?.response && typeof o.response === "object") return JSON.stringify(o.response);
  const choice = o?.choices?.[0]?.message?.content;
  if (typeof choice === "string") return choice;
  if (typeof o?.output_text === "string") return o.output_text;
  const parts: string[] = [];
  for (const item of o?.output ?? []) for (const c of item?.content ?? []) if (typeof c?.text === "string") parts.push(c.text);
  if (parts.length) return parts.join("");
  throw new Upstream(502);
}

const GROQ_TIMEOUT_MS = 20_000;
const WORKERS_AI_TIMEOUT_MS = 55_000;
// One deadline for a whole AI task (strict Groq, its plain-JSON retry, a 429 wait, Workers AI): the app gives up at
// 90 s, and the steps added up to 95-127 s in the worst case (audit 2026-11-21). The fallback keeps at least 20 s.
const TASK_DEADLINE_MS = 85_000;
const WORKERS_AI_RESERVE_MS = 20_000;

async function workersAi(env: Env, system: string, user: string, deadline: number): Promise<string> {
  let timer: ReturnType<typeof setTimeout> | undefined;
  const budget = Math.max(1_000, Math.min(WORKERS_AI_TIMEOUT_MS, deadline - Date.now()));
  const late = new Promise<never>((_, reject) => (timer = setTimeout(() => reject(new Upstream(504)), budget)));
  try {
    const r = await Promise.race([
      env.AI.run(env.WORKERS_AI_MODEL || "@cf/openai/gpt-oss-120b", {
        messages: [
          { role: "system", content: system },
          { role: "user", content: user },
        ],
        max_tokens: 4000,
        temperature: 0.2,
      }),
      late,
    ]);
    return textFromWorkersAi(r);
  } finally {
    clearTimeout(timer);
  }
}

// --------------------------------------------------------------------------------------------- routing

async function runTask(env: Env, task: string, payload: string): Promise<{ result: unknown; via: string }> {
  const system = prompts[task];
  const deadline = Date.now() + TASK_DEADLINE_MS;
  if (env.GROQ_API_KEY) {
    try {
      return { result: extractJson(await groq(env, task, system, payload, true, deadline)), via: "groq" };
    } catch (e) {
      if (e instanceof Refused) throw e;
      // 429 (free-tier minute/day budget) with a short wait: wait once and retry; otherwise use Workers AI.
      if (e instanceof Upstream && e.status === 429 && e.retryAfter > 0 && e.retryAfter <= 12 && Date.now() + e.retryAfter * 1000 + 5_000 < deadline - WORKERS_AI_RESERVE_MS) {
        await new Promise((r) => setTimeout(r, e.retryAfter * 1000));
        try {
          return { result: extractJson(await groq(env, task, system, payload, true, deadline)), via: "groq" };
        } catch {
          // fall through to Workers AI
        }
      }
      console.log(`[pdf-nova] groq unavailable (${e instanceof Upstream ? `${e.status}${e.code ? ` ${e.code}` : ""}` : (e as Error).name}) → workers-ai`);
    }
  }
  return { result: extractJson(await workersAi(env, system, payload, deadline)), via: "workers-ai" };
}

// --------------------------------------------------------------------------------------------- conversion (Adobe PDF Services)

const MEDIA: Record<string, string> = {
  pdf: "application/pdf",
  doc: "application/msword",
  docx: "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
  xls: "application/vnd.ms-excel",
  xlsx: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
  ppt: "application/vnd.ms-powerpoint",
  pptx: "application/vnd.openxmlformats-officedocument.presentationml.presentation",
  rtf: "text/rtf",
  odt: "application/vnd.oasis.opendocument.text",
  ods: "application/vnd.oasis.opendocument.spreadsheet",
  odp: "application/vnd.oasis.opendocument.presentation",
};
const TO_PDF = ["doc", "docx", "xls", "xlsx", "ppt", "pptx", "rtf"];
const LIBREOFFICE_TO_PDF = [...TO_PDF, "odt", "ods", "odp"];
const FROM_PDF = ["docx", "xlsx", "pptx"];

const adobeConfigured = (env: Env) => Boolean(env.ADOBE_CLIENT_ID && env.ADOBE_CLIENT_SECRET);
const gotenbergConfigured = (env: Env) => Boolean(env.GOTENBERG_URL);
const toPdfFormats = (env: Env) => (gotenbergConfigured(env) ? LIBREOFFICE_TO_PDF : adobeConfigured(env) ? TO_PDF : []);
const fromPdfFormats = (env: Env) => (adobeConfigured(env) ? FROM_PDF : []);

/** Office → PDF with LibreOffice in a self-hosted Gotenberg container. */
async function gotenbergConvert(env: Env, file: File): Promise<ArrayBuffer> {
  const body = new FormData();
  body.append("files", file, file.name);
  const headers: Record<string, string> = {};
  if (env.GOTENBERG_USER) headers.authorization = `Basic ${btoa(`${env.GOTENBERG_USER}:${env.GOTENBERG_PASSWORD ?? ""}`)}`;
  const r = await fetch(`${env.GOTENBERG_URL}/forms/libreoffice/convert`, { method: "POST", headers, body, signal: AbortSignal.timeout(90_000) });
  if (!r.ok) throw new Upstream(r.status === 400 ? 422 : r.status === 503 ? 429 : 502);
  return await r.arrayBuffer();
}
const adobeBase = (env: Env) => (env.ADOBE_REGION === "eu" ? "https://pdf-services-ew1.adobe.io" : "https://pdf-services.adobe.io");
const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));

let adobeToken: { value: string; until: number } | null = null; // per isolate; tokens last about a day

async function adobeAuth(env: Env): Promise<Record<string, string>> {
  if (!adobeToken || adobeToken.until < Date.now() + 60_000) {
    const r = await fetch(`${adobeBase(env)}/token`, {
      method: "POST",
      headers: { "content-type": "application/x-www-form-urlencoded" },
      body: new URLSearchParams({ client_id: env.ADOBE_CLIENT_ID!, client_secret: env.ADOBE_CLIENT_SECRET! }),
    });
    if (!r.ok) throw new Upstream(r.status === 400 || r.status === 401 ? 503 : r.status);
    const j = (await r.json()) as { access_token: string; expires_in?: number };
    adobeToken = { value: j.access_token, until: Date.now() + (j.expires_in ?? 3600) * 1000 };
  }
  return { authorization: `Bearer ${adobeToken.value}`, "x-api-key": env.ADOBE_CLIENT_ID! };
}

/** Upload → createpdf / exportpdf → poll → download → delete the assets (Adobe would drop them after 24 h anyway). */
async function adobeConvert(env: Env, bytes: ArrayBuffer, from: string, to: string): Promise<ArrayBuffer> {
  const base = adobeBase(env);
  const auth = await adobeAuth(env);
  const a = await fetch(`${base}/assets`, { method: "POST", headers: { ...auth, "content-type": "application/json" }, body: JSON.stringify({ mediaType: MEDIA[from] }) });
  if (!a.ok) throw new Upstream(a.status);
  const { uploadUri, assetID } = (await a.json()) as { uploadUri: string; assetID: string };
  let resultID: string | undefined;
  try {
    const up = await fetch(uploadUri, { method: "PUT", headers: { "content-type": MEDIA[from] }, body: bytes });
    if (!up.ok) throw new Upstream(up.status);
    const [path, body] = from === "pdf" ? ["exportpdf", { assetID, targetFormat: to }] : ["createpdf", { assetID }];
    const op = await fetch(`${base}/operation/${path}`, { method: "POST", headers: { ...auth, "content-type": "application/json" }, body: JSON.stringify(body) });
    if (op.status !== 201) throw new Upstream(op.status);
    const location = op.headers.get("location");
    if (!location) throw new Upstream(502);
    // The free plan allows 50 outbound requests per call: ≤ 40 polls (about 100 s).
    for (let i = 0; i < 40; i++) {
      await sleep(i < 4 ? 1500 : 2500);
      const st = await fetch(location, { headers: auth });
      if (!st.ok) throw new Upstream(st.status);
      const j = (await st.json()) as { status?: string; asset?: { assetID?: string; downloadUri?: string } };
      if (j.status === "failed") throw new Upstream(422);
      if (j.status === "done" && j.asset?.downloadUri) {
        resultID = j.asset.assetID;
        const d = await fetch(j.asset.downloadUri);
        if (!d.ok) throw new Upstream(d.status);
        return await d.arrayBuffer();
      }
    }
    throw new Upstream(504);
  } finally {
    for (const id of [assetID, resultID]) {
      if (id) await fetch(`${base}/assets/${encodeURIComponent(id)}`, { method: "DELETE", headers: auth }).catch(() => undefined);
    }
  }
}

async function convert(req: Request, env: Env, url: URL): Promise<Response> {
  if (!adobeConfigured(env) && !gotenbergConfigured(env)) return json(501, { error: "conversion not configured on this server" });
  const to = (url.searchParams.get("to") ?? "").toLowerCase();
  // Refuse a declared oversize body before parsing it into memory (the post-parse check below covers a missing header).
  const maxBytes = Number(env.MAX_CONVERT_BYTES || 50_000_000);
  if (Number(req.headers.get("content-length") ?? 0) > maxBytes) return json(413, { error: "file too large" });
  const form = await req.formData();
  const file = form.get("files");
  if (!file || typeof file === "string") return json(400, { error: "file required" });
  const from = (file.name.split(".").pop() ?? "").toLowerCase();
  const ok = (to === "pdf" && toPdfFormats(env).includes(from)) || (from === "pdf" && fromPdfFormats(env).includes(to));
  if (!ok) return json(415, { error: "unsupported conversion" });
  if (file.size > maxBytes) return json(413, { error: "file too large" });
  // Charged only for a request that will be converted: junk requests emptied the 30-day budget (audit 2026-11-21).
  const budget = await convertBudget(req, env);
  if (budget !== "ok") return json(429, { error: budget === "user" ? "rate limited" : "conversion quota reached" });
  const engine = to === "pdf" && gotenbergConfigured(env) ? "libreoffice" : "adobe";
  try {
    const out = engine === "libreoffice" ? await gotenbergConvert(env, file) : await adobeConvert(env, await file.arrayBuffer(), from, to);
    return new Response(out, { status: 200, headers: { "content-type": MEDIA[to], "cache-control": "no-store", "x-pdfnova-convert": engine } });
  } catch (e) {
    if (e instanceof Upstream || (e instanceof Error && e.name === "TimeoutError")) {
      const code = e instanceof Upstream ? e.status : 504;
      console.log(`[pdf-nova] convert ${from}->${to} failed: ${engine} ${code}`);
      if (!(e instanceof Upstream)) return json(504, { error: "conversion timed out" });
      return json(e.status === 422 ? 422 : e.status === 429 ? 429 : 502, { error: e.status === 429 ? "conversion quota reached" : "conversion failed" });
    }
    throw e;
  }
}

export default {
  /** Daily housekeeping (wrangler.jsonc "triggers"): D1 holds every table, nothing else ever deletes these rows. */
  async scheduled(_event: unknown, env: Env): Promise<void> {
    if (!env.VAULT_DB) return;
    await purgeStaleChunks(env.VAULT_DB);
    await purgeRewardRows(env.VAULT_DB);
  },
  async fetch(req: Request, env: Env): Promise<Response> {
    const url = new URL(req.url);
    const started = Date.now();
    let status = 500;
    let check = "";
    try {
      if (req.method === "GET" && url.pathname === "/healthz") return (status = 200), json(200, { ok: true, ai: env.GROQ_API_KEY ? "groq+workers-ai" : "workers-ai", convert: [gotenbergConfigured(env) && "libreoffice", adobeConfigured(env) && "adobe"].filter(Boolean).join("+") || "none" });
      // Firebase App Check on every app route (src/app_check.ts); not on AdMob's own SSV callback. Monitor mode only logs.
      if (url.pathname.startsWith("/v1/") && url.pathname !== "/v1/admob/ssv") {
        const ac = await appCheck(req, env);
        check = ac.outcome;
        if (ac.refuse) return (status = 401), json(401, { error: "app_check" });
      }
      // What this server converts, so the app only offers what works (nothing when Adobe isn't configured).
      if (req.method === "GET" && url.pathname === "/v1/convert/capabilities") {
        return (status = 200), json(200, { toPdf: toPdfFormats(env), fromPdf: fromPdfFormats(env), engine: [gotenbergConfigured(env) && "gotenberg-libreoffice", adobeConfigured(env) && "adobe-pdf-services"].filter(Boolean).join("+") });
      }
      // Per-IP limits for the account and vault routes (src/limits.ts); AI / convert have their own below.
      const limited = await routeLimit(req, env, url.pathname);
      if (limited) return (status = 429), limited;
      // Vault Sync (end-to-end encrypted; its own device authentication): src/vault.ts
      const vr = await vault(req, env, url);
      if (vr) return (status = vr.status), vr;
      // Optional PDF NOVA account (Firebase ID token verified here): src/account.ts
      const ar = await handleAccount(req, env, url.pathname);
      if (ar) return (status = ar.status), ar;
      // Rewarded ads with AdMob server-side verification (docs/ads/SSV_PROTOCOL.md): src/rewards.ts
      const rr = await handleRewards(req, env, url);
      if (rr) return (status = rr.status), rr;
      if (req.method !== "POST") return (status = 405), json(405, { error: "method not allowed" });
      // JSON only on the app's AI / counter routes: a web page can't send a cross-site "simple" (text/plain) POST that
      // spends visitors' per-IP AI allowance or the shared hourly budget (application/json forces a CORS preflight, which
      // this Worker never answers). Audit 2026-11-05 SEC3-5.
      if ((url.pathname === "/v1/events" || url.pathname.startsWith("/v1/ai/")) && !(req.headers.get("content-type") ?? "").toLowerCase().startsWith("application/json")) return (status = 415), json(415, { error: "json required" });
      if (env.PDFNOVA_APP_TOKEN && req.headers.get("x-pdfnova-app-token") !== env.PDFNOVA_APP_TOKEN) return (status = 401), json(401, { error: "unauthorized" });
      // Anonymous usage counters (src/events.ts): their own per-IP budget, so they never eat into AI calls.
      if (url.pathname === "/v1/events") {
        if (!allow(`events:${ipKey(req)}`, 30)) return (status = 429), json(429, { error: "rate limited" });
        const res = await handleEvents(req, env);
        return (status = res.status), res;
      }
      if (!allow(ipKey(req))) return (status = 429), json(429, { error: "rate limited" });
      if (url.pathname === "/v1/convert") {
        const res = await convert(req, env, url);
        status = res.status;
        return res;
      }
      const m = url.pathname.match(/^\/v1\/ai\/([a-z_]+)$/);
      if (!m) return (status = 404), json(404, { error: "not found" });
      const task = m[1];
      if (!prompts[task]) return (status = 404), json(404, { error: "unknown task" });
      // AI Study is Pro: once Play credentials are set, the server checks Pro itself with Google Play (account.ts proOf).
      // Ask PDF shares the "ask" task with the free follow-up questions, so the app's gate stays its only gate.
      if (PRO_TASKS.has(task) && env.PLAY_SERVICE_ACCOUNT_JSON && env.PLAY_PACKAGE_NAME && !(await proOf(req, env))) return (status = 402), json(402, { error: "pro required" });
      const raw = await req.text();
      if (raw.length > Number(env.MAX_AI_BODY_BYTES || 1_000_000)) return (status = 413), json(413, { error: "payload too large" });
      let payload: Record<string, unknown>;
      try {
        payload = JSON.parse(raw);
      } catch {
        return (status = 400), json(400, { error: "invalid json" });
      }
      if (task !== "translate" && !Array.isArray(payload?.chunks)) return (status = 400), json(400, { error: "chunks required" });
      // Hourly caps per user and for the whole service (rewards.ts aiBudget), before any unlock is spent.
      const budget = await aiBudget(req, env);
      if (budget !== "ok") {
        status = 429;
        const res = json(429, { error: budget === "user" ? "ai_hourly_limit" : "ai_busy" });
        res.headers.set("retry-after", String(Math.ceil((3_600_000 - (Date.now() % 3_600_000)) / 1000)));
        return res;
      }
      // Free users spend one AI unlock (2 verified rewarded ads) per action (its requests within 10 min), once Pro is
      // provable server-side.
      let unlock: string | null = null;
      if (aiUnlockRequired(env) && !(await proOf(req, env))) {
        const admitted = await consumeAiUnlock(req, env);
        if (!admitted) return (status = 402), json(402, { error: "ai_unlock_required" });
        unlock = admitted.refund;
      }
      let ran: { result: unknown; via: string };
      try {
        ran = await runTask(env, task, raw);
      } catch (e) {
        if (unlock) await refundAiUnlock(env, unlock); // the user keeps the unlock when the AI failed
        throw e;
      }
      const { result, via } = ran;
      status = 200;
      const res = json(200, result);
      res.headers.set("x-pdfnova-ai", via);
      return res;
    } catch (e) {
      if (e instanceof Refused) return (status = 422), json(422, { error: "refused" });
      console.log(`[pdf-nova] ${url.pathname} failed: ${(e as Error).name}`); // never log bodies or document text
      return (status = 502), json(502, { error: "upstream failure" });
    } finally {
      console.log(`[pdf-nova] ${req.method} ${url.pathname} ${status} ${Date.now() - started}ms${check && ` appcheck=${check}`}`);
    }
  },
};
