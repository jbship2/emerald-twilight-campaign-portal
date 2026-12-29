import { createClient } from "npm:@supabase/supabase-js@2.112.3";
import { corsHeaders } from "npm:@supabase/supabase-js@2.112.3/cors";

const projectUrl = Deno.env.get("SUPABASE_URL") ?? "";
const publicKey = Deno.env.get("SUPABASE_ANON_KEY") ?? Deno.env.get("SUPABASE_PUBLISHABLE_KEY") ?? "";
const secretKey = Deno.env.get("SUPABASE_SECRET_KEY") ?? Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
const appRedirect = "https://jbship2.github.io/emerald-twilight-campaign-portal/";
const allowedOrigins = new Set([
  "https://jbship2.github.io",
  "http://localhost:5173",
  "http://localhost:5500",
  "http://127.0.0.1:5173",
  "http://127.0.0.1:5500",
]);

function json(body: unknown, status = 200, origin = "https://jbship2.github.io") {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      ...corsHeaders,
      "Access-Control-Allow-Origin": origin,
      "Access-Control-Allow-Methods": "POST, OPTIONS",
      "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
      "Vary": "Origin",
      "Content-Type": "application/json",
    },
  });
}

Deno.serve(async (req: Request) => {
  const origin = req.headers.get("origin") ?? "";
  const corsOrigin = allowedOrigins.has(origin) ? origin : "https://jbship2.github.io";

  if (origin && !allowedOrigins.has(origin)) return json({ error: "Origin is not allowed." }, 403, corsOrigin);
  if (req.method === "OPTIONS") return new Response("ok", { headers: { ...corsHeaders, "Access-Control-Allow-Origin": corsOrigin, "Access-Control-Allow-Methods": "POST, OPTIONS", "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type", "Vary": "Origin" } });
  if (req.method !== "POST") return json({ error: "Use POST." }, 405, corsOrigin);
  if (!projectUrl || !publicKey || !secretKey) return json({ error: "The campaign-access function is missing its Supabase environment settings." }, 500, corsOrigin);

  try {
    const authorization = req.headers.get("Authorization");
    if (!authorization?.startsWith("Bearer ")) return json({ error: "Sign in before managing campaign access." }, 401, corsOrigin);

    const callerClient = createClient(projectUrl, publicKey, {
      global: { headers: { Authorization: authorization } },
      auth: { persistSession: false, autoRefreshToken: false },
    });
    const { data: callerData, error: callerError } = await callerClient.auth.getUser();
    const caller = callerData.user;
    if (callerError || !caller) return json({ error: "Your sign-in session could not be verified." }, 401, corsOrigin);

    const admin = createClient(projectUrl, secretKey, {
      auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
    });
    const body = await req.json();
    const action = body?.action;

    if (action === "accept") {
      const { data, error } = await admin
        .from("campaign_memberships")
        .update({ status: "active", joined_at: new Date().toISOString() })
        .eq("user_id", caller.id)
        .eq("status", "invited")
        .select("campaign_id");
      if (error) throw error;
      return json({ ok: true, activated: data?.length ?? 0 }, 200, corsOrigin);
    }

    if (action !== "invite" && action !== "set_password") return json({ error: "Unknown campaign access action." }, 400, corsOrigin);
    const campaignId = String(body?.campaignId ?? "");
    if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(campaignId)) return json({ error: "Choose a valid campaign." }, 400, corsOrigin);

    const { data: campaignRow, error: campaignError } = await callerClient
      .from("campaigns")
      .select("id, owner_id")
      .eq("id", campaignId)
      .maybeSingle();
    if (campaignError || !campaignRow) return json({ error: "Campaign not found or you do not have access." }, 404, corsOrigin);

    let callerIsGM = campaignRow.owner_id === caller.id;
    if (!callerIsGM) {
      const { data: membership, error: membershipError } = await callerClient
        .from("campaign_memberships")
        .select("role")
        .eq("campaign_id", campaignId)
        .eq("user_id", caller.id)
        .eq("status", "active")
        .maybeSingle();
      if (membershipError) throw membershipError;
      callerIsGM = membership?.role === "gm";
    }
    if (!callerIsGM) return json({ error: "Only a campaign GM can manage campaign access and player credentials." }, 403, corsOrigin);

    if (action === "set_password") {
      const targetId = String(body?.userId ?? "");
      const password = String(body?.password ?? "");
      if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(targetId)) return json({ error: "Choose a valid player account." }, 400, corsOrigin);
      if (targetId === caller.id) return json({ error: "Use your own account password settings to change your GM password." }, 400, corsOrigin);
      if (password.length < 12 || password.length > 128) return json({ error: "Player passwords must be between 12 and 128 characters." }, 400, corsOrigin);

      const { data: targetMembership, error: targetMembershipError } = await callerClient
        .from("campaign_memberships")
        .select("user_id, role, status")
        .eq("campaign_id", campaignId)
        .eq("user_id", targetId)
        .maybeSingle();
      if (targetMembershipError) throw targetMembershipError;
      if (!targetMembership || !["player", "spectator"].includes(targetMembership.role) || !["active", "invited"].includes(targetMembership.status)) {
        return json({ error: "That account is not an active or invited player or spectator in this campaign." }, 404, corsOrigin);
      }

      const { error: passwordError } = await admin.auth.admin.updateUserById(targetId, { password });
      if (passwordError) throw passwordError;
      return json({ ok: true, message: "Player password updated. Share it with the player privately; they can change it after signing in." }, 200, corsOrigin);
    }

    const email = String(body?.email ?? "").trim().toLowerCase();
    const role = String(body?.role ?? "");
    if (!/^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$/.test(email) || email.length > 254) return json({ error: "Enter a valid email address." }, 400, corsOrigin);
    if (!["player", "spectator"].includes(role)) return json({ error: "Only Player or Spectator invitations can be sent here." }, 400, corsOrigin);
    const campaignId = String(body?.campaignId ?? "");
    const email = String(body?.email ?? "").trim().toLowerCase();
    const role = String(body?.role ?? "");
    if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(campaignId)) return json({ error: "Choose a valid campaign." }, 400, corsOrigin);
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) || email.length > 254) return json({ error: "Enter a valid email address." }, 400, corsOrigin);
    if (!["player", "spectator"].includes(role)) return json({ error: "Only Player or Spectator invitations can be sent here." }, 400, corsOrigin);

    const { data: campaignRow, error: campaignError } = await callerClient
      .from("campaigns")
      .select("id, owner_id")
      .eq("id", campaignId)
      .maybeSingle();
    if (campaignError || !campaignRow) return json({ error: "Campaign not found or you do not have access." }, 404, corsOrigin);

    let callerIsGM = campaignRow.owner_id === caller.id;
    if (!callerIsGM) {
      const { data: membership, error: membershipError } = await callerClient
        .from("campaign_memberships")
        .select("role")
        .eq("campaign_id", campaignId)
        .eq("user_id", caller.id)
        .eq("status", "active")
        .maybeSingle();
      if (membershipError) throw membershipError;
      callerIsGM = membership?.role === "gm";
    }
    if (!callerIsGM) return json({ error: "Only a campaign GM can invite members." }, 403, corsOrigin);

    const { data: userList, error: listError } = await admin.auth.admin.listUsers({ page: 1, perPage: 1000 });
    if (listError) throw listError;
    let target = userList.users.find((candidate) => candidate.email?.toLowerCase() === email);

    if (!target) {
      const { data: inviteData, error: inviteError } = await admin.auth.admin.inviteUserByEmail(email, {
        redirectTo: appRedirect,
        data: { invited_to_campaign: campaignId },
      });
      if (inviteError) {
        const { data: refreshed, error: refreshError } = await admin.auth.admin.listUsers({ page: 1, perPage: 1000 });
        if (refreshError) throw refreshError;
        target = refreshed.users.find((candidate) => candidate.email?.toLowerCase() === email);
        if (!target) throw inviteError;
      } else {
        target = inviteData.user;
      }
    }

    if (!target) throw new Error("Supabase did not return the invited account.");
    const alreadyVerified = Boolean(target.email_confirmed_at || target.confirmed_at);
    if (!alreadyVerified && !target.invited_at) {
      const { error: resendError } = await admin.auth.resend({
        type: "signup",
        email,
        options: { emailRedirectTo: appRedirect },
      });
      if (resendError) console.warn("Could not resend signup confirmation:", resendError.message);
    }

    const membershipStatus = alreadyVerified ? "active" : "invited";
    const displayName = email;
    const { error: upsertError } = await admin
      .from("campaign_memberships")
      .upsert({
        campaign_id: campaignId,
        user_id: target.id,
        role,
        status: membershipStatus,
        display_name: displayName,
      }, { onConflict: "campaign_id,user_id" });
    if (upsertError) throw upsertError;

    const message = alreadyVerified
      ? "Existing login added to the campaign. They can sign in with this email."
      : "Invitation email sent. Access will activate when they follow the email link.";
    return json({ ok: true, status: membershipStatus, message }, 200, corsOrigin);
  } catch (error) {
    console.error("campaign-access error:", error instanceof Error ? error.message : "unknown error");
    return json({ error: error instanceof Error ? error.message : "Campaign access could not be updated." }, 400, corsOrigin);
  }
});
