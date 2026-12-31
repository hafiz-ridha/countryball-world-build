// Tunes and animal voices of the new countries: node tools/make_more_sounds.mjs
// Original, synthesised material, so there is nothing to license.
import { mkdirSync, writeFileSync } from 'node:fs';

const RATE = 22050;
const out = new URL('../assets/audio/', import.meta.url);
mkdirSync(out, { recursive: true });

let seed = 7;
const rnd = () => ((seed = (seed * 1664525 + 1013904223) >>> 0) / 4294967296);
const noise = () => rnd() * 2 - 1;
const make = (seconds) => new Float32Array(Math.round(seconds * RATE));

function lowpass(x, hz) {
	const k = 1 - Math.exp((-2 * Math.PI * hz) / RATE);
	let y = 0;
	return x.map((v) => (y += k * (v - y)));
}
const highpass = (x, hz) => { const low = lowpass(x, hz); return x.map((v, i) => v - low[i]); };

// Noise whose end flows into its beginning.
function loopNoise(seconds, shape) {
	const n = Math.round(seconds * RATE), fade = Math.round(0.6 * RATE);
	const long = shape(Float32Array.from({ length: n + fade }, noise));
	const x = long.slice(0, n);
	for (let i = 0; i < fade; i++) {
		const t = i / fade;
		x[i] = x[i] * Math.sqrt(t) + long[n + i] * Math.sqrt(1 - t);
	}
	return x;
}

// Adds a tone; wraps around the end so loops stay seamless.
function tone(x, at, seconds, freq, volume, { attack = 0.005, decay = 4, partials = [[1, 1]] } = {}) {
	const start = Math.round(at * RATE), n = Math.round(seconds * RATE);
	let phase = 0;
	for (let i = 0; i < n; i++) {
		const t = i / RATE;
		phase += (2 * Math.PI * (typeof freq === 'function' ? freq(t / seconds) : freq)) / RATE;
		const envelope = Math.min(t / attack, 1) * Math.exp(-decay * t) * Math.min((n - i) / (0.01 * RATE), 1);
		let v = 0;
		for (const [ratio, gain] of partials) v += Math.sin(phase * ratio) * gain;
		x[(start + i) % x.length] += v * envelope * volume;
	}
}
function hit(x, at, seconds, hz, volume, decay) {
	const burst = lowpass(Float32Array.from({ length: Math.round(seconds * RATE) }, noise), hz);
	const start = Math.round(at * RATE);
	burst.forEach((v, i) => { x[(start + i) % x.length] += v * volume * Math.exp((-decay * i) / RATE); });
}

function save(name, x, peak) {
	let top = 0;
	for (const v of x) top = Math.max(top, Math.abs(v));
	const data = Buffer.alloc(44 + x.length * 2);
	data.write('RIFF', 0); data.writeUInt32LE(36 + x.length * 2, 4); data.write('WAVEfmt ', 8);
	data.writeUInt32LE(16, 16); data.writeUInt16LE(1, 20); data.writeUInt16LE(1, 22);
	data.writeUInt32LE(RATE, 24); data.writeUInt32LE(RATE * 2, 28); data.writeUInt16LE(2, 32); data.writeUInt16LE(16, 34);
	data.write('data', 36); data.writeUInt32LE(x.length * 2, 40);
	x.forEach((v, i) => data.writeInt16LE(Math.round((v / top) * peak * 32767), 44 + i * 2));
	writeFileSync(new URL(name + '.wav', out), data);
}
const single = (seconds, fill) => { const x = make(seconds); fill(x); return x; };
save('cow', single(1.5, (x) => tone(x, 0, 1.4, (t) => 105 + 45 * Math.sin(Math.PI * Math.min(t * 1.3, 1)), 1,
	{ attack: 0.12, decay: 0.7, partials: [[1, 1], [2, 0.8], [3, 0.55], [4, 0.3], [5, 0.2]] })), 0.7);
save('cat', single(0.8, (x) => tone(x, 0, 0.7, (t) => 480 + 330 * Math.sin(Math.PI * Math.pow(t, 0.7)), 1,
	{ attack: 0.06, decay: 1.6, partials: [[1, 1], [2, 0.55], [3, 0.4], [4, 0.12]] })), 0.55);

const PLUCK = [[1, 1], [2, 0.55], [3, 0.35], [4, 0.18], [5, 0.1]], WOOD = [[1, 1], [3.9, 0.25], [9.2, 0.08]], REED = [[1, 1], [2, 0.7], [3, 0.55], [4, 0.4], [5, 0.25], [6, 0.18]], HORN = [[1, 1], [2, 0.5], [3, 0.22], [4, 0.1]], BRASS = [[1, 0.8], [2, 1], [3, 0.8], [4, 0.5], [5, 0.3]];
const note = (base, steps, n) => base * Math.pow(2, (steps[((n % steps.length) + steps.length) % steps.length] + 12 * Math.floor(n / steps.length)) / 12);
const MAJOR = [0, 2, 4, 5, 7, 9, 11], MINOR = [0, 2, 3, 5, 7, 8, 10], HARMONIC = [0, 2, 3, 5, 7, 8, 11], HIJAZ = [0, 1, 4, 5, 7, 8, 10], PENTA = [0, 2, 4, 7, 9], PENTAM = [0, 3, 5, 7, 10], IN = [0, 1, 5, 7, 8], MIXO = [0, 2, 4, 5, 7, 9, 10], THAI = [0, 1.71, 3.43, 5.14, 6.86, 8.57, 10.29];
// One loop: a melody in steps ("." rests, "-" holds), a bass, and drums ("x" low, "o" middle, "k" stick, "s" shaker).
function song(name, { beat, base, scale, tune, voice, decay = 5, attack = 0.004, long = 1, bass, second, drum = '', skin = 95, wobble = 0, pad }) {
	const notes = tune.trim().split(/\s+/), x = make(notes.length * beat);
	notes.forEach((entry, i) => {
		if (entry !== '.' && entry !== '-') {
			let held = 1; while (notes[(i + held) % notes.length] === '-' && held < 16) held++;
			const f = note(base, scale, Number(entry)), length = Math.max(held * beat * long, 0.12);
			tone(x, i * beat, length, wobble ? (t) => f * (1 + wobble * Math.sin(t * length * 36) * Math.min(t * 4, 1)) : f, 0.5, { attack, decay, partials: voice });
			if (second !== undefined) tone(x, i * beat, length, note(base, scale, Number(entry) + second), 0.26, { attack, decay, partials: voice });
		}
		if (bass && i % bass.every === 0) tone(x, i * beat, beat * bass.every * 0.95, note(base / 2, scale, bass.notes[(i / bass.every) % bass.notes.length]), 0.42, { attack: 0.01, decay: bass.decay ?? 2, partials: bass.voice ?? PLUCK });
		if (pad && i % pad.every === 0) for (const p of pad.chord) tone(x, i * beat, beat * pad.every, note(base, scale, p + pad.notes[(i / pad.every) % pad.notes.length]), 0.12, { attack: 0.06, decay: 0.4, partials: REED });
		const hitKind = drum[i % (drum.length || 1)];
		if (hitKind === 'x') tone(x, i * beat, 0.45, (t) => skin * (1 - 0.35 * t), 0.75, { decay: 9, partials: [[1, 1], [1.6, 0.35]] });
		if (hitKind === 'o') tone(x, i * beat, 0.25, (t) => skin * 2.1 * (1 - 0.25 * t), 0.5, { decay: 15, partials: [[1, 1], [1.59, 0.45]] });
		if (hitKind === 'k') hit(x, i * beat, 0.06, 5200, 0.55, 55);
		if (hitKind === 's') hit(x, i * beat, 0.09, 7000, 0.3, 32);
	});
	save(name, x, 0.68);
}
song('taiko', { beat: 0.24, base: 440, scale: IN, tune: '4 - 3 . 4 - 5 - 4 3 2 - . . . . 2 - 3 . 4 - 3 - 2 1 0 - . . . .', voice: HORN, attack: 0.05, decay: 1.2, long: 1, wobble: 0.006, drum: 'x..xo.x.x.xxoko.', skin: 72 });
song('janggu', { beat: 0.22, base: 294, scale: PENTA, tune: '4 - 5 6 - 5 4 - 3 2 - . 3 - 4 5 - 4 3 - 2 0 - .', voice: PLUCK, decay: 3.4, wobble: 0.008, drum: 'x.kxokx.ko.k', skin: 88 });
song('ranat', { beat: 0.17, base: 262, scale: THAI, tune: '4 5 7 5 4 5 4 2 1 2 4 2 1 2 1 0 2 4 5 7 8 7 5 4 5 4 2 1 0 1 0 .', voice: WOOD, decay: 7, second: -7, drum: 'k...o...k...x.o.', skin: 120 });
song('erhu', { beat: 0.3, base: 294, scale: PENTA, tune: '5 - - 6 7 - 6 5 4 - - 3 4 - - . 2 - 3 4 5 - 4 3 2 - 1 2 0 - - .', voice: REED, attack: 0.07, decay: 0.5, long: 1.02, wobble: 0.009, bass: { every: 4, notes: [0, 2, 3, 0], voice: PLUCK }, drum: 'k.......s.......', skin: 100 });
song('saz', { beat: 0.17, base: 220, scale: HIJAZ, tune: '4 4 5 4 3 2 3 . 4 5 6 5 4 3 2 . 2 3 4 3 2 1 2 . 3 2 1 2 0 0 0 .', voice: PLUCK, decay: 5.5, bass: { every: 4, notes: [0] }, drum: 'x.o.xoo.', skin: 92 });
song('marimba', { beat: 0.17, base: 196, scale: PENTA, tune: '5 . 7 5 . 8 7 . 5 . 4 5 . 3 4 . 2 . 4 2 . 5 4 . 3 . 2 3 . 0 2 .', voice: WOOD, decay: 6, second: 2, bass: { every: 8, notes: [0, 3, 1, 3], voice: WOOD, decay: 2.5 }, drum: 'x.s.o.s.', skin: 84 });
song('pipes', { beat: 0.2, base: 233, scale: MIXO, tune: '4 - 5 4 2 - 4 - 7 - 6 5 4 - 2 - 1 - 2 4 5 - 4 2 4 5 4 2 0 - - -', voice: REED, attack: 0.02, decay: 0.25, long: 1.02, pad: { every: 8, chord: [-7, -3], notes: [0, 0, 0, 0] }, drum: 'xkkokkok', skin: 150 });
song('accordion', { beat: 0.19, base: 262, scale: MINOR, tune: '4 - - 5 4 3 4 - - 2 - - 3 - - 4 3 2 1 - - . . . 2 - - 3 4 5 4 - - 2 - - 1 2 3 2 1 0 0 - - . . .', voice: REED, attack: 0.03, decay: 0.7, long: 0.98, wobble: 0.004, pad: { every: 3, chord: [0, 2], notes: [0, -3, 0, -3] }, bass: { every: 6, notes: [0, 3, 4, 0] } });
song('mandolin', { beat: 0.13, base: 330, scale: MINOR, tune: '4 4 4 5 4 3 2 2 2 3 2 1 0 0 0 1 2 3 4 - - . . . 3 3 3 4 3 2 1 1 1 2 1 0 -1 -1 0 1 0 -1 0 - - . . .', voice: PLUCK, decay: 8, bass: { every: 6, notes: [0, 3, 0, 4, 3, 0, 4, 0] }, drum: 's.kk.k', skin: 110 });
song('alphorn', { beat: 0.42, base: 131, scale: MAJOR, tune: '0 - 4 - 7 - - 9 8 - 7 - 4 - - . 4 - 7 - 9 - 8 7 9 - 7 - - - - .', voice: HORN, attack: 0.09, decay: 0.35, long: 1.05, wobble: 0.003, second: -7 });
song('banjo', { beat: 0.125, base: 294, scale: MAJOR, tune: '0 2 4 7 4 2 9 7 4 2 0 2 4 5 4 2 3 5 7 9 7 5 3 5 4 2 1 -3 0 2 0 .', voice: PLUCK, decay: 9, bass: { every: 8, notes: [0, 0, 3, 4] }, drum: 'x.k.x.k.', skin: 78 });
song('fiddle', { beat: 0.15, base: 294, scale: MAJOR, tune: '4 7 9 7 8 7 5 4 3 5 7 5 6 5 4 2 4 7 9 7 8 9 11 9 8 7 6 5 7 - 7 .', voice: REED, attack: 0.02, decay: 1.6, long: 1, wobble: 0.003, bass: { every: 4, notes: [0, 3, 0, 4] }, drum: 'x.k.', skin: 90 });
song('mariachi', { beat: 0.17, base: 294, scale: MAJOR, tune: '4 - 4 5 - 4 7 - - 6 - 5 4 - 4 3 - 2 1 - - . . . 3 - 3 4 - 3 6 - - 5 - 4 3 - 2 1 - 1 0 - - . . .', voice: BRASS, attack: 0.025, decay: 1.4, second: 2, bass: { every: 3, notes: [0, 4] }, drum: '.kk', skin: 100 });
song('samba', { beat: 0.125, base: 330, scale: MAJOR, tune: '4 . 4 5 . 4 2 . 4 . 7 . 5 4 . . 3 . 3 4 . 3 1 . 2 . 4 . 2 0 . .', voice: PLUCK, decay: 8, bass: { every: 8, notes: [0, 4, 1, 4] }, drum: 'skoxsskxsokxskox', skin: 68 });
song('bandoneon', { beat: 0.26, base: 220, scale: HARMONIC, tune: '4 . 4 5 4 - 3 2 3 . 3 4 3 - 2 1 2 . 2 3 4 - 6 7 6 5 4 3 2 1 0 .', voice: REED, attack: 0.012, decay: 1.8, long: 0.9, wobble: 0.003, bass: { every: 2, notes: [0, 4, 0, 2, 3, 0, 4, 0], decay: 6 }, pad: { every: 4, chord: [0, 2], notes: [0, -3, 0, -3] } });
song('guitar', { beat: 0.2, base: 247, scale: PENTA, tune: '0 2 4 5 4 2 4 . 5 7 5 4 2 4 2 . 0 2 4 5 7 5 4 . 2 4 2 1 0 - . .', voice: PLUCK, decay: 3.6, bass: { every: 4, notes: [0, 3, 4, 0] }, drum: 'x...k...', skin: 85 });
// Drone with a breathing pulse and clap sticks.
save('didgeridoo', (() => {
	const seconds = 9.6, x = make(seconds);
	for (let i = 0; i < 24; i++) tone(x, i * 0.4, 0.52, (t) => 73 * (1 + 0.012 * Math.sin(t * 14)), [1, 0.6, 0.8, 0.55][i % 4], { attack: 0.05, decay: 1.6, partials: [[1, 1], [2, 0.5], [3, i % 4 === 0 ? 0.9 : 0.35], [5, i % 4 === 2 ? 0.7 : 0.15], [7, 0.2]] });
	for (let i = 0; i < 12; i++) { tone(x, i * 0.8, 0.12, 1250, 0.4, { decay: 32, partials: WOOD }); if (i % 4 === 3) tone(x, (i + 0.5) * 0.8, 0.12, 1250, 0.3, { decay: 32, partials: WOOD }); }
	return x;
})(), 0.68);
const bark = (x, at, f) => { tone(x, at, 0.2, (t) => f * (1.25 - 0.55 * t), 1, { attack: 0.012, decay: 9, partials: [[1, 1], [2, 0.8], [3, 0.6], [4, 0.35]] }); hit(x, at, 0.1, 1800, 0.5, 30); };
save('dog', (() => { const x = make(1); bark(x, 0, 330); bark(x, 0.36, 350); return x; })(), 0.6);
save('sheep', (() => { const x = make(1.2); tone(x, 0, 1.0, (t) => 340 * (1 + 0.05 * Math.sin(t * 58)) - 60 * t, 1, { attack: 0.06, decay: 1.4, partials: REED }); return x; })(), 0.5);
save('elephant', (() => { const x = make(1.8); tone(x, 0, 1.6, (t) => 420 + 260 * Math.sin(Math.PI * Math.min(t * 1.3, 1)) + 14 * Math.sin(t * 110), 1, { attack: 0.1, decay: 0.7, partials: BRASS }); return x; })(), 0.5);
save('bird', (() => { const x = make(1.1); [0, 0.22, 0.5, 0.66].forEach((at, i) => tone(x, at, 0.16, (t) => 1900 + 700 * Math.sin(Math.PI * t) + i * 120, 0.8, { attack: 0.02, decay: 6, partials: [[1, 1], [2, 0.2]] })); return x; })(), 0.45);
save('seal', (() => { const x = make(1.2); [0, 0.42].forEach((at) => tone(x, at, 0.36, (t) => 290 - 70 * t + 16 * Math.sin(t * 90), 1, { attack: 0.03, decay: 3.5, partials: REED })); return x; })(), 0.5);
save('crossing', (() => { const x = make(1.2); [0, 0.6].forEach((at, i) => tone(x, at, 0.55, i ? 700 : 760, 0.9, { decay: 6, partials: [[1, 1], [2.4, 0.5], [3.8, 0.25]] })); return x; })(), 0.5);
save('ship', (() => { const x = make(3); tone(x, 0, 2.7, 104, 1, { attack: 0.2, decay: 0.5, partials: BRASS }); tone(x, 0.05, 2.7, 131, 0.7, { attack: 0.2, decay: 0.5, partials: BRASS }); return x; })(), 0.6);
console.log('more sounds written');
