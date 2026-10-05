// Model providers for the PDF NOVA backend. The key lives only in this process's environment.
import type Anthropic from "@anthropic-ai/sdk";

export class ModelRefusal extends Error {}

const PROVIDER = process.env.AI_PROVIDER ?? "anthropic"; // anthropic | openai | gemini
const MODEL =
  process.env.AI_MODEL ??
  { anthropic: "claude-opus-5", openai: "gpt-4.1-mini", gemini: "gemini-2.5-flash" }[PROVIDER] ??
  "claude-opus-5";

// Loaded on first use; the client reads ANTHROPIC_API_KEY from the environment.
let anthropic: Anthropic | null = null;
async function anthropicClient(): Promise<Anthropic> {
  if (!anthropic) {
    const { default: AnthropicSdk } = await import("@anthropic-ai/sdk");
    anthropic = new AnthropicSdk();
  }
  return anthropic;
}

/** Sends one task (system prompt + JSON payload) and returns the model's text. */
export async function callModel(system: string, user: string, signal: AbortSignal): Promise<string> {
  switch (PROVIDER) {
    case "anthropic":
      return callAnthropic(system, user, signal);
    case "openai":
      return callOpenAi(system, user, signal);
    case "gemini":
      return callGemini(system, user, signal);
    default:
      throw new Error(`unknown AI_PROVIDER ${PROVIDER}`);
  }
}

async function callAnthropic(system: string, user: string, signal: AbortSignal): Promise<string> {
  // The system prompt is identical for every request of a task, so it's cached (prefix match).
  // Refusals are re-run server-side on Anthropic's recommended fallback model (`fallbacks: "default"`).
  const response = await (await anthropicClient()).beta.messages.create(
    {
      model: MODEL,
      max_tokens: 16000,
      betas: ["server-side-fallback-2026-07-01"],
      fallbacks: "default",
      system: [{ type: "text", text: system, cache_control: { type: "ephemeral" } }],
      messages: [{ role: "user", content: user }],
    } as unknown as Anthropic.Beta.MessageCreateParamsNonStreaming,
    { signal },
  );
  if (response.stop_reason === "refusal") throw new ModelRefusal();
  return response.content
    .filter((b): b is Anthropic.Beta.BetaTextBlock => b.type === "text")
    .map((b) => b.text)
    .join("");
}

async function callOpenAi(system: string, user: string, signal: AbortSignal): Promise<string> {
  const r = await fetch("https://api.openai.com/v1/chat/completions", {
    method: "POST",
    headers: { "content-type": "application/json", authorization: `Bearer ${process.env.OPENAI_API_KEY}` },
    body: JSON.stringify({
      model: MODEL,
      response_format: { type: "json_object" },
      messages: [
        { role: "system", content: system },
        { role: "user", content: user },
      ],
    }),
    signal,
  });
  if (!r.ok) throw new Error(`openai ${r.status}`);
  const j = (await r.json()) as { choices?: { message?: { content?: string } }[] };
  const text = j.choices?.[0]?.message?.content;
  if (!text) throw new Error("openai: empty response");
  return text;
}

async function callGemini(system: string, user: string, signal: AbortSignal): Promise<string> {
  const r = await fetch(`https://generativelanguage.googleapis.com/v1beta/models/${MODEL}:generateContent`, {
    method: "POST",
    headers: { "content-type": "application/json", "x-goog-api-key": process.env.GEMINI_API_KEY ?? "" },
    body: JSON.stringify({
      systemInstruction: { parts: [{ text: system }] },
      contents: [{ role: "user", parts: [{ text: user }] }],
      generationConfig: { responseMimeType: "application/json" },
    }),
    signal,
  });
  if (!r.ok) throw new Error(`gemini ${r.status}`);
  const j = (await r.json()) as { candidates?: { content?: { parts?: { text?: string }[] } }[] };
  const text = j.candidates?.[0]?.content?.parts?.map((p) => p.text ?? "").join("");
  if (!text) throw new Error("gemini: empty response");
  return text;
}
