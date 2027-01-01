window.EDAK_CONFIG = {
  SUPABASE_URL: 'https://fwkukunbbymydgmdwebe.supabase.co',
  SUPABASE_ANON_KEY: 'sb_publishable_-McJKX-j5ocyGEkXejBVOw_59y9bV9y'
};
/*
 * The TEST COPY of eDak (test.html): made-up people, its own database, no emails. The same pages are used;
 * only a browser tab in which a test user was chosen on test.html works with the test copy. Everything such
 * a tab saves stays in the tab (sessionStorage), so each tab can be another person and the real sign-in
 * of this device is not touched.
 */
(function() {
  let on = false, tab = null;
  try {
    tab = window.sessionStorage;
    if (/[?&]test=1(?:&|$)/.test(location.search)) tab.setItem('edakTest', '1');
    on = tab.getItem('edakTest') === '1';
  } catch (e) { return; }
  if (!on) return;

  const html = document.documentElement;
  const isSignIn = /\/staff\.html$/.test(location.pathname);
  const signedIn = !!tab.getItem('sb-foefbgvfaztoscqvilhf-auth-token');
  if (isSignIn && (!signedIn || /[?&]switch=1/.test(location.search))) {
    const open = /[?&]open=([\w-]{10,100})(?:&|$)/.exec(location.search);
    if (open) tab.setItem('edakStaffOpen', JSON.stringify({ id: open[1], at: Date.now() }));
    window.EDAK_CONFIG = null;   // the Google sign-in of the real eDak does not start
    html.style.visibility = 'hidden';
    location.replace('test.html');
    return;
  }

  window.EDAK_CONFIG = {
    TEST: true,
    SUPABASE_URL: 'https://foefbgvfaztoscqvilhf.supabase.co',
    SUPABASE_ANON_KEY: 'sb_publishable_eEYyqvLUH2ICvh2Jh6sJbQ_4qz1FIkv'
  };
  Object.defineProperty(window, 'localStorage', { configurable: true, get: function() { return tab; } });
  // Supabase tells the other tabs who signed in; here every tab is somebody else.
  window.BroadcastChannel = undefined;

  // WhatsApp opens without a number, because the numbers of the test users are made up. Documents that
  // open in a new tab keep this tab's test user.
  document.addEventListener('click', function(ev) {
    const a = ev.target.closest && ev.target.closest('a[href]');
    if (!a) return;
    const url = new URL(a.href, location.href);
    if (url.hostname === 'wa.me' || /(^|\.)whatsapp\.com$/.test(url.hostname)) a.href = 'https://wa.me/?text=' + encodeURIComponent((url.searchParams.get('text') || 'Test from eDak').replace(/eDak\/staff\.html(?!\?)/g, 'eDak/test.html'));
    else if (url.origin === location.origin && a.target === '_blank') a.rel = 'opener';
  }, true);

  function bar() {
    if (document.getElementById('testBar') || /\/test\.html$/.test(location.pathname)) return;
    let who = {};
    try { who = JSON.parse(tab.getItem('edakStaff') || '{}') || {}; } catch (e) { /* no name */ }
    const label = tab.getItem('edakTestWho') || who.name || '';
    const box = document.createElement('div');
    box.id = 'testBar';
    box.style.cssText = 'display:flex;flex-wrap:wrap;align-items:center;gap:4px 14px;padding:6px 14px;background:#fde68a;color:#1c2433;font:600 15px/1.35 Inter,system-ui,sans-serif;position:relative;z-index:38';
    const text = document.createElement('span');
    text.style.cssText = 'flex:1 1 260px;min-width:0';
    text.textContent = 'TEST COPY' + (label ? ' · You are ' + label : '');
    box.appendChild(text);
    [['Change user', 'test.html'], ['Leave the test', 'test.html?leave=1']].forEach(function(x) {
      const a = document.createElement('a');
      a.href = x[1]; a.textContent = x[0];
      a.style.cssText = 'padding:9px 0;color:#1c2f60;text-decoration:underline;white-space:nowrap';
      box.appendChild(a);
    });
    document.body.insertBefore(box, document.body.firstChild);
  }
  if (document.body) bar(); else document.addEventListener('DOMContentLoaded', bar);
})();
