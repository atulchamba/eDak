// TEST COPY of eDak only. Same checks as the real get-view-url, but the file comes from the test copy's own storage.
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const cors = { "Access-Control-Allow-Origin": "*", "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type", "Access-Control-Allow-Methods": "POST, OPTIONS" };
const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });
const KINDS = new Set(["letterhead", "saved_file", "despatch_draft", "despatch_soft", "despatch_signed", "own_letter", "unsigned_copy"]);
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  try {
    const url = Deno.env.get("SUPABASE_URL")!;
    const me = createClient(url, Deno.env.get("SUPABASE_ANON_KEY")!, { global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } } });
    const body = await req.json();
    const special = body?.kind && KINDS.has(String(body.kind));
    if (!special && !UUID.test(String(body?.fileId ?? "").trim())) return json({ error: "Invalid document ID." }, 400);
    const { data: info, error } = special
      ? await me.rpc("get_special_r2_access", { p_kind: String(body.kind), p_ref: String(body?.ref || ""), p_sub: String(body?.sub || "") })
      : await me.rpc("get_file_access_info", { p_id: String(body.fileId).trim() });
    if (error || !info?.found) return json({ error: String(info?.error || "File not found or access denied.") }, 403);
    if (!info.r2_key) return json({ error: "No stored file found for this item." }, 404);
    const all = createClient(url, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
    const { data, error: no } = await all.storage.from("test-files").createSignedUrl(String(info.r2_key), 120);
    if (no) throw no;
    const title = String(info.title || "");
    return json({ viewUrl: data.signedUrl, title, name: String(info.name || title || "document"), mimeType: String(info.mime_type || "application/octet-stream"), canSave: info.can_save !== false });
  } catch (err) {
    return json({ error: err instanceof Error ? err.message : String(err) }, 500);
  }
});
