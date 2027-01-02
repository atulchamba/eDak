'use strict';
/*
 * Supabase + Cloudflare R2 drop-in replacement for Apps Script staff-api.js (Step 10).
 * Routes Admin.html & Members.html server calls (google.script.run.staffCall) to Supabase RPCs
 * and R2 Edge Functions. Includes full client-side validation & preview for all 5 Excel importers.
 */
(function() {
  const STORE = 'edakStaff';
  const HINT = 'edakStaffHint';
  const PAGES = { admin: 'admin.html', members: 'staff-area.html' };
  const SCHOOL_TYPES = ['GSSS', 'GHS', 'GMS', 'CGPS', 'GPS'];
  const DEFAULT_DESIG = {
    GSSS: 'Principal',
    GHS: 'Headmaster',
    GMS: 'Incharge',
    CGPS: 'Centre Head Teacher',
    GPS: 'Head Teacher'
  };

  const cfg = window.EDAK_CONFIG;
  const anonKey = cfg && (cfg.SUPABASE_ANON_KEY || cfg.SUPABASE_PUBLISHABLE_KEY || '');
  if (!cfg || !cfg.SUPABASE_URL || !anonKey || String(anonKey).indexOf('PASTE_') !== -1 ||
      !window.supabase || typeof window.supabase.createClient !== 'function') {
    location.replace('staff.html');
    return;
  }
  const sb = window.supabase.createClient(cfg.SUPABASE_URL, anonKey);

  function saved() {
    try { return JSON.parse(localStorage.getItem(STORE) || 'null') || {}; } catch (e) { return {}; }
  }
  function forget() {
    try { localStorage.removeItem(STORE); } catch (e) { /* nothing saved */ }
  }
  function toSignIn() {
    const email = saved().email;
    forget();
    try { if (email) localStorage.setItem(HINT, JSON.stringify(email)); } catch (e) { /* only a help */ }
    location.replace('staff.html');
  }

  let currentSession = null;
  let currentProfile = null;
  let waiting = 0;
  window.EDAK_MISSING_HANDLERS = new Set();

  const ready = (async function boot() {
    const res = await sb.auth.getSession();
    if (!res || res.error || !res.data || !res.data.session) { toSignIn(); throw new Error('Not signed in'); }
    currentSession = res.data.session;

    const rpc = await sb.rpc('my_access_profile');
    if (rpc.error || !rpc.data || !rpc.data.can_sign_in) {
      await sb.auth.signOut().catch(function() {});
      toSignIn();
      throw new Error('Not registered');
    }
    currentProfile = rpc.data;

    try {
      localStorage.setItem(STORE, JSON.stringify({
        page: currentProfile.page,
        email: currentProfile.email,
        name: currentProfile.name,
        role: currentProfile.role,
        isAdmin: !!currentProfile.is_admin,
        seen: Date.now()
      }));
    } catch (e) { /* storage blocked */ }

    if (window.STAFF_PAGE === 'admin' && currentProfile.page !== 'admin') {
      location.replace(PAGES.members);
      throw new Error('Redirecting to staff area');
    }
    return currentProfile;
  })();

  sb.auth.onAuthStateChange(function(event, session) {
    currentSession = session;
    if (event === 'SIGNED_OUT') toSignIn();
  });

  /* ---------------- shared helpers ---------------- */

  async function rpcCall(name, params) {
    const { data, error } = await sb.rpc(name, params || {});
    if (error) throw new Error(error.message || ('Server error in ' + name));
    return data;
  }

  function arrayBufferToBase64(buf) {
    const bytes = new Uint8Array(buf);
    let bin = '';
    const chunk = 0x8000;
    for (let i = 0; i < bytes.length; i += chunk) {
      bin += String.fromCharCode.apply(null, bytes.subarray(i, i + chunk));
    }
    return btoa(bin);
  }

  function base64ToBytes(b64) {
    const bin = atob(String(b64 || ''));
    const bytes = new Uint8Array(bin.length);
    for (let i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
    return bytes;
  }

  function isInlineViewable(mime) {
    const m = String(mime || '').toLowerCase();
    return m === 'application/pdf' || m.indexOf('image/') === 0 || m.indexOf('text/') === 0;
  }

  async function invokeFn(name, body) {
    const { data, error } = await sb.functions.invoke(name, { body: body });
    if (error) {
      let detail = error.message || ('Function error in ' + name);
      try {
        if (error.context && typeof error.context.json === 'function') {
          const j = await error.context.json();
          if (j && j.error) detail = j.error;
        }
      } catch (_e) { /* keep original error message */ }
      throw new Error(detail);
    }
    if (data && data.error) throw new Error(data.error);
    return data;
  }

  async function uploadFileToR2(fileName, mimeType, base64Data) {
    const bytes = base64ToBytes(base64Data);
    if (!bytes.byteLength) throw new Error('The selected file appears to be empty.');
    if (bytes.byteLength > 10 * 1024 * 1024) throw new Error('Maximum file size is 10 MB.');
    const mime = String(mimeType || 'application/octet-stream').trim() || 'application/octet-stream';
    const signed = await invokeFn('get-upload-url', {
      filename: String(fileName || 'document.bin'),
      contentType: mime,
      sizeBytes: bytes.byteLength
    });
    if (!signed || !signed.uploadUrl || !signed.r2Key) {
      throw new Error('Could not obtain a signed upload link from R2.');
    }
    const putRes = await fetch(signed.uploadUrl, {
      method: 'PUT',
      headers: { 'Content-Type': signed.contentType || mime },
      body: bytes
    });
    if (!putRes.ok) {
      throw new Error('R2 file upload failed (HTTP ' + putRes.status + '). Check bucket CORS and try again.');
    }
    return {
      r2Key: signed.r2Key,
      sizeBytes: bytes.byteLength,
      mimeType: signed.contentType || mime
    };
  }

  async function downloadSpecialR2(kind, ref, sub) {
    const data = await invokeFn('get-view-url', {
      kind: kind,
      ref: String(ref || ''),
      sub: String(sub || '')
    });
    if (!data.viewUrl) throw new Error(data.error || 'File not available.');
    const res = await fetch(data.viewUrl);
    if (!res.ok) throw new Error('Could not download file from R2 (HTTP ' + res.status + ').');
    const buf = await res.arrayBuffer();
    const mime = data.mimeType || res.headers.get('Content-Type') || 'application/octet-stream';
    return {
      name: data.name || 'document',
      title: data.title || '',
      mimeType: mime,
      data: arrayBufferToBase64(buf),
      canSave: data.canSave !== false
    };
  }

  function docOfKey(key) { return String(key || '').split('@')[0]; }

  function typedNumber(v) {
    return String(v == null ? '' : v).trim().slice(0, 60)
      .replace(/^(no\.?|dy\.?\s*no\.?|diary\s*no\.?)\s*/i, '').trim();
  }

  function cleanUdise(v) {
    let d = String(v == null ? '' : v).replace(/\D/g, '');
    if (d.length === 10 && d.charAt(0) === '2') d = '0' + d;
    return d;
  }

  function cleanMobile(v) {
    let d = String(v == null ? '' : v).replace(/\D/g, '');
    if (d.length === 11 && d.charAt(0) === '0') d = d.slice(1);
    if (d.length === 12 && d.slice(0, 2) === '91') d = d.slice(2);
    return /^[6-9]\d{9}$/.test(d) ? d : '';
  }

  function isValidEmail(v) {
    const s = String(v == null ? '' : v).trim().toLowerCase();
    return /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(s);
  }

  function normYesNo(v) {
    const s = String(v == null ? '' : v).trim().toLowerCase();
    if (!s) return '';
    if (/^(1|y|yes|true|pm\s*shri|cbse)$/.test(s)) return 'Yes';
    if (/^(0|n|no|false|not applicable|na)$/.test(s)) return 'No';
    return '';
  }

  function nameKey(n) {
    return String(n || '').toLowerCase()
      .replace(/\b(sh|shri|smt|dr|ms|mr|mrs|km|kumari)\b\.?/g, ' ')
      .replace(/[^a-z]/g, '');
  }

  function stripCode(s) {
    return String(s == null ? '' : s)
      .replace(/\(\s*\d+\s*\)/g, '')
      .replace(/\s*[-–,]+\s*\d[\d\s]*$/, '')
      .replace(/\s+/g, ' ')
      .trim();
  }

  function matchBlock(raw, blocks) {
    const clean = stripCode(raw).toLowerCase();
    if (!clean) return '';
    const exact = blocks.find(function(b) { return b.toLowerCase() === clean; });
    if (exact) return exact;
    const prefix = blocks.find(function(b) { return clean.indexOf(b.toLowerCase()) === 0; });
    if (prefix) return prefix;
    const part = blocks.filter(function(b) { return clean.indexOf(b.toLowerCase()) !== -1; });
    return part.length === 1 ? part[0] : '';
  }

  function isDeptGovtSchool(mgmt) {
    const s = String(mgmt == null ? '' : mgmt).trim();
    if (!s) return true;
    if (/private|unaided|aided|unrecognized|madarsa|madrasa|\bkvs?\b|\bnvs?\b|\bjnv\b|sainik|railway|military|army|air\s*force|navy|navodaya|kendriya|central\s*govt/i.test(s)) {
      return false;
    }
    if (/^\s*(1|2)\s*($|[-–.(:\s])/.test(s)) return true;
    if (/department\s*of\s*education|dept\.?\s*of\s*education|tribal\s*welfare|state\s*govt/i.test(s)) return true;
    return false;
  }

  function inferSchoolType(name) {
    const s = String(name || '').toUpperCase().replace(/\./g, ' ').replace(/\s+/g, ' ').trim();
    if (/\bGSSS\b|\bG\s*S\s*S\s*S\b|\bSR\s*SEC\b|\bSENIOR\s*SECONDARY\b/.test(s)) return 'GSSS';
    if (/\bGHS\b|\bG\s*H\s*S\b|\bGOVT\s*HIGH\b|\bHIGH\s*SCHOOL\b/.test(s)) return 'GHS';
    if (/\bGMS\b|\bG\s*M\s*S\b|\bGOVT\s*MIDDLE\b|\bMIDDLE\s*SCHOOL\b/.test(s)) return 'GMS';
    if (/\bCGPS\b|\bGCPS\b|\bCENTRAL\s*PRIMARY\b|\bCENTRE\s*PRIMARY\b|\bC\s*G\s*P\s*S\b/.test(s)) return 'CGPS';
    if (/\bGPS\b|\bG\s*P\s*S\b|\bGOVT\s*PRIMARY\b|\bPRIMARY\s*SCHOOL\b/.test(s)) return 'GPS';
    return '';
  }

  function matchInterventions(raw, knownNames) {
    const items = String(raw || '').split(/[;\n]+/).map(function(x) { return x.trim(); }).filter(Boolean);
    const matched = [];
    const unknown = [];
    items.forEach(function(item) {
      const t = item.toLowerCase();
      const exact = knownNames.find(function(n) { return n.toLowerCase() === t; });
      if (exact) { if (matched.indexOf(exact) === -1) matched.push(exact); return; }
      const part = knownNames.filter(function(n) { return n.toLowerCase().indexOf(t) !== -1; });
      if (part.length === 1) { if (matched.indexOf(part[0]) === -1) matched.push(part[0]); return; }
      unknown.push(item);
    });
    return { matched: matched, unknown: unknown };
  }

  function pushError(errors, maxErrs, rowNum, message) {
    if (errors.length < maxErrs) errors.push({ row: rowNum, message: message });
  }

  async function runInBatches(items, size, fn) {
    const totals = { added: 0, changed: 0, same: 0 };
    for (let i = 0; i < items.length; i += size) {
      const res = await fn(items.slice(i, i + size));
      totals.added += Number((res && res.added) || 0);
      totals.changed += Number((res && res.changed) || 0);
      totals.same += Number((res && res.same) || 0);
    }
    return totals;
  }

  async function fetchAllRows(table, selectCols) {
    const out = [];
    const step = 1000;
    for (let from = 0; ; from += step) {
      const { data, error } = await sb.from(table).select(selectCols).range(from, from + step - 1);
      if (error) throw new Error(error.message);
      if (!data || !data.length) break;
      out.push.apply(out, data);
      if (data.length < step) break;
    }
    return out;
  }

  /* ---------------- Excel uploaders (all 5 templates) ---------------- */

  async function handlePeopleSheet(kind, rawRows, save) {
    if (!Array.isArray(rawRows) || !rawRows.length) throw new Error('No rows found in the uploaded sheet.');
    const [blocksData, ivData, existingSchools] = await Promise.all([
      fetchAllRows('blocks', 'name'),
      fetchAllRows('interventions', 'name'),
      fetchAllRows('schools', 'udise_code,school_name,block,school_type,cluster,reports_to,head_name,designation,whatsapp_number,email,school_email,pm_shri,cbse,kgbv_hostel,warden_name,warden_whatsapp,warden_email')
    ]);
    const blocks = blocksData.map(function(b) { return b.name; });
    const ivNames = ivData.map(function(i) { return i.name; });
    const schoolByUdise = {};
    existingSchools.forEach(function(s) {
      const k = cleanUdise(s.udise_code);
      if (k) schoolByUdise[k] = s;
    });

    const errors = [];
    const notes = [];
    let wrong = 0;
    const MAX_ERRS = 50;

    /* ---- 1. Schools from UDISE+ report ---- */
    if (kind === 'udise') {
      const skippedMgmt = {};
      const prepared = [];
      const previewSchools = [];
      const seenUdise = {};
      let added = 0, changed = 0, same = 0, skippedNonGovt = 0, skippedDup = 0;

      for (let i = 0; i < rawRows.length; i++) {
        const r = rawRows[i] || {};
        const rowNo = Number(r.sheetRow) || (i + 2);
        const mgmt = String(r.management || '').trim();
        if (!isDeptGovtSchool(mgmt)) {
          skippedNonGovt++;
          const label = mgmt || 'blank';
          skippedMgmt[label] = (skippedMgmt[label] || 0) + 1;
          continue;
        }
        const udise = cleanUdise(r.udise);
        if (udise.length !== 11) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'UDISE code must be 11 digits (got "' + (r.udise || '') + '").'); continue; }
        if (seenUdise[udise]) { skippedDup++; continue; }
        seenUdise[udise] = true;

        const name = String(r.school || '').trim();
        if (!name) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'School name is blank.'); continue; }
        const block = matchBlock(r.block, blocks);
        if (!block) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'Unknown block "' + (r.block || '') + '".'); continue; }
        const type = inferSchoolType(name);
        if (!type) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'Could not tell school type (GSSS/GHS/GMS/CGPS/GPS) from "' + name + '".'); continue; }

        const cluster = stripCode(r.cluster || '');
        const head = String(r.head || '').trim();
        const headType = String(r.headType || '').trim();
        const mobile = cleanMobile(r.mobile || '');
        const headEmail = isValidEmail(r.headEmail) ? String(r.headEmail).trim().toLowerCase() : '';
        const schoolEmail = isValidEmail(r.schoolEmail) ? String(r.schoolEmail).trim().toLowerCase() : '';
        const pmshri = normYesNo(r.pmshri) || 'No';
        const cbse = /\bcbse\b/i.test(String(r.board || '')) ? 'Yes' : 'No';

        const ex = schoolByUdise[udise];
        let state = 'new';
        if (!ex) {
          added++;
        } else if (
          String(ex.school_name || '') === name &&
          String(ex.block || '') === block &&
          String(ex.school_type || '') === type &&
          String(ex.cluster || '') === (cluster || String(ex.cluster || '')) &&
          String(ex.head_name || '') === (head || String(ex.head_name || '')) &&
          String(ex.designation || '') === (headType || String(ex.designation || '')) &&
          String(ex.whatsapp_number || '') === (mobile || String(ex.whatsapp_number || '')) &&
          String(ex.email || '') === (headEmail || String(ex.email || '')) &&
          String(ex.school_email || '') === (schoolEmail || String(ex.school_email || '')) &&
          String(ex.pm_shri || 'No') === pmshri &&
          String(ex.cbse || 'No') === cbse
        ) {
          state = 'same';
          same++;
        } else {
          state = 'updated';
          changed++;
        }

        const item = {
          row: rowNo,
          udise: udise,
          school_name: name,
          school_type: type,
          block: block,
          cluster: cluster,
          head_name: head,
          designation: headType || DEFAULT_DESIG[type] || '',
          whatsapp_number: mobile,
          email: headEmail,
          school_email: schoolEmail,
          pm_shri: pmshri,
          cbse: cbse
        };
        if (state !== 'same') prepared.push(item);
        previewSchools.push([name, type, block, cluster || '', head || '', state]);
      }

      if (skippedNonGovt) {
        const parts = Object.keys(skippedMgmt).slice(0, 8).map(function(k) { return k + ' (' + skippedMgmt[k] + ')'; });
        notes.push('Skipped ' + skippedNonGovt + ' non-Education/Tribal govt row(s): ' + parts.join(', ') + '.');
      }
      if (skippedDup) notes.push('Skipped ' + skippedDup + ' duplicate UDISE row(s) inside the file.');
      notes.push('Cluster "Reports To" links and head login emails are added later via Template 3 (Schools and their heads) or the Staff tab.');

      if (save) {
        const res = await runInBatches(prepared, 200, function(batch) {
          return rpcCall('admin_apply_schools_batch', { p_rows: batch, p_sync_heads: false });
        });
        return {
          added: res.added, changed: res.changed, same: same + res.same, wrong: wrong,
          errors: errors, notes: notes, schools: [],
          message: 'Saved ' + res.added + ' new and ' + res.changed + ' updated school(s)' +
            (same + res.same ? ' (' + (same + res.same) + ' unchanged)' : '') +
            (wrong ? ', ' + wrong + ' row(s) skipped due to errors.' : '.')
        };
      }
      return {
        added: added, changed: changed, same: same, wrong: wrong,
        errors: errors, notes: notes, schools: previewSchools, items: prepared,
        message: added + ' new, ' + changed + ' updated, ' + same + ' unchanged' + (wrong ? ', ' + wrong + ' with mistakes' : '') + '.'
      };
    }

    /* ---- 2. Teachers from UDISE+ report ---- */
    if (kind === 'teachers') {
      const existingTeachers = await fetchAllRows('teachers_to_add', 'udise_code,name,designation,mobile,email,national_code');
      const byCode = {}, byUdiseName = {};
      existingTeachers.forEach(function(t) {
        const c = String(t.national_code || '').trim();
        if (c) byCode[c] = t;
        byUdiseName[cleanUdise(t.udise_code) + '|' + nameKey(t.name)] = t;
      });

      const prepared = [];
      const previewTeachers = [];
      const seen = {};
      let added = 0, changed = 0, same = 0, skippedNonGovt = 0, noSchool = 0, skippedDup = 0;

      for (let i = 0; i < rawRows.length; i++) {
        const r = rawRows[i] || {};
        const rowNo = Number(r.sheetRow) || (i + 2);
        if (!isDeptGovtSchool(r.management)) { skippedNonGovt++; continue; }
        const udise = cleanUdise(r.udise);
        if (udise.length !== 11) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'UDISE code must be 11 digits.'); continue; }
        const school = schoolByUdise[udise];
        if (!school) { noSchool++; continue; }
        const name = String(r.name || '').trim();
        if (!name) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'Teacher name is blank.'); continue; }

        const code = String(r.code || '').trim();
        const dedupeKey = code ? ('c:' + code) : ('u:' + udise + '|' + nameKey(name));
        if (seen[dedupeKey]) { skippedDup++; continue; }
        seen[dedupeKey] = true;

        const staffType = String(r.type || '').trim();
        const subject = String(r.subject || '').trim();
        const desig = subject && !/^(na|n\/a|none|not applicable|all|0|-)$/i.test(subject)
          ? (staffType ? staffType + ' (' + subject + ')' : subject)
          : staffType;
        const mobile = cleanMobile(r.mobile || '');
        const email = isValidEmail(r.email) ? String(r.email).trim().toLowerCase() : '';

        const ex = (code && byCode[code]) || byUdiseName[udise + '|' + nameKey(name)];
        let state = 'new';
        if (!ex) { added++; }
        else if (
          cleanUdise(ex.udise_code) === udise &&
          String(ex.name || '') === name &&
          String(ex.designation || '') === (desig || String(ex.designation || '')) &&
          String(ex.mobile || '') === (mobile || String(ex.mobile || '')) &&
          String(ex.email || '') === (email || String(ex.email || ''))
        ) { state = 'same'; same++; }
        else { state = 'updated'; changed++; }

        if (state !== 'same') {
          prepared.push({
            udise: udise,
            school_name: school.school_name || String(r.school || '').trim(),
            block: school.block || matchBlock(r.block, blocks),
            name: name,
            designation: desig,
            mobile: mobile,
            email: email,
            national_code: code
          });
        }
        previewTeachers.push([name, desig, school.school_name || udise, school.block || '', state]);
      }

      if (skippedNonGovt) notes.push('Skipped ' + skippedNonGovt + ' non-Education/Tribal govt row(s).');
      if (noSchool) notes.push('Skipped ' + noSchool + ' teacher(s) whose school UDISE code is not in the Schools list yet. Upload Schools first.');
      if (skippedDup) notes.push('Skipped ' + skippedDup + ' duplicate teacher row(s) inside the file.');

      if (save) {
        const res = await runInBatches(prepared, 250, function(batch) {
          return rpcCall('admin_apply_teachers_batch', { p_rows: batch });
        });
        return {
          added: res.added, changed: res.changed, same: same + res.same, wrong: wrong,
          errors: errors, notes: notes, teachers: [],
          message: 'Saved ' + res.added + ' new and ' + res.changed + ' updated teacher(s) to "Teachers to add"' +
            (same + res.same ? ' (' + (same + res.same) + ' unchanged)' : '') + '.'
        };
      }
      return {
        added: added, changed: changed, same: same, wrong: wrong,
        errors: errors, notes: notes, teachers: previewTeachers,
        message: added + ' new, ' + changed + ' updated, ' + same + ' unchanged' + (wrong ? ', ' + wrong + ' with mistakes' : '') + '.'
      };
    }

    /* ---- 3. Schools and their heads ---- */
    if (kind === 'schools') {
      const sheetSchools = {};
      rawRows.forEach(function(r) {
        const u = cleanUdise(r && r.udise);
        const b = matchBlock(r && r.block, blocks);
        if (u.length === 11 && b) sheetSchools[u] = b;
      });
      const seenEmails = {};
      const prepared = [];
      const previewSchools = [];
      let added = 0, changed = 0, same = 0;

      for (let i = 0; i < rawRows.length; i++) {
        const r = rawRows[i] || {};
        const rowNo = Number(r.sheetRow) || (i + 2);
        const type = String(r.type || '').trim().toUpperCase();
        if (SCHOOL_TYPES.indexOf(type) === -1) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'School Type must be GSSS, GHS, GMS, CGPS or GPS.'); continue; }
        const name = String(r.school || '').trim();
        if (!name) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'School Name is blank.'); continue; }
        const block = matchBlock(r.block, blocks);
        if (!block) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'Choose a valid block (got "' + (r.block || '') + '").'); continue; }
        const udise = cleanUdise(r.udise);
        if (udise.length !== 11) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'UDISE Code must be 11 digits.'); continue; }

        const parentRaw = String(r.parent || '').trim();
        const parent = parentRaw ? cleanUdise(parentRaw) : '';
        if (parentRaw && parent.length !== 11) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'Reports To (UDISE) must be 11 digits.'); continue; }
        if (parent) {
          const pBlock = sheetSchools[parent] || (schoolByUdise[parent] && schoolByUdise[parent].block) || '';
          if (!pBlock) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'Reports To UDISE ' + parent + ' is not in this sheet or on the website yet.'); continue; }
          if (pBlock.toLowerCase() !== block.toLowerCase()) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'Reports To UDISE ' + parent + ' belongs to ' + pBlock + ' block, not ' + block + '.'); continue; }
        }

        const emailRaw = String(r.email || '').trim().toLowerCase();
        if (emailRaw && !isValidEmail(emailRaw)) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'Head Email "' + emailRaw + '" is invalid.'); continue; }
        if (emailRaw && seenEmails[emailRaw]) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'Duplicate email ' + emailRaw + ' in this sheet.'); continue; }
        if (emailRaw) seenEmails[emailRaw] = true;

        const mobileRaw = String(r.mobile || '').trim();
        const mobile = mobileRaw ? cleanMobile(mobileRaw) : '';
        if (mobileRaw && !mobile) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'Head WhatsApp number must be 10 digits.'); continue; }

        const wardenEmailRaw = String(r.wardenEmail || '').trim().toLowerCase();
        if (wardenEmailRaw && !isValidEmail(wardenEmailRaw)) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'Warden Email "' + wardenEmailRaw + '" is invalid.'); continue; }
        if (wardenEmailRaw && seenEmails[wardenEmailRaw]) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'Duplicate email ' + wardenEmailRaw + ' in this sheet.'); continue; }
        if (wardenEmailRaw) seenEmails[wardenEmailRaw] = true;

        const wardenMobileRaw = String(r.wardenMobile || '').trim();
        const wardenMobile = wardenMobileRaw ? cleanMobile(wardenMobileRaw) : '';
        if (wardenMobileRaw && !wardenMobile) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'Warden WhatsApp number must be 10 digits.'); continue; }

        const ex = schoolByUdise[udise];
        const state = ex ? 'updated' : 'new';
        if (ex) changed++; else added++;

        prepared.push({
          row: rowNo,
          udise: udise,
          school_name: name,
          school_type: type,
          block: block,
          reports_to: parent,
          head_name: String(r.name || '').trim(),
          designation: String(r.designation || '').trim() || DEFAULT_DESIG[type],
          whatsapp_number: mobile,
          email: emailRaw,
          pm_shri: normYesNo(r.pmshri),
          cbse: normYesNo(r.cbse),
          kgbv_hostel: normYesNo(r.kgbv),
          kgbv_name: String(r.kgbvName || '').trim(),
          warden_name: String(r.warden || '').trim(),
          warden_whatsapp: wardenMobile,
          warden_email: wardenEmailRaw,
          bpo: normYesNo(r.bpo)
        });
        previewSchools.push([name, type, block, parent, String(r.name || '').trim(), state]);
      }

      if (save) {
        const res = await runInBatches(prepared, 150, function(batch) {
          return rpcCall('admin_apply_schools_batch', { p_rows: batch, p_sync_heads: true });
        });
        return {
          added: res.added, changed: res.changed, same: res.same, wrong: wrong,
          errors: errors, notes: notes, schools: [],
          message: 'Saved ' + res.added + ' new and ' + res.changed + ' updated school(s) and their head records' +
            (res.same ? ' (' + res.same + ' unchanged)' : '') +
            (wrong ? ', ' + wrong + ' skipped.' : '.')
        };
      }
      return {
        added: added, changed: changed, same: same, wrong: wrong,
        errors: errors, notes: notes, schools: previewSchools, items: prepared,
        message: added + ' new, ' + changed + ' to update/sync' + (wrong ? ', ' + wrong + ' with mistakes' : '') + '.'
      };
    }

    /* ---- 4. BPOs and BEEOs ---- */
    if (kind === 'offices') {
      const existingStaff = await fetchAllRows('staff', 'email');
      const staffEmails = new Set(existingStaff.map(function(s) { return String(s.email || '').toLowerCase().trim(); }));
      const prepared = [];
      let added = 0, changed = 0;

      for (let i = 0; i < rawRows.length; i++) {
        const r = rawRows[i] || {};
        const rowNo = Number(r.sheetRow) || (i + 2);
        const officeRaw = String(r.office || '').trim().toUpperCase();
        const grp = officeRaw === 'BPO' || officeRaw === 'BPOS' ? 'BPOs' : officeRaw === 'BEEO' || officeRaw === 'BEEOS' ? 'BEEOs' : '';
        if (!grp) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'Office must be BPO or BEEO.'); continue; }
        const block = matchBlock(r.block, blocks);
        if (!block) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'Unknown block "' + (r.block || '') + '".'); continue; }
        const name = String(r.name || '').trim();
        if (!name) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'Name is blank.'); continue; }
        const desig = String(r.designation || '').trim() || (grp === 'BPOs' ? 'BPO' : 'BEEO');
        const mobile = cleanMobile(r.mobile);
        if (!mobile) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'WhatsApp Number must be 10 digits.'); continue; }
        const email = String(r.email || '').trim().toLowerCase();
        if (!isValidEmail(email)) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'Valid Email is required.'); continue; }

        if (staffEmails.has(email)) changed++; else added++;
        prepared.push({ row: rowNo, email: email, name: name, designation: desig, mobile: mobile, group_name: grp, block: block, is_head: 'true' });
      }

      if (save) {
        const res = await runInBatches(prepared, 150, function(batch) {
          return rpcCall('admin_apply_staff_batch', { p_rows: batch });
        });
        return {
          added: res.added, changed: res.changed, same: res.same, wrong: wrong,
          errors: errors, notes: notes,
          message: 'Saved ' + res.added + ' new and ' + res.changed + ' updated officer(s)' +
            (res.same ? ' (' + res.same + ' unchanged)' : '') + (wrong ? ', ' + wrong + ' skipped.' : '.')
        };
      }
      return {
        added: added, changed: changed, same: 0, wrong: wrong, errors: errors, notes: notes, items: prepared,
        message: added + ' new, ' + changed + ' to update' + (wrong ? ', ' + wrong + ' with mistakes' : '') + '.'
      };
    }

    /* ---- 5. Staff and their interventions ---- */
    if (kind === 'staff') {
      const existingStaff = await fetchAllRows('staff', 'email');
      const staffEmails = new Set(existingStaff.map(function(s) { return String(s.email || '').toLowerCase().trim(); }));
      const prepared = [];
      let added = 0, changed = 0;

      for (let i = 0; i < rawRows.length; i++) {
        const r = rawRows[i] || {};
        const rowNo = Number(r.sheetRow) || (i + 2);
        const name = String(r.name || '').trim();
        const desig = String(r.designation || '').trim();
        const mobile = cleanMobile(r.mobile);
        const email = String(r.email || '').trim().toLowerCase();
        if (!name || !desig) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'Name and Designation are required.'); continue; }
        if (!mobile) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'WhatsApp Number must be 10 digits.'); continue; }
        if (!isValidEmail(email)) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'Valid Email is required.'); continue; }

        const officeRaw = String(r.office || '').trim().toLowerCase();
        let grp = '', block = '', udise = '', school = '';
        if (officeRaw === 'diet') {
          grp = 'DIET';
        } else if (officeRaw === 'school') {
          udise = cleanUdise(r.udise);
          const sc = schoolByUdise[udise];
          if (!sc) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'School UDISE "' + (r.udise || '') + '" not found. Upload schools first.'); continue; }
          grp = sc.school_type || 'GPS';
          block = sc.block || '';
          school = sc.school_name || '';
        } else if (/^bpo/.test(officeRaw)) {
          grp = 'BPOs';
          block = matchBlock(r.block, blocks);
          if (!block) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'Choose a valid block for BPO office.'); continue; }
        } else if (/^beeo/.test(officeRaw)) {
          grp = 'BEEOs';
          block = matchBlock(r.block, blocks);
          if (!block) { wrong++; pushError(errors, MAX_ERRS, rowNo, 'Choose a valid block for BEEO office.'); continue; }
        } else {
          wrong++; pushError(errors, MAX_ERRS, rowNo, 'Office must be DIET, School, BPO office or BEEO office.');
          continue;
        }

        const ivMatch = matchInterventions(r.interventions, ivNames);
        if (ivMatch.unknown.length) {
          notes.push('Row ' + rowNo + ': ignored unknown intervention(s): ' + ivMatch.unknown.join(', '));
        }

        if (staffEmails.has(email)) changed++; else added++;
        prepared.push({
          row: rowNo, email: email, name: name, designation: desig, mobile: mobile,
          group_name: grp, block: block, udise: udise, school: school,
          interventions: ivMatch.matched.join('; '), is_head: 'false'
        });
      }

      if (save) {
        const res = await runInBatches(prepared, 150, function(batch) {
          return rpcCall('admin_apply_staff_batch', { p_rows: batch });
        });
        return {
          added: res.added, changed: res.changed, same: res.same, wrong: wrong,
          errors: errors, notes: notes.slice(0, 30),
          message: 'Saved ' + res.added + ' new and ' + res.changed + ' updated staff member(s)' +
            (res.same ? ' (' + res.same + ' unchanged)' : '') + (wrong ? ', ' + wrong + ' skipped.' : '.')
        };
      }
      return {
        added: added, changed: changed, same: 0, wrong: wrong, errors: errors, notes: notes.slice(0, 30), items: prepared,
        message: added + ' new, ' + changed + ' to update' + (wrong ? ', ' + wrong + ' with mistakes' : '') + '.'
      };
    }

    throw new Error('Unknown Excel upload kind: ' + kind);
  }

  /**
   * A sheet from the pages Schools, Staff, and Blocks and offices: what would change, or saves it. An Administrator's goes to the
   * database in parts; a DEO's row by row through the same functions as the forms, which check the block.
   */
  async function setupSheet(kind, rows, save) {
    const data = await rpcCall('setup_get_data');
    if (!data.admin && ['schools', 'offices', 'staff'].indexOf(kind) === -1) throw new Error('Only an Administrator can upload this sheet.');
    if (kind === 'teachers' || (data.admin && save)) return handlePeopleSheet(kind, rows, save);
    const plan = await handlePeopleSheet(kind, rows, false);
    const key = function(v) { return String(v == null ? '' : v).trim(); }, yes = function(v) { return v ? 'Yes' : 'No'; };
    const school = {}, byMail = {}, head = {};
    data.schools.forEach(function(s) { school[s.udise] = s; });
    data.staff.forEach(function(p) {
      if (p.email) byMail[p.email] = p;
      p.posts.forEach(function(o) { if (o.head && !head[o.office]) head[o.office] = p; });
    });
    const schoolName = function(u) { return school[u] ? school[u].name : u; };
    const officeOf = function(x) { return x.group_name === 'DIET' ? 'DIET' : x.group_name === 'BPOs' ? 'BPO:' + x.block : x.group_name === 'BEEOs' ? 'BEEO:' + x.block : 'SCHOOL:' + x.udise; };
    const officeName = function(o) { return /^SCHOOL:/.test(o) ? schoolName(o.slice(7)) : o === 'DIET' ? 'DIET Chamba' : o ? o.replace(':', ' office, ') : ''; };
    const postOf = function(p) { return (p && p.posts[0]) || { office: '', designation: '' }; };
    // [what, now, new]; an empty box in the sheet changes nothing.
    const differ = function(list) { return list.filter(function(c) { return key(c[2]) !== '' && key(c[1]) !== key(c[2]); }).map(function(c) { return c.slice(0, 3).map(key); }); };
    const schools = kind === 'schools' || kind === 'udise';
    const out = { added: 0, changed: 0, same: 0, wrong: plan.wrong, errors: plan.errors, notes: plan.notes, list: [] }, todo = [];

    plan.items.forEach(function(x) {
      const was = schools ? school[x.udise] : byMail[x.email], name = schools ? x.school_name : x.name;
      if (!data.admin && x.block !== data.block) {
        out.wrong++;
        pushError(out.errors, 50, x.row, name + ' is ' + (x.block ? 'in ' + x.block + ' block' : 'not in your block') + '. You enter data for ' + data.block + ' block only.');
        return;
      }
      let what = [];
      if (was && schools) {
        const h = head['SCHOOL:' + x.udise], hostel = head['SCHOOL:9' + x.udise.slice(1)];
        what = differ([['School', was.name, x.school_name], ['School type', was.type, x.school_type], ['Block', was.block, x.block], ['Cluster school', schoolName(was.cluster), x.reports_to && schoolName(x.reports_to)],
          ['PM SHRI', yes(was.pmshri), x.pm_shri], ['CBSE', yes(was.cbse), x.cbse], ['KGBV hostel', yes(was.kgbv), x.kgbv_hostel], ['KGBV name', was.kgbvName, x.kgbv_name], ['Email of the school', was.email, x.school_email],
          ['Head', h && h.name, x.head_name], ['Designation of the head', postOf(h).designation, x.head_name && x.designation], ['WhatsApp number of the head', h && h.mobile, x.whatsapp_number], ['Email of the head', h && h.email, x.email],
          ['Warden', hostel && hostel.name, x.warden_name], ['Email of the Warden', hostel && hostel.email, x.warden_email]]);
      } else if (was) {
        const mine = was.interventions.map(function(v) { return v[0]; }).sort().join(', ');
        what = differ([['Name', was.name, x.name], ['Designation', postOf(was).designation, x.designation], ['WhatsApp number', was.mobile, x.mobile], ['Works at', officeName(postOf(was).office), officeName(officeOf(x))],
          ['Interventions', mine, x.interventions && x.interventions.split('; ').sort().join(', ')]]);
      }
      if (was && !what.length) { out.same++; return; }
      if (was) out.changed++; else out.added++;
      if (out.list.length < 300) out.list.push([x.row, name, was ? 'changed' : 'new', what]);
      todo.push(x);
    });
    // The rows that are the same already were left out of a UDISE report before.
    if (kind === 'udise') out.same += plan.same;
    out.message = out.added + ' new, ' + out.changed + ' to change, ' + out.same + ' already the same' + (out.wrong ? ', ' + out.wrong + ' with a mistake' : '') + '.';
    if (!save) return out;

    const person = async function(office, x) {
      const old = x.old, there = postOf(old).office;
      if (old && there !== office) await rpcCall('setup_transfer', { p: { id: old.id, office: office, designation: x.designation } });
      await rpcCall('setup_save_staff', { p: { id: old ? old.id : '', name: x.name, mobile: x.mobile || (old ? old.mobile : ''), email: x.email || (old ? old.email : ''), office: office, designation: x.designation,
        interventions: x.interventions ? x.interventions.split('; ') : undefined } });
    };
    let added = 0, changed = 0;
    for (const x of todo) {
      try {
        if (schools) {
          const s = school[x.udise] || {}, pick = function(v, now) { return v ? v === 'Yes' : !!now; };
          await rpcCall('setup_save_school', { p: { was: s.udise || '', name: x.school_name, udise: x.udise, type: x.school_type, block: x.block, cluster: x.reports_to || s.cluster || '', email: s.email || '',
            pmshri: pick(x.pm_shri, s.pmshri), cbse: pick(x.cbse, s.cbse), kgbv: pick(x.kgbv_hostel, s.kgbv), kgbvName: x.kgbv_name || s.kgbvName || '' } });
          const office = 'SCHOOL:' + x.udise, hostel = 'SCHOOL:9' + x.udise.slice(1);
          const same = function(p, n) { return p && nameKey(p.name) === nameKey(n) ? p : null; };
          if (x.head_name) await person(office, { old: same(head[office], x.head_name) || (x.email && byMail[x.email]), name: x.head_name, mobile: x.whatsapp_number, email: x.email, designation: x.designation });
          if (x.warden_name) await person(hostel, { old: same(head[hostel], x.warden_name) || (x.warden_email && byMail[x.warden_email]), name: x.warden_name, mobile: x.warden_whatsapp, email: x.warden_email, designation: 'Warden' });
          if (x.bpo === 'Yes') await rpcCall('setup_save_block', { p_block: x.block, p_udise: x.udise, p_bpo: true });
        } else await person(officeOf(x), Object.assign({ old: byMail[x.email] }, x));
        if (schools ? school[x.udise] : byMail[x.email]) changed++; else added++;
      } catch (e) {
        out.wrong++;
        pushError(out.errors, 50, x.row, String((e && e.message) || e));
      }
    }
    return { added: added, changed: changed, same: out.same, wrong: out.wrong, errors: out.errors, notes: out.notes,
      message: added + ' added, ' + changed + ' changed, ' + out.same + ' already the same' + (out.wrong ? ', ' + out.wrong + ' left out' : '') + '.' };
  }

  /* ---------------- Edit website: the text is made clean here, as in SiteEditor.gs of the website ---------------- */

  /** Returns a clean copy with only the known fields, or throws a plain message. */
  function cleanSite_(input) {
    if (!input || typeof input !== 'object' || !Array.isArray(input.menus)) throw new Error('The website could not be read. Please reload the page and try again.');
    const line = function(v, max) { return String(v == null ? '' : v).replace(/[\u0000-\u001F\u007F]/g, ' ').trim().slice(0, max).replace(/\s+/g, ' ').trim(); };
    const address = /^[a-z0-9][a-z0-9-]{0,59}$/;
    const hero = input.hero || {};
    const out = { hero: { title: line(hero.title, 80), text: line(hero.text, 300) }, menus: [] };
    if (!out.hero.title) throw new Error('Please write the heading at the top of the home page.');

    if (!input.menus.length || input.menus.length > 8) {
      throw new Error('The menu can have 1 to ' + 8 + ' names.');
    }
    const menuIds = {}, pageIds = {};
    let pages = 0;
    input.menus.forEach(function(m) {
      const menu = { id: String((m && m.id) || ''), name: line(m && m.name, 30), short: line(m && m.short, 12), links: !!(m && m.links === true), pages: [] };
      if (!address.test(menu.id) || menuIds['_' + menu.id]) throw new Error('The menu could not be read. Please reload the page and try again.');
      menuIds['_' + menu.id] = true;
      if (!menu.name) throw new Error('One of the menu names is empty. Please write a name or remove that menu.');
      (Array.isArray(m.pages) ? m.pages : []).forEach(function(p) {
        const page = { id: String((p && p.id) || ''), title: line(p && p.title, 120), html: cleanSiteHtml_(p && p.html) };
        if (!address.test(page.id) || pageIds['_' + page.id]) throw new Error('Two pages have the same address. Please reload the page and try again.');
        pageIds['_' + page.id] = true;
        if (!page.title) throw new Error('A page under "' + menu.name + '" has no title. Please write one.');
        menu.pages.push(page);
        pages++;
      });
      if (!menu.pages.length) throw new Error('"' + menu.name + '" has no page. Add a page to it, or remove that menu name.');
      if (menu.pages.length > 1) menu.links = false;
      out.menus.push(menu);
    });
    if (!pageIds._welcome) throw new Error('The home page is missing. Please reload the page and try again.');
    if (pages > 80) throw new Error('The website can have at most ' + 80 + ' pages.');
    if (JSON.stringify(out).length > 390000) throw new Error('The pages are too long to save together. Please shorten or remove some text.');
    return out;
  }

  const SITE_TAGS = {
    p: 1, h3: 1, h4: 1, ul: 1, ol: 1, li: 1, strong: 1, em: 1, u: 1, a: 1, blockquote: 1,
    table: 1, thead: 1, tbody: 1, tr: 1, th: 1, td: 1, br: 1, hr: 1, img: 1
  };
  const SITE_SAME_TAGS = { b: 'strong', i: 'em', div: 'p', h1: 'h3', h2: 'h3', h5: 'h4', h6: 'h4' };

  /**
   * Builds the text again from the allowed tags, writing every tag and attribute itself. Anything else
   * loses its tag (scripts and styles lose their content too), and what is left open is closed.
   */
  function cleanSiteHtml_(html) {
    const out = [], open = [];
    let skip = '';   // inside <script>, <style>...: nothing is kept until it ends
    const tokens = String(html == null ? '' : html).replace(/[\u0000-\u0008\u000B\u000C\u000E-\u001F]/g, '')
      .match(/<!--[\s\S]*?-->|<\/?[a-zA-Z][a-zA-Z0-9]*(?:"[^"]*"|'[^']*'|[^'">])*>|[^<]+|</g) || [];
    tokens.forEach(function(token) {
      const tag = token.match(/^<(\/?)([a-zA-Z][a-zA-Z0-9]*)([\s\S]*)>$/);
      if (!tag) {
        if (!skip && token.slice(0, 4) !== '<!--') out.push(siteText_(token));
        return;
      }
      const closing = !!tag[1];
      let name = tag[2].toLowerCase();
      if (skip) { if (closing && name === skip) skip = ''; return; }
      if (/^(script|style|title|textarea|noscript|template|iframe|object|svg|math|select|xmp|noembed|noframes)$/.test(name)) {
        if (!closing) skip = name;
        return;
      }
      if (Object.prototype.hasOwnProperty.call(SITE_SAME_TAGS, name)) name = SITE_SAME_TAGS[name];
      if (!Object.prototype.hasOwnProperty.call(SITE_TAGS, name)) return;
      if (closing) {
        const at = open.lastIndexOf(name);
        if (at === -1) return;
        while (open.length > at) out.push('</' + open.pop() + '>');
        return;
      }
      const attributes = siteAttributes_(name, tag[3]);
      if (attributes === null) return;
      out.push('<' + name + attributes + '>');
      if (!/^(br|hr|img)$/.test(name)) open.push(name);
    });
    while (open.length) out.push('</' + open.pop() + '>');
    return out.join('').trim();
  }

  /** The attributes to write for a tag, or null to leave the tag out (a photo or link we do not know). */
  function siteAttributes_(name, text) {
    const given = {};
    const each = /([a-zA-Z][\w-]*)\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"'>]+))/g;
    let m;
    while ((m = each.exec(text))) {
      const key = m[1].toLowerCase();
      if (!Object.prototype.hasOwnProperty.call(given, key)) given[key] = siteDecode_(m[2] || m[3] || m[4] || '');
    }
    const number = function(key, max) {
      const n = /^\d{1,4}$/.test(given[key] || '') ? Number(given[key]) : 0;
      return n > 0 && n <= max ? ' ' + key + '="' + n + '"' : '';
    };
    if (name === 'a') {
      const href = String(given.href || '').replace(/[\u0000-\u0020]/g, '');
      if (/^#(about(\/[a-z0-9-]+)?|home|more)$/.test(href) || /^(mailto:|tel:)[^<>"]+$/i.test(href)) return ' href="' + siteQuote_(href) + '"';
      if (/^https?:\/\/[^<>"]+$/i.test(href)) return ' href="' + siteQuote_(href) + '" target="_blank" rel="noopener noreferrer"';
      return null;
    }
    if (name === 'img') {
      let from = '';
      if (/^[a-f0-9]{32}$/.test(given['data-photo'] || '')) from = ' data-photo="' + given['data-photo'] + '"';
      else if (/^images\/[\w-]+\.(jpg|png|webp)$/.test(given.src || '')) from = ' src="' + given.src + '"';
      else return null;
      return (given['class'] === 'plain' ? ' class="plain"' : '') + from + number('width', 4000) + number('height', 4000) +
        ' alt="' + siteQuote_(given.alt || '') + '"';
    }
    if (name === 'td' || name === 'th') return number('colspan', 20) + number('rowspan', 100);
    return '';
  }

  function siteDecode_(text) {
    const names = { amp: '&', lt: '<', gt: '>', quot: '"', apos: "'", nbsp: ' ' };
    return String(text).replace(/&(?:#(\d{1,7})|#[xX]([0-9a-fA-F]{1,6})|(amp|lt|gt|quot|apos|nbsp));/g, function(all, dec, hex, name) {
      if (name) return names[name];
      const code = dec ? Number(dec) : parseInt(hex, 16);
      return code > 0 && code <= 0x10FFFF ? String.fromCodePoint(code) : '';
    });
  }

  function siteQuote_(text) {
    return String(text).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
  }

  function siteText_(text) {
    return String(text).replace(/&(?!(?:[a-zA-Z][a-zA-Z0-9]{1,30}|#\d{1,7}|#[xX][0-9a-fA-F]{1,6});)/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
  }

  /* ---------------- Owner tools of eDak ---------------- */

  const OWNER_TASKS = [
    { fn: 'backupNow', label: 'Make a backup now', note: 'A copy of all records (staff, schools, letters, registers). It is kept in Cloudflare, and your browser downloads it too. This also runs by itself every night at 2:00 AM.', confirm: '' },
    { fn: 'lastBackup', label: 'When was the last backup?', note: 'Shows the time and the size of the last copy.', confirm: '' },
    { fn: 'mailTest', label: 'Send me a test email', note: 'Sends one email to you from the office address, so that you can see that the emails work.', confirm: '' },
    { fn: 'mailStatus', label: 'Are the emails going out?', note: 'Shows how many were sent today, how many wait, and which could not be sent.', confirm: '' },
    { fn: 'missingFiles', label: 'Check for missing files', note: 'Looks whether the file of every document is in Cloudflare. It changes nothing.', confirm: '' }
  ];
  const ownerTools = function() {
    return { tasks: OWNER_TASKS, links: [
      { label: 'Supabase: database, sign-in and functions', url: 'https://supabase.com/dashboard/project/fwkukunbbymydgmdwebe' },
      { label: 'Cloudflare: files and backups', url: 'https://dash.cloudflare.com/?to=/:account/r2' },
      { label: 'GitHub: the pages of eDak', url: 'https://github.com/atulchamba/eDak' }
    ] };
  };
  const size = function(n) { return n > 1048576 ? (n / 1048576).toFixed(1) + ' MB' : Math.ceil((n || 0) / 1024) + ' KB'; };
  async function ownerTask(fn) {
    if (fn === 'backupNow') {
      const r = await invokeFn('backup', {});
      if (r.url) { const a = document.createElement('a'); a.href = r.url; a.download = ''; document.body.appendChild(a); a.click(); a.remove(); }
      return { ok: true, message: 'The backup is made and is being downloaded.', log: r.file + ', ' + size(r.bytes) + '\n' + Object.keys(r.rows || {}).map(function(t) { return t + ': ' + r.rows[t]; }).join('\n') };
    }
    if (fn === 'lastBackup') {
      const r = await rpcCall('backup_last');
      return { ok: !!r.at, message: r.at ? 'The last backup was made on ' + new Date(r.at).toLocaleString('en-IN', { dateStyle: 'medium', timeStyle: 'short' }) + ' (' + size(r.bytes) + ').' : 'No backup has been made yet. Press "Make a backup now".', log: r.file || '' };
    }
    if (fn === 'missingFiles') {
      const r = await invokeFn('backup', { task: 'check' });
      return { ok: !r.missing.length, message: r.missing.length ? r.missing.length + ' of ' + r.files + ' documents have no file in Cloudflare.' : 'All ' + r.files + ' documents have their file.', log: r.missing.join('\n') };
    }
    if (fn === 'mailTest' || fn === 'mailStatus') {
      let to = '';
      if (fn === 'mailTest') {
        to = (await rpcCall('mail_test')).to;
        await new Promise(function(r) { setTimeout(r, 8000); });   // it goes out right after the call
      }
      const r = await rpcCall('mail_status'), ok = !r.note && !(r.failed || []).length;
      return { ok: ok, message: r.note ? 'The emails are not going out: ' + r.note : to ? 'The test email was sent to ' + to + '. Look in your inbox, and in Spam.' : r.sent + ' emails were sent in the last 24 hours.',
        log: 'Last email: ' + (r.at ? new Date(r.at).toLocaleString('en-IN', { dateStyle: 'medium', timeStyle: 'short' }) : 'none yet') + '\nSent in the last 24 hours: ' + r.sent + ' (Gmail allows 500)\nWaiting: ' + r.waiting +
          ((r.failed || []).length ? '\nNot sent:\n' + r.failed.join('\n') : '') };
    }
    throw new Error('Unknown task.');
  }

  /* ---------------- Server call handler map ---------------- */

  /* ---------------- letters that are written here ---------------- */

  const NO_AI = 'The AI is not set up for eDak yet: the Administrator has to enter its key in Supabase once.';
  let letterSenders = [];   // whom this person's letters can be from, as the page has them
  let pdfMaker = null;
  let staffList = null;   // everyone in Staff, as they came with the page
  // The PDF is made on the page (letter-pdf.js), which is only loaded for it.
  function letterPdf() {
    if (!pdfMaker) {
      pdfMaker = new Promise(function(done, failed) {
        const s = document.createElement('script');
        s.src = 'letter-pdf.js?v=1';
        s.charset = 'utf-8';
        s.onload = function() { done(window.LetterPdf); };
        s.onerror = function() { pdfMaker = null; s.remove(); failed(new Error('The letter could not be made. Check your internet and try again.')); };
        document.head.appendChild(s);
      });
    }
    return pdfMaker;
  }
  /** An office with its own letterhead gets the picture, and its height for one unit of width. */
  async function withPicture(sender) {
    if (!sender || !sender.hasImage) return sender;
    const img = await downloadSpecialR2('letterhead', sender.office);
    if (!img.data) return sender;
    const size = await new Promise(function(done, failed) {
      const i = new Image();
      i.onload = function() { done(i); };
      i.onerror = function() { failed(new Error('The letterhead of your office could not be read. Upload it again.')); };
      i.src = 'data:image/png;base64,' + img.data;
    });
    return Object.assign({}, sender, { logo: img.data, ratio: size.naturalHeight / size.naturalWidth });
  }
  /** Without the AI, the person's own words become the draft, to be corrected on the page. */
  function ownWords(p) {
    const hindi = String(p.language) === 'Hindi';
    return { to: p.to, subject: '', body: (hindi ? 'महोदय/महोदया,' : 'Sir/Madam,') + '\n\n' + String(p.points || '').trim().replace(/\s*\n\s*/g, '\n\n'), form: null, formError: '',
      signature: '', copyTo: p.copyTo || '', referenceNumber: '', kind: p.kind || (p.itemId ? 'Reply to the sender' : 'Letter to an office'), model: '', notice: NO_AI + ' Your own words are put in the letter: correct them and write the subject.' };
  }
  /** eDak cannot make a Google Form: the line for its link is there, to be filled in. */
  function withFormLine(body, wanted, hindi, noLink) {
    if (!wanted) return { body: body.replace(/[ \t]*\[FORM\][ \t]*/gi, ''), error: '' };
    const line = '\n\n' + (hindi ? 'गूगल फॉर्म: ' : 'Google Form: ') + noLink + '\n\n';
    let put = false;
    body = body.replace(/https:\/\/(?:forms\.gle|docs\.google\.com\/forms)\/\S*/g, '[FORM]').replace(/[ \t]*\[FORM\][ \t]*[.,;।]?/gi, function() { if (put) return ''; put = true; return line; });
    if (!put) body += line;
    return { body: body.replace(/[ \t]*\n[ \t]*\n\s*/g, '\n\n').trim(), error: 'eDak cannot make Google Forms. Make the form yourself and put its link in the letter, in the place of ' + noLink + '.' };
  }

  /** What "Share on WhatsApp" needs in the message after an upload; never for a Private document. */
  async function withShare(answer, p, office) {
    const res = await answer;
    if (!res || !res.id || res.share !== undefined) return res;
    const me = currentProfile || {};
    // doc_save keeps what an Uploader sends as a Private draft, whatever was ticked.
    const own = !office && !me.is_admin && ['Publisher', 'Administrator'].indexOf(me.role) === -1;
    if (own || p.visibility !== 'All users') return Object.assign({}, res, { share: null });
    const at = function(t) { return t ? new Date(t).getTime() : 0; }, now = Date.now();
    const open = p.status === 'Published' && !(at(p.visibleFrom) > now) && !(p.visibleUntil && at(p.visibleUntil) < now);
    return Object.assign({}, res, { share: { title: p.title, fileId: String(res.id), open: open } });
  }

  /**
   * "Email this document to ..." was ticked: a Publisher or an Administrator sends it to the coordinator for action, as on
   * the website. The document is saved already, so a problem here is only told.
   */
  async function sendOn(answer, p, docId) {
    const res = await answer, me = currentProfile || {};
    if (!res) return res;
    const id = String(docId || res.id || '');
    let note = '';
    if (docId && p.emailDiaryClerk === true) {   // an upload asks for the number by itself
      try { note += (await rpcCall('diary_ask', { p_doc_id: id })).message; } catch (e) { note += ' The Diary Clerk was not asked for a number (' + e.message + ').'; }
    }
    if (p.emailCoordinator !== true) return note ? Object.assign({}, res, { message: String(res.message || '') + note }) : res;
    if (!(me.is_admin || ['Publisher', 'Administrator'].indexOf(me.role) !== -1)) {
      try { note += (await rpcCall('mail_document', { p_doc_id: id })).message; } catch (e) { note += ' It was not emailed to the coordinator (' + e.message + ').'; }
      return Object.assign({}, res, { message: String(res.message || '') + note });
    }
    try {
      const done = await rpcCall('letter_assign', { p_payload: { documentId: id, coordinator: p.coordinator || '', dueDate: p.dueDate || '', priority: p.priority || '' } });
      note += ' Sent for action: ' + done.message;
    } catch (e) {
      note += ' It was not sent for action (' + e.message + '). Press Assign on the document instead.';
    }
    return Object.assign({}, res, { message: String(res.message || '') + note });
  }

  const TELLS = ['assignLetter', 'reassignLetter', 'reportReceiptProblem', 'submitLetterAction', 'reviewLetterAction', 'createNewLetter', 'recordReply', 'recordOwnLetter', 'recordNewLetter', 'uploadSignedLetter',
    'uploadFinalLetter', 'addEnclosure', 'saveDocument', 'saveOfficeDocument', 'updateDocumentMetadata'];

  const HANDLERS = {
    getAdminData: function() { return rpcCall('admin_get_data'); },
    // The page without the people, and the people for the two tabs that show them.
    async getAdminPage() {
      const all = await rpcCall('admin_get_data');
      staffList = { stamp: all.stamp, signIns: all.signIns || [], at: Date.now() };
      return Object.assign({}, all, { signIns: [], staff: [], members: [], newSheets: true, ownerTools: currentProfile && currentProfile.is_admin && !cfg.TEST ? ownerTools() : null });
    },
    async getAdminPeople() {
      if (!staffList || Date.now() - staffList.at > 10000) await HANDLERS.getAdminPage();
      return { stamp: staffList.stamp, signIns: staffList.signIns };
    },
    /** Several lists asked for in one moment, all at once. */
    async readLists(names) {
      return { answers: await Promise.all((names || []).map(function(n) {
        if (['getAdminPage', 'getMembersPageData', 'getMyLetters'].indexOf(n) === -1) return { error: 'Unknown list.' };
        return HANDLERS[n]().then(function(x) { return { result: x }; }, function(e) { return { error: String((e && e.message) || e) }; });
      })) };
    },
    async getMembersPageData() {
      const all = await rpcCall('get_members_page_data');
      // An Administrator may delete a letter that has action: only then is a letter with a "stop" removable here.
      Object.values((all.manage || {}).can || {}).forEach(c => { if (c.remove && c.stop) c.all = true; });
      if (all.role || (all.groups || [])[0] !== 'DEOs') return all;
      return Object.assign(all, { setup: true, canEditDirectory: false });   // the DEO of a block has the new pages instead
    },

    runOwnerTask: function(fn) { return ownerTask(fn); },

    // Edit website
    getSiteForEdit: function() { return rpcCall('site_get'); },
    getSiteVersion: function(n) { return rpcCall('site_get', { p_n: Number(n) }); },
    saveSite: function(p) { return rpcCall('site_save', { p_base: Number(p && p.base) || 0, p_site: cleanSite_(p && p.site) }); },
    saveSitePhoto: function(data) { return rpcCall('site_photo_save', { p_data: String(data || '') }); },
    async getSitePhoto(id) {
      const { data, error } = await sb.from('site_photos').select('data_base64').eq('id', String(id || '')).maybeSingle();
      if (error || !data) throw new Error('Unknown photo.');
      return { data: data.data_base64 };
    },

    // Schools, Staff, Blocks and offices, Interventions
    getSetupData: function() { return rpcCall('setup_get_data'); },
    saveStaffRecord: function(x) { return rpcCall('setup_save_staff', { p: x || {} }); },
    transferStaff: function(x) { return rpcCall('setup_transfer', { p: x || {} }); },
    setSecondCharge: function(id, on) { return rpcCall('setup_charge', { p_id: String(id || ''), p_on: !!on }); },
    removeStaffRecord: function(id) { return rpcCall('setup_remove_staff', { p_id: String(id || '') }); },
    saveSchoolRecord: function(x) { return rpcCall('setup_save_school', { p: x || {} }); },
    removeSchoolRecord: function(udise) { return rpcCall('setup_remove_school', { p_udise: String(udise || '') }); },
    saveBlockRecord: function(block, udise, bpo) { return rpcCall('setup_save_block', { p_block: block || '', p_udise: udise || '', p_bpo: !!bpo }); },
    uploadSetupSheet: function(kind, rows, save) { return setupSheet(kind, rows, save); },
    async getMyLetters() {
      const all = await rpcCall('get_my_letters_summary');
      letterSenders = (all.aiSenders || []).concat(all.aiMe || []);
      return all;
    },
    changeStamp: function() { return rpcCall('get_change_stamp'); },

    addPerson: function(email, group, name, block, meta) {
      return rpcCall('admin_add_person', { p_email: email || '', p_group: group || '', p_name: name || '', p_block: block || '', p_meta: meta || {} });
    },
    setStaffName: function(email, name, meta, block) {
      return rpcCall('admin_update_person', { p_email: email || '', p_name: name || '', p_meta: meta || {}, p_block: block === undefined ? null : block });
    },
    changePersonEmail: function(fromEmail, toEmail) {
      return rpcCall('admin_change_person_email', { p_from: fromEmail || '', p_to: toEmail || '' });
    },
    setMemberGroup: function(email, group) {
      return rpcCall('admin_set_member_group', { p_email: email || '', p_group: group || '' });
    },
    setMemberBlock: function(email, block) {
      return rpcCall('admin_set_member_block', { p_email: email || '', p_block: block || '' });
    },
    setOfficeHead: function(email, on) {
      return rpcCall('admin_set_office_head', { p_email: email || '', p_on: !!on });
    },
    setBlockCharge: function(email, on) {
      return rpcCall('admin_set_block_charge', { p_email: email || '', p_on: !!on });
    },
    removePerson: function(email) {
      return rpcCall('admin_remove_person', { p_email: email || '', p_mode: 'all' });
    },
    removeAuthorisedStaff: function(email) {
      return rpcCall('admin_remove_person', { p_email: email || '', p_mode: 'role' });
    },
    removeMember: function(email) {
      return rpcCall('admin_remove_person', { p_email: email || '', p_mode: 'group' });
    },
    checkAccess: function(email) {
      return rpcCall('admin_check_access', { p_email: email || '' });
    },

    addCategory: function(name) {
      return rpcCall('admin_add_category', { p_name: name || '' });
    },
    renameCategory: function(oldName, newName) {
      return rpcCall('admin_rename_category', { p_old: oldName || '', p_new: newName || '' });
    },
    approveCategoryRequest: function(id, name) {
      return rpcCall('admin_approve_category_request', { p_id: String(id || ''), p_name: name || '' });
    },
    declineCategoryRequest: function(id) {
      return rpcCall('admin_decline_category_request', { p_id: String(id || '') });
    },
    saveIntervention: function(name, coord, desig, phone, email, mode) {
      return rpcCall('admin_save_intervention', {
        p_name: name || '', p_coord: coord || '', p_desig: desig || '',
        p_phone: phone || '', p_email: email || '', p_mode: mode || 'edit'
      });
    },
    renameIntervention: function(oldName, newName) {
      return rpcCall('admin_rename_intervention', { p_old: oldName || '', p_new: newName || '' });
    },
    removeIntervention: function(name) {
      return rpcCall('admin_remove_intervention', { p_name: name || '' });
    },
    removeStaffOnlyCoordinator: function() {
      return Promise.reject(new Error('All coordinators are managed inside the Staff tab in this Supabase portal.'));
    },

    uploadPeopleSheet: function(kind, rows, save) {
      return handlePeopleSheet(kind, rows, !!save);
    },
    uploadSchoolsTab: function() {
      return Promise.reject(new Error('Google Sheet tab import is retired after migrating to Supabase. Use "Upload filled sheet…" (.xlsx or .csv) instead.'));
    },

    getDirectoryData: function() { return rpcCall('get_directory_data'); },
    saveDirectoryEntry: function(entry) { return rpcCall('save_directory_entry', { p_entry: entry || {} }); },
    deleteDirectoryEntry: function(id) { return rpcCall('delete_directory_entry', { p_id: String(id || '') }); },
    importDirectoryEntries: function(rows) { return rpcCall('import_directory_entries', { p_rows: Array.isArray(rows) ? rows : [] }); },

    getSchoolGroups: function() { return rpcCall('get_school_groups_data'); },
    saveSchoolGroup: function(payload) {
      const p = payload || {};
      return rpcCall('save_school_group', {
        p_id: p.id ? String(p.id) : null,
        p_name: String(p.name || ''),
        p_schools: Array.isArray(p.schools) ? p.schools : []
      });
    },
    deleteSchoolGroup: function(id) { return rpcCall('delete_school_group', { p_id: String(id || '') }); },

    async addSchoolStaff(entries) {
      if (!Array.isArray(entries) || !entries.length) throw new Error('There is nobody to add.');
      if (entries.length > 5) throw new Error('At most 5 people in one call.');
      const added = [];
      const errors = [];
      for (let i = 0; i < entries.length; i++) {
        const entry = entries[i] || {};
        try {
          const { error } = await sb.rpc('add_school_staff', {
            p_email: entry.email || '',
            p_name: entry.name || '',
            p_designation: entry.designation || '',
            p_mobile: entry.mobile || '',
            p_interventions: Array.isArray(entry.interventions) ? entry.interventions : []
          });
          if (error) throw new Error(error.message);
          added.push(String(entry.name || entry.email || 'Staff'));
        } catch (e) {
          if (entries.length === 1 && !entry.sheetRow) throw e;
          errors.push({ row: Number(entry.sheetRow) || i + 2, message: e.message || String(e) });
        }
      }
      return {
        added: added.length,
        errors: errors,
        message: added.length
          ? added.join(', ') + (added.length === 1 ? ' was' : ' were') + ' added. You can choose them in Assign.'
          : 'Nobody was added.'
      };
    },
    setSchoolInterventions: function(email, interventions) {
      return rpcCall('set_school_interventions', {
        p_email: email || '',
        p_interventions: Array.isArray(interventions) ? interventions : []
      });
    },
    removeSchoolStaff: function(email) {
      return rpcCall('remove_school_staff', { p_email: email || '' });
    },

    // Letters, Assignments, Diary & Despatch Registers (Step 10)
    assignLetter: function(payload) {
      return rpcCall('letter_assign', { p_payload: payload || {} });
    },
    reassignLetter: function(payload) {
      return rpcCall('letter_reassign', { p_payload: payload || {} });
    },
    reportReceiptProblem: function(itemId, problem, note) {
      return rpcCall('letter_report_problem', {
        p_item_id: String(itemId || ''),
        p_problem: String(problem || ''),
        p_note: String(note || '')
      });
    },
    setDiaryNumber: function(docId, diaryNo, office) {
      return rpcCall('letter_set_diary_number', {
        p_doc_id: docOfKey(docId),
        p_diary_no: String(diaryNo || ''),
        p_office: String(office || 'DIET')
      });
    },
    enterInOfficeDiary: function(payload) {
      return rpcCall('letter_enter_office_diary', { p_payload: payload || {} });
    },
    async submitLetterAction(payload) {
      const p = Object.assign({}, payload || {});
      const filesOut = [];
      for (let i = 0; i < (p.files || []).length; i++) {
        const f = p.files[i];
        if (!f || !f.data) continue;
        const up = await uploadFileToR2(f.fileName, f.mimeType, f.data);
        filesOut.push({
          fileName: f.fileName, mimeType: up.mimeType, r2Key: up.r2Key, sizeBytes: up.sizeBytes,
          kind: f.kind || '', addressedTo: f.addressedTo || '', referenceNumber: f.referenceNumber || ''
        });
      }
      const attsOut = [];
      for (let i = 0; i < (p.attachments || []).length; i++) {
        const a = p.attachments[i];
        if (!a || !a.data) continue;
        const up = await uploadFileToR2(a.fileName, a.mimeType, a.data);
        attsOut.push({
          fileName: a.fileName, mimeType: up.mimeType, r2Key: up.r2Key, sizeBytes: up.sizeBytes,
          title: a.title || ''
        });
      }
      p.files = filesOut;
      p.attachments = attsOut;
      return rpcCall('letter_submit_action', { p_payload: p });
    },
    reviewLetterAction: function(itemId, decision, comment, orders) {
      return rpcCall('letter_review_action', {
        p_item_id: String(itemId || ''),
        p_decision: String(decision || 'close'),
        p_comment: String(comment || ''),
        p_orders: String(orders || '')
      });
    },
    async recordLetterIssue(payload) {
      const p = Object.assign({}, payload || {});
      if (p.file && p.file.data) {
        const up = await uploadFileToR2(p.file.fileName, p.file.mimeType, p.file.data);
        p.signedR2Key = up.r2Key;
        p.signedFileName = p.file.fileName;
        p.signedMimeType = up.mimeType;
        p.signedSizeBytes = up.sizeBytes;
      }
      delete p.file;
      if (p.stampedCopy && p.stampedCopy.data) {
        const upSoft = await uploadFileToR2('soft-copy.pdf', 'application/pdf', p.stampedCopy.data);
        p.softCopyR2Key = upSoft.r2Key;
      }
      delete p.stampedCopy;
      return rpcCall('letter_record_issue', { p_payload: p });
    },
    async uploadFinalLetter(payload) {
      const p = Object.assign({}, payload || {});
      if (!p.file || !p.file.data) throw new Error('Choose the signed final letter.');
      const up = await uploadFileToR2(p.file.fileName, p.file.mimeType, p.file.data);
      return rpcCall('letter_upload_final', {
        p_payload: {
          documentId: p.documentId,
          r2Key: up.r2Key,
          fileName: p.file.fileName,
          mimeType: up.mimeType,
          sizeBytes: up.sizeBytes
        }
      });
    },
    async uploadSignedLetter(payload) {
      const p = Object.assign({}, payload || {});
      if (!p.file || !p.file.data) throw new Error('Choose the signed letter file.');
      const up = await uploadFileToR2(p.file.fileName, p.file.mimeType, p.file.data);
      return rpcCall('letter_upload_signed', {
        p_payload: {
          documentId: p.documentId,
          despatchNo: p.despatchNo || '',
          issuedOn: p.issuedOn || '',
          office: p.office || '',
          r2Key: up.r2Key,
          fileName: p.file.fileName,
          mimeType: up.mimeType,
          sizeBytes: up.sizeBytes
        }
      });
    },
    async recordOwnLetter(payload) {
      const p = Object.assign({}, payload || {});
      if (p.file && p.file.data) {
        const up = await uploadFileToR2(p.file.fileName, p.file.mimeType, p.file.data);
        p.r2Key = up.r2Key;
        p.fileName = p.file.fileName;
        p.mimeType = up.mimeType;
        p.sizeBytes = up.sizeBytes;
      }
      delete p.file;
      return rpcCall('letter_record_own', { p_payload: p });
    },
    async createNewLetter(payload) {
      const p = Object.assign({}, payload || {});
      if (!p.file || !p.file.data) throw new Error('Choose the letter file.');
      const up = await uploadFileToR2(p.file.fileName, p.file.mimeType, p.file.data);
      p.r2Key = up.r2Key;
      p.fileName = p.file.fileName;
      p.mimeType = up.mimeType;
      p.sizeBytes = up.sizeBytes;
      delete p.file;
      return rpcCall('letter_create_new', { p_payload: p });
    },
    saveLetterForLater: function(payload) {
      return rpcCall('letter_save_later', { p_payload: payload || {} });
    },
    async addSavedFile(payload) {
      const p = Object.assign({}, payload || {});
      if (!p.data) throw new Error('Missing attachment data.');
      const up = await uploadFileToR2(p.fileName, p.mimeType, p.data);
      delete p.data;
      p.r2Key = up.r2Key;
      p.mimeType = up.mimeType;
      return rpcCall('letter_add_saved_file', { p_payload: p });
    },
    getSavedLetter: function(key) {
      return rpcCall('letter_get_saved', { p_key: String(key || '') });
    },
    deleteSavedLetter: function(key) {
      return rpcCall('letter_delete_saved', { p_key: String(key || '') });
    },
    getUnsignedLetter: function(docId) {
      return rpcCall('letter_get_unsigned', { p_doc_id: String(docId || '') });
    },
    getSavedFile: function(key, id) {
      return downloadSpecialR2('saved_file', key, id);
    },
    getOwnLetterFile: function(docId) {
      return downloadSpecialR2('own_letter', docId);
    },
    // An uploaded letter is its own file; one that was written here is made again from its words, marked on every page.
    async getUnsignedCopy(docId) {
      const kept = await rpcCall('letter_unsigned_source', { p_doc_id: String(docId || '') });
      if (!kept) return downloadSpecialR2('unsigned_copy', docId);
      const pdf = await letterPdf();
      return pdf.copyOf(kept.source, await withPicture(kept.sender), 'UNSIGNED COPY - NOT ISSUED');
    },
    async makeLetterPdf(payload) {
      const p = payload || {};
      const sender = letterSenders.find(function(x) { return x.name === String(p.sender || ''); });
      if (!sender) throw new Error('This letterhead is not of your office. Reload the page and choose who the letter is from.');
      const pdf = await letterPdf();
      return pdf.make(p, await withPicture(sender.office ? sender : null));
    },
    recordNewLetter: function(payload) { return rpcCall('letter_record_new', { p_payload: payload || {} }); },
    recordReply: function(payload) { return rpcCall('letter_record_reply', { p_payload: payload || {} }); },
    async draftLetterWithAi(payload) {
      const p = payload || {};
      const pdf = await letterPdf();
      const got = await invokeFn('ai-letter', Object.assign({ task: 'letter' }, p));
      if (got.noKey) return ownWords(p);
      const cut = function(v, max) { return String(v == null ? '' : Array.isArray(v) ? v.join('\n') : v).slice(0, max); };
      const words = pdf.paragraphs(cut(got.out.body, 11700)).slice(0, 11800);
      const body = got.table ? pdf.withTables(words, got.out).slice(0, 11800) : words.replace(/^[ \t]*(?:\|.*|\[TABLE\s*\d*\][ \t]*)$/gim, '');
      const form = withFormLine(body, got.form, String(p.language) === 'Hindi', pdf.NO_LINK);
      return { to: cut(got.out.to, 4000) || p.to, subject: cut(got.out.subject, 500), body: form.body, form: null, formError: form.error,
        signature: '', copyTo: p.copyTo || '', referenceNumber: '', kind: got.kind, model: got.model };
    },
    async suggestDocumentMetadata(payload) {
      const got = await invokeFn('ai-letter', Object.assign({ task: 'details' }, payload || {}));
      if (got.noKey) throw new Error(NO_AI);
      return got;
    },
    letterDraftForStamp: function(docId) {
      return downloadSpecialR2('despatch_draft', docId);
    },
    lookupDocumentsBySerial: function(text) {
      return rpcCall('letter_lookup_serials', { p_text: String(text || '') });
    },
    getForwardTo: function(docId) { return rpcCall('letter_forward_to', { p_doc_id: String(docId || '').split('@')[0] }); },
    forwardLetter: function(payload) {
      const p = payload || {};
      return rpcCall('letter_forward', { p_doc_id: String(p.documentId || ''), p_to: Array.isArray(p.to) ? p.to : [] });
    },
    async getOfficeLetterhead(office) {
      const meta = await rpcCall('office_letterhead_get', { p_office: String(office || '') });
      if (!meta || !meta.hasImage) return { data: '', heading: (meta && meta.heading) || [] };
      const img = await downloadSpecialR2('letterhead', office);
      return { data: img.data || '', heading: meta.heading || [] };
    },
    async saveOfficeLetterhead(payload) {
      const p = payload || {};
      if (!p.data) throw new Error('Choose a letterhead image.');
      const up = await uploadFileToR2('letterhead.png', 'image/png', p.data);
      const meta = await rpcCall('office_letterhead_save', { p_office: String(p.office || ''), p_r2_key: up.r2Key, p_ratio: null });
      return { data: p.data, heading: (meta && meta.heading) || [] };
    },
    async removeOfficeLetterhead(office) {
      const meta = await rpcCall('office_letterhead_remove', { p_office: String(office || '') });
      return { data: '', heading: (meta && meta.heading) || [] };
    },
    // Documents & R2 storage (Step 9)
    async saveDocument(payload) {
      const p = Object.assign({}, payload || {});
      if (!p.data) throw new Error('Choose a file to upload.');
      const up = await uploadFileToR2(p.fileName, p.mimeType, p.data);
      delete p.data;
      p.r2Key = up.r2Key;
      p.sizeBytes = up.sizeBytes;
      p.mimeType = up.mimeType;
      return withShare(sendOn(rpcCall('doc_save', { p_payload: p, p_is_office: false }), p), p);
    },
    async saveOfficeDocument(payload) {
      const p = Object.assign({}, payload || {});
      if (!p.data) throw new Error('Choose a file to upload.');
      const up = await uploadFileToR2(p.fileName, p.mimeType, p.data);
      delete p.data;
      p.r2Key = up.r2Key;
      p.sizeBytes = up.sizeBytes;
      p.mimeType = up.mimeType;
      return withShare(rpcCall('doc_save', { p_payload: p, p_is_office: true }), p, true);
    },
    async addEnclosure(payload) {
      const p = Object.assign({}, payload || {});
      if (!p.data) throw new Error('Choose an enclosure file.');
      const up = await uploadFileToR2(p.fileName, p.mimeType, p.data);
      delete p.data;
      p.r2Key = up.r2Key;
      p.sizeBytes = up.sizeBytes;
      p.mimeType = up.mimeType;
      return rpcCall('doc_add_enclosure', { p_payload: p });
    },
    async updateDocumentMetadata(docId, fields) {
      const f = Object.assign({}, fields || {});
      if (f.file && f.file.data) {
        const up = await uploadFileToR2(f.file.fileName, f.file.mimeType, f.file.data);
        f.r2Key = up.r2Key;
        f.sizeBytes = up.sizeBytes;
        f.mimeType = up.mimeType;
        f.uploadedFileName = f.file.fileName;
      }
      delete f.file;
      return sendOn(rpcCall('doc_update_metadata', { p_doc_id: String(docId || ''), p_fields: f }), f, docId);
    },
    updateDocumentStatus: function(docId, visibility, status, privacy) {
      return rpcCall('doc_update_status', {
        p_doc_id: String(docId || ''),
        p_visibility: String(visibility || 'Private'),
        p_status: String(status || 'Draft'),
        p_privacy: privacy || null
      });
    },
    setOfficeDocument: function(docId, visibility, status, privacy) {
      return rpcCall('doc_update_status', {
        p_doc_id: String(docId || ''),
        p_visibility: String(visibility || 'Private'),
        p_status: String(status || 'Draft'),
        p_privacy: privacy || null
      });
    },
    deleteDocument: function(docId) {
      return rpcCall('doc_delete', { p_doc_id: String(docId || '') });
    },
    toggleLike: function(docId) {
      return rpcCall('doc_toggle_like', { p_doc_id: String(docId || '') });
    },
    async openDocument(fileId, original) {
      const fid = String(fileId || '');
      if (fid.indexOf('drsoft_') === 0) return downloadSpecialR2('despatch_soft', fid.slice(7));
      if (fid.indexOf('drsigned_') === 0) return downloadSpecialR2('despatch_signed', fid.slice(9));
      const data = await invokeFn('get-view-url', {
        fileId: String(fileId || ''),
        original: !!original
      });
      if (data.legacyDriveFileId && !data.viewUrl) {
        return {
          name: data.name || 'document',
          title: data.title || '',
          mimeType: data.mimeType || 'application/octet-stream',
          reason: 'type',
          canSave: false
        };
      }
      if (!data.viewUrl) throw new Error('You cannot open this document.');
      const res = await fetch(data.viewUrl);
      if (!res.ok) throw new Error('Could not download the file from R2 (HTTP ' + res.status + ').');
      const buf = await res.arrayBuffer();
      const mime = data.mimeType || res.headers.get('Content-Type') || 'application/octet-stream';
      const out = {
        name: data.name || 'document',
        title: data.title || '',
        mimeType: mime,
        data: arrayBufferToBase64(buf),
        canSave: data.canSave !== false,
        converted: false
      };
      if (!original && !isInlineViewable(mime)) {
        out.reason = 'type';
      }
      return out;
    }
  };

  async function dispatch(fn, args) {
    waiting++;
    try {
      await ready;
      const handler = HANDLERS[fn];
      if (!handler) {
        window.EDAK_MISSING_HANDLERS.add(fn);
        console.warn('[eDak migration] Unmapped server call:', fn, args);
        throw new Error('This action (' + fn + ') is scheduled for the next migration step (AI / PDF letters / Website Editor).');
      }
      const answer = await handler.apply(null, args);
      // What the change told others by email is offered on WhatsApp too (the page shows "Send on WhatsApp").
      if (TELLS.indexOf(fn) !== -1 && answer && typeof answer === 'object') {
        try { const list = await rpcCall('mail_offers'); if (list && list.length) answer.whatsapp = list; } catch (e) { /* only a help */ }
      }
      return answer;
    } finally {
      waiting--;
    }
  }

  window.STAFF_WEB = {
    sb: function() { return sb; },
    profile: function() { return currentProfile; },
    api: function(req) {
      return dispatch(req && req.fn, (req && req.args) || []).then(function(result) {
        return { ok: true, result: result };
      });
    },
    oldLists: function() { return false; },   // eDak keeps no lists of last time
    session: function() { return currentSession ? currentSession.access_token : ''; },
    open: function(fields, target) {
      fields = fields || {};
      if (String(fields.signout || '') === '1') {
        const done = function() { forget(); location.replace('./'); };
        sb.auth.signOut().then(done, done);
        return;
      }
      const url = PAGES[String(fields.page || 'admin')] || PAGES.admin;
      if (target === '_blank') window.open(url, '_blank', 'noopener');
      else location.href = url;
    }
  };

  function runner(ok, fail, user) {
    return new Proxy({}, {
      get: function(_target, name) {
        if (name === 'withSuccessHandler') return function(f) { return runner(f, fail, user); };
        if (name === 'withFailureHandler') return function(f) { return runner(ok, f, user); };
        if (name === 'withUserObject') return function(u) { return runner(ok, fail, u); };
        if (typeof name !== 'string') return undefined;
        return function() {
          const args = Array.prototype.slice.call(arguments);
          const fn = name === 'staffCall' ? args[1] : name;
          const fnArgs = name === 'staffCall' ? (args[2] || []) : args;
          dispatch(fn, fnArgs).then(function(result) {
            if (ok) ok(result, user);
          }, function(err) {
            const msg = err && err.message ? err.message : '';
            if (/not signed in|jwt expired/i.test(msg)) { toSignIn(); return; }
            if (/not registered|redirecting to staff area/i.test(msg)) return;
            if (fail) fail(err, user);
            else console.error(err);
          });
        };
      }
    });
  }

  (function newestPage() {
    const mine = (document.querySelector('meta[name="page-version"]') || {}).content;
    if (!mine) return;
    const SEEN = 'edakStaffNewest';
    const seen = function() { try { return JSON.parse(sessionStorage.getItem(SEEN) || '[]'); } catch (e) { return []; } };
    const note = function(v) { sessionStorage.setItem(SEEN, JSON.stringify(seen().filter(function(x) { return x !== v; }).concat(v).slice(-20))); };
    try { note(mine); } catch (e) { return; }
    const typed = new Set();
    document.addEventListener('input', function(ev) { typed.add(ev.target); }, true);
    const shown = function(el) { return el.isConnected && el.getClientRects().length > 0; };
    const busy = function() {
      return waiting > 0 || !!document.querySelector('dialog[open]') ||
        Array.from(document.querySelectorAll('[contenteditable="true"]')).some(shown) ||
        Array.from(typed).some(function(el) { return shown(el) && (el.type === 'checkbox' || el.type === 'radio' || !!el.value); });
    };
    let newer = '', asked = 0;
    const load = function() {
      if (!newer || document.hidden || busy()) return;
      note(newer);
      location.reload();
    };
    const look = function() {
      if (document.hidden || newer || Date.now() - asked < 60000) { load(); return; }
      asked = Date.now();
      fetch(PAGES[window.STAFF_PAGE] || PAGES.members, { cache: 'no-cache' })
        .then(function(res) { return res.ok ? res.text() : ''; })
        .then(function(html) {
          const now = (html.slice(0, 5000).match(/<meta name="page-version" content="(\w+)">/) || [])[1];
          if (now && seen().indexOf(now) === -1) { newer = now; load(); }
        }).catch(function() { /* offline: asked again later */ });
    };
    setTimeout(look, 3000);
    document.addEventListener('visibilitychange', function() { if (!document.hidden) setTimeout(look, 300); });
    setInterval(function() { if (newer || Date.now() - asked > 10 * 60000) look(); }, 15000);
  })();

  window.google = window.google || {};
  window.google.script = {
    run: runner(null, null, undefined),
    history: { replace: function() {}, push: function() {}, setChangeHandler: function() {} },
    host: { close: function() {}, setHeight: function() {}, setWidth: function() {} }
  };
})();
