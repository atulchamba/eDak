'use strict';
// Signs in to the TEST COPY of eDak as one of its made-up people (config.js, supabase/test-copy). The test code
// is the password of all of them and is not written in any file of this website.
(function() {
  const PEOPLE = [
    ['DIET, Chamba', [
      ['admin', 'Administrator', 'Anil Test. Sees and manages everything'],
      ['publisher', 'Publisher', 'Bina Test. Publishes documents'],
      ['uploader', 'Uploader', 'Chetan Test. Uploads documents'],
      ['dpo', 'District Project Officer', 'Deepa Test. Head of the District Project Office'],
      ['principal.diet', 'Principal, DIET', 'Eshan Test. Head of DIET'],
      ['clerk.diet', 'Diary and Despatch Clerk', 'Farida Test. Keeps the registers of DIET'],
      ['coordinator1', 'Coordinator, FLN, DIKSHA and Yoga', 'Gopal Test, Lecturer'],
      ['coordinator2', 'Coordinator, other interventions', 'Hema Test, Lecturer']
    ]],
    ['Block offices', [
      ['principal.chamba', 'BPO Chamba, also Principal', 'Meena Test. GSSS Testpur, one person with two charges'],
      ['bpo.tissa', 'BPO Tissa', 'Kiran Test. Only a block office'],
      ['clerk.tissa', 'Clerk, BPO office Tissa', 'Lalit Test'],
      ['beeo.chamba', 'BEEO Chamba', 'Jagat Test'],
      ['deo.chamba', 'DEO Chamba', 'Indu Test. Enters staff and schools of the block']
    ]],
    ['Schools', [
      ['principal.tissa', 'Principal, GSSS', 'Omkar Test. GSSS Namunagarh, Tissa'],
      ['ghs', 'Headmaster, GHS', 'Pooja Test. GHS Nakalgaon, Chamba'],
      ['gms', 'Incharge, GMS', 'Qadir Test. GMS Abhyas, Chamba'],
      ['cgps', 'Centre Head Teacher, CGPS', 'Rekha Test. CGPS Pariksha, Chamba'],
      ['gps', 'Head Teacher, GPS', 'Sunil Test. GPS Udaharan, Chamba'],
      ['teacher', 'Teacher and coordinator, GSSS', 'Naresh Test. GSSS Testpur, Chamba'],
      ['warden', 'Warden, KGBV hostel', 'Tara Test. KGBV Testpur, Chamba']
    ]]
  ];
  const $ = function(id) { return document.getElementById(id); };
  const tab = window.sessionStorage;
  const CODE = 'edakTestCode';   // remembered on this device, so it is typed once

  if (/[?&]leave=1/.test(location.search)) {
    tab.clear();
    location.replace('staff.html');
    return;
  }
  function say(text, bad) { $('msg').textContent = text || ''; $('msg').classList.toggle('bad', !!bad); }
  function busy(on) { document.querySelectorAll('button').forEach(function(b) { b.disabled = on; }); }
  try { $('code').value = localStorage.getItem(CODE) || ''; } catch (e) { /* typed again */ }
  if (!window.supabase) { say('The sign-in could not load. Check your internet connection and reload the page.', true); return; }

  window.BroadcastChannel = undefined;   // the other tabs are other people
  const sb = window.supabase.createClient('https://foefbgvfaztoscqvilhf.supabase.co', 'sb_publishable_eEYyqvLUH2ICvh2Jh6sJbQ_4qz1FIkv', { auth: { storage: tab } });

  async function enter(email) {
    const code = $('code').value.trim();
    if (!code) { say('Type the test code first.', true); $('code').focus(); return false; }
    const res = await sb.auth.signInWithPassword({ email: email, password: code });
    if (res.error) {
      say(/invalid login/i.test(res.error.message) ? 'The test code or the email is not right.' : 'Could not sign in: ' + res.error.message, true);
      return false;
    }
    try { localStorage.setItem(CODE, code); } catch (e) { /* typed again next time */ }
    return true;
  }
  async function signIn(email, label) {
    busy(true);
    say('Signing in as ' + label + '…');
    try {
      const open = tab.getItem('edakStaffOpen');
      if (!await enter(email)) return;
      // Nothing of the person before is left in this tab.
      Object.keys(tab).forEach(function(k) { if (!/^sb-/.test(k)) tab.removeItem(k); });
      if (open) tab.setItem('edakStaffOpen', open);
      tab.setItem('edakTest', '1');
      tab.setItem('edakTestWho', label);
      location.assign('staff.html');
    } catch (e) {
      say('Could not sign in. Check your internet connection and try again.', true);
    } finally { busy(false); }
  }

  PEOPLE.forEach(function(group) {
    const h = document.createElement('h2'), grid = document.createElement('div');
    h.textContent = group[0];
    grid.className = 'grid';
    group[1].forEach(function(p) {
      const b = document.createElement('button'), s = document.createElement('small');
      b.type = 'button';
      b.textContent = p[1];
      s.textContent = p[2];
      b.appendChild(s);
      b.addEventListener('click', function() { signIn(p[0] + '@edak.test', p[1]); });
      grid.appendChild(b);
    });
    $('people').append(h, grid);
  });

  $('codeForm').addEventListener('submit', function(ev) { ev.preventDefault(); say('Now press a person below.'); });
  $('otherForm').addEventListener('submit', function(ev) {
    ev.preventDefault();
    const email = $('other').value.trim().toLowerCase();
    if (email) signIn(email, email);
  });
  let sure = false;
  $('afresh').addEventListener('click', async function() {
    if (!sure) { sure = true; $('afresh').textContent = 'Press again to delete all test letters'; return; }
    sure = false;
    $('afresh').textContent = 'Start afresh';
    busy(true);
    say('Starting afresh…');
    window.scrollTo(0, 0);
    try {
      if (!await enter('admin@edak.test')) return;
      const res = await sb.rpc('test_start_afresh');
      if (res.error) say('That did not work: ' + res.error.message, true);
      else say('Done. Everything is as at the beginning.');
    } catch (e) {
      say('That did not work. Check your internet connection and try again.', true);
    } finally { busy(false); }
  });
})();
