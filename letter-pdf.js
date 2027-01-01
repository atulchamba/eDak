/*
 * eDak: the PDF of a letter written here, made on the device of the person who writes it.
 * The layout and its rules are those of the DIET Chamba website (Letters.gs, LetterTable.gs, LetterForm.gs), which
 * makes it through Google Docs. Fonts (letter-pdf/): Tinos and Arimo have the widths of Times New Roman and Arial,
 * Noto Serif Devanagari is for Hindi. PDF writer: pdfkit (MIT).
 */
(function() {
'use strict';

/* ---------------- rules shared with the DIET Chamba website ---------------- */

const SALUTATION = (function() {
  const en = "(?:sirs?|madam|ma['’]am)", hi = '(?:महोदया|महोदय|महाशय|श्रीमान|श्रीमती)';
  return new RegExp('^\\s*((?:(?:(?:respected|dear)\\s+)?' + en + '(?:\\s*(?:/|or|and)\\s*' + en + ')*|dear\\s[^,.\\n]{1,40}' +
    '|(?:(?:आदरणीय|माननीय|प्रिय)\\s+)?' + hi + '(?:\\s*(?:/|या|एवं)\\s*' + hi + ')*(?:\\s+जी)?|मान्यवर)[ \\t]*(?:[,;:!]-?|(?=\\r?\\n)))\\s*(?=\\S)', 'i');
})();

/** The letter's text with "Sir/Madam," in a paragraph of its own, also when the words go on beside or right below it (user, 29 Dec 2026). */
function salutationAlone_(body) {
  return String(body || '').replace(SALUTATION, function(m, words) { return words.trim() + '\n\n'; });
}

/**
 * The AI's text in paragraphs. It sometimes writes the whole letter on in one line, or with single line ends:
 * then every line is a paragraph, and "1.", "2." ... after the end of a sentence begin new ones.
 */
function bodyParagraphs_(body) {
  const text = salutationAlone_(body).trim();
  const at = SALUTATION.test(text) ? text.indexOf('\n\n') + 2 : 0;
  let rest = text.slice(at);
  if (/\n\s*\n/.test(rest)) return text;
  if (rest.indexOf('\n') !== -1) rest = rest.replace(/\r?\n(?!\s*\|)/g, '\n\n');   // the lines of a table stay together
  else {
    let next = /^1\.\s/.test(rest) ? 2 : 1;
    rest = rest.replace(/([.।:;?!)\]])\s+(\d{1,2})\.\s+(?=[^\s\d])/g, function(m, end, no) {
      if (Number(no) !== next) return m;
      next++;
      return end + '\n\n' + no + '. ';
    });
  }
  return text.slice(0, at) + rest;
}

/**
 * An address written on one line, as its parts: "The Principal", "GSSS Tissa", "District Chamba".
 * Himachal Pradesh stays with its place. The same rules as addressLines in LettersUi.html.
 */
function addressLines_(line) {
  const parts = String(line || '').split(/,(?!\d)(?![^()]*\))/).map(function(x) { return x.trim(); }).filter(Boolean);
  const state = /^(himachal pradesh|h\.?\s?p\.?|हिमाचल प्रदेश)([\s–-]*\d{6})?\.?$/i;
  const out = [];
  for (let n = 0; n < parts.length; n++) {
    if (n && state.test(parts[n])) {
      if (n + 1 < parts.length) { out.push(parts[n] + ', ' + parts[n + 1]); n++; continue; }
      if (out.length > 1) { out[out.length - 1] += ', ' + parts[n]; continue; }
    }
    out.push(parts[n]);
  }
  return out;
}

/**
 * The signature block with the signing officer's name (in brackets, above the designation) and
 * phone number (last line), as the Office Manual asks (11.4 (xviii)). Both are optional.
 */
function signerBlock_(signature, name, phone) {
  const lines = String(signature || '').split(/\r?\n/);
  if (name && !lines.some(function(l) { return l.indexOf(name) !== -1; })) {
    // After "Yours faithfully," and the blank lines left for the signature.
    let at = 0;
    while (at < lines.length && (/^\s*(yours|भवदीय)/i.test(lines[at]) || !lines[at].trim())) at++;
    lines.splice(at, 0, '(' + name.replace(/^\(|\)$/g, '') + ')');
  }
  if (phone) lines.push((/[a-z]/i.test(phone) ? '' : 'Phone: ') + phone);
  return lines.join('\n');
}

const LETTER_FIT = [
  { line: 1.15, gap: 10 },
  { line: 1.0, gap: 10 },
  { line: 1.0, gap: 6 },
  { line: 1.0, gap: 3 },
  { line: 1.0, gap: 0 }
];

/** A long reference number may break onto the next line after "/" (a space is added there). */
function breakRef_(text) {
  return String(text || '').replace(/\/(?=\S)/g, '/ ');
}

/**
 * Ends a line with the given mark (',' or '.'), replacing a comma, semicolon or colon already
 * there. A full stop that ends an abbreviation such as "H.P." is kept.
 */
function endWith_(line, mark) {
  let l = String(line || '').trim().replace(/[\s,;:]+$/, '');
  if (mark === ',') {
    if (/[.।]$/.test(l) && !/\b[A-Z]\.$/.test(l)) l = l.slice(0, -1);
    return l + ',';
  }
  return /[.।]$/.test(l) ? l : l + mark;
}

const LETTER_SOURCE_FIELDS = ['kind', 'to', 'subject', 'body', 'signature', 'copyTo', 'copyPlain', 'enclosures', 'sender', 'language',
  'referenceNumber', 'dated', 'priority', 'refLine', 'earlier', 'signerName', 'signerPhone', 'office'];

function letterSourceFields_(payload) {
  const out = {};
  LETTER_SOURCE_FIELDS.forEach(function(k) { out[k] = String(payload[k] == null ? '' : payload[k]).slice(0, 12000); });
  return out;
}

const LETTER_TABLE = { TABLES: 5, COLUMNS: 10, ROWS: 60, EMPTY_ROWS: 10 };

/** The text of the letter with its tables in the places of their marks. out: Gemini's answer. */
function bodyWithTables_(body, out) {
  const list = function(v) { return Array.isArray(v) ? v : []; };
  const given = list(out.tables).slice(0, LETTER_TABLE.TABLES).map(function(t) { t = t || {}; return tableText_(list(t.columns), list(t.rows), t.emptyRows); });
  const used = [];
  // The AI may draw a table in the text all the same, often with a single empty row: that one is completed.
  const drawn = [];
  const names = function(t) { return t.split('\n')[0].toLowerCase().replace(/^\| sr\. no\. /, ''); };
  body = body.replace(/(?:^[ \t]*\|.*(?:\n|$))+/gm, function(t) {
    const cells = tableCells_(t.trim().split('\n'));
    const text = cells.length ? tableText_(cells[0], cells.slice(1)) : '';
    if (!text) return t;
    if (given.some(function(g) { return g && names(g) === names(text); })) return '\n';   // the same table twice
    drawn.push(text);
    return '[DRAWN ' + drawn.length + ']\n';
  });
  body = body.replace(/\[(TABLE|DRAWN)\s*(\d*)\]/gi, function(m, what, no) {
    const n = (Number(no) || 1) - 1;
    if (/drawn/i.test(what)) return '\n\n' + (drawn[n] || '') + '\n\n';
    if (used.indexOf(n) !== -1) return '';
    used.push(n);
    return '\n\n' + (given[n] || '') + '\n\n';
  });
  // A table without its mark comes after the last paragraph.
  given.forEach(function(t, n) { if (t && used.indexOf(n) === -1) body += '\n\n' + t; });
  return body.replace(/[ \t]*\n[ \t]*\n\s*/g, '\n\n').trim();
}

/** One table as lines of text, or ''. A table with nothing in it gets empty rows, numbered, to be filled in. */
function tableText_(columns, given, emptyRows) {
  const cell = function(v) { return String(v == null ? '' : v).replace(/[|\s]+/g, ' ').trim().slice(0, 200); };
  columns = columns.map(cell).slice(0, LETTER_TABLE.COLUMNS);
  if (columns.filter(Boolean).length < 2) return '';
  let serial = isSerialColumn_(columns[0]);
  const rows = given.filter(Array.isArray).map(function(r) { return columns.map(function(c, n) { return cell(r[n]); }); })
    .filter(function(r) { return r.some(function(c, k) { return c && (k || !serial); }); }).slice(0, LETTER_TABLE.ROWS);
  const left = given.length - rows.length;   // empty rows that the AI gave itself
  const asked = Math.floor(Number(emptyRows)) || (left > 1 ? left : 0);
  const empty = asked > 0 ? Math.min(asked, LETTER_TABLE.ROWS) : rows.length ? 0 : LETTER_TABLE.EMPTY_ROWS;
  if (!serial && !rows.length && columns.length < LETTER_TABLE.COLUMNS) { columns.unshift('Sr. No.'); serial = true; }
  for (let n = 0; n < empty; n++) rows.push(columns.map(function(c, k) { return k === 0 && serial ? String(rows.length + 1) : ''; }));
  return [columns].concat(rows).map(function(r) { return '| ' + r.join(' | ') + ' |'; }).join('\n');
}

function isSerialColumn_(name) { return /^(s(r|l)?\.?\s*no|serial|क्र|क्रम)/i.test(String(name)); }

/** The cells of the lines of a table: [[column names], [row], ...]. The line of dashes of a typed table is left out. */
function tableCells_(lines) {
  const rows = lines.map(function(l) { return l.trim().replace(/^\|/, '').replace(/\|$/, '').split('|').map(function(c) { return c.trim(); }); })
    .filter(function(r) { return !r.every(function(c) { return /^:?-{2,}:?$/.test(c); }); });
  const n = rows.reduce(function(m, r) { return Math.max(m, r.length); }, 0);
  return rows.map(function(r) { while (r.length < n) r.push(''); return r; });
}

/** The widths of the columns (twips) for a table of this width: by their words, wider for a school or an email address. */
function tableWidths_(rows, width) {
  const weight = rows[0].map(function(name, k) {
    if (isSerialColumn_(name)) return 0.55;
    const longest = rows.slice(1).reduce(function(m, r) { return Math.max(m, r[k].length); }, 0);
    const word = name.split(/\s+/).reduce(function(m, w) { return Math.max(m, w.length); }, 0);
    return Math.max(/school|e-?mail|address|विद्यालय|स्कूल|ई-?मेल|पता/i.test(name) ? 1.5 : 1.05, word / 9, Math.min(2.5, longest / 12));
  });
  const sum = weight.reduce(function(a, b) { return a + b; }, 0);
  return weight.map(function(w) { return Math.floor(width * w / sum); });
}

const FORM_LINK = /https:\/\/(?:forms\.gle|docs\.google\.com\/forms)\/[^\s|<>"]*[^\s|<>".,;:)।]/;

/** { label, url } when the line is a link to a form, with a few words before it; else null. */
function formLine_(line) {
  const m = FORM_LINK.exec(line);
  return m && m.index <= 60 && !/[^\s.,;:)।]/.test(line.slice(m.index + m[0].length)) ? { label: line.slice(0, m.index).trim(), url: m[0] } : null;
}

/** The QR code of a text: rows of true (dark) and false; null when the text is too long. */
function qrCode_(text) {
  const data = Array.from(new TextEncoder().encode(text));
  // Data bytes in each block, number of blocks, error correction bytes in each block.
  const KINDS = [[16, 1, 10], [28, 1, 16], [44, 1, 26], [32, 2, 18], [43, 2, 24], [27, 4, 16]];
  const version = KINDS.findIndex(function(k) { return data.length + 2 <= k[0] * k[1]; }) + 1;
  if (!version) return null;
  const per = KINDS[version - 1][0], blocks = KINDS[version - 1][1], ecc = KINDS[version - 1][2];
  const size = 17 + 4 * version;

  const bits = [];
  const add = function(v, n) { while (n--) bits.push((v >> n) & 1); };
  add(4, 4); add(data.length, 8);
  data.forEach(function(b) { add(b, 8); });
  add(0, 4);
  const bytes = [];
  for (let i = 0; i < bits.length; i += 8) bytes.push(parseInt(bits.slice(i, i + 8).join(''), 2));
  for (let pad = 0xEC; bytes.length < per * blocks; pad ^= 0xEC ^ 0x11) bytes.push(pad);

  // Reed-Solomon over GF(256).
  const mul = function(a, b) {
    let z = 0;
    for (let i = 7; i >= 0; i--) { z = (z << 1) ^ ((z >> 7) * 0x11D); z ^= ((b >> i) & 1) * a; }
    return z;
  };
  const gen = []; for (let i = 0; i < ecc; i++) gen.push(i === ecc - 1 ? 1 : 0);
  for (let i = 0, root = 1; i < ecc; i++, root = mul(root, 2)) {
    for (let j = 0; j < ecc; j++) gen[j] = mul(gen[j], root) ^ (j + 1 < ecc ? gen[j + 1] : 0);
  }
  const words = [], checks = [];
  for (let b = 0; b < blocks; b++) {
    const w = bytes.slice(b * per, (b + 1) * per);
    const rem = gen.map(function() { return 0; });
    w.forEach(function(v) {
      const f = v ^ rem.shift();
      rem.push(0);
      gen.forEach(function(g, i) { rem[i] ^= mul(g, f); });
    });
    words.push(w); checks.push(rem);
  }
  const stream = [];
  for (let i = 0; i < per; i++) words.forEach(function(w) { stream.push(w[i]); });
  for (let i = 0; i < ecc; i++) checks.forEach(function(w) { stream.push(w[i]); });

  // The fixed patterns. fixed marks the places that the data and the mask leave alone.
  const grid = [], fixed = [];
  for (let y = 0; y < size; y++) { grid.push([]); fixed.push([]); for (let x = 0; x < size; x++) { grid[y].push(false); fixed[y].push(false); } }
  const set = function(x, y, dark) { if (x < 0 || y < 0 || x >= size || y >= size) return; grid[y][x] = !!dark; fixed[y][x] = true; };
  for (let i = 0; i < size; i++) { set(6, i, i % 2 === 0); set(i, 6, i % 2 === 0); }
  [[3, 3], [size - 4, 3], [3, size - 4]].forEach(function(c) {
    for (let dy = -4; dy <= 4; dy++) for (let dx = -4; dx <= 4; dx++) {
      const d = Math.max(Math.abs(dx), Math.abs(dy));
      set(c[0] + dx, c[1] + dy, d !== 2 && d !== 4);
    }
  });
  if (version > 1) for (let dy = -2; dy <= 2; dy++) for (let dx = -2; dx <= 2; dx++) set(size - 7 + dx, size - 7 + dy, Math.max(Math.abs(dx), Math.abs(dy)) !== 1);
  const format = function(mask) {
    let rem = mask;   // error correction M is 00
    for (let i = 0; i < 10; i++) rem = (rem << 1) ^ ((rem >> 9) * 0x537);
    const f = ((mask << 10) | rem) ^ 0x5412;
    const bit = function(i) { return (f >> i) & 1; };
    for (let i = 0; i <= 5; i++) set(8, i, bit(i));
    set(8, 7, bit(6)); set(8, 8, bit(7)); set(7, 8, bit(8));
    for (let i = 9; i < 15; i++) set(14 - i, 8, bit(i));
    for (let i = 0; i < 8; i++) set(size - 1 - i, 8, bit(i));
    for (let i = 8; i < 15; i++) set(8, size - 15 + i, bit(i));
    set(8, size - 8, true);
  };
  format(0);

  let at = 0;
  for (let right = size - 1; right >= 1; right -= 2) {
    if (right === 6) right = 5;
    for (let v = 0; v < size; v++) for (let j = 0; j < 2; j++) {
      const x = right - j, up = ((right + 1) & 2) === 0, y = up ? size - 1 - v : v;
      if (fixed[y][x] || at >= stream.length * 8) continue;
      grid[y][x] = ((stream[at >> 3] >> (7 - (at & 7))) & 1) === 1;
      at++;
    }
  }

  const MASKS = [function(x, y) { return (x + y) % 2; }, function(x, y) { return y % 2; }, function(x) { return x % 3; }, function(x, y) { return (x + y) % 3; },
    function(x, y) { return (Math.floor(x / 3) + Math.floor(y / 2)) % 2; }, function(x, y) { return x * y % 2 + x * y % 3; },
    function(x, y) { return (x * y % 2 + x * y % 3) % 2; }, function(x, y) { return ((x + y) % 2 + x * y % 3) % 2; }];
  const flip = function(m) { for (let y = 0; y < size; y++) for (let x = 0; x < size; x++) if (!fixed[y][x] && MASKS[m](x, y) === 0) grid[y][x] = !grid[y][x]; };
  // The mask with the fewest long runs, squares and false corners is the easiest to scan.
  const penalty = function() {
    let p = 0, dark = 0;
    const lines = grid.map(function(r) { return r.map(Number).join(''); }).concat(grid.map(function(r, x) { return grid.map(function(q) { return Number(q[x]); }).join(''); }));
    lines.forEach(function(l) {
      (l.match(/0{5,}|1{5,}/g) || []).forEach(function(run) { p += run.length - 2; });
      p += 40 * (l.match(/(?=00001011101|10111010000)/g) || []).length;
    });
    for (let y = 0; y < size; y++) for (let x = 0; x < size; x++) {
      if (grid[y][x]) dark++;
      if (x && y && grid[y][x] === grid[y - 1][x] && grid[y][x] === grid[y][x - 1] && grid[y][x] === grid[y - 1][x - 1]) p += 3;
    }
    return p + 10 * Math.floor(Math.abs(dark * 20 - size * size * 10) / (size * size));
  };
  let best = 0, least = Infinity;
  for (let m = 0; m < 8; m++) {
    flip(m); format(m);
    const p = penalty();
    if (p < least) { least = p; best = m; }
    flip(m);
  }
  flip(best); format(best);
  return grid;
}
/* ---------------- what the letter says ---------------- */

const clean_ = function(v, max) {
  return String(v || '').replace(/[\u0000-\u0008\u000B\u000C\u000E-\u001F]/g, '').trim().slice(0, max || 2000);
};
const OWN_LETTER = /^From me \(/;
const NO_LINK = '[link to be added]';
const KINDS = ['Reply to the sender', 'Letter to block / school officials', 'Request for information / data', 'Letter to an office', 'Other'];
const PRIORITIES = ['Most Immediate', 'Immediate', 'Urgent', 'Time-bound'];
// The two letterheads of DIET; every other office has its plain heading, or its own picture.
const DIET = {
  'Principal, DIET Chamba': { picture: 'letterheads/diet-principal.png', ratio: 231 / 1400, color: '#a3001b', prefix: 'EDN-CHM-DIET-' },
  'District Project Officer (SS)': { picture: 'letterheads/samagra-shiksha-dpo.png', ratio: 217 / 1400, color: '#0b2a6f', prefix: 'EDN-CHM-SS-' }
};

/** What is printed (o), and the name of the file. sender: { heading: [lines], signature, logo (base64 or ''), ratio } of a block office or school. */
function layoutOf(payload, sender) {
  const lines = function(v, max) { return clean_(v, max).split(/\r?\n/).map(function(x) { return x.trim(); }).filter(Boolean); };
  const to = clean_(payload.to, 4000), subject = clean_(payload.subject, 500), body = String(payload.body || '').slice(0, 12000).trim();
  if (!to || !subject || !body) throw new Error('The letter needs the address, a subject and the text.');
  const own = OWN_LETTER.test(String(payload.sender));
  const from = own ? { plain: true } : DIET[payload.sender] || Object.assign({ prefix: '' }, sender);
  const dated = /^\d{4}-\d{2}-\d{2}$/.test(String(payload.dated || '')) ? payload.dated : new Date(Date.now() + 19800000).toISOString().slice(0, 10);
  const kind = String(payload.kind || '');
  return {
    o: { to: to, subject: subject, body: body, copies: lines(payload.copyTo, 4000), copyPlain: String(payload.copyPlain || '') === '1', enclosures: lines(payload.enclosures, 1500),
      signature: signerBlock_(clean_(payload.signature, 500) || from.signature || '', clean_(payload.signerName, 100), clean_(payload.signerPhone, 60)),
      number: own ? '' : from.prefix + (clean_(payload.referenceNumber, 100) || '__________'), day: dated.split('-').reverse().join('-'),
      hindi: String(payload.language) === 'Hindi', sender: from, priority: PRIORITIES.indexOf(payload.priority) >= 0 ? payload.priority : '',
      refLine: clean_(payload.refLine, 400), earlier: lines(payload.earlier, 1500) },
    name: (kind + ' ' + subject).replace(/[\\/:*?"<>|]+/g, ' ').replace(/\s+/g, ' ').trim().slice(0, 80)
  };
}

/* ---------------- the blocks of the page: the same measures as the DIET Chamba website (letterDocxParts_), in twips ---------------- */

const PAGE = { w: 11906, h: 16838, top: 576, side: 720, bottom: 720 };
const TEXT_W = PAGE.w - 2 * PAGE.side;

function blocksOf(o, fit) {
  const sender = o.sender, line = fit.line, gap = fit.gap * 20, color = sender.color || '#000000', out = [];
  const run = function(text, s) { return [Object.assign({ text: String(text) }, s)]; };
  const para = function(runs, p) { return Object.assign({ runs: runs, before: 0, left: 0, line: line }, p); };
  const add = function(runs, p) { out.push(para(runs, p)); };
  const linesOf = function(v) { return String(v || '').split(/\r?\n/); };
  const end = o.hindi ? '।' : '.';
  const signature = function(text, before) {
    const ls = linesOf(text), longest = ls.reduce(function(m, l) { return Math.max(m, l.trim().length); }, 0);
    const left = Math.max(3600, Math.min(7200, TEXT_W - longest * (sender.heading ? 112 : 102)));
    ls.forEach(function(l, n) { add(run(l), { before: n ? 0 : before, left: left, keepNext: n < ls.length - 1, keepLines: true, line: 1 }); });
  };
  let forms = 0;
  const form = function(f, keepNext) {
    const grid = forms++ < 3 ? qrCode_(f.url) : null;
    add((f.label ? run(f.label + ' ', { b: 1 }) : []).concat(run(f.url, { b: 1, link: f.url })), { before: gap, jc: 'center', keepNext: !!grid || keepNext });
    if (!grid) return;
    out.push({ qr: grid, w: 1584, h: 1584, before: 0, keepNext: true });
    add(run(o.hindi ? 'फॉर्म खोलने के लिए इस कोड को मोबाइल से स्कैन करें।' : 'Scan this code with a mobile phone to open the form.', { small: 1 }), { jc: 'center', line: 1, keepNext: keepNext });
  };
  const table = function(lines, keepNext) {
    const rows = tableCells_(lines);
    if (!rows.length) return;
    const widths = tableWidths_(rows, TEXT_W);
    const head = rows.map(function(r, n) {
      return { cells: r.map(function(c, k) { return { w: widths[k], p: para(run(c, { b: !n, small: 1 }), { line: 1, jc: !n || isSerialColumn_(rows[0][k]) ? 'center' : '' }) }; }),
        box: true, pad: 70, min: n ? 380 : 300, before: 0, keepNext: !n || (keepNext && n === rows.length - 1) };
    });
    head.forEach(function(r, n) { if (n) r.head = head[0]; out.push(r); });
  };

  if (sender.logo) out.push({ png: sender.logo, w: TEXT_W, h: Math.round(TEXT_W * sender.ratio), before: 0 });
  else if (sender.heading) {
    sender.heading.forEach(function(l) { add(run(l, { b: 1, big: 1 }), { left: 1440, line: 1.05 }); });
    add([], { line: 0.5, rule: true });
  } else if (!sender.plain) {
    add(run('O/o the ' + sender.name, { b: 1 }), { jc: 'center' });
    add(run('DIET Chamba at Saru, District Chamba (H.P.)'), { jc: 'center' });
  }
  const no = { b: 1, arial: 1, color: color };
  if (sender.plain) add(run('Date:\u00A0' + o.day, { b: 1, arial: 1 }), { before: 40, jc: 'right', line: 1 });
  else out.push({ before: 40, cells: [{ w: TEXT_W - 2600, p: para(run('No. ' + breakRef_(o.number), no), { line: 1 }) }, { w: 2600, p: para(run('Date:\u00A0' + o.day, no), { jc: 'right', line: 1 }) }] });
  if (o.priority) add(run(o.priority.toUpperCase(), { b: 1, u: 1, arial: 1 }), { before: gap + 60, jc: 'right', keepNext: true });
  add(run(o.hindi ? 'सेवा में,' : 'To,'), { before: gap + 80 });
  const toLines = linesOf(o.to).map(function(l) { return l.trim(); }).filter(Boolean);
  toLines.forEach(function(l, n) {
    const mark = n < toLines.length - 1 ? ',' : end, m = l.match(/^(\d+\.)\s+(.*)$/);
    if (m) add(run(m[1] + '\t' + endWith_(m[2], mark)), { left: 1860, hanging: 420 });
    else add(run(endWith_(l, mark)), { left: 1440 });
  });
  add(run((o.hindi ? 'विषय:' : 'Subject:') + '\t' + o.subject, { b: 1, arial: 1 }), { before: gap + 120, left: 1440, hanging: 1440, keepNext: true });
  if (o.refLine) add(run((o.hindi ? 'संदर्भ:' : 'Ref.:') + '\t' + endWith_(o.refLine, end)), { before: gap + 40, left: 1440, hanging: 1440, keepNext: true });

  const paras = o.body.split(/\r?\n\s*\r?\n/).map(function(p) { return p.trim(); }).filter(Boolean);
  paras.forEach(function(p, n) {
    const lastOne = n === paras.length - 1, all = linesOf(p);
    if (n === 0 && p.length < 40 && !/[.।]$/.test(p)) { add(run(p, { b: 1 }), { before: gap + 120, keepNext: true }); return; }
    for (let k = 0; k < all.length; k++) {
      if (/^\s*\|/.test(all[k])) {
        const from = k;
        while (k + 1 < all.length && /^\s*\|/.test(all[k + 1])) k++;
        add([], { line: 0.5, keepNext: true });
        table(all.slice(from, k + 1), lastOne && k === all.length - 1);
        continue;
      }
      const f = formLine_(all[k]);
      if (f) { form(f, lastOne && k === all.length - 1); continue; }
      add(run(all[k]), { before: k ? 0 : gap, first: k ? 0 : 1440, jc: 'both',
        keepNext: (lastOne && k === all.length - 1) || /^\s*\|/.test(all[k + 1] || (k === all.length - 1 && paras[n + 1]) || '') });
    }
  });
  signature(o.signature, gap + 240);

  const encl = o.enclosures;
  if (encl.length) {
    const label = (o.hindi ? 'संलग्न-' : 'Encl.-') + encl.length + ':';
    if (encl.length === 1) add(run(label + '\t' + endWith_(encl[0], end)), { before: gap + 120, left: 1080, hanging: 1080, keepLines: true });
    else {
      add(run(label), { before: gap + 120, keepNext: true });
      encl.forEach(function(c, n) { add(run((n + 1) + '.\t' + endWith_(c, end)), { left: 1080, hanging: 360, keepNext: n < encl.length - 1, keepLines: true }); });
    }
  }
  if (o.earlier.length) {
    const roman = ['i', 'ii', 'iii', 'iv', 'v', 'vi', 'vii', 'viii', 'ix', 'x'];
    add(run(o.hindi ? 'इस संदर्भ में पूर्व पत्र भी देखें:' : 'In this context also read the earlier communications as under:'), { before: gap + 120, keepNext: true });
    o.earlier.forEach(function(c, n) { add(run('(' + (roman[n] || n + 1) + ')\t' + endWith_(c, end)), { left: 1080, hanging: 540, keepNext: n < o.earlier.length - 1, keepLines: true }); });
  }
  if (o.copies.length) {
    if (!sender.plain) out.push({ before: gap + 280, keepNext: true, cells: [{ w: TEXT_W - 2600, p: para(run('Endst. No. ' + breakRef_(o.number), no), { line: 1 }) }, { w: 2600, p: para(run('Date:\u00A0' + o.day, no), { jc: 'right', line: 1 }) }] });
    add(run('Copy forwarded for information to:'), { before: gap + (sender.plain ? 280 : 40), keepNext: true });
    o.copies.forEach(function(c, n) {
      const text = endWith_(c.replace(/\bfor\s+necessary\s+action(\s+please)?\b/i, 'for n/a please'), end);
      if (o.copyPlain) add(run(text), { before: 40, left: 720, keepNext: true, keepLines: true });
      else add(run((n + 1) + '.\t' + text), { before: 40, left: 1080, hanging: 360, keepNext: true, keepLines: true });
    });
    signature(o.signature.replace(/^\s*(yours faithfully|yours sincerely|भवदीय)[,.]?\s*/i, ''), gap + 480);
  }
  return out;
}

/* ---------------- lines and pages, in points ---------------- */

const HINDI = /[\u0900-\u097F\uA8E0-\uA8FF\u200C\u200D]/;
const pt = function(twips) { return twips / 20; };

/** Lines and pages for one document; doc measures the words. */
function typesetter(doc) {
  const metric = {};
  const use = function(f) { doc.font(f.font).fontSize(f.size); return doc; };
  const widthOf = function(text, f) { use(f); return doc.widthOfString(text); };
  const heightOf = function(f) {
    const k = f.font + f.size;
    if (!metric[k]) { use(f); const x = doc._font; metric[k] = { up: x.ascender * f.size / 1000, down: (Math.abs(x.descender) + (x.lineGap || 0)) * f.size / 1000 }; }
    return metric[k];
  };
  // A run in pieces of one font: Hindi and English letters have different ones.
  const pieces = function(text, s) {
    const size = s.big ? 14 : s.small ? 10 : 12, out = [];
    (text.match(/[\u0900-\u097F\uA8E0-\uA8FF\u200C\u200D]+|[^\u0900-\u097F\uA8E0-\uA8FF\u200C\u200D]+/g) || []).forEach(function(t) {
      const hindi = HINDI.test(t);
      out.push({ text: t, f: { font: hindi ? (s.b ? 'hindi-bold' : 'hindi') : s.arial ? 'sans-bold' : s.b ? 'serif-bold' : 'serif', size: size }, s: s });
    });
    return out;
  };
  // Words: { bits: [piece with x inside the word], w }. A line may end after a space or a hyphen.
  const wordsOf = function(runs, max) {
    const words = [];
    let word = null;
    const close = function() { if (word) words.push(word); word = null; };
    const put = function(piece) { piece.w = widthOf(piece.text, piece.f); word = word || { bits: [], w: 0 }; word.bits.push(piece); word.w += piece.w; };
    runs.forEach(function(r) {
      (r.text.match(/\t|[ \u2009]+|[^\t \u2009]+/g) || []).forEach(function(t) {
        if (t === '\t') { close(); words.push({ tab: true, bits: [], w: 0 }); return; }
        if (/^[ \u2009]/.test(t)) { close(); const last = words[words.length - 1]; if (last && !last.tab) last.space = widthOf(' ', pieces('a', r)[0].f) * t.length; return; }
        const split = t.match(/[^-]+-+(?=[^\d\s-])|[^-]+-*(?=$)|.+/g) || [t];
        split.forEach(function(part, n) {
          if (n) close();
          pieces(part, r).forEach(function(p) {
            if (widthOf(p.text, p.f) <= max) { put(p); return; }
            let rest = p.text;   // longer than the line: cut where it is full
            while (rest) {
              let k = rest.length;
              while (k > 1 && widthOf(rest.slice(0, k), p.f) > max) k--;
              close();
              put(Object.assign({}, p, { text: rest.slice(0, k) }));
              rest = rest.slice(k);
            }
          });
        });
      });
    });
    close();
    return words;
  };
  /** The lines of a paragraph that is width points wide: [{ items: [{ word, x }], h, base }]. */
  const linesIn = function(p, width) {
    const left = pt(p.left), lines = [], empty = heightOf({ font: 'serif', size: 12 });
    const words = wordsOf(p.runs, width - left);
    let items = [], x = left - pt(p.hanging || 0) + pt(p.first || 0), from = x;
    const end = function(last) {
      let up = 0, down = 0, used = 0, gaps = 0;
      items.forEach(function(it, n) {
        it.word.bits.forEach(function(b) { const m = heightOf(b.f); up = Math.max(up, m.up); down = Math.max(down, m.down); });
        used = it.x + it.word.w;
        if (n < items.length - 1 && it.word.space && !items.slice(n + 1).some(function(y) { return y.after; })) gaps++;
      });
      if (!items.length) { up = empty.up; down = empty.down; }
      const spare = width - used;
      if (items.length && (p.jc === 'right' || p.jc === 'center')) items.forEach(function(it) { it.x += p.jc === 'right' ? spare : spare / 2; });
      if (p.jc === 'both' && !last && gaps && spare > 0) {
        let add = 0;
        items.forEach(function(it) { it.x += add; if (it.word.space) { add += spare / gaps; it.word.wide = true; } });
      }
      const h = (up + down) * p.line;
      lines.push({ items: items, h: h, base: h - down * Math.min(1, p.line) });
      items = []; x = from = left;
    };
    words.forEach(function(w) {
      if (w.tab) { x = Math.max(x, left); if (x > left) x += 6; items.forEach(function(it) { it.after = true; }); return; }
      if (x + w.w > width + 0.01 && items.length) end(false);
      items.push({ word: w, x: x });
      x += w.w + (w.space || 0);
    });
    end(true);
    return lines;
  };
  const measure = function(b) {
    if (b.cells) {
      let h = pt(b.min || 0);
      b.cells.forEach(function(c) { c.lines = linesIn(c.p, pt(c.w - 2 * (b.pad || 0))); c.h = c.lines.reduce(function(s, l) { return s + l.h; }, 0); h = Math.max(h, c.h + (b.pad ? 2 : 0)); });
      b.height = h;
    } else if (b.runs) {
      b.lines = linesIn(b, pt(TEXT_W));
      b.height = b.lines.reduce(function(s, l) { return s + l.h; }, 0);
    } else b.height = pt(b.h);
  };

  /** Puts the blocks on pages: [[{ block, y, from, to }]]. A page never begins or ends with a single line of a paragraph. */
  const pagesOf = function(blocks) {
    blocks.forEach(measure);
    const top = pt(PAGE.top), bottom = pt(PAGE.h - PAGE.bottom), pages = [[]];
    let y = top;
    const whole = function(b) { return !b.lines || b.keepLines || b.lines.length <= 3; };
    const sum = function(ls) { return ls.reduce(function(s, l) { return s + l.h; }, 0); };
    const need = function(i) {   // what must be on one page from block i on
      const b = blocks[i];
      if (!b) return 0;
      if (!whole(b)) return pt(b.before) + sum(b.lines.slice(0, 2));
      return pt(b.before) + b.height + (b.keepNext ? need(i + 1) : 0);
    };
    const turn = function() { pages.push([]); y = top; };
    const put = function(b, from, to, h) { pages[pages.length - 1].push({ block: b, y: y, from: from, to: to }); y += h; };
    blocks.forEach(function(b, i) {
      if (y > top && y + need(i) > bottom + 0.01 && (need(i) <= bottom - top || y + pt(b.before) + (whole(b) ? b.height : need(i)) > bottom)) {
        turn();
        if (b.head) { put(b.head, 0, 0, b.head.height); }
      }
      if (y > top) y += pt(b.before);
      if (whole(b)) { put(b, 0, b.lines ? b.lines.length : 0, b.height); return; }
      let at = 0;
      for (;;) {
        const left = b.lines.slice(at);
        let n = 0, h = 0;
        while (n < left.length && y + h + left[n].h <= bottom + 0.01) h += left[n++].h;
        if (n === left.length) {
          const rest = b.keepNext ? need(i + 1) : 0;
          if (!rest || y + h + rest <= bottom + 0.01 || left.length < 4 || rest + sum(left.slice(-2)) > bottom - top) { put(b, at, b.lines.length, h); return; }
          n = left.length - 2;   // two lines go with the signature
        } else if (left.length - n < 2) n = left.length - 2;
        n = Math.max(n, 1);
        put(b, at, at + n, sum(left.slice(0, n)));
        at += n;
        turn();
      }
    });
    return pages;
  };

  /* ---------- drawing ---------- */
  const drawLines = function(lines, x0, y) {
    lines.forEach(function(l) {
      l.items.forEach(function(it) {
        let x = x0 + it.x;
        it.word.bits.forEach(function(b, n) {
          const text = b.text + (n === it.word.bits.length - 1 && it.word.space ? ' ' : '');
          use(b.f).fillColor(b.s.link ? '#0b57d0' : b.s.color || '#000000').text(text, x, y + l.base, { lineBreak: false, baseline: 'alphabetic' });
          if (b.s.u || b.s.link) doc.rect(x, y + l.base + 1.4, b.w, 0.7).fill();
          if (b.s.link) doc.link(x, y, b.w, l.h, b.s.link);
          x += b.w;
        });
      });
      y += l.h;
    });
  };
  const draw = function(pages, pictures, mark) {
    const x0 = pt(PAGE.side);
    pages.forEach(function(page) {
      doc.addPage({ size: [pt(PAGE.w), pt(PAGE.h)], margin: 0 });
      page.forEach(function(it) {
        const b = it.block;
        if (b.png) doc.image(pictures(b.png), x0, it.y, { width: pt(b.w), height: pt(b.h) });
        else if (b.qr) {
          const d = pt(b.w) / (b.qr.length + 8), x = (pt(PAGE.w) - pt(b.w)) / 2;
          b.qr.forEach(function(row, r) { row.forEach(function(dark, c) { if (dark) doc.rect(x + (c + 4) * d, it.y + (r + 4) * d, d + 0.05, d + 0.05); }); });
          doc.fill('#000000');
        } else if (b.cells) {
          let x = x0;
          b.cells.forEach(function(c) {
            drawLines(c.lines, x + pt(b.pad || 0), it.y + (b.box ? (b.height - c.h) / 2 : 0));
            if (b.box) doc.lineWidth(0.75).strokeColor('#000000').rect(x, it.y, pt(c.w), b.height).stroke();
            x += pt(c.w);
          });
        } else {
          drawLines(b.lines.slice(it.from, it.to), x0, it.y);
          if (b.rule) doc.rect(x0, it.y + b.height, pt(TEXT_W), 1.5).fill('#000000');
        }
      });
      if (mark) [18, pt(PAGE.h) - 14].forEach(function(y) {
        const f = { font: 'sans-bold', size: 11 };
        const w = widthOf(mark, f);
        use(f).fillColor('#c00000').text(mark, (pt(PAGE.w) - w) / 2, y, { lineBreak: false, baseline: 'alphabetic' });
      });
    });
  };
  return { pagesOf: pagesOf, draw: draw };
}

/* ---------------- the PDF ---------------- */

const BASE = (function() { try { return new URL('.', document.currentScript.src).href; } catch (e) { return ''; } })();
const kept = {};   // files of this folder, read once
const once = function(name, make) { if (!kept[name]) { kept[name] = make(); kept[name].catch(function() { delete kept[name]; }); } return kept[name]; };
const fileOf = function(path) {
  return once(path, function() {
    return fetch(new URL(path, BASE)).then(function(r) {
      if (!r.ok) throw new Error('The PDF could not be made: a part of the website did not load. Check the internet and try again.');
      return r.arrayBuffer();
    });
  });
};
const makerOf = function() {
  return once('pdfkit', function() {
    return window.PDFDocument ? Promise.resolve(window.PDFDocument) : new Promise(function(ok, no) {
      const s = document.createElement('script');
      s.src = new URL('letter-pdf/pdfkit.js', BASE).href;
      s.onload = function() { ok(window.PDFDocument); };
      s.onerror = function() { s.remove(); no(new Error('The PDF could not be made: a part of the website did not load. Check the internet and try again.')); };
      document.head.appendChild(s);
    });
  });
};
const toBase64 = function(bytes) {
  let bin = '';
  for (let i = 0; i < bytes.length; i += 0x8000) bin += String.fromCharCode.apply(null, bytes.subarray(i, i + 0x8000));
  return btoa(bin);
};

/** The PDF of a letter in base64: { data, name, fit }. fit: the step of LETTER_FIT to use, or undefined to choose the fewest pages. */
async function make(payload, sender, mark, fit) {
  const L = layoutOf(payload, sender);
  const from = L.o.sender;
  if (from.picture) from.logo = from.picture;
  const words = JSON.stringify(blocksOf(L.o, LETTER_FIT[0]));
  const fonts = ['serif', 'serif-bold', 'sans-bold'].concat(HINDI.test(words) ? ['hindi', 'hindi-bold'] : []);
  const [Maker, picture, ...files] = await Promise.all([makerOf(), from.picture ? fileOf(from.picture) : null].concat(fonts.map(function(f) { return fileOf('letter-pdf/' + f + '.ttf'); })));
  const doc = new Maker({ autoFirstPage: false, margin: 0, info: { Title: L.name, Creator: 'eDak' } });
  const parts = [];
  const done = new Promise(function(ok, no) { doc.on('data', function(d) { parts.push(d); }); doc.on('end', ok); doc.on('error', no); });
  fonts.forEach(function(f, n) { doc.registerFont(f, new Uint8Array(files[n])); });
  const T = typesetter(doc);
  const at = function(n) { return T.pagesOf(blocksOf(L.o, LETTER_FIT[n])); };
  // Closer lines only when they save a page, for example when only the signature is on the last one.
  let step = fit >= 0 && fit < LETTER_FIT.length ? Number(fit) : 0, pages = at(step);
  if (fit === undefined && pages.length > 1) {
    const tight = at(LETTER_FIT.length - 1).length;
    while (pages.length > tight) pages = at(++step);
  }
  T.draw(pages, function() { return from.picture ? picture : 'data:image/png;base64,' + from.logo; }, mark);
  doc.end();
  await done;
  const bytes = new Uint8Array(parts.reduce(function(n, p) { return n + p.length; }, 0));
  parts.reduce(function(n, p) { bytes.set(p, n); return n + p.length; }, 0);
  return { data: toBase64(bytes), name: L.name, fit: step, pages: pages.length };
}

/** As makeLetterPdf on the DIET Chamba website. sender: the letter's office from aiSenders, with its own picture if it has one. */
async function makeLetterPdf(payload, sender) {
  payload = Object.assign({}, payload);
  if (KINDS.indexOf(String(payload.kind || '')) === -1) throw new Error('Choose what kind of letter this is.');
  if (String(payload.body || '').indexOf(NO_LINK) !== -1) throw new Error('The letter has no link to its Google Form yet. Put the link of your form in the place of ' + NO_LINK + '.');
  const toLines = clean_(payload.to, 4000).split(/\r?\n/).map(function(x) { return x.trim(); }).filter(Boolean);
  if (toLines.length === 1) payload.to = addressLines_(toLines[0]).join(',\n');
  const oneAddressee = toLines.length === 1 || String(payload.toOne || '') === '1';
  payload.body = salutationAlone_(payload.body);
  payload.office = (sender || {}).office || '';
  const pdf = await make(payload, sender);
  return {
    data: pdf.data, fileName: pdf.name + '.pdf', mimeType: 'application/pdf', kind: payload.kind,
    addressedTo: clean_(payload.to, 4000).split(/\r?\n/).map(function(x) { return x.trim().replace(/^\d+\.\s+/, '').replace(/[\s,;]+$/, ''); })
      .filter(Boolean).join(oneAddressee ? ', ' : '; ').slice(0, 300),
    referenceNumber: layoutOf(payload, sender).o.number,
    source: JSON.stringify({ v: 1, fit: pdf.fit, p: letterSourceFields_(payload), heading: (sender || {}).heading || null }), sourceSig: ''
  };
}

/** The letter again from what was kept of it, with words in red on every page. */
async function copyOf(source, sender, mark) {
  const pdf = await make(source.p, sender, mark, source.fit);
  return { name: 'Unsigned ' + pdf.name + '.pdf', mimeType: 'application/pdf', data: pdf.data, canSave: false };
}

window.LetterPdf = { make: makeLetterPdf, copyOf: copyOf, paragraphs: bodyParagraphs_, withTables: bodyWithTables_, NO_LINK: NO_LINK };
})();
