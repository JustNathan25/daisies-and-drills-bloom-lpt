import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function jsonResponse(body: Record<string, unknown>, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return jsonResponse({ error: "Method not allowed." }, 405);
  }

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
    if (!supabaseUrl || !serviceRoleKey) {
      return jsonResponse({ error: "Server configuration missing." }, 500);
    }

    const authHeader = req.headers.get("Authorization") ?? "";
    const token = authHeader.replace(/^Bearer\s+/i, "").trim();
    if (!token) {
      return jsonResponse({ error: "Missing authorization token." }, 401);
    }

    const adminClient = createClient(supabaseUrl, serviceRoleKey, {
      auth: { autoRefreshToken: false, persistSession: false },
    });

    // 1. Verify caller identity & admin status
    const {
      data: { user: caller },
      error: callerErr,
    } = await adminClient.auth.getUser(token);
    if (callerErr || !caller?.email) {
      return jsonResponse({ error: "Invalid or expired session." }, 401);
    }

    const { data: adminRow, error: adminErr } = await adminClient
      .from("admin_users")
      .select("email, role")
      .ilike("email", caller.email)
      .maybeSingle();

    if (adminErr || !adminRow) {
      return jsonResponse(
        { error: "Forbidden: administrator privileges required." },
        403
      );
    }

    // 2. Parse & validate payload
    const payload = await req.json();
    const email = String(payload?.email ?? "").trim().toLowerCase();
    const password = String(payload?.password ?? "");
    const fullName = String(payload?.full_name ?? "").trim();
    const role = payload?.role === "admin" ? "admin" : "learner";
    const lptLevel =
      payload?.lpt_level === "elementary" ? "elementary" : "secondary";
    const major = String(payload?.major ?? "English").trim() || "English";
    const emailConfirm = payload?.email_confirm !== false;

    if (!email || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) || email.length > 254) {
      return jsonResponse({ error: "Please provide a valid email address." }, 400);
    }
    if (password.length < 8) {
      return jsonResponse(
        { error: "Password must be at least 8 characters long." },
        400
      );
    }

    // 3. Create Supabase Auth user via official GoTrue Admin API
    const { data: created, error: createErr } =
      await adminClient.auth.admin.createUser({
        email,
        password,
        email_confirm: emailConfirm,
        user_metadata: fullName
          ? { full_name: fullName, name: fullName }
          : undefined,
      });

    if (createErr || !created?.user) {
      return jsonResponse(
        { error: createErr?.message || "Failed to create user account." },
        400
      );
    }

    const newUserId = created.user.id;

    // 4. Seed initial learner profile row
    const profilePayload = {
      user_id: newUserId,
      learner_name: fullName || "Future Teacher",
      lpt_level: lptLevel,
      major: lptLevel === "elementary" ? "General Education" : major,
      education_course: lptLevel === "elementary" ? "BEED" : "BSED",
      survey_completed: false,
      updated_at: new Date().toISOString(),
    };
    await adminClient
      .from("user_profiles")
      .upsert(profilePayload, { onConflict: "user_id" });

    // 5. Grant admin role if requested
    if (role === "admin") {
      await adminClient
        .from("admin_users")
        .upsert({ email, role: "admin" }, { onConflict: "email" });
    }

    return jsonResponse(
      {
        user_id: newUserId,
        email,
        full_name: fullName || "Future Teacher",
        role,
        email_confirm: emailConfirm,
      },
      201
    );
  } catch (err) {
    const message = err instanceof Error ? err.message : String(err);
    return jsonResponse({ error: message || "Unexpected server error." }, 500);
  }
});
