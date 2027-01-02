#!/usr/bin/env node
'use strict';
/*
 * Builds the GitHub Pages staff dashboards from apps-script/*.html:
 *   apps-script/Admin.html   -> admin.html       (Administration)
 *   apps-script/Members.html -> staff-area.html  (Users' area)
 * Run locally after changing any apps-script/*.html template:
 *   node tools/build-staff-pages.js
 *   node tools/build-staff-pages.js --check
 */
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

const ROOT = path.join(__dirname, '..');
const SRC = path.join(ROOT, 'apps-script');
const VERSION = '17';   // keep in sync with sw.js
const PAGES = [
  { from: 'Admin.html', to: 'admin.html', page: 'admin' },
  { from: 'Members.html', to: 'staff-area.html', page: 'members' }
];

const CSP = [
  "default-src 'self'",
  "script-src 'self' 'unsafe-inline' https://cdn.jsdelivr.net",   // Supabase SDK + SheetJS Excel reader
  "style-src 'self' 'unsafe-inline'",
  "font-src 'self'",
  "img-src 'self' data: blob: https:",
  "connect-src 'self' https://fwkukunbbymydgmdwebe.supabase.co wss://fwkukunbbymydgmdwebe.supabase.co https://*.r2.cloudflarestorage.com https://foefbgvfaztoscqvilhf.supabase.co",
  "frame-src 'self' https://*.r2.cloudflarestorage.com https://foefbgvfaztoscqvilhf.supabase.co blob:",
  "form-action 'self'",
  "base-uri 'none'",
  "object-src 'none'"
].join('; ');

const FONT = '<style>@font-face{font-family:"Inter";font-style:normal;font-weight:400 700;font-display:swap;' +
  'src:url(fonts/inter-latin.woff2) format("woff2")}</style>';

function read(name) {
  return fs.readFileSync(path.join(SRC, name), 'utf8');
}

function replaceOnce(text, from, to, where) {
  const count = text.split(from).length - 1;
  if (count !== 1) throw new Error(where + ': expected "' + from + '" once, found ' + count + ' times');
  return text.split(from).join(to);
}

function rewriteSiteUrls(html) {
  return html
    // Internal links, icons, and pages.js (run BEFORE restoring external share links)
    .split('https:\\/\\/atulchamba.github.io/DIET-Chamba-WebSite/staff.html?open=').join('__EDAK_OPEN__')
    .split('https://atulchamba.github.io/DIET-Chamba-WebSite/staff.html?open=').join('__EDAK_OPEN__')
    .split('https:\\/\\/atulchamba.github.io/DIET-Chamba-WebSite/').join('./')
    .split('https://atulchamba.github.io/DIET-Chamba-WebSite/').join('./')
    .split('https://atulchamba.github.io/eDak/').join('./')
    .split('__EDAK_OPEN__').join('https://atulchamba.github.io/eDak/staff.html?open=')
    // SiteEditorUi display text & link validator regex
    .split('atulchamba.github.io/DIET-Chamba-WebSite/').join('atulchamba.github.io/eDak/')
    .split('DIET-Chamba-WebSite\\/?').join('eDak\\/?')
    // Links copied in the test copy open the test copy (config.js)
    .split("staff.html?open=' + file[1]").join("staff.html?open=' + file[1] + (window.EDAK_CONFIG.TEST ? '&test=1' : '')")
    .split("staff.html?open=' + fileId;").join("staff.html?open=' + fileId + (window.EDAK_CONFIG.TEST ? '&test=1' : '');");
}

// eDak and the present website share the address atulchamba.github.io, and with it everything a browser
// saves. Own names keep a sign-in, a theme or a saved list of one from replacing that of the other.
const OWN_NAMES = [
  ['dietStaff', 'edakStaff'],
  ['diet-chamba-site-v1', 'edak-site-v1'],
  ['diet-chamba-site-preview', 'edak-site-preview'],
  ['diet-chamba-photos', 'edak-photos'],
  ['diet-chamba-saved-v1', 'edak-saved-v1'],
  ['diet-theme', 'edak-theme'],
  ["'ltSigner:'", "'edakSigner:'"],
  ["'ltLastFrom'", "'edakLastFrom'"]
];
function ownNames(html) {
  return OWN_NAMES.reduce(function(text, n) { return text.split(n[0]).join(n[1]); }, html);
}

function build(p) {
  let html = read(p.from).replace(/\r\n/g, '\n');
  const where = p.from;

  html = html.replace(/<\?!=\s*include_\('(\w+)'\)\s*\?>/g, (m, name) => read(name + '.html').replace(/\r\n/g, '\n'));

  html = html
    .replace(/<link rel="preconnect" href="https:\/\/fonts\.g(oogleapis|static)\.com"( crossorigin)?>\n?/g, '')
    .replace(/<link rel="stylesheet" href="https:\/\/fonts\.googleapis\.com\/[^"]*">/, FONT);

  html = replaceOnce(html, "<?!= JSON.stringify(String(session || '')) ?>",
    "(window.STAFF_WEB ? window.STAFF_WEB.session() : '')", where);
  html = replaceOnce(html, "<?!= JSON.stringify(String(staffUrl || '')) ?>", "'website'", where);
  html = replaceOnce(html, '<?= switchUrl ?>', 'staff.html?switch=1', where);

  html = replaceOnce(html, '<head>\n', '<head>\n' +
    '  <!-- Made by tools/build-staff-pages.js from apps-script/' + p.from + '. Do not edit: edit that file and run the tool. -->\n' +
    '  <meta charset="utf-8">\n' +
    '  <meta http-equiv="Content-Security-Policy" content="' + CSP + '">\n' +
    '  <meta name="robots" content="noindex">\n' +
    '  <meta name="theme-color" content="#173b5f">\n' +
    '  <link rel="manifest" href="manifest.webmanifest">\n' +
    '  <link rel="icon" type="image/png" sizes="32x32" href="icons/favicon-32.png">\n' +
    '  <title>' + (p.page === 'admin' ? 'DIET Chamba | Administration' : 'DIET Chamba | Users’ area') + '</title>\n' +
    '  <script>window.STAFF_PAGE = ' + JSON.stringify(p.page) + ';</script>\n' +
    '  <script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>\n' +
    '  <script src="config.js"></script>\n' +
    '  <script src="staff-api.js?v=' + VERSION + '"></script>\n', where);

  html = ownNames(rewriteSiteUrls(html));

  const left = html.match(/<\?[\s\S]*?\?>/);
  if (left) throw new Error(where + ': template part left over: ' + left[0].slice(0, 80));
  const version = crypto.createHash('sha256').update(html).digest('hex').slice(0, 12);
  return replaceOnce(html, '  <meta name="robots" content="noindex">\n',
    '  <meta name="robots" content="noindex">\n  <meta name="page-version" content="' + version + '">\n', where);
}

const check = process.argv.includes('--check');
let stale = [];
for (const p of PAGES) {
  const html = build(p);
  const out = path.join(ROOT, p.to);
  const old = fs.existsSync(out) ? fs.readFileSync(out, 'utf8') : '';
  if (html === old) continue;
  if (check) stale.push(p.to);
  else { fs.writeFileSync(out, html); console.log('Wrote ' + p.to); }
}
if (stale.length) {
  console.error('Out of date: ' + stale.join(', ') + '. Run: node tools/build-staff-pages.js');
  process.exit(1);
}
