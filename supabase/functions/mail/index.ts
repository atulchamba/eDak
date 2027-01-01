// Sends the emails that wait in mail_outbox from the office address (Gmail), one by one.
// Only the database calls it, with its token. The address and its App Password are secrets of Supabase: MAIL_USER, MAIL_PASSWORD.
import { createClient } from "npm:@supabase/supabase-js@2";
import { AwsClient } from "npm:aws4fetch@1.0.20";
import { Buffer } from "node:buffer";
import nodemailer from "npm:nodemailer@6.9.16";

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { "Content-Type": "application/json" } });
const env = (name: string) => (Deno.env.get(name) ?? "").trim();
const SITE = "https://atulchamba.github.io/eDak/staff.html";

// deno-lint-ignore no-explicit-any
type Mail = { id: number; to: string; subject: string; body: string; file: any };

Deno.serve(async (req) => {
  const token = req.headers.get("x-mail-token") ?? "";
  if (req.method !== "POST" || !token) return json({ error: "Not allowed." }, 403);
  const db = createClient(env("SUPABASE_URL"), env("SUPABASE_SERVICE_ROLE_KEY"));
  const done = (id: number | null, error: string | null) => db.rpc("mail_done", { p_token: token, p_id: id, p_error: error });

  const user = env("MAIL_USER"), pass = env("MAIL_PASSWORD").replace(/\s+/g, "");
  if (!user || !pass) {
    const { error } = await done(null, "the office address and its App Password are not entered in Supabase yet.");
    return error ? json({ error: "Not allowed." }, 403) : json({ sent: 0, note: "not set up" });
  }
  const box = nodemailer.createTransport({ host: "smtp.gmail.com", port: 465, secure: true, auth: { user, pass }, connectionTimeout: 15000, greetingTimeout: 15000, socketTimeout: 30000 });
  const r2 = new AwsClient({ accessKeyId: env("R2_ACCESS_KEY_ID"), secretAccessKey: env("R2_SECRET_ACCESS_KEY"), service: "s3", region: "auto" });
  const bucket = `https://${env("R2_ACCOUNT_ID")}.r2.cloudflarestorage.com/${env("R2_BUCKET_NAME")}`;
  const until = Date.now() + 90000;
  let sent = 0;
  try {
    while (Date.now() < until) {
      const { data, error } = await db.rpc("mail_take", { p_token: token });
      if (error) return json({ error: error.message === "Not allowed." ? error.message : "The emails could not be read." }, error.message === "Not allowed." ? 403 : 500);
      const list = (data ?? []) as Mail[];
      if (!list.length) break;
      for (const m of list) {
        try {
          const attachments = [];
          let more = "";
          if (m.file) {
            const res = await r2.fetch(`${bucket}/${String(m.file.key).split("/").map(encodeURIComponent).join("/")}`);
            if (res.ok) {
              attachments.push({ filename: m.file.name || "document.pdf", content: Buffer.from(await res.arrayBuffer()), contentType: m.file.type || "application/octet-stream" });
              more = "\n\nThe document is attached.";
            } else await res.body?.cancel();
          }
          await box.sendMail({
            from: { name: "DIET Chamba eDak", address: user }, to: m.to, subject: `[DIET Chamba] ${m.subject}`,
            text: `${m.body}${more}\n\nSign in: ${SITE}\n\nThis is an automatic message from eDak, DIET Chamba.`, attachments,
          });
          await done(m.id, null);
          sent++;
        } catch (e) {
          const err = e as { responseCode?: number; message?: string };
          const signIn = err.responseCode === 535 || err.responseCode === 534;
          await done(m.id, signIn ? "Gmail refused the sign-in. Check MAIL_USER and the App Password in Supabase." : (err.message ?? String(e)).slice(0, 250));
          if (signIn) return json({ sent, error: "sign-in refused" });
        }
      }
    }
  } finally {
    box.close();
  }
  return json({ sent });
});
