import { createClient } from "npm:@supabase/supabase-js@2";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Content-Type": "application/json"
};
const reply = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: cors });

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return reply({ error: "Méthode non autorisée." }, 405);

  const authHeader = req.headers.get("Authorization") ?? "";
  if (!authHeader.startsWith("Bearer ")) return reply({ error: "Connexion requise." }, 401);

  const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? Deno.env.get("SUPABASE_PUBLISHABLE_KEY") ?? "";
  const groqKey = Deno.env.get("GROQ_API_KEY");
  if (!anonKey || !groqKey) return reply({ error: "Le service IA n'est pas configuré sur le serveur." }, 503);

  const supabase = createClient(supabaseUrl, anonKey, {
    global: { headers: { Authorization: authHeader } },
    auth: { persistSession: false, autoRefreshToken: false }
  });
  const { data: userData, error: userError } = await supabase.auth.getUser();
  if (userError || !userData.user) return reply({ error: "Session expirée. Reconnecte-toi." }, 401);

  let payload: { messages?: Array<{ role: string; content: string }> };
  try { payload = await req.json(); } catch { return reply({ error: "Requête JSON invalide." }, 400); }
  if (!Array.isArray(payload.messages) || payload.messages.length === 0 || payload.messages.length > 12) {
    return reply({ error: "Envoie entre 1 et 12 messages." }, 400);
  }
  const messages = payload.messages.map((m) => {
    if (!m || !["user", "assistant"].includes(m.role) || typeof m.content !== "string") {
      throw new Error("Message invalide.");
    }
    return { role: m.role, content: m.content.slice(0, 6000) };
  });
  if (messages.reduce((n, m) => n + m.content.length, 0) > 18000) {
    return reply({ error: "Conversation trop longue. Raccourcis ton énoncé." }, 413);
  }

  try {
    const response = await fetch("https://api.groq.com/openai/v1/chat/completions", {
      method: "POST",
      headers: { "Authorization": `Bearer ${groqKey}`, "Content-Type": "application/json" },
      body: JSON.stringify({
        model: "llama-3.3-70b-versatile",
        temperature: 0.25,
        max_tokens: 1200,
        messages: [
          { role: "system", content: "Tu es un professeur particulier patient et rigoureux. Réponds en français clair. Pour les exercices, explique les données, la méthode, chaque étape du calcul, les unités et la vérification. Si l'énoncé est incomplet ou une image manque, demande précisément ce qui manque au lieu d'inventer. Encourage l'élève à comprendre plutôt que donner seulement le résultat. Signale les incertitudes." },
          ...messages
        ]
      })
    });
    const data = await response.json().catch(() => ({}));
    if (!response.ok) {
      return reply({ error: response.status === 429 ? "Limite temporaire du service Groq atteinte. Réessaie plus tard." : "Le fournisseur IA n'a pas pu répondre." }, response.status === 429 ? 429 : 502);
    }
    const text = data.choices?.[0]?.message?.content;
    if (typeof text !== "string" || !text.trim()) return reply({ error: "Réponse IA vide." }, 502);
    return reply({ reply: text });
  } catch (error) {
    console.error("groq-assistant failure", error instanceof Error ? error.message : "unknown");
    return reply({ error: "Impossible de joindre le service IA pour le moment." }, 502);
  }
});
