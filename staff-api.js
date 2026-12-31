'use strict';
/*
 * Supabase + Cloudflare R2 drop-in replacement for the legacy Apps Script staff-api.js.
 * Admin.html and Members.html continue calling google.script.run.staffCall(session, fn, args)
 * unchanged; calls route directly to Supabase Auth, Postgres RPCs, and R2 Edge Functions.
 */
(function() {
  const STORE = 'dietStaff';
  const HINT = 'dietStaffHint';
  const PAGES = { admin: 'admin.html', members: 'staff-area.html' };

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

  // Gate page boot on a valid Supabase session & staff authorization profile.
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

  function arrayBufferToBase64(buf) {
    const bytes = new Uint8Array(buf);
    let bin = '';
    const chunk = 0x8000;
    for (let i = 0; i < bytes.length; i += chunk) {
      bin += String.fromCharCode.apply(null, bytes.subarray(i, i + chunk));
    }
    return btoa(bin);
  }

  function docOfKey(key) {
    return String(key || '').split('@')[0];
  }

  function typedNumber(v) {
    return String(v == null ? '' : v).trim().slice(0, 60)
      .replace(/^(no\.?|dy\.?\s*no\.?|diary\s*no\.?)\s*/i, '').trim();
  }

  // Verified server function handlers (expanded step by step in Steps 8 & 9).
  const HANDLERS = {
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

    async setSchoolInterventions(email, interventions) {
      const { data, error } = await sb.rpc('set_school_interventions', {
        p_email: email || '',
        p_interventions: Array.isArray(interventions) ? interventions : []
      });
      if (error) throw new Error(error.message);
      return data;
    },

    async removeSchoolStaff(email) {
      const { data, error } = await sb.rpc('remove_school_staff', { p_email: email || '' });
      if (error) throw new Error(error.message);
      return data;
    },

    async setDiaryNumber(docId, diaryNo, office) {
      const id = docOfKey(docId);
      const no = typedNumber(diaryNo);
      if (!no) throw new Error('Type the diary number from the office diary.');
      const targetOffice = /^(SCHOOL|BPO|BEEO):/.test(String(office || '')) ? String(office) : 'DIET';
      const { data, error } = await sb.from('diary_register')
        .update({ diary_no: no })
        .eq('document_id', id)
        .eq('office', targetOffice)
        .select('id');
      if (error) throw new Error(error.message);
      if (!data || !data.length) {
        throw new Error('This letter is not in the diary yet, or you do not keep this office register.');
      }
      return { message: 'Diary No. ' + no + ' saved.' };
    },

    async declineCategoryRequest(requestId) {
      const { data, error } = await sb.from('category_requests')
        .update({ status: 'Declined', handled_by: currentProfile.email, handled_at: new Date().toISOString() })
        .eq('id', String(requestId || ''))
        .eq('status', 'Pending')
        .select('category_asked_for')
        .single();
      if (error) throw new Error(error.message);
      return { message: 'Request for "' + data.category_asked_for + '" declined. The document stays under Miscellaneous.' };
    },

    async openDocument(fileId, original) {
      const { data, error } = await sb.functions.invoke('get-view-url', {
        body: { fileId: String(fileId || ''), original: !!original }
      });
      if (error || !data || !data.viewUrl) {
        throw new Error((error && error.message) || (data && data.error) || 'You cannot open this document.');
      }
      // Fetches R2 signed URL bytes as base64 for ViewerUi.html compatibility (requires R2 GET CORS).
      const res = await fetch(data.viewUrl);
      if (!res.ok) throw new Error('Could not download the file (' + res.status + ').');
      const buf = await res.arrayBuffer();
      return {
        name: data.name || 'document',
        title: data.title || '',
        mimeType: data.mimeType || res.headers.get('Content-Type') || 'application/octet-stream',
        data: arrayBufferToBase64(buf),
        canSave: data.canSave !== false
      };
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
        throw new Error('This action (' + fn + ') has not been migrated to Supabase yet.');
      }
      return await handler.apply(null, args);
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

  // Preserved newestPage() auto-reload from original staff-api.js.
  (function newestPage() {
    const mine = (document.querySelector('meta[name="page-version"]') || {}).content;
    if (!mine) return;
    const SEEN = 'dietStaffNewest';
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
