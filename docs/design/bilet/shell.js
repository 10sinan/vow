/* Ortak simülatör. Konseptler V.add({...}) ile eklenir. */
const V = (() => {
  const $ = id => document.getElementById(id);
  const still = matchMedia('(prefers-reduced-motion: reduce)');
  const people = {
    deniz: { name: 'Deniz', c: '#4636c9' }, mert: { name: 'Mert', c: '#c2410c' },
    ece: { name: 'Ece', c: '#0f766e' }, can: { name: 'Can', c: '#9d174d' }, selin: { name: 'Selin', c: '#44403c' },
  };
  /* Günlük sonuçlar: 1 onay, 0 kaçırma. Onay = 10 + min(seri,10); kaçırma = -5, ceza = -5 (docs/modules/leaderboard-penalties BR-03). */
  const log = { mert: '101111111', deniz: '110111111', ece: '111011111', can: '111001111' };
  const tally = days => {
    let s = 0, streak = 0, best = 0, pen = 0; const per = [];
    for (const d of days) {
      if (d === '1') { streak++; per.push(10 + Math.min(streak, 10)); } else { streak = 0; pen++; per.push(-10); }
      best = Math.max(best, streak); s += per.at(-1);
    }
    return { score: s, streak, best, pen, per };
  };
  const duel = {
    title: 'Her sabah 5\u00a0km', icon: 'directions_run', first: '21 Ara', last: '3 Oca', dates: '21 Ara – 3 Oca', day: 10, total: 14,
    players: 4, window: '06:00–21:00', left: '3 sa 12 dk', moderator: 'selin',
    penalty: 'Kaçıran, gruba kahvaltı ısmarlar', penaltyPoints: 'Kaçırılan her kanıt için 5 puan düşer', invite: 'KOS5KM',
    weekdays: ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz', 'Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'],
    dates14: ['21', '22', '23', '24', '25', '26', '27', '28', '29', '30', '31', '1', '2', '3'],
  };
  const others = [
    { id: 'book', title: '30 sayfa kitap', icon: 'menu_book', dates: '28 Ara – 10 Oca', day: 3, total: 14, players: 3, status: 'approved' },
    { id: 'sugar', title: 'Şekersiz ocak', icon: 'cookie_off', dates: '1 – 31 Oca', day: 0, total: 31, players: 5, status: 'soon' },
  ];
  const invite = { title: 'Erken kalkma', icon: 'alarm', from: 'ece', role: 'Oyuncu daveti', dates: '4 – 17 Oca' };
  const feed = [
    { who: 'mert', photo: 'run', when: 'Bugün 07:14', note: 'Sahil bugün buz gibiydi, yine de bitti.', status: 'pending', fire: 3, talk: 2 },
    { who: 'ece', photo: 'track', when: 'Dün 06:52', note: '5,2 km. Son turu saymadım bile.', status: 'approved', fire: 5, talk: 4 },
    { who: 'can', photo: 'shoes', when: 'Dün 20:31', note: 'Akşama kaldı ama kaldı mı? Kalmadı.', status: 'approved', fire: 2, talk: 1 },
  ];
  const penalties = [{ who: 'can', reason: 'Kaçırılan gün', day: '25 Ara', points: -5, status: 'Kanıt bekleniyor' }, { who: 'deniz', reason: 'Kaçırılan gün', day: '23 Ara', points: -5, status: 'Tamamlandı' }];
  const looks = {
    open: { icon: 'timer', label: '3 sa 12 dk kaldı', v: 'brand' },
    pending: { icon: 'hourglass_top', label: 'Hakem incelemesi bekleniyor', v: 'pending' },
    approved: { icon: 'check_circle', label: 'Onaylandı', v: 'approved' },
    rejected: { icon: 'cancel', label: 'Reddedildi', v: 'rejected' },
    missed: { icon: 'event_busy', label: 'Kaçırıldı', v: 'missed' },
    soon: { icon: 'schedule', label: 'Başlamadı', v: 'pending' },
  };
  const st = { screen: 'home', status: 'open', photo: false };
  let cur, epoch = 0, busy = false, playing = false, dark = null;
  const list = [];
  const root = () => $('app');
  const icon = (n, s = 24, extra = '') => `<span class="ms" aria-hidden="true" style="font-size:${s}px;${extra}">${n}</span>`;
  const avatar = (id, s = 36) => `<span class="av" style="width:${s}px;height:${s}px;background:${people[id].c};font-size:${Math.round(s * .42)}px" aria-hidden="true">${people[id].name[0]}</span>`;
  const status = k => { const l = looks[k]; return `<span class="st" style="--st:var(--${l.v})">${icon(l.icon, 20)}${l.label}</span>`; };
  const ranking = (state = st) => {
    const rows = Object.entries(log).map(([id, d]) => ({ id, name: people[id].name + (id === 'deniz' ? ' (sen)' : ''), me: id === 'deniz', ...tally(d + (id === 'deniz' && state.status === 'approved' ? '1' : '')) }));
    rows.sort((a, b) => b.score - a.score || b.best - a.best);
    return rows.map((r, i) => ({ ...r, rank: i + 1, pens: r.pen ? r.pen + ' ceza' : 'ceza yok' }));
  };
  const me = (state = st) => ranking(state).find(r => r.me);
  /* 14 gün: {n, wd, date, kind:'approved'|'missed'|'today'|'next', status, pts} */
  const days = (state = st) => { const per = me(state).per; return duel.dates14.map((date, i) => ({ n: i + 1, wd: duel.weekdays[i], date, kind: i > 9 ? 'next' : i === 9 ? 'today' : log.deniz[i] === '1' ? 'approved' : 'missed', status: i === 9 ? state.status : null, pts: per[i] ?? null })); };
  /* Örnek kanıt fotoğrafları (çizim). */
  const art = {
    run: `<rect width="400" height="400" fill="#ffb68a"/><circle cx="290" cy="150" r="52" fill="#fff0c9"/><path d="M0 190Q90 130 190 180T400 160V400H0Z" fill="#7d86c9"/><path d="M0 215H400V290H0Z" fill="#5a77b8"/><path d="M250 215h80l-14 10h-52zM240 240h100l-20 9h-60z" fill="#ffd9ad"/><path d="M0 290Q200 262 400 285V400H0Z" fill="#3b3f63"/><path d="M150 400 212 278H232L330 400Z" fill="#e7d3c4"/><path d="M216 400 222 278H226L262 400Z" fill="#fff" opacity=".7"/><path d="M62 290V120M62 170l-24-26M62 200l28-34" stroke="#2a2d4a" stroke-width="12" fill="none" stroke-linecap="round"/><circle cx="62" cy="106" r="56" fill="#2f5d62"/><circle cx="96" cy="140" r="34" fill="#3d7373"/>`,
    track: `<rect width="400" height="400" fill="#a7d8ee"/><path d="M0 130Q100 90 200 120T400 105V170H0Z" fill="#3f7f5b"/><path d="M0 160H400V400H0Z" fill="#d4553a"/><path d="M-40 400 170 160M80 400 190 160M200 400 210 160M320 400 230 160M440 400 250 160" stroke="#fff" stroke-width="6"/><path d="M0 160H400" stroke="#8f3222" stroke-width="6"/>`,
    shoes: `<rect width="400" height="400" fill="#39405f"/><path d="M0 0H400V120H0Z" fill="#2c3250"/><path d="M0 330H400V400H0Z" fill="#272c48"/><g><path d="M60 250Q60 190 96 178Q120 210 158 206L236 252Q272 262 274 296H62Q54 280 60 250Z" fill="#ff6b4a"/><path d="M56 290H278Q282 318 262 320H72Q54 318 56 290Z" fill="#fff"/><path d="M150 214l-16 24M172 224l-16 24M194 236l-16 22" stroke="#fff" stroke-width="7" stroke-linecap="round"/></g><path d="M190 200Q200 150 232 146Q250 176 286 178L344 226Q372 238 370 268H282Q270 244 236 238Z" fill="#e0502f"/><path d="M284 264H374Q376 288 358 290H290Z" fill="#e9e6f2"/>`,
    book: `<rect width="400" height="400" fill="#7a4b33"/><path d="M0 90H400M0 210H400M0 330H400" stroke="#693e29" stroke-width="5"/><path d="M50 130 200 150 350 130V310L200 330 50 310Z" fill="#fff8ea"/><path d="M200 150V330" stroke="#d6c7a8" stroke-width="5"/><path d="M76 170l96 12M76 200l96 12M76 230l96 12M76 260l70 9M228 182l96-12M228 212l96-12M228 242l96-12M228 272l60-8" stroke="#b9a98a" stroke-width="7" stroke-linecap="round"/><circle cx="330" cy="70" r="46" fill="#f4f1ea"/><circle cx="330" cy="70" r="32" fill="#4a2a1b"/>`,
  };
  const photo = (k = 'run', alt = 'Örnek kanıt fotoğrafı') => `<svg class="photo" viewBox="0 0 400 400" preserveAspectRatio="xMidYMid slice" role="img" aria-label="${alt}">${art[k]}</svg>`;

  /* Hareket yardımcıları. Konsept/ekran değişince eskiler hiç çözülmez. */
  const guard = p => { const e = epoch; return new Promise(r => p.then(() => e === epoch && r(), () => {})); };
  const wait = ms => guard(new Promise(r => setTimeout(r, still.matches ? Math.min(ms, 60) : ms)));
  const anim = (el, frames, o = {}) => {
    if (!el) return Promise.resolve();
    const a = el.animate(frames, { duration: 400, easing: 'cubic-bezier(.2,.8,.2,1)', fill: 'both', ...o });
    if (still.matches) a.finish();
    return guard(a.finished);
  };
  const count = (el, from, to, ms = 700, f = x => x) => {
    if (!el) return Promise.resolve();
    if (still.matches) { el.textContent = f(to); return Promise.resolve(); }
    return guard(new Promise(done => { const t0 = performance.now(); const e = epoch; const step = t => { if (e !== epoch) return; const k = Math.min(1, Math.max(0, (t - t0) / ms)); el.textContent = f(Math.round(from + (to - from) * (1 - (1 - k) ** 3))); k < 1 ? requestAnimationFrame(step) : done(); }; requestAnimationFrame(step); }));
  };
  /* FLIP: [data-key] öğeleri change() sonrası eski yerinden yeni yerine kayar. */
  const flip = (scope, change, o = {}) => {
    const at = new Map([...scope().querySelectorAll('[data-key]')].map(e => [e.dataset.key, e.getBoundingClientRect()]));
    change();
    return Promise.all([...scope().querySelectorAll('[data-key]')].map(e => { const a = at.get(e.dataset.key), b = e.getBoundingClientRect(); if (!a) return; const dy = a.top - b.top, dx = a.left - b.left; if (dx || dy) return anim(e, [{ transform: `translate(${dx}px,${dy}px)`, zIndex: e.dataset.key === 'deniz' ? 3 : 2 }, { transform: 'none', zIndex: e.dataset.key === 'deniz' ? 3 : 2 }], { duration: 750, easing: 'cubic-bezier(.3,1.35,.5,1)', fill: 'none', ...o }); }));
  };
  /* Kâğıt parçacıkları; el'in ortasından. ≤1,3 sn. */
  const burst = (el, colors, n = 26) => {
    if (still.matches || !el) return;
    const r = root().getBoundingClientRect(), b = el.getBoundingClientRect(), fx = document.createElement('div');
    fx.className = 'fx'; root().append(fx);
    for (let i = 0; i < n; i++) {
      const p = document.createElement('i'), a = i / n * 6.283 + Math.random() * .4, d = 70 + Math.random() * 120, s = 7 + Math.random() * 8;
      p.style.cssText = `left:${b.left - r.left + b.width / 2}px;top:${b.top - r.top + b.height / 2}px;width:${s}px;height:${s * (i % 3 ? .5 : 1)}px;border-radius:${i % 3 ? 2 : 9}px;background:${colors[i % colors.length]}`;
      fx.append(p);
      p.animate([{ transform: 'translate(0,0) scale(.3)' }, { transform: `translate(${Math.cos(a) * d}px,${Math.sin(a) * d - 40}px) rotate(${a * 200}deg)`, offset: .45, easing: 'ease-in' }, { transform: `translate(${Math.cos(a) * d * 1.15}px,${Math.sin(a) * d + 130}px) rotate(${a * 420}deg)`, opacity: 0 }], { duration: 1000 + Math.random() * 300, easing: 'cubic-bezier(.1,.8,.3,1)', fill: 'both' });
    }
    setTimeout(() => fx.remove(), 1400);
  };

  const tabs = [['home', 'home', 'Ana Sayfa'], ['duel', 'emoji_events', 'Düellolar'], ['sheet', 'add_circle', 'Yeni'], ['friends', 'group', 'Arkadaşlar'], ['profile', 'person', 'Profil']];
  const nav = s => `<nav class="nav" aria-label="Alt menü">${tabs.map(([a, i, l]) => `<button data-act="${a === 'sheet' ? a : 'go:' + a}" ${s.screen === a || (a === 'duel' && s.screen === 'board') ? 'aria-current="page"' : ''}>${icon(i, a === 'sheet' ? 30 : 25, a === 'sheet' ? 'color:var(--brand)' : '')}${l}${a === 'duel' ? '<span class="badge" aria-label="1 bekleyen davet">1</span>' : ''}</button>`).join('')}</nav>`;
  const plain = {
    friends: () => `<div class="scr plain"><h1>Arkadaşlar</h1>${['ece', 'mert', 'can', 'selin'].map(p => `<div class="li">${avatar(p, 42)}<div><b>${people[p].name}</b><small>${p === 'selin' ? 'Her sabah 5 km · Hakem' : 'Her sabah 5 km · Rakibin'}</small></div></div>`).join('')}</div>`,
    profile: s => { const m = me(s); return `<div class="scr plain"><h1>Deniz</h1><div class="stats"><div><b>${m.streak}</b>gün seri</div><div><b>3</b>Kazandığı düello</div><div><b>${s.status === 'approved' ? 42 : 41}</b>Onaylı kanıt</div><div><b>${m.rank}.</b>sıra, 5 km</div></div><div class="li">${icon('local_fire_department', 34, 'color:var(--penalty)')}<div><b>7 günlük seri</b><small>${m.streak >= 7 ? 'Kazanıldı' : 'Henüz kazanılmadı · 6 / 7'}</small></div></div><div class="li">${icon('photo_camera', 34, 'color:var(--brand)')}<div><b>İlk kanıt</b><small>Kazanıldı</small></div></div></div>`; },
  };
  const html = (c, s) => (c.screens[s.screen] || plain[s.screen])(s) + (s.screen === 'proof' ? '' : (c.nav || nav)(s));
  const paint = (el, c, s) => { el.className = 'app c-' + c.id; el.dataset.mode = isDark() ? 'dark' : 'light'; el.innerHTML = html(c, s); };
  const isDark = () => dark ?? (document.documentElement.dataset.theme ? document.documentElement.dataset.theme === 'dark' : matchMedia('(prefers-color-scheme: dark)').matches);
  const draw = () => { paint(root(), cur, st); controls(); };
  const go = (screen, enter = true) => {
    if (screen === 'proof' && st.status !== 'open') { toast('Bugünün kanıtı zaten gönderildi.'); return; }
    epoch++; busy = false; st.screen = screen; if (screen === 'proof') st.photo = false; draw(); if (enter) cur.enter?.(root(), screen, st);
  };
  const toast = t => { root().querySelector('.toast')?.remove(); const d = document.createElement('div'); d.className = 'toast'; d.setAttribute('role', 'status'); d.textContent = t; root().append(d); d.animate([{ transform: 'translateY(20px)', opacity: 0 }, { transform: 'none', opacity: 1 }], { duration: 250 }); setTimeout(() => d.remove(), 2400); };
  const sheet = () => { const d = document.createElement('div'); d.innerHTML = `<div class="sheetbg" data-act="close"></div><div class="sheet"><button data-act="soon">${icon('emoji_events')}Düello Oluştur</button><button data-act="soon">${icon('pin')}Kodla Katıl</button></div>`; d.className = 'sheetwrap'; root().append(d); anim(d.querySelector('.sheet'), [{ transform: 'translateY(100%)' }, { transform: 'none' }], { duration: 320 }); };

  const send = async () => {
    if (busy || !st.photo) return; busy = true; const e = epoch;
    const commit = () => { if (e !== epoch) return; st.status = 'pending'; st.screen = 'home'; draw(); };
    await (cur.send ? cur.send(root(), commit) : commit());
    if (e !== epoch) return; busy = false; controls(); toast('Kanıtın gönderildi.');
  };
  const decide = async kind => {
    if (busy || st.status !== 'pending') return;
    if (!['home', 'board'].includes(st.screen)) go('home', false);
    busy = true; controls(); const e = epoch, before = { ...st };
    const commit = () => { if (e !== epoch) return; st.status = kind; draw(); };
    const f = kind === 'approved' ? cur.approve : cur.reject;
    await (f ? f(root(), commit, { screen: st.screen, before: me(before), after: me({ ...before, status: kind }) }) : commit());
    if (e === epoch) { busy = false; controls(); }
  };
  const reset = () => { epoch++; busy = false; Object.assign(st, { screen: 'home', status: 'open', photo: false }); draw(); cur.enter?.(root(), 'home', st); };
  const act = a => {
    root().querySelector('.sheetwrap')?.remove();
    if (a.startsWith('go:')) go(a.slice(3)); else if (a === 'sheet') sheet(); else if (a === 'send') send();
    else if (a === 'photo') { if (busy || st.photo) return; st.photo = true; draw(); cur.shot?.(root()); }
    else if (a === 'soon') toast('Bu makette yalnızca bugünkü düello çalışıyor.');
  };

  /* Otomatik gösterim: gerçek düğmelere dokunur. */
  let run = 0;
  const pause = (ms, id) => new Promise((r, x) => setTimeout(() => id === run ? r() : x('stop'), ms));
  const tap = async (sel, id) => {
    const el = root().querySelector(sel); if (!el) throw 'yok: ' + sel;
    el.scrollIntoView({ block: 'nearest' });
    const p = $('phone').getBoundingClientRect(), b = el.getBoundingClientRect(), f = $('finger'), x = b.left - p.left + b.width / 2, y = b.top - p.top + b.height / 2;
    f.animate([{ opacity: 1, transform: `translate(${x}px,${y}px)` }], { duration: 550, easing: 'ease-in-out', fill: 'forwards' }); await pause(620, id);
    f.animate([{ transform: `translate(${x}px,${y}px) scale(.65)` }, { transform: `translate(${x}px,${y}px)` }], { duration: 260 }); await pause(140, id);
    act(el.dataset.act); await pause(200, id); f.animate([{ opacity: 0 }], { duration: 250, fill: 'forwards' });
  };
  const idle = async id => { while (busy) await pause(80, id); };
  const say = t => $('now').textContent = t;
  const stop = () => { run++; playing = false; $('finger').getAnimations().forEach(a => a.cancel()); controls(); say('Telefona dokunabilir ya da baştan oynatabilirsin.'); };
  const play = async () => {
    if (playing) return stop(); const id = ++run; playing = true; reset();
    try {
      say('Bugünün kanıtı bekleniyor, 3 sa 12 dk kaldı.'); await pause(1900, id);
      await tap('[data-act="go:proof"]', id); say('Kanıt fotoğrafı ekleniyor.'); await pause(900, id);
      await tap('[data-act="photo"]', id); await pause(1300, id);
      say('Gönderiliyor.'); await tap('[data-act="send"]', id); await idle(id);
      say('Hakem Selin kanıta bakıyor.'); await pause(2000, id);
      say('Onaylandı: 10 puan + 7 günlük seri = +17.'); decide('approved'); await pause(60, id); await idle(id); await pause(1800, id);
      say('Deniz 111 puanla ilk sıraya geçti.'); await tap('[data-act="go:board"]', id); await pause(2600, id);
      say('Düello detayında günler ve kanıtlar.'); await tap('[data-act="go:duel"]', id); await pause(2600, id);
      stop();
    } catch (e) { if (e !== 'stop') { stop(); console.error(e); } }
  };
  const controls = () => {
    $('approve').disabled = $('reject').disabled = st.status !== 'pending' || busy;
    $('play').innerHTML = playing ? icon('stop') + 'Durdur' : icon('play_arrow') + 'Simülasyonu oynat';
    $('mode').innerHTML = isDark() ? icon('light_mode') + 'Açık tema' : icon('dark_mode') + 'Koyu tema';
  };
  const strip = () => { $('strip').innerHTML = list.map(c => `<button data-id="${c.id}" aria-label="${c.name} arayüzünü aç"><span class="mini"><div class="app"></div></span>${c.name}</button>`).join(''); $('strip').querySelectorAll('button').forEach((b, i) => { const a = b.querySelector('.app'); paint(a, list[i], { screen: 'home', status: 'open', photo: false }); a.inert = true; }); size(); };
  const size = () => $('strip').querySelectorAll('.mini').forEach(m => m.firstChild.style.transform = `scale(${m.clientWidth / 375})`);
  const pick = id => {
    run++; playing = false; $('finger').getAnimations().forEach(a => a.cancel());
    cur = list.find(c => c.id === id) || list[0]; $('picks').querySelectorAll('button').forEach(b => b.setAttribute('aria-pressed', b.dataset.id === cur.id));
    $('about').innerHTML = `<dl><div><dt>${cur.name}</dt><dd>${cur.idea}</dd></div><div><dt>Hareketler</dt><dd>${cur.motion}</dd></div><div><dt>Uygulamada iş yükü: ${['', 'küçük', 'orta', 'büyük'][cur.effort]}<span class="eff" aria-hidden="true">${[1, 2, 3].map(i => `<i class="${i <= cur.effort ? 'on' : ''}"></i>`).join('')}</span></dt><dd>${cur.work}</dd></div></dl>`;
    say('Telefona dokunabilir ya da simülasyonu oynatabilirsin.'); reset();
  };
  const start = () => {
    $('picks').innerHTML = list.map(c => `<button data-id="${c.id}"><i aria-hidden="true">${c.swatch.map(x => `<b style="background:${x}"></b>`).join('')}</i><div><strong>${c.name}</strong><span>${c.line}</span></div></button>`).join('');
    const choose = e => { const b = e.target.closest('button'); if (b) { pick(b.dataset.id); try { history.replaceState(null, '', '#' + b.dataset.id); } catch {} if (e.currentTarget.id === 'strip') $('phone').scrollIntoView({ block: 'center' }); } };
    $('picks').onclick = choose; $('strip').onclick = choose;
    $('app').onclick = e => { const b = e.target.closest('[data-act]'); if (!b || b.disabled) return; if (playing) stop(); act(b.dataset.act); };
    $('play').onclick = play; $('reset').onclick = () => { if (playing) stop(); reset(); };
    $('approve').onclick = () => { if (playing) stop(); decide('approved'); }; $('reject').onclick = () => { if (playing) stop(); decide('rejected'); };
    const remode = () => { root().dataset.mode = isDark() ? 'dark' : 'light'; strip(); controls(); };
    $('mode').onclick = () => { dark = !isDark(); remode(); };
    new MutationObserver(remode).observe(document.documentElement, { attributeFilter: ['data-theme'] }); matchMedia('(prefers-color-scheme: dark)').onchange = remode;
    const ro = new ResizeObserver(size); ro.observe($('strip')); addEventListener('hashchange', () => pick(location.hash.slice(1)));
    strip(); pick(location.hash.slice(1));
  };
  return { add: c => list.push(c), start, people, duel, others, invite, feed, penalties, looks, st, icon, avatar, status, photo, ranking, me, days, nav, tabs, wait, anim, count, flip, burst, root, still, _: { go, act, decide, reset, play } };
})();
