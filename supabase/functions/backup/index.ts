// A copy of the whole database as one file in Cloudflare R2 (backups/), every night and when an Administrator asks for it.
// The nightly job of the database (pg_cron) is known by its token; an Administrator by the sign-in. Nobody else gets anything.
// Kept: the last 30 days, and the first day of every month.
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { AwsClient } from "https://esm.sh/aws4fetch@1.0.20";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });
const env = (name: string) => (Deno.env.get(name) ?? "").trim();
const KEEP_DAYS = 30;

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  try {
    const token = req.headers.get("x-backup-token") ?? "";
    let email = "";
    if (!token) {
      const user = createClient(env("SUPABASE_URL"), env("SUPABASE_ANON_KEY"), { global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } } });
      const { data, error } = await user.auth.getUser();
      if (error || !data.user?.email) return json({ error: "Please sign in again." }, 401);
      email = data.user.email;
    }
    const body = await req.json().catch(() => ({}));

    // backup_data checks the token, or that this person is an Administrator.
    const db = createClient(env("SUPABASE_URL"), env("SUPABASE_SERVICE_ROLE_KEY"));
    const { data, error } = await db.rpc("backup_data", { p_token: token, p_email: email });
    if (error) return json({ error: error.message === "Not allowed." ? "Only an Administrator can do this." : error.message }, 403);

    const r2 = new AwsClient({ accessKeyId: env("R2_ACCESS_KEY_ID"), secretAccessKey: env("R2_SECRET_ACCESS_KEY"), service: "s3", region: "auto" });
    const bucket = `https://${env("R2_ACCOUNT_ID")}.r2.cloudflarestorage.com/${env("R2_BUCKET_NAME")}`;

    if (body?.task === "check") {
      const have = new Set<string>();
      let next = "";
      do {
        const res = await r2.fetch(`${bucket}?list-type=2&max-keys=1000${next ? "&continuation-token=" + encodeURIComponent(next) : ""}`);
        const text = await res.text();
        if (!res.ok) return json({ error: "Cloudflare did not give the list of files (" + res.status + ")." }, 502);
        for (const m of text.matchAll(/<Key>([^<]*)<\/Key>/g)) have.add(m[1].replace(/&amp;/g, "&"));
        next = /<IsTruncated>true/.test(text) ? (text.match(/<NextContinuationToken>([^<]*)</)?.[1] ?? "") : "";
      } while (next);
      const docs = ((data as Record<string, unknown>).documents as Record<string, string>[]).filter((d) => d.r2_key);
      const missing = docs.filter((d) => !have.has(d.r2_key));
      return json({ files: docs.length, missing: missing.map((d) => `#${d.serial_no} ${d.title}`) });
    }

    const now = new Date();
    const day = (d: Date) => new Date(d.getTime() + 5.5 * 3600e3).toISOString().slice(0, 10);   // the date in India
    const key = (d: string) => `backups/edak-${d}.json.gz`;
    const file = key(day(now));
    const tables = Object.fromEntries(Object.entries(data as Record<string, unknown[]>).map(([t, rows]) => [t, rows.length]));
    const text = JSON.stringify({ made: now.toISOString(), rows: tables, data });
    const packed = new Uint8Array(await new Response(new Blob([text]).stream().pipeThrough(new CompressionStream("gzip"))).arrayBuffer());
    const put = await r2.fetch(`${bucket}/${file}`, { method: "PUT", headers: { "Content-Type": "application/gzip" }, body: packed });
    if (!put.ok) return json({ error: "The copy could not be kept in Cloudflare (" + put.status + ")." }, 502);
    await put.body?.cancel();
    await db.rpc("backup_done", { p_file: file, p_bytes: packed.length });

    // A few days at once, in case a night was missed.
    for (let i = KEEP_DAYS + 1; i <= KEEP_DAYS + 5; i++) {
      const old = day(new Date(now.getTime() - i * 24 * 3600e3));
      if (!old.endsWith("-01")) await r2.fetch(`${bucket}/${key(old)}`, { method: "DELETE" }).then((x) => x.body?.cancel()).catch(() => {});
    }

    if (token) return json({ ok: true, file, bytes: packed.length });
    const name = file.split("/")[1];
    const link = await r2.sign(`${bucket}/${file}?X-Amz-Expires=600&response-content-disposition=${encodeURIComponent(`attachment; filename="${name}"`)}`, { aws: { signQuery: true } });
    return json({ ok: true, file, bytes: packed.length, rows: tables, url: link.url });
  } catch (err) {
    return json({ error: err instanceof Error ? err.message : String(err) }, 500);
  }
});
