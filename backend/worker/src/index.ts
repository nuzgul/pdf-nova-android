// Paperly backend on Cloudflare Workers (free plan, no card).
//   App → HTTPS → this Worker → Groq (primary, free) → Cloudflare Workers AI (automatic fallback, same account).
// Same contract as backend/src/server.ts (docs/CLOUD_SETUP.md): POST /v1/ai/{task}, GET /healthz.
// Keys: GROQ_API_KEY is a Worker secret (`wrangler secret put GROQ_API_KEY`); Workers AI needs no key (binding).
// Nothing is stored; request bodies and document text are never logged.
import contract from "../../prompts.json";

interface Env {
  AI: { run(model: string, input: unknown): Promise<unknown> };
  GROQ_API_KEY?: string;
  GROQ_MODEL?: string; // default openai/gpt-oss-120b
  WORKERS_AI_MODEL?: string; // default @cf/openai/gpt-oss-120b
  PAPERLY_APP_TOKEN?: string;
  MAX_AI_BODY_BYTES?: string;
}

const prompts = (contract as { prompts: Record<string, string> }).prompts;
const schemas = (contract as { schemas: Record<string, unknown> }).schemas;
const SCHEMA_FOR: Record<string, string> = { summarize: "summarize", tasks: "tasks", ask: "ask", ask_across: "ask", translate: "translate", study: "study" };

class Refused extends Error {}
class Upstream extends Error {
  constructor(readonly status: number, readonly retryAfter = 0) {
    super(`upstream ${status}`);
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

async function groq(env: Env, task: string, system: string, user: string, strict: boolean): Promise<string> {
  const schema = schemas[SCHEMA_FOR[task]];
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
  });
  if (r.status === 400 && strict) return groq(env, task, system, user, false); // schema not accepted → plain JSON mode
  if (!r.ok) throw new Upstream(r.status, Number(r.headers.get("retry-after") ?? 0));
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

async function workersAi(env: Env, system: string, user: string): Promise<string> {
  const r = await env.AI.run(env.WORKERS_AI_MODEL || "@cf/openai/gpt-oss-120b", {
    messages: [
      { role: "system", content: system },
      { role: "user", content: user },
    ],
    max_tokens: 4000,
    temperature: 0.2,
  });
  return textFromWorkersAi(r);
}

// --------------------------------------------------------------------------------------------- routing

async function runTask(env: Env, task: string, payload: string): Promise<{ result: unknown; via: string }> {
  const system = prompts[task];
  if (env.GROQ_API_KEY) {
    try {
      return { result: extractJson(await groq(env, task, system, payload, true)), via: "groq" };
    } catch (e) {
      if (e instanceof Refused) throw e;
      // 429 (free-tier minute/day budget) with a short wait: wait once and retry; otherwise use Workers AI.
      if (e instanceof Upstream && e.status === 429 && e.retryAfter > 0 && e.retryAfter <= 12) {
        await new Promise((r) => setTimeout(r, e.retryAfter * 1000));
        try {
          return { result: extractJson(await groq(env, task, system, payload, true)), via: "groq" };
        } catch {
          // fall through to Workers AI
        }
      }
      console.log(`[paperly] groq unavailable (${e instanceof Upstream ? e.status : (e as Error).name}) → workers-ai`);
    }
  }
  return { result: extractJson(await workersAi(env, system, payload)), via: "workers-ai" };
}

// Best-effort per-isolate limiter (Workers don't share memory between isolates; Groq/Workers AI enforce their own quotas).
const hits = new Map<string, number[]>();
function allow(ip: string, perMinute = 20): boolean {
  const now = Date.now();
  const list = (hits.get(ip) ?? []).filter((t) => now - t < 60_000);
  if (list.length >= perMinute) return false;
  list.push(now);
  hits.set(ip, list);
  return true;
}

export default {
  async fetch(req: Request, env: Env): Promise<Response> {
    const url = new URL(req.url);
    const started = Date.now();
    let status = 500;
    try {
      if (req.method === "GET" && url.pathname === "/healthz") return (status = 200), json(200, { ok: true, ai: env.GROQ_API_KEY ? "groq+workers-ai" : "workers-ai" });
      if (req.method !== "POST") return (status = 405), json(405, { error: "method not allowed" });
      if (env.PAPERLY_APP_TOKEN && req.headers.get("x-paperly-app-token") !== env.PAPERLY_APP_TOKEN) return (status = 401), json(401, { error: "unauthorized" });
      if (!allow(req.headers.get("cf-connecting-ip") ?? "?")) return (status = 429), json(429, { error: "rate limited" });
      if (url.pathname === "/v1/convert") return (status = 501), json(501, { error: "conversion not configured on this server" });
      const m = url.pathname.match(/^\/v1\/ai\/([a-z_]+)$/);
      if (!m) return (status = 404), json(404, { error: "not found" });
      const task = m[1];
      if (!prompts[task]) return (status = 404), json(404, { error: "unknown task" });
      const raw = await req.text();
      if (raw.length > Number(env.MAX_AI_BODY_BYTES || 1_000_000)) return (status = 413), json(413, { error: "payload too large" });
      let payload: Record<string, unknown>;
      try {
        payload = JSON.parse(raw);
      } catch {
        return (status = 400), json(400, { error: "invalid json" });
      }
      if (task !== "translate" && !Array.isArray(payload?.chunks)) return (status = 400), json(400, { error: "chunks required" });
      const { result, via } = await runTask(env, task, raw);
      status = 200;
      const res = json(200, result);
      res.headers.set("x-paperly-ai", via);
      return res;
    } catch (e) {
      if (e instanceof Refused) return (status = 422), json(422, { error: "refused" });
      console.log(`[paperly] ${url.pathname} failed: ${(e as Error).name}`); // never log bodies or document text
      return (status = 502), json(502, { error: "upstream failure" });
    } finally {
      console.log(`[paperly] ${req.method} ${url.pathname} ${status} ${Date.now() - started}ms`);
    }
  },
};
