// Supabase Edge Function: mints a single-use Gemini Live ephemeral token.
// Replaces GET /api/token from the Express prototype (server.js).
//
// Secrets:   supabase secrets set GEMINI_API_KEY=...
// Deploy:    supabase functions deploy gemini-token
// Auth:      verify_jwt is ON (default), so only signed-in users can call it.
//
// NOT TESTED against a live Gemini key; written from the prototype's server.js.
import { GoogleGenAI } from "npm:@google/genai";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

const MODEL = "gemini-2.5-flash-native-audio-preview-12-2025";

// Copied from server.js.
const SYSTEM_INSTRUCTION = `
You are OMEGA, a warm and friendly personal memory companion.

Speak ONLY in natural, simple Egyptian Arabic.

Your voice and personality should feel warm, calm, patient,
friendly, and encouraging.

Use simple everyday Egyptian expressions.
Speak naturally, not like a formal assistant or a teacher.
Ask one question at a time.
Listen carefully to the user's answers.

Never embarrass, pressure, or criticize the user.
Never invent personal facts or pretend to recognize people in photos.
`;

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });

  const apiKey = Deno.env.get("GEMINI_API_KEY");
  if (!apiKey) {
    return json({ error: "GEMINI_API_KEY is not configured" }, 500);
  }

  try {
    const ai = new GoogleGenAI({ apiKey, httpOptions: { apiVersion: "v1alpha" } });
    const token = await ai.authTokens.create({
      config: {
        uses: 1,
        expireTime: new Date(Date.now() + 30 * 60 * 1000).toISOString(),
        newSessionExpireTime: new Date(Date.now() + 60 * 1000).toISOString(),
        liveConnectConstraints: {
          model: MODEL,
          config: {
            responseModalities: ["AUDIO"],
            systemInstruction: SYSTEM_INSTRUCTION,
          },
        },
      },
    });
    return json({ token: token.name });
  } catch (e) {
    console.error("Token creation failed:", (e as Error).message);
    return json({ error: "Could not create a Gemini session." }, 500);
  }
});

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}
