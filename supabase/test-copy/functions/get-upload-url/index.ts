// TEST COPY of eDak only. Same checks as the real get-upload-url, but the file goes to the test copy's own storage.
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const cors = { "Access-Control-Allow-Origin": "*", "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type", "Access-Control-Allow-Methods": "POST, OPTIONS" };
const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });
const EXTS = new Set("pdf doc docx xls xlsx ppt pptx txt csv rtf odt ods odp jpg jpeg png gif webp zip mp3 wav".split(" "));

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  try {
    const url = Deno.env.get("SUPABASE_URL")!;
    const me = createClient(url, Deno.env.get("SUPABASE_ANON_KEY")!, { global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } } });
    const { data: may, error } = await me.rpc("can_upload_document");
    if (error || !may) return json({ error: "Your account does not have permission to upload documents." }, 403);
    const body = await req.json();
    const size = body?.sizeBytes == null ? 1 : Number(body.sizeBytes);
    if (!(size > 0 && size <= 10 * 1024 * 1024)) return json({ error: "File size must be between 1 byte and 10 MB." }, 400);
    const ext = (/\.([a-z0-9]+)$/i.exec(String(body?.filename ?? "").trim())?.[1] ?? "").toLowerCase();
    if (!EXTS.has(ext)) return json({ error: `File type ".${ext || "unknown"}" is not allowed.` }, 400);
    const now = new Date();
    const r2Key = `${now.getUTCFullYear()}/${String(now.getUTCMonth() + 1).padStart(2, "0")}/${crypto.randomUUID()}.${ext}`;
    const all = createClient(url, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
    const { data, error: no } = await all.storage.from("test-files").createSignedUploadUrl(r2Key);
    if (no) throw no;
    return json({ uploadUrl: data.signedUrl, r2Key, contentType: String(body?.contentType || "application/octet-stream") });
  } catch (err) {
    return json({ error: err instanceof Error ? err.message : String(err) }, 500);
  }
});
