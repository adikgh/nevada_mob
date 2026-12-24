// Тағам суреттері: фотосы жоқ тағамға шығатын иллюстрациялар мен программа иконкасы. node tools/art.js → assets/food/*.webp
const { chromium } = require('playwright');
let seed = 1; const R = () => (seed = (seed * 16807) % 2147483647) / 2147483647, r = (a, b) => a + R() * (b - a);
const pick = a => a[Math.floor(R() * a.length)];
let uid = 0;
const wob = (rad, k, n = 14) => { // сәл тегіс емес шеңбер
	const p = [...Array(n)].map((_, i) => { const a = i / n * 6.2832, q = rad * (1 + r(-k, k)); return [Math.cos(a) * q, Math.sin(a) * q]; });
	let d = ''; p.forEach((c, i) => { const nx = p[(i + 1) % n], m = [(c[0] + nx[0]) / 2, (c[1] + nx[1]) / 2]; d += (i ? 'Q' + c.map(v => v.toFixed(1)) + ' ' : 'M' + [(p[n - 1][0] + c[0]) / 2, (p[n - 1][1] + c[1]) / 2].map(v => v.toFixed(1)) + 'Q' + c.map(v => v.toFixed(1)) + ' ') + m.map(v => v.toFixed(1)); });
	return d + 'Z';
};
const FILL = { salmon: ['#ff8a5c', '#f2683c'], avo: ['#b9d86a', '#7fae3a'], cuc: ['#a9d38a', '#5e9a4a'], crab: ['#fff', '#f0593e'], cheese: ['#fffdf4', '#efe6cd'], shrimp: ['#ffc2a4', '#f08a63'], tuna: ['#d8405a', '#a82240'], egg: ['#ffd866', '#f0b52e'] };
const rice = (rad, n) => [...Array(n)].map(() => { const a = r(0, 6.28), q = Math.sqrt(R()) * rad; return `<ellipse cx="${(Math.cos(a) * q).toFixed(1)}" cy="${(Math.sin(a) * q).toFixed(1)}" rx="5.4" ry="2.7" transform="rotate(${r(0, 180).toFixed(0)} ${(Math.cos(a) * q).toFixed(1)} ${(Math.sin(a) * q).toFixed(1)})" fill="${pick(['#fff', '#fff', '#f6f1ea', '#ece4da'])}" stroke="#ddd2c6" stroke-width=".5"/>`; }).join('');
// Ролл кесіндісі, радиусы 50
function roll(kind, fills) {
	const id = 'c' + ++uid; let o = `<ellipse cx="3" cy="7" rx="51" ry="49" fill="#000" opacity=".34" filter="url(#b)"/>`;
	const coat = { tobiko: '#f0641e', masago: '#ffa62b', sesame: '#f3e7d3', nori: '#1d2a24', salmon: '#ff8152', tempura: '#e0a044', baked: '#f4c56b', green: '#a8c94a', eel: '#7a3a1e' }[kind];
	o += `<path d="${wob(50, .012)}" fill="${coat}"/>`;
	if (kind === 'tobiko' || kind === 'masago' || kind === 'green') { const cs = { tobiko: ['#ff7a2a', '#ff9340', '#d94e10', '#ffb066'], masago: ['#ffb84a', '#ffcf7a', '#ee8c14'], green: ['#bddb5e', '#8fb233', '#d5eb8b'] }[kind];
		for (let i = 0; i < 210; i++) { const a = r(0, 6.28), q = r(39, 50); o += `<circle cx="${(Math.cos(a) * q).toFixed(1)}" cy="${(Math.sin(a) * q).toFixed(1)}" r="${r(1.5, 2.5).toFixed(1)}" fill="${pick(cs)}"/>`; } }
	if (kind === 'sesame') for (let i = 0; i < 80; i++) { const a = r(0, 6.28), q = r(41, 49); o += `<ellipse cx="${Math.cos(a) * q}" cy="${Math.sin(a) * q}" rx="2.6" ry="1.4" transform="rotate(${r(0, 180)} ${Math.cos(a) * q} ${Math.sin(a) * q})" fill="${pick(['#fff8e8', '#2a2420', '#e8cf9d'])}"/>`; }
	if (kind === 'tempura') for (let i = 0; i < 130; i++) { const a = r(0, 6.28), q = r(41, 53); o += `<circle cx="${Math.cos(a) * q}" cy="${Math.sin(a) * q}" r="${r(1.5, 4)}" fill="${pick(['#f0bb62', '#d18a2c', '#ffd892', '#c47a20'])}"/>`; }
	if (kind === 'salmon') for (let i = 0; i < 9; i++) { const a = i / 9 * 6.28 + r(-.1, .1); o += `<path d="M${Math.cos(a) * 41} ${Math.sin(a) * 41}Q${Math.cos(a + .16) * 46} ${Math.sin(a + .16) * 46} ${Math.cos(a + .1) * 50} ${Math.sin(a + .1) * 50}" stroke="#ffc9ad" stroke-width="3" fill="none" stroke-linecap="round"/>`; }
	const ri = kind === 'nori' ? 45 : 40;
	if (kind !== 'nori') o += '';
	o += `<clipPath id="${id}"><circle r="${ri}"/></clipPath><circle r="${ri}" fill="#f4eee6"/><g clip-path="url(#${id})">${rice(ri, 150)}</g>`;
	const ni = kind === 'nori' ? 0 : 23;
	if (ni) o += `<path d="${wob(ni, .05)}" fill="#1b2822"/>`;
	const fr = ni ? 20 : 19, id2 = 'c' + ++uid, n = fills.length;
	o += `<clipPath id="${id2}"><path d="${wob(fr, .06)}"/></clipPath><g clip-path="url(#${id2})"><circle r="24" fill="#fffaf0"/>`;
	const rot = r(0, 6.28);
	if (n === 1) { const [c1, c2] = FILL[fills[0]]; o += `<circle r="24" fill="${c1}"/>` + [-12, -3, 6, 15].map(y => `<path d="M-20 ${y}Q0 ${y - 7} 20 ${y}" stroke="${c2}" stroke-width="2.6" fill="none" opacity=".6"/>`).join(''); }
	else fills.forEach((f, i) => { const a0 = rot + i / n * 6.2832, a1 = rot + (i + 1) / n * 6.2832, [c1, c2] = FILL[f], am = (a0 + a1) / 2;
		o += `<path d="M0 0L${Math.cos(a0) * 34} ${Math.sin(a0) * 34}L${Math.cos(am) * 44} ${Math.sin(am) * 44}L${Math.cos(a1) * 34} ${Math.sin(a1) * 34}Z" fill="${c1}" stroke="#fff6e8" stroke-width="1.6"/><path d="M${Math.cos(am) * 7} ${Math.sin(am) * 7}Q${Math.cos(am + .5) * 13} ${Math.sin(am + .5) * 13} ${Math.cos(am) * 19} ${Math.sin(am) * 19}" stroke="${c2}" stroke-width="3" fill="none" stroke-linecap="round" opacity=".75"/>`; });
	o += '</g>';
	if (kind === 'baked') { o += `<path d="${wob(33, .16, 9)}" fill="#ffdf9a"/><path d="${wob(28, .2, 9)}" fill="#f7b955"/>`; for (let i = 0; i < 6; i++) o += `<ellipse cx="${r(-18, 18)}" cy="${r(-18, 18)}" rx="${r(3, 6)}" ry="${r(2, 4)}" fill="#b8641c" opacity=".7"/>`; o += `<path d="M-22 -8Q-8 -20 2 -4T24 4" stroke="#5a2410" stroke-width="4" fill="none" stroke-linecap="round"/>`; }
	return o + `<path d="M-33 -30A45 45 0 0 1 8 -44" stroke="#fff" stroke-width="5" opacity=".34" fill="none" stroke-linecap="round"/>`;
}
const at = (x, y, s, inner, rot = 0) => `<g transform="translate(${x} ${y}) rotate(${rot}) scale(${s})">${inner}</g>`;
const KINDS = [['tobiko', ['avo', 'shrimp', 'cuc']], ['salmon', ['cheese', 'cuc']], ['sesame', ['crab', 'avo']], ['nori', ['salmon']], ['tempura', ['salmon', 'cheese', 'cuc']], ['baked', ['cheese']], ['masago', ['tuna', 'cheese']], ['green', ['shrimp', 'cheese', 'avo']], ['nori', ['cuc']], ['eel', ['egg', 'cuc']]];
const ginger = `<g>${[0, 1, 2, 3].map(i => `<path d="${wob(20 - i * 4, .14, 8)}" fill="${['#ffc4bd', '#ffd5cd', '#ffb3ad', '#ffe3dc'][i]}" stroke="#f59c96" stroke-width="1"/>`).join('')}</g>`;
const wasabi = `<path d="${wob(15, .09, 9)}" fill="#a4c957"/><path d="${wob(9, .1, 8)}" transform="translate(-3 -4)" fill="#c1dd7e"/>`;
const board = s => `<ellipse cx="260" cy="284" rx="${s + 4}" ry="${s}" fill="#000" opacity=".4" filter="url(#b2)"/><circle cx="260" cy="260" r="${s}" fill="url(#slate)"/><circle cx="260" cy="260" r="${s - 9}" fill="none" stroke="#fff" stroke-opacity=".07" stroke-width="2"/>`;
function set(n, ks) { let o = board(236), pos = [];
	const rings = n > 14 ? [[0, 1], [82, 6], [164, 12]] : n > 9 ? [[52, 3], [148, 9]] : [[0, 1], [112, 6]], sc = n > 14 ? .78 : n > 9 ? .92 : 1.06;
	rings.forEach(([q, c], k) => { const off = r(0, 6); for (let i = 0; i < c; i++) pos.push([260 + Math.cos(off + i / c * 6.2832) * q, 260 + Math.sin(off + i / c * 6.2832) * q, k, i, c]); });
	pos.forEach(([x, y, k, i, c]) => { const t = KINDS[ks[(k + Math.floor(i / Math.max(1, c / 3))) % ks.length]]; o += c > 9 && i === 0 ? at(x, y, 1.9, ginger) : c > 9 && i === 1 ? at(x, y, 1.7, wasabi) : at(x, y, sc, roll(...t), r(0, 360)); });
	return o; }
const single = k => { let o = board(212); const n = 6; for (let i = 0; i < n; i++) { const a = i / n * 6.2832 + .3; o += at(260 + Math.cos(a) * 112, 260 + Math.sin(a) * 112, 1.05, roll(...KINDS[k]), r(0, 360)); } return o + at(248, 256, 1.5, ginger) + at(276, 280, 1, wasabi); };
function pizza(t) { let o = `<ellipse cx="262" cy="282" rx="232" ry="226" fill="#000" opacity=".4" filter="url(#b2)"/><g transform="translate(260 260)"><path d="${wob(230, .012, 22)}" fill="#d99a4e"/><path d="${wob(220, .014, 22)}" fill="#edb76a"/><path d="${wob(196, .02, 20)}" fill="#c8381c"/><path d="${wob(190, .035, 20)}" fill="#ffd46e"/>`;
	for (let i = 0; i < 40; i++) { const a = r(0, 6.28), q = Math.sqrt(R()) * 176; o += `<ellipse cx="${Math.cos(a) * q}" cy="${Math.sin(a) * q}" rx="${r(8, 24)}" ry="${r(6, 15)}" fill="${pick(['#ffe39a', '#fff0c0', '#f7bd4e'])}" opacity=".75"/>`; }
	const put = (n, q, f) => { for (let i = 0; i < n; i++) { const a = i * 2.39996, rr = Math.sqrt((i + .6) / n) * q; o += `<g transform="translate(${Math.cos(a) * rr} ${Math.sin(a) * rr}) rotate(${r(0, 360)})">${f(i)}</g>`; } };
	const pep = () => `<circle cx="1" cy="4" r="25" fill="#000" opacity=".22"/><circle r="25" fill="#b3261a"/><circle r="21" fill="#d23c26"/>${[...Array(6)].map(() => `<circle cx="${r(-13, 13)}" cy="${r(-13, 13)}" r="${r(1.5, 3)}" fill="#f0806a"/>`).join('')}`;
	const leaf = () => `<path d="M0 -20Q16 -6 0 20Q-16 -6 0 -20" fill="#3f8a3a"/><path d="M0 -15V14" stroke="#9fd07c" stroke-width="1.6"/>`;
	const tom = () => `<circle r="21" fill="#e0402a"/><circle r="16" fill="#ff6a4d"/>${[0, 1, 2, 3].map(i => `<ellipse cx="${Math.cos(i * 1.57) * 8}" cy="${Math.sin(i * 1.57) * 8}" rx="4" ry="3" fill="#ffd1a0"/>`).join('')}`;
	const mush = () => `<path d="M-17 2A17 15 0 0 1 17 2L6 4V16H-6V4Z" fill="#f2e3cd" stroke="#b9946a" stroke-width="2"/>`;
	const olive = () => `<circle r="9" fill="#2e2a33"/><circle r="4" fill="#ffd46e"/>`;
	if (t === 0) put(14, 160, pep); if (t === 1) { put(9, 150, tom); put(8, 120, leaf); }
	if (t === 2) { put(10, 158, mush); put(9, 120, olive); put(5, 90, leaf); } if (t === 3) { put(8, 155, pep); put(7, 110, mush); put(8, 165, olive); put(5, 60, leaf); }
	for (let i = 0; i < 4; i++) o += `<path d="M-226 0H226" transform="rotate(${i * 45 + 12})" stroke="#8a3c14" stroke-width="2.5" opacity=".42"/>`;
	return o + '</g>'; }
const bowl = (c1, c2) => `<ellipse cx="262" cy="290" rx="150" ry="140" fill="#000" opacity=".4" filter="url(#b2)"/><circle cx="260" cy="260" r="148" fill="#2a2024"/><circle cx="260" cy="260" r="128" fill="#3a2c31"/><circle cx="260" cy="260" r="118" fill="${c2}"/><path d="${wob(112, .02)}" transform="translate(260 260)" fill="${c1}"/><path d="M190 200A95 95 0 0 1 280 168" stroke="#fff" stroke-width="12" stroke-linecap="round" fill="none" opacity=".35"/>`;
const plate = `<ellipse cx="262" cy="286" rx="222" ry="212" fill="#000" opacity=".4" filter="url(#b2)"/><circle cx="260" cy="260" r="220" fill="url(#slate)"/>`;
const fries = () => { let o = plate; for (let i = 0; i < 46; i++) { const c = pick(['#ffd15c', '#ffc23d', '#ffdf86']); o += `<g transform="translate(${260 + r(-92, 92)} ${260 + r(-92, 92)}) rotate(${r(0, 180)})"><rect x="-68" y="-6" width="136" height="19" rx="5" fill="#000" opacity=".2"/><rect x="-68" y="-10" width="136" height="19" rx="5" fill="#e2992a"/><rect x="-66" y="-10" width="132" height="13" rx="4" fill="${c}"/></g>`; } return o; };
const nug = () => { let o = plate; for (let i = 0; i < 11; i++) { const a = i * 2.4, q = Math.sqrt(i / 11) * 145; o += `<g transform="translate(${260 + Math.cos(a) * q} ${260 + Math.sin(a) * q}) rotate(${r(0, 360)})"><path d="${wob(47, .1, 9)}" transform="translate(3 7)" fill="#000" opacity=".28"/><path d="${wob(46, .1, 9)}" fill="#d98a2c"/><path d="${wob(38, .1, 9)}" transform="translate(-2 -3)" fill="#efab4c"/>${[...Array(18)].map(() => `<circle cx="${r(-28, 28)}" cy="${r(-28, 28)}" r="${r(1.5, 4)}" fill="${pick(['#ffd08a', '#c57620'])}"/>`).join('')}</g>`; } return o; };
const wings = () => { let o = plate; for (let i = 0; i < 9; i++) { const a = i / 9 * 6.28; o += `<g transform="translate(${260 + Math.cos(a) * 112} ${260 + Math.sin(a) * 112}) rotate(${a * 57.3 + 90})"><path d="M-30 30C-46 -8 -26 -56 4 -58C36 -58 40 -14 24 14C16 30 14 48 6 60C-4 70 -20 54 -30 30Z" transform="translate(4 8)" fill="#000" opacity=".3"/><path d="M-30 30C-46 -8 -26 -56 4 -58C36 -58 40 -14 24 14C16 30 14 48 6 60C-4 70 -20 54 -30 30Z" fill="#9c3c10"/><path d="M-24 24C-36 -8 -20 -48 4 -50C28 -50 32 -14 18 10C8 30 -12 40 -24 24Z" fill="#cf5f1c"/><path d="M-14 -30Q0 -44 14 -32" stroke="#ffc58a" stroke-width="7" stroke-linecap="round" fill="none" opacity=".7"/></g>`; } return o + at(260, 260, 1.1, `<path d="${wob(30, .15, 7)}" fill="#4d9a3f"/><path d="${wob(18, .2, 7)}" fill="#7cc05a"/>`); };
const cola = () => { let o = `<ellipse cx="264" cy="292" rx="172" ry="166" fill="#000" opacity=".4" filter="url(#b2)"/><circle cx="260" cy="260" r="172" fill="#e9eef0" opacity=".9"/><circle cx="260" cy="260" r="156" fill="#4a160c"/><circle cx="260" cy="260" r="146" fill="#6a2412"/>`; for (let i = 0; i < 7; i++) { const a = i * 2.4, q = Math.sqrt(i / 7) * 92; o += `<g transform="translate(${260 + Math.cos(a) * q} ${260 + Math.sin(a) * q}) rotate(${r(0, 90)})"><rect x="-32" y="-32" width="64" height="64" rx="13" fill="#fff" opacity=".28"/><rect x="-25" y="-25" width="50" height="50" rx="10" fill="#fff" opacity=".22"/><path d="M-20 -8V-20H0" stroke="#fff" stroke-width="5" stroke-linecap="round" fill="none" opacity=".7"/></g>`; } for (let i = 0; i < 30; i++) o += `<circle cx="${260 + r(-95, 95)}" cy="${260 + r(-95, 95)}" r="${r(2, 5)}" fill="#ffd9b0" opacity=".5"/>`; return o; };
const wrap = (inner, s = 520, bg = '') => `<svg xmlns="http://www.w3.org/2000/svg" width="${s}" height="${s}" viewBox="0 0 520 520"><defs><filter id="b" x="-30%" y="-30%" width="160%" height="160%"><feGaussianBlur stdDeviation="4"/></filter><filter id="b2" x="-30%" y="-30%" width="160%" height="160%"><feGaussianBlur stdDeviation="12"/></filter><radialGradient id="slate" cx=".38" cy=".3" r=".9"><stop offset="0" stop-color="#4a3b41"/><stop offset="1" stop-color="#231a1e"/></radialGradient><radialGradient id="sky" cx=".5" cy=".42" r=".8"><stop offset="0" stop-color="#c01a2c"/><stop offset=".55" stop-color="#8c0a18"/><stop offset="1" stop-color="#4d040d"/></radialGradient></defs>${bg}${inner}</svg>`;
(async () => {
	const out = {}; const S = [[7, [0, 1, 3]], [12, [0, 2, 1]], [19, [1, 6, 3]], [7, [4, 5, 0]], [12, [6, 1, 8]], [19, [0, 4, 2]], [12, [7, 1, 0]], [19, [5, 1, 0]], [7, [2, 1, 6]], [12, [4, 9, 1]]];
	S.forEach(([n, k], i) => { seed = 100 + i * 77; out['set' + i] = set(n, k); });
	KINDS.forEach((_, i) => { seed = 900 + i * 31; out['roll' + i] = single(i); });
	for (let i = 0; i < 4; i++) { seed = 500 + i * 13; out['pizza' + i] = pizza(i); }
	seed = 42; out.fries = fries(); out.nuggets = nug(); out.wings = wings(); out.cola = cola(); out.sauce_soy = bowl('#3b130a', '#260b05'); out.sauce_white = bowl('#fbf4e2', '#e3d6b8');
	KINDS.slice(0, 7).forEach((k, i) => { seed = 70 + i; out['one' + i] = at(260, 254, 4.7, roll(...k)); });
	const b = await chromium.launch(), p = await b.newPage(); const fs = require('fs');
	const shot = async (svg, w, file, type) => { const d = await p.evaluate(async ([svg, w, type]) => { const im = new Image(); im.src = 'data:image/svg+xml;base64,' + btoa(unescape(encodeURIComponent(svg))); await im.decode(); const c = document.createElement('canvas'); c.width = c.height = w; c.getContext('2d').drawImage(im, 0, 0, w, w); return c.toDataURL(type, .86); }, [svg, w, type]); fs.writeFileSync(file, Buffer.from(d.split(',')[1], 'base64')); };
	const dir = __dirname + '/../assets/';
	for (const k in out) await shot(wrap(`<g transform="translate(260 250) scale(.93) translate(-260 -260)">${out[k]}</g>`), k.startsWith('one') ? 260 : 480, dir + 'food/' + k + '.webp', 'image/webp');
	seed = 5;
	await shot(wrap(`<circle cx="260" cy="250" r="226" fill="#fff" opacity=".06"/>` + at(260, 256, 4.05, roll('tobiko', ['avo', 'shrimp', 'cuc']), -14), 1024, '<rect width="520" height="520" fill="url(#sky)"/>'), 1024, dir + 'icon.png', 'image/png');
	const names = Object.keys(out); await p.setViewportSize({ width: 1320, height: 900 });
	await p.setContent('<body style="margin:0;background:#f7f4f4;display:grid;grid-template-columns:repeat(9,1fr)">' + [...names.map(n => 'food/' + n + '.webp'), 'icon.png'].map(n => `<img style="width:100%" src="data:image/${n.endsWith('png') ? 'png' : 'webp'};base64,${fs.readFileSync(dir + n).toString('base64')}">`).join(''));
	await p.screenshot({ path: '/tmp/art.png' }); await b.close();
})();
