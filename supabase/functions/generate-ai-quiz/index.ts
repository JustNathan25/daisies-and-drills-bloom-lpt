import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const CORS_HEADERS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const DAILY_USER_LIMIT = 3;
const DAILY_GLOBAL_CAP = 250;

function jsonResp(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...CORS_HEADERS, "Content-Type": "application/json" },
  });
}

function normalizeCacheKey(
  prompt: string,
  difficulty: string,
  count: number,
  majorTag: string,
): string {
  const norm = prompt
    .toLowerCase()
    .replace(/[^a-z0-9\s]/g, " ")
    .replace(/\s+/g, " ")
    .trim()
    .slice(0, 120);
  const maj = (majorTag || "core").toLowerCase().replace(/[^a-z0-9]+/g, "_");
  return `${maj}|${difficulty}|${count}|${norm}`;
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: CORS_HEADERS });
  }

  try {
    const authHeader = req.headers.get("Authorization") ?? "";
    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";

    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const { data: userData, error: userErr } = await userClient.auth.getUser();
    if (userErr || !userData?.user) {
      return jsonResp({ error: "Unauthorized" }, 401);
    }
    const user = userData.user;
    const isAdmin = user.app_metadata?.role === "admin";

    const payload = await req.json();
    const rawPrompt = String(payload?.prompt ?? "").trim();
    if (rawPrompt.length < 3 || rawPrompt.length > 260) {
      return jsonResp(
        { source: "fallback", reason: "invalid_prompt", questions: [] },
        200,
      );
    }

    const count = Math.min(15, Math.max(5, Number(payload?.count ?? 5) || 5));
    const difficulty = ["easy", "moderate", "difficult"].includes(
      String(payload?.difficulty ?? ""),
    )
      ? String(payload.difficulty)
      : "moderate";
    const trackSummary = String(payload?.track_summary ?? "PRC LET").slice(0, 80);
    const majorTag = String(payload?.major_tag ?? "").slice(0, 64);
    const subjectHint = payload?.subject_hint ? String(payload.subject_hint) : null;

    const adminClient = createClient(supabaseUrl, serviceKey);
    const cacheKey = normalizeCacheKey(rawPrompt, difficulty, count, majorTag);

    // 1. Check shared ai_quiz_cache first (0 Gemini tokens, does not use daily quota!)
    const { data: cached } = await adminClient
      .from("ai_quiz_cache")
      .select("id, questions, hit_count")
      .eq("cache_key", cacheKey)
      .maybeSingle();

    if (cached && Array.isArray(cached.questions) && cached.questions.length > 0) {
      await adminClient
        .from("ai_quiz_cache")
        .update({
          hit_count: (cached.hit_count ?? 1) + 1,
          updated_at: new Date().toISOString(),
        })
        .eq("id", cached.id);

      return jsonResp({
        source: "cache",
        questions: cached.questions,
        message: "Loaded instantly from shared Bloom AI study cache (0 quota used).",
      });
    }

    // 2. Check Gemini API Key availability
    const geminiKey = Deno.env.get("GEMINI_API_KEY")?.trim() ?? "";
    if (!geminiKey) {
      return jsonResp({
        source: "fallback",
        reason: "ai_not_configured",
        questions: [],
        message: "Matched from your verified PRC question bank.",
      });
    }

    // 3. Enforce per-user daily quota (3/day) and global free-tier safety cap (250/day)
    const todayYmd = new Date().toISOString().slice(0, 10);
    const { data: usageRow } = await adminClient
      .from("ai_quiz_usage")
      .select("generations_count")
      .eq("user_id", user.id)
      .eq("usage_date", todayYmd)
      .maybeSingle();

    const usedToday = usageRow?.generations_count ?? 0;
    if (!isAdmin && usedToday >= DAILY_USER_LIMIT) {
      return jsonResp({
        source: "fallback",
        reason: "daily_limit_reached",
        remaining_today: 0,
        questions: [],
        message:
          "Daily Bloom AI limit (3/3) reached — matched from your verified PRC bank instead.",
      });
    }

    const { data: globalRows } = await adminClient
      .from("ai_quiz_usage")
      .select("generations_count")
      .eq("usage_date", todayYmd);
    const globalTotal = (globalRows ?? []).reduce(
      (sum: number, r: { generations_count?: number }) =>
        sum + (r.generations_count ?? 0),
      0,
    );
    if (!isAdmin && globalTotal >= DAILY_GLOBAL_CAP) {
      return jsonResp({
        source: "fallback",
        reason: "global_cap_reached",
        remaining_today: Math.max(0, DAILY_USER_LIMIT - usedToday),
        questions: [],
        message:
          "Bloom AI is resting for the day — matched from your verified PRC bank instead.",
      });
    }

    // 4. Call Gemini 2.5 Flash with strict Philippine PRC LET JSON output
    const systemPrompt =
      `You are Bloom AI, an expert Philippine PRC Licensure Examination for Teachers (LET / BLEPT) reviewer author.\n` +
      `RULES:\n` +
      `- ONLY generate original Philippine LET/BLEPT educational multiple-choice questions.\n` +
      `- If the user's request is unrelated to teaching, Philippine education, GenEd, ProfEd, or LET specializations, return {"questions": []}.\n` +
      `- Learner track: ${trackSummary}${majorTag ? ` (Major: ${majorTag})` : ""}.\n` +
      `- Generate exactly ${count} original ${difficulty}-difficulty questions with 4 distinct choices (A-D), 0-based correct_index (0..3), and a clear 1-2 sentence rationale citing Philippine laws/theorists where relevant.\n` +
      `- Return ONLY valid JSON matching: {"questions":[{"subject_name":"profEd"|"genEd"|"specialization","sub_category":"string","topic":"string","bloom_level":"remember"|"understand"|"apply"|"analyze"|"evaluate"|"create","difficulty":"easy"|"moderate"|"difficult","prompt":"string","choices":["A","B","C","D"],"correct_index":0,"rationale":"string"}]}`;

    const geminiUrl =
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${encodeURIComponent(geminiKey)}`;

    const gResp = await fetch(geminiUrl, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        system_instruction: { parts: [{ text: systemPrompt }] },
        contents: [
          {
            role: "user",
            parts: [
              {
                text: `Create ${count} ${difficulty} PRC LET practice questions for this request: "${rawPrompt}"${subjectHint ? ` (prefer subject_name: ${subjectHint})` : ""}.`,
              },
            ],
          },
        ],
        generationConfig: {
          responseMimeType: "application/json",
          temperature: 0.4,
        },
      }),
    });

    if (!gResp.ok) {
      return jsonResp({
        source: "fallback",
        reason: `gemini_http_${gResp.status}`,
        questions: [],
        message: "Matched from your verified PRC question bank.",
      });
    }

    const gJson = await gResp.json();
    const textOut =
      gJson?.candidates?.[0]?.content?.parts?.[0]?.text ?? "{}";
    let parsed: { questions?: unknown[] } = {};
    try {
      parsed = JSON.parse(textOut);
    } catch {
      return jsonResp({ source: "fallback", reason: "parse_error", questions: [] });
    }

    const validQs = (Array.isArray(parsed.questions) ? parsed.questions : [])
      .filter((q: any) =>
        q &&
        typeof q.prompt === "string" &&
        q.prompt.trim().length > 8 &&
        Array.isArray(q.choices) &&
        q.choices.length === 4 &&
        typeof q.rationale === "string" &&
        q.rationale.trim().length > 8
      )
      .slice(0, count);

    if (validQs.length === 0) {
      return jsonResp({
        source: "fallback",
        reason: "off_topic_or_empty",
        questions: [],
        message:
          "Please enter a Philippine LET study topic — matched from your PRC bank instead.",
      });
    }

    // 5. Cache generated drill & increment daily usage
    await adminClient.from("ai_quiz_cache").upsert(
      {
        cache_key: cacheKey,
        prompt_normalized: rawPrompt.toLowerCase().slice(0, 180),
        track_summary: trackSummary,
        difficulty,
        question_count: validQs.length,
        questions: validQs,
        hit_count: 1,
        updated_at: new Date().toISOString(),
      },
      { onConflict: "cache_key" },
    );

    const nextUsed = usedToday + 1;
    await adminClient.from("ai_quiz_usage").upsert(
      {
        user_id: user.id,
        usage_date: todayYmd,
        generations_count: nextUsed,
        updated_at: new Date().toISOString(),
      },
      { onConflict: "user_id,usage_date" },
    );

    return jsonResp({
      source: "gemini",
      remaining_today: Math.max(0, DAILY_USER_LIMIT - nextUsed),
      questions: validQs,
      message: `Generated ${validQs.length} custom Bloom AI practice items.`,
    });
  } catch (err) {
    return jsonResp(
      {
        source: "fallback",
        reason: String(err),
        questions: [],
      },
      200,
    );
  }
});
