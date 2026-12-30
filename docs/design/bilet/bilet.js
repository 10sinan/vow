{
  const { icon, avatar, status, photo, duel, others, invite, feed, penalties, people } = V;
  const q = (r, s) => r.querySelector(s), qa = (r, s) => [...r.querySelectorAll(s)];
  const minus = n => String(n).replace('-', '−');

  /* Koşucunun rotası: M14 70 Q120 -8 226 70 */
  const at = t => [14 + 212 * t, 70 * ((1 - t) ** 2 + t * t) - 16 * t * (1 - t)];
  const done = s => (s.status === 'approved' ? 10 : 9.4) / 14;
  const route = s => {
    const t = done(s), [x, y] = at(t);
    return `<svg class="route" viewBox="0 0 240 86" aria-hidden="true"><path class="rest" d="M14 70Q120 -8 226 70"/><path class="gone" d="M14 70Q120 -8 226 70" pathLength="100" stroke-dasharray="${t * 100} 200"/><circle class="end" cx="14" cy="70" r="6"/><circle class="end hollow" cx="226" cy="70" r="6"/>
    <g transform="translate(${x} ${y})"><g class="runner"><circle class="halo" cx="0" cy="-8" r="21"/><g class="man"><circle cx="5" cy="-20" r="4.6"/><path d="M2-13-3-3M-3-3 5 2 3 11M-3-3-8 4-15 4M1-11-8-12-12-6M1-11 7-5 13-7"/></g></g></g></svg>`;
  };
  const stamp = k => k === 'approved' ? `<div class="stamp ok" aria-hidden="true">${icon('check', 24)}ONAYLANDI</div>` : k === 'rejected' ? `<div class="stamp bad" aria-hidden="true">${icon('close', 24)}REDDEDİLDİ</div>` : '';
  const code = `<i class="code" aria-hidden="true"></i>`;

  const week = s => `<ol class="week" aria-label="Bu hafta">${V.days(s).slice(7).map(d => {
    const ok = d.kind === 'approved' || d.kind === 'today' && s.status === 'approved';
    const m = ok ? icon('check', 16) : d.kind === 'missed' ? icon('close', 16) : d.kind === 'today' ? icon(V.looks[s.status].icon, 16) : '<i></i>';
    return `<li class="${d.kind}${ok ? ' ok' : ''}" aria-label="${d.date} ${d.wd}${ok ? ', onaylandı' : d.kind === 'missed' ? ', kaçırıldı' : d.kind === 'today' ? ', bugün' : ''}"><span>${d.wd}</span><b>${d.date}</b>${m}</li>`;
  }).join('')}</ol>`;

  const stubHome = (s, m) => {
    const k = s.status;
    if (k === 'open') return `<p class="line">${status(k)}${code}</p><button class="cta" data-act="go:proof">${icon('add_a_photo')}Kanıt yükle</button>`;
    if (k === 'pending') return `<p class="line">${status(k)}</p><p class="info">${avatar('selin', 40)}<span>Hakem <b>Selin</b> bakıyor</span>${code}</p>`;
    if (k === 'approved') return `<p class="line">${status(k)}</p><p class="info"><strong class="gain">+17 puan</strong><span>${m.streak} gün seri</span>${code}</p>`;
    return `<p class="line">${status(k)}</p><p class="sm">İtiraz için 23 sa 59 dk kaldı</p><button class="cta alt" data-act="soon">${icon('balance')}İtiraz et</button>`;
  };

  const home = s => {
    const m = V.me(s), [b, z] = others;
    return `<div class="scr home"><div class="deck"><header class="top"><h1>Vow</h1><p>İyi akşamlar, Deniz</p><button class="ib" data-act="soon" aria-label="Bildirimler">${icon('notifications')}</button></header>${week(s)}<div class="slot" aria-hidden="true"></div></div>
    <section class="tk s-${s.status}">
      <div class="piece body">
        <button class="open" data-act="go:duel"><span class="tt"><span class="h">${duel.title}</span><span>${duel.players} oyuncu</span></span>
          <span class="trip"><span class="end"><b>21</b><span>Ara, Pzt</span></span><span class="mid">${route(s)}<span class="of"><b>${duel.day}/${duel.total}</b> gün</span></span><span class="end r"><b>3</b><span>Oca, Paz</span></span></span></button>
        <button class="fields" data-act="go:board" aria-label="Liderlik: ${m.rank}. sıra, ${m.score} puan"><span>Sıra<b><em class="rk">${m.rank}</em>.</b></span><span>Puan<b><em class="sc">${m.score}</em></b></span><span>Seri<b>${m.streak} gün</b></span><span class="go">Liderlik${icon('arrow_forward', 20)}</span></button>
      </div>
      <div class="piece stub">${stubHome(s, m)}</div>
      ${stamp(s.status)}
    </section>
    <div class="pile">
      <button class="edge e1" data-act="soon">${icon(b.icon, 28)}<span><b>${b.title}</b>${b.day}. gün / ${b.total}</span>${status('approved')}</button>
      <button class="edge e2" data-act="soon">${icon(z.icon, 28)}<span><b>${z.title}</b>${z.dates}</span>${status('soon')}</button>
      <button class="edge e3" data-act="soon">${icon(invite.icon, 28)}<span><b>${invite.title}</b>Ece davet etti</span><span class="chip">${icon('mail', 18)}Davet</span></button>
    </div></div>`;
  };

  const head = (title, sub, back) => `<header class="sub"><button class="ib" data-act="${back}" aria-label="Geri">${icon('arrow_back')}</button><div><h1>${title}</h1><p>${sub}</p></div></header>`;
  const tabs = board => `<div class="seg"><button data-act="go:duel" ${board ? '' : 'aria-current="page"'}>${icon('confirmation_number', 20)}Günler ve akış</button><button data-act="go:board" ${board ? 'aria-current="page"' : ''}>${icon('leaderboard', 20)}Liderlik</button></div>`;

  const coupon = (d, s) => {
    const k = d.kind === 'today' && s.status === 'approved' ? 'approved today' : d.kind;
    const label = k.startsWith('approved') ? 'onaylandı' : k === 'missed' ? 'kaçırıldı' : k === 'today' ? 'bugün, ' + V.looks[s.status].label : 'gelecek gün';
    const mark = k.startsWith('approved') ? `<i class="hole">${icon('check', 20)}</i>` : k === 'missed' ? `<i class="x">${icon('close', 30)}</i>` : k === 'today' ? `<i class="nowmark">${icon(V.looks[s.status].icon, 22)}</i>` : '<i></i>';
    return `<li class="cp ${k}" aria-label="${d.date} ${d.wd}, ${label}"><span>${d.wd}</span><b>${d.date}</b>${mark}</li>`;
  };

  const duelScr = s => `<div class="scr">${head(duel.title, `${duel.dates} · ${duel.players} oyuncu`, 'go:home')}${tabs(0)}
    <section class="book"><ol>${V.days(s).map(d => coupon(d, s)).join('')}</ol>
      <p class="legend"><span class="a">${icon('check_circle', 18)}Onaylandı</span><span class="m">${icon('cancel', 18)}Kaçırıldı</span><span>${icon(V.looks[s.status].icon, 18)}${s.status === 'approved' ? 'Bugün tamam' : 'Bugün 30'}</span></p>${s.status === 'pending' || s.status === 'rejected' ? `<p class="bugun">${status(s.status)}</p>` : ''}</section>
    <dl class="rules"><div><dt>Kanıt saatleri</dt><dd>${duel.window}</dd></div><div><dt>Hakem</dt><dd>${avatar('selin', 28)}Selin</dd></div><div class="w"><dt>${icon('gavel', 18)}Ceza kuralı</dt><dd>${duel.penalty}<small>${duel.penaltyPoints}</small></dd></div></dl>
    <h2>Akış</h2>${feed.map(f => `<article class="post"><div class="ph">${photo(f.photo, people[f.who].name + ' kanıtı')}</div><div class="pb"><p class="who">${avatar(f.who, 28)}<b>${people[f.who].name}</b><small>${f.when}</small></p><p>${f.note}</p><p class="ft">${status(f.status)}<small>${icon('local_fire_department', 18)}${f.fire}&ensp;${icon('chat_bubble', 17)}${f.talk}</small></p></div></article>`).join('')}</div>`;

  const proof = s => `<div class="scr pf">${head('Kanıt yükle', `${duel.title} · ${duel.left} kaldı`, 'go:home')}
    <section class="tk">
      <div class="piece body">
        ${s.photo ? `<div class="shotbox">${photo('run')}</div>` : `<button class="shotbox add" data-act="photo">${icon('add_a_photo', 52)}<b>Fotoğraf ekle</b><span>1–3 fotoğraf</span></button>`}
        <div class="memo"><small>Not (isteğe bağlı)</small><p>${s.photo ? 'Bugün hava buz gibiydi ama 5&nbsp;km tamam.' : '&nbsp;'}</p></div>
      </div>
      <div class="piece stub"><p class="line"><span>Kanıt saatleri ${duel.window}</span>${code}</p><button class="cta" data-act="send" ${s.photo ? '' : 'disabled'}>${icon('send')}Gönder</button></div>
    </section></div>`;

  const board = s => `<div class="scr">${head(duel.title, `${duel.dates} · ${duel.day}. gün / ${duel.total}`, 'go:duel')}${tabs(1)}
    <section class="list"><p class="cols" aria-hidden="true"><span>Sıra</span><span>Oyuncu</span><span>Puan</span></p>${V.ranking(s).map(r => `<div class="rank${r.me ? ' me' : ''}" data-key="${r.id}"><span class="no">${r.rank}</span>${avatar(r.id, 36)}<div><b>${r.name}</b><small>${r.streak} gün seri · ${r.pens}</small></div><em class="pts" aria-label="${r.score} puan">${r.score}</em></div>`).join('')}</section>
    ${s.status === 'open' ? '' : `<p class="verdict">${status(s.status)}</p>`}
    <h2>Cezalar</h2>${penalties.map(p => `<div class="fine">${icon('gavel', 26)}<span><b>${people[p.who].name}</b>${p.reason}, ${p.day}<br>${p.status}</span><em>${minus(p.points)}</em></div>`).join('')}</div>`;

  /* Büyük mühür biletin ortasına iner, bir an durur, köşeye oturur. impact() çarpma anında çağrılır. */
  const slam = async (root, impact) => {
    const el = q(root, '.stamp'), body = q(root, '.body');
    if (!el) return;
    const a = body.getBoundingClientRect(), x = a.left + a.width / 2 - (body.offsetParent.getBoundingClientRect().left + el.offsetLeft + el.offsetWidth / 2), y = a.height / 2 - (el.offsetTop + el.offsetHeight / 2);
    const big = `translate(${x}px,${y}px) rotate(-9deg)`;
    const all = V.anim(el, [{ transform: `translate(${x}px,${y - 30}px) rotate(-26deg) scale(3)`, opacity: 0, easing: 'cubic-bezier(.6,0,.9,.6)' }, { transform: `${big} scale(1.75)`, opacity: 1, offset: .34 }, { transform: `${big} scale(1.9)`, offset: .42 }, { transform: `${big} scale(1.85)`, offset: .66, easing: 'cubic-bezier(.4,0,.2,1)' }, { transform: 'translate(0px,0px) rotate(-9deg) scale(1)', opacity: 1 }], { duration: 780, easing: 'linear' });
    await V.wait(265);
    impact(el);
    await all;
  };
  const thud = [[0, 0, 0], [0, 12, 1.4], [-5, -3, -1], [4, 4, .6], [-2, 0, -.3], [0, 0, 0]].map(([x, y, r]) => ({ transform: `translate(${x}px,${y}px) rotate(${r}deg)` }));
  const nope = [0, -16, 14, -10, 7, -3, 0].map(x => ({ transform: `translateX(${x}px)` }));

  V.add({
    id: 'bilet', name: 'Bilet', line: 'Her düello bir biniş kartı', swatch: ['#d23a24', '#fff6f5', '#171a45'],
    idea: 'Düellon, başlangıçtan bitişe giden bir bilet; koşucu kaçıncı günde olduğunu rotada gösterir. Diğer düellolar ve davet altta üst üste dizili biletler olarak durur.',
    motion: 'Bilet yazıcıdan çıkar gibi iner, gönderince alt koçan delikli yerden yırtılıp uçar. Onay ya da ret mührü biletin üstüne vurur, liderlik satırları tabela gibi çevrilir.',
    effort: 3, work: 'Ana sayfa, düello ve liderlik baştan düzenlenir. Bilet kesimi, rota çizimi, mühür ve yırtılma için özel çizim ve animasyon gerekir.',
    screens: { home, duel: duelScr, proof, board },
    enter(root, scr, s) {
      if (scr === 'home') {
        V.anim(q(root, '.tk'), [[-108, 0], [-78, .16], [-78, .24], [-46, .42], [-46, .5], [-18, .68], [-18, .74], [1.5, .9], [0, 1]].map(([y, o]) => ({ transform: `translateY(${y}%)`, offset: o })), { duration: 1100, easing: 'linear' });
        const t = done(s), [x1, y1] = at(t);
        V.anim(q(root, '.runner'), Array.from({ length: 9 }, (_, i) => { const [x, y] = at(t * i / 8); return { transform: `translate(${x - x1}px,${y - y1 - (i % 2) * 5}px)` }; }), { duration: 900, delay: 1000, easing: 'ease-out' });
        qa(root, '.edge').forEach((e, i) => V.anim(e, [{ transform: 'translateY(260px)' }, { transform: 'none' }], { duration: 560, delay: 500 + i * 110, easing: 'cubic-bezier(.3,1.25,.5,1)' }));
      }
      if (scr === 'duel') qa(root, '.cp').forEach((c, i) => V.anim(c, [{ transform: 'perspective(400px) rotateX(-95deg)' }, { transform: 'none' }], { duration: 380, delay: i * 45, easing: 'cubic-bezier(.3,1.5,.5,1)' }));
      if (scr === 'board') qa(root, '.rank').forEach((r, i) => V.anim(r, [{ transform: 'perspective(500px) rotateX(-100deg)' }, { transform: 'perspective(500px) rotateX(22deg)', offset: .7 }, { transform: 'none' }], { duration: 520, delay: 80 + i * 130 }));
      if (scr === 'proof') V.anim(q(root, '.tk'), [{ transform: 'translateY(-105%)' }, { transform: 'none' }], { duration: 560 });
    },
    shot: root => V.anim(q(root, '.shotbox'), [{ transform: 'translateY(-30px) scale(1.12) rotate(-3deg)' }, { transform: 'none' }], { duration: 420, easing: 'cubic-bezier(.3,1.5,.5,1)' }),
    async send(root, commit) {
      q(root, '.scr').scrollTop = 0;
      const stub = q(root, '.stub');
      await V.anim(stub, [{ transform: 'none' }, { transform: 'translate(-3px,6px) rotate(-3deg)', offset: .4 }, { transform: 'translate(2px,3px) rotate(1deg)', offset: .55 }, { transform: 'translate(8px,26px) rotate(9deg)' }], { duration: 420, easing: 'ease-in-out' });
      V.anim(q(root, '.body'), [{ transform: 'none' }, { transform: 'translateY(-12px)', offset: .25 }, { transform: 'none' }], { duration: 320 });
      await V.anim(stub, [{ transform: 'translate(8px,26px) rotate(9deg)' }, { transform: 'translate(36px,-170px) rotate(150deg) scale(.85)', offset: .4 }, { transform: 'translate(150px,-760px) rotate(430deg) scale(.4)' }], { duration: 640, easing: 'cubic-bezier(.4,0,.8,.6)' });
      commit();
      await V.anim(q(root, '.stub'), [{ transform: 'translate(60px,-130px) rotate(24deg) scale(1.15)', opacity: 0 }, { opacity: 1, offset: .25 }, { transform: 'translateY(7px) rotate(-2deg)', offset: .8 }, { transform: 'none', opacity: 1 }], { duration: 520 });
    },
    async approve(root, commit, { screen, before, after }) {
      if (screen === 'board') {
        await V.flip(() => root, () => { commit(); q(root, '.rank.me .pts').textContent = before.score; });
        const me = q(root, '.rank.me');
        await V.count(q(me, '.pts'), before.score, after.score, 500);
        V.burst(q(me, '.pts'), ['#ffffff', '#171a45', '#ffb4a6', '#ffd23f']);
        await V.wait(300); return;
      }
      q(root, '.scr').scrollTop = 0; commit();
      const sc = q(root, '.sc'), rk = q(root, '.rk'); sc.textContent = before.score; rk.textContent = before.rank;
      await slam(root, st => {
        V.anim(q(root, '.tk'), thud, { duration: 320, easing: 'linear', fill: 'none' });
        V.burst(st, ['#ffffff', '#171a45', '#ffb4a6', '#ffd23f'], 30);
      });
      rk.textContent = after.rank;
      V.anim(rk.parentNode, [{ transform: 'none' }, { transform: 'scale(1.35)', offset: .4 }, { transform: 'none' }], { duration: 420, fill: 'none' });
      await V.count(sc, before.score, after.score, 600);
    },
    async reject(root, commit, { screen }) {
      if (screen === 'board') { commit(); await V.anim(q(root, '.rank.me'), nope, { duration: 460, easing: 'linear', fill: 'none' }); return; }
      q(root, '.scr').scrollTop = 0; commit();
      await slam(root, () => V.anim(q(root, '.tk'), nope, { duration: 360, easing: 'linear', fill: 'none' }));
      await V.wait(250);
    },
  });
}
