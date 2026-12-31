'use strict';
// Is someone signed in to the users' area on this device? Sets data-staff on <html>, which hides the
// visitor text menu at the top (styles.css) and switches "User login" to "Users’ area".
// Reads the dietStaff entry saved by staff.js / staff-api.js after Supabase Auth checks the account.
// For display only: Supabase RLS and RPCs enforce all actual access on the server.
(function() {
  const SESSION_MS = (6 * 60 - 5) * 60000;   // 6-hour display window; clicking still checks Supabase
  function hasSupabaseToken() {
    try {
      for (let i = 0; i < localStorage.length; i++) {
        const k = localStorage.key(i);
        if (k && /^sb-[a-z0-9]+-auth-token$/i.test(k)) {
          const raw = localStorage.getItem(k) || '';
          if (raw.indexOf('access_token') !== -1) return true;
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }
  function signedIn() {
    try {
      const s = JSON.parse(localStorage.getItem('dietStaff') || 'null');
      const validPage = !!s && (s.page === 'admin' || s.page === 'members');
      const validEmail = !!s && typeof s.email === 'string' && s.email.indexOf('@') !== -1;
      const fresh = !!s && (!s.seen || Date.now() - s.seen < SESSION_MS);
      return validPage && validEmail && fresh && hasSupabaseToken();
    } catch (e) {
      return false;   // storage blocked: treat as signed out
    }
  }
  function show() {
    const on = signedIn();
    document.documentElement.toggleAttribute('data-staff', on);
    document.querySelectorAll('[data-staff-text]').forEach(function(el) {
      if (!el.dataset.visitorText) el.dataset.visitorText = el.textContent;
      el.textContent = on ? el.dataset.staffText : el.dataset.visitorText;
    });
  }
  show();
  document.addEventListener('DOMContentLoaded', show);
  window.addEventListener('storage', show);
  window.addEventListener('pageshow', show);
  document.addEventListener('visibilitychange', show);
  setInterval(show, 60000);
})();