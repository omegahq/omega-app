// Supabase Edge Function: authenticated proxy to the Python AI services
// (services/omega-ai and services/sleep-stress-ai, run with docker compose).
// The Flutter app never sees the Gemini key or the service URLs.
//
// Secrets:  supabase secrets set OMEGA_AI_URL=https://ai.example.com/services/omega-ai \
//                                 SLEEP_STRESS_URL=https://ai.example.com/services/sleep-stress-ai \
//                                 OMEGA_SERVICE_TOKEN=<shared secret for the proxy>
// Deploy:   supabase functions deploy ai-analysis        (verify_jwt = true)
//
// Request:  { "kind": "omega" | "sleep_stress", "payload": {...} }
//   omega        -> POST {OMEGA_AI_URL}/analyze
//   sleep_stress -> POST {SLEEP_STRESS_URL}/api/sleep-stress/analyze
// The payload is validated by the Python services; their status codes and
// JSON bodies are passed through.
//
// NOT TESTED against a deployed Supabase project.
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });

// The services have no auth of their own, so the proxy in front of them wants
// a shared secret. Sent only when the secret exists, which keeps a local stack
// without one working.
const serviceHeaders = (): Record<string, string> => {
  const headers: Record<string, string> = { "Content-Type": "application/json" };
  const token = Deno.env.get("OMEGA_SERVICE_TOKEN");
  if (token) headers["X-Omega-Token"] = token;
  return headers;
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "POST only" }, 405);

  let body: { kind?: string; payload?: unknown };
  try {
    body = await req.json();
  } catch {
    return json({ error: "Invalid JSON" }, 400);
  }

  const targets: Record<string, string | undefined> = {
    omega: Deno.env.get("OMEGA_AI_URL")
      ? `${Deno.env.get("OMEGA_AI_URL")}/analyze`
      : undefined,
    sleep_stress: Deno.env.get("SLEEP_STRESS_URL")
      ? `${Deno.env.get("SLEEP_STRESS_URL")}/api/sleep-stress/analyze`
      : undefined,
  };
  const url = body.kind ? targets[body.kind] : undefined;
  if (!body.kind || !(body.kind in targets)) return json({ error: "Unknown kind" }, 400);
  if (!url) return json({ error: `${body.kind} service URL is not configured` }, 503);

  try {
    const res = await fetch(url, {
      method: "POST",
      headers: serviceHeaders(),
      body: JSON.stringify(body.payload ?? {}),
      signal: AbortSignal.timeout(45_000),
    });
    const text = await res.text();
    return new Response(text, {
      status: res.status,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (e) {
    return json({ error: `AI service unreachable: ${(e as Error).message}` }, 502);
  }
});
