'use strict';
/*
 * Staff sign-in powered by Supabase Auth + Google OAuth (config.js).
 * Preserves: in-app WebView warning, ?open=<docId> shared links, ?switch=1 account switch,
 * and role-based routing to admin.html (Admins / role holders) or staff-area.html.
 */
(function() {
  const STORE = 'edakStaff';
  const HINT = 'edakStaffHint';
  const OPEN = 'edakStaffOpen';
  const PAGES = { admin: 'admin.html', members: 'staff-area.html' };

  const button = document.getElementById('gbutton');
  const label = document.getElementById('gbuttonText');
  const other = document.getElementById('otherAccount');
  const retry = document.getElementById('retry');
  const oldSignin = document.getElementById('oldSignin');
  if (oldSignin) oldSignin.hidden = true;

  function msg(text, busy) {
    const el = document.getElementById('signinMsg');
    if (!el) return;
    el.textContent = text || '';
    el.classList.toggle('busy', !!busy);
  }
  function read(key) {
    try { return JSON.parse(localStorage.getItem(key) || 'null'); } catch (e) { return null; }
  }
  function write(key, value) {
    try { localStorage.setItem(key, JSON.stringify(value)); return true; } catch (e) { return false; }
  }
  function drop(key) {
    try { localStorage.removeItem(key); } catch (e) { /* nothing saved */ }
  }

  // Google refuses sign-in inside in-app browsers (Facebook, Instagram, WhatsApp/Telegram views, WebViews).
  if (/FBAN|FBAV|FB_IAB|Instagram|Line\/|Snapchat|; wv\)|WebView/i.test(navigator.userAgent || '')) {
    const info = document.getElementById('signinText');
    if (info) {
      info.textContent =
        'This page is open inside another app, where Google does not allow signing in. ' +
        'Tap ⋮ (or …) and choose "Open in Chrome" or "Open in browser", then sign in there.';
    }
  }

  // Keep shared-link document ID across the Google redirect.
  const shared = /[?&]open=([\w-]{10,100})(?:&|$)/.exec(location.search);
  if (shared) {
    write(OPEN, { id: shared[1], at: Date.now() });
    const info = document.getElementById('signinText');
    if (info) info.textContent += ' The document that was shared with you opens after you sign in.';
  }

  const cfg = window.EDAK_CONFIG;
  const anonKey = cfg && (cfg.SUPABASE_ANON_KEY || cfg.SUPABASE_PUBLISHABLE_KEY || '');
  if (!cfg || !cfg.SUPABASE_URL || !anonKey || String(anonKey).indexOf('PASTE_') !== -1) {
    msg('Missing config.js or Supabase keys. Confirm config.js sits in the same folder as staff.html.');
    if (button) button.disabled = true;
    return;
  }
  if (!window.supabase || typeof window.supabase.createClient !== 'function') {
    msg('Could not load the sign-in library. Check your internet connection and reload the page.');
    if (button) button.disabled = true;
    return;
  }

  const sb = window.supabase.createClient(cfg.SUPABASE_URL, anonKey);

  let hint = '';
  let switching = /[?&]switch=1/.test(location.search);
  let routed = false;

  function showButton() {
    if (label) label.textContent = hint ? 'Continue as ' + hint : 'Sign in with Google';
    if (other) {
      other.textContent = 'Use another account';
      other.hidden = !hint;
    }
    if (button) {
      button.disabled = false;
      button.hidden = false;
    }
    if (retry) retry.hidden = true;
  }

  function showOAuthErrorIfAny() {
    const hash = location.hash ? new URLSearchParams(location.hash.slice(1)) : null;
    const query = location.search ? new URLSearchParams(location.search) : null;
    const err = (hash && hash.get('error')) || (query && query.get('error')) || '';
    if (!err) return false;
    const desc = (hash && hash.get('error_description')) || (query && query.get('error_description')) || '';
    history.replaceState(null, '', location.pathname);
    if (err === 'access_denied') {
      msg('The sign-in was cancelled. Press the button to try again.');
    } else {
      msg(desc ? desc.replace(/\+/g, ' ') : 'Google did not complete the sign-in. Please try again.');
    }
    return true;
  }

  function getPagesReady() {
    Object.keys(PAGES).forEach(function(k) { fetch(PAGES[k]).catch(function() { /* prefetch only */ }); });
  }

  async function goToGoogle(email) {
    if (button) button.disabled = true;
    if (other) other.hidden = true;
    msg('Opening Google…', true);
    const redirectTo = window.location.origin + window.location.pathname;
    const queryParams = email ? { login_hint: email } : { prompt: 'select_account' };
    const res = await sb.auth.signInWithOAuth({
      provider: 'google',
      options: { redirectTo: redirectTo, queryParams: queryParams }
    });
    if (res && res.error) {
      showButton();
      msg('Google sign-in could not start: ' + res.error.message);
    }
  }

  async function routeSignedInUser(session) {
    if (routed || !session) return;
    routed = true;
    if (button) button.hidden = true;
    if (other) other.hidden = true;
    if (retry) retry.hidden = true;
    msg('Checking your account and opening the users’ area…', true);

    if (/[#&](access_token|error)=/.test(location.hash) || /[?&](code|error)=/.test(location.search)) {
      history.replaceState(null, '', location.pathname);
    }

    let profile = null;
    let error = null;
    try {
      const rpc = await sb.rpc('my_access_profile');
      profile = rpc.data;
      error = rpc.error;
    } catch (e) {
      error = e;
    }

    if (error || !profile) {
      routed = false;
      msg('Could not verify your account' + (error && error.message ? ' (' + error.message + ')' : '') + '. Check your connection and press "Try again".');
      if (retry) {
        retry.hidden = false;
        retry.onclick = function() { routeSignedInUser(session); };
      }
      return;
    }

    if (!profile.can_sign_in) {
      const signedEmail = profile.email || (session.user && session.user.email) || 'this account';
      drop(STORE);
      drop(HINT);
      hint = '';
      routed = false;
      await sb.auth.signOut().catch(function() {});
      showButton();
      msg(
        'The account ' + signedEmail + ' is not registered with DIET Chamba. ' +
        'Ask the DIET Administrator to add it, or press Sign in with Google to choose a registered account.'
      );
      return;
    }

    if (!write(STORE, {
      page: profile.page,
      email: profile.email,
      name: profile.name,
      role: profile.role,
      isAdmin: !!profile.is_admin,
      seen: Date.now()
    })) {
      routed = false;
      showButton();
      msg('This browser is not letting the website save your sign-in. Allow site data for this website, then try again.');
      return;
    }
    drop(HINT);

    const target = PAGES[profile.page] || PAGES.members;
    // Safe Step 7 guard: avoid jumping to a 404 before admin.html / staff-area.html are deployed.
    let exists = true;
    try {
      const head = await fetch(target, { method: 'HEAD', cache: 'no-cache' });
      if (head.status === 404) exists = false;
    } catch (e) {
      exists = true;
    }
    if (!exists) {
      msg(
        'Signed in as ' + profile.name + ' (' + (profile.role || 'Staff') + ', ' + profile.email + '). ' +
        target + ' is not uploaded to this site yet — your login shell is verified and ready for the next step.'
      );
      if (other) {
        other.textContent = 'Sign out / Switch account';
        other.hidden = false;
      }
      return;
    }
    location.replace(target);
  }

  if (button) button.addEventListener('click', function() { goToGoogle(hint); });
  if (other) {
    other.addEventListener('click', async function() {
      drop(STORE);
      drop(HINT);
      hint = '';
      routed = false;
      await sb.auth.signOut().catch(function() {});
      goToGoogle('');
    });
  }
  window.addEventListener('pageshow', function(event) {
    if (event.persisted && !routed) { msg(''); showButton(); }
  });

  (async function init() {
    if (switching) {
      drop(STORE);
      drop(HINT);
      await sb.auth.signOut().catch(function() {});
      history.replaceState(null, '', location.pathname);
      switching = false;
      hint = '';
      showButton();
      getPagesReady();
      return;
    }

    hint = String(read(HINT) || '');
    const hadError = showOAuthErrorIfAny();

    sb.auth.onAuthStateChange(function(_event, session) {
      if (session && !switching && !routed) routeSignedInUser(session);
    });

    const res = await sb.auth.getSession().catch(function() { return null; });
    const session = res && res.data ? res.data.session : null;
    if (session) {
      await routeSignedInUser(session);
      return;
    }

    showButton();
    if (!hadError) getPagesReady();
  })();
})();
