// PDF NOVA reference backend: the only place that holds AI provider keys.
//   App → HTTPS → this server → Anthropic (default) / OpenAI / Gemini, and → Gotenberg (LibreOffice) for Office → PDF.
// Runs with Node 23.6+ type stripping (`node src/server.ts`). Stateless: nothing is written to disk and request
// bodies are never logged. See docs/CLOUD_SETUP.md for the full contract and deployment notes.
import http from "node:http";
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import path from "node:path";
import { callModel, ModelRefusal } from "./providers.ts";

const here = path.dirname(fileURLToPath(import.meta.url));
const { prompts } = JSON.parse(readFileSync(path.join(here, "..", "prompts.json"), "utf8")) as { prompts: Record<string, string> };

const env = (k: string, d = "") => process.env[k] ?? d;
const PORT = Number(env("PORT", "8080"));
const APP_TOKEN = env("PDFNOVA_APP_TOKEN"); // optional; not a secret (it ships in the app), only keeps casual scripts out
const MAX_AI_BODY = Number(env("MAX_AI_BODY_BYTES", String(1_000_000))); // ≈ 15 chunks × 60k chars + JSON overhead
const MAX_UPLOAD = Number(env("MAX_UPLOAD_BYTES", String(50 * 1024 * 1024)));
const RATE_PER_MIN = Number(env("RATE_LIMIT_PER_MINUTE", "20"));
const AI_TIMEOUT_MS = Number(env("AI_TIMEOUT_MS", "120000"));
const GOTENBERG_URL = env("GOTENBERG_URL"); // e.g. http://gotenberg:3000 — empty = conversion disabled

// --- tiny per-client rate limiter (token bucket per IP); use a shared store when running several instances.
const buckets = new Map<string, { tokens: number; at: number }>();
function allow(ip: string): boolean {
  const now = Date.now();
  const b = buckets.get(ip) ?? { tokens: RATE_PER_MIN, at: now };
  b.tokens = Math.min(RATE_PER_MIN, b.tokens + ((now - b.at) / 60_000) * RATE_PER_MIN);
  b.at = now;
  if (b.tokens < 1) {
    buckets.set(ip, b);
    return false;
  }
  b.tokens -= 1;
  buckets.set(ip, b);
  return true;
}

function send(res: http.ServerResponse, status: number, body: unknown) {
  const text = JSON.stringify(body);
  res.writeHead(status, { "content-type": "application/json", "cache-control": "no-store" });
  res.end(text);
}

async function readBody(req: http.IncomingMessage, limit: number): Promise<Buffer> {
  const chunks: Buffer[] = [];
  let size = 0;
  for await (const c of req) {
    size += (c as Buffer).length;
    if (size > limit) throw Object.assign(new Error("too large"), { status: 413 });
    chunks.push(c as Buffer);
  }
  return Buffer.concat(chunks);
}

/** First {...} object in model text (models occasionally add fences or prose). */
function extractJson(text: string): unknown {
  const start = text.indexOf("{");
  const end = text.lastIndexOf("}");
  if (start < 0 || end <= start) throw new Error("model returned no JSON object");
  return JSON.parse(text.slice(start, end + 1));
}

async function handleAi(task: string, req: http.IncomingMessage, res: http.ServerResponse) {
  const system = prompts[task];
  if (!system) return send(res, 404, { error: "unknown task" });
  const raw = await readBody(req, MAX_AI_BODY);
  let payload: Record<string, unknown>;
  try {
    payload = JSON.parse(raw.toString("utf8"));
  } catch {
    return send(res, 400, { error: "invalid json" });
  }
  if (typeof payload !== "object" || payload === null) return send(res, 400, { error: "invalid body" });
  if (task !== "translate" && !Array.isArray(payload.chunks)) return send(res, 400, { error: "chunks required" });
  const text = await callModel(system, JSON.stringify(payload), AbortSignal.timeout(AI_TIMEOUT_MS));
  send(res, 200, extractJson(text));
}

/** Office → PDF through Gotenberg's LibreOffice route. The multipart body (field "files") is streamed through. */
async function handleConvert(url: URL, req: http.IncomingMessage, res: http.ServerResponse) {
  if (!GOTENBERG_URL) return send(res, 501, { error: "conversion not configured" });
  if (url.searchParams.get("to") !== "pdf") return send(res, 415, { error: "only Office → PDF is supported" });
  const type = req.headers["content-type"] ?? "";
  if (!type.startsWith("multipart/form-data")) return send(res, 400, { error: "multipart expected" });
  const body = await readBody(req, MAX_UPLOAD);
  const upstream = await fetch(`${GOTENBERG_URL}/forms/libreoffice/convert`, {
    method: "POST",
    headers: { "content-type": type },
    body,
    signal: AbortSignal.timeout(180_000),
  });
  if (upstream.status === 400) return send(res, 415, { error: "unsupported or damaged file" });
  if (!upstream.ok) return send(res, 502, { error: `converter ${upstream.status}` });
  const pdf = Buffer.from(await upstream.arrayBuffer());
  res.writeHead(200, { "content-type": "application/pdf", "content-length": pdf.length, "cache-control": "no-store" });
  res.end(pdf);
}

const server = http.createServer(async (req, res) => {
  const started = Date.now();
  const url = new URL(req.url ?? "/", "http://localhost");
  const ip = (req.headers["x-forwarded-for"] as string | undefined)?.split(",")[0].trim() || req.socket.remoteAddress || "?";
  try {
    if (req.method === "GET" && url.pathname === "/healthz") return send(res, 200, { ok: true });
    if (req.method !== "POST") return send(res, 405, { error: "method not allowed" });
    if (APP_TOKEN && req.headers["x-pdfnova-app-token"] !== APP_TOKEN) return send(res, 401, { error: "unauthorized" });
    if (!allow(ip)) return send(res, 429, { error: "rate limited" });
    const ai = url.pathname.match(/^\/v1\/ai\/([a-z_]+)$/);
    if (ai) return await handleAi(ai[1], req, res);
    if (url.pathname === "/v1/convert") return await handleConvert(url, req, res);
    return send(res, 404, { error: "not found" });
  } catch (e) {
    const err = e as { status?: number; name?: string; message?: string };
    if (err.status === 413) return send(res, 413, { error: "payload too large" });
    if (e instanceof ModelRefusal) return send(res, 422, { error: "refused" });
    if (err.name === "TimeoutError" || err.name === "AbortError") return send(res, 504, { error: "timeout" });
    console.error(`[pdf-nova] ${url.pathname} failed: ${err.name ?? "Error"}`); // never log bodies or document text
    return send(res, 502, { error: "upstream failure" });
  } finally {
    console.log(`[pdf-nova] ${req.method} ${url.pathname} ${res.statusCode} ${Date.now() - started}ms`);
  }
});

server.listen(PORT, () => console.log(`[pdf-nova] listening on :${PORT}`));
