// Anonymous usage counters (docs/PRIVACY.md "Logging and analytics"): POST /v1/events {"v":"1.0.0+4","c":{"appOpen":1,
// "exportCompleted:merge":2}}. Only event names, tool ids, counts and the app version are kept, in Cloudflare Workers
// Analytics Engine (binding EVENTS; Cloudflare keeps 3 months): no IP, user id, device id or document data.
// Read them with the Analytics Engine SQL API, e.g.
//   SELECT blob1 AS event, blob2 AS tool, SUM(_sample_interval * double1) AS n FROM pdfnova_events
//   WHERE timestamp > NOW() - INTERVAL '7' DAY GROUP BY event, tool ORDER BY n DESC

export interface EventsEnv {
  EVENTS?: { writeDataPoint(p: { blobs?: string[]; doubles?: number[]; indexes?: string[] }): void };
}

const NAME = /^[A-Za-z]{1,40}(:[a-z0-9_]{1,40})?$/;
const VERSION = /^[0-9A-Za-z.+_-]{1,24}$/;
const MAX_KEYS = 60; // one app session's distinct counters; Analytics Engine takes 250 points per request
const MAX_COUNT = 1000;

/** 204 when the counters were recorded (or there is nowhere to record them); 400 for anything malformed. */
export async function handleEvents(req: Request, env: EventsEnv): Promise<Response> {
  const raw = await req.text();
  if (raw.length > 8192) return new Response(null, { status: 413 });
  let body: { v?: unknown; c?: unknown };
  try {
    body = JSON.parse(raw);
  } catch {
    return new Response(null, { status: 400 });
  }
  const version = typeof body?.v === "string" && VERSION.test(body.v) ? body.v : "";
  const counts = body?.c;
  if (!version || !counts || typeof counts !== "object" || Array.isArray(counts)) return new Response(null, { status: 400 });
  const entries = Object.entries(counts as Record<string, unknown>);
  if (entries.length > MAX_KEYS) return new Response(null, { status: 400 });
  for (const [k, n] of entries) {
    if (!NAME.test(k) || !Number.isInteger(n) || (n as number) < 1 || (n as number) > MAX_COUNT) return new Response(null, { status: 400 });
  }
  for (const [k, n] of entries) {
    const [event, tool = ""] = k.split(":");
    env.EVENTS?.writeDataPoint({ blobs: [event, tool, version], doubles: [n as number], indexes: [event] });
  }
  return new Response(null, { status: 204 });
}
