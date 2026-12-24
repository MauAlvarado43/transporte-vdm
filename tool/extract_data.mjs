// Extracts the data embedded in the original HTML map into app assets.
// Usage: node tool/extract_data.mjs <Transporte-Valle-de-Mexico.html> assets/data
//
// Writes:
//  - lines.json  : lines, trips, stations and precomputed metadata
//                  (order, color, chip text, title, endpoints).
//  - labels.json : name table plus label data for parks, places and municipalities.
//  - base.bin    : geometry (parks/water, borders, streets) as 32-bit integers.
import fs from 'fs';
import zlib from 'zlib';

const [, , src, out] = process.argv;
const rows = fs.readFileSync(src, 'utf8').split('\n');
const dRow = rows.find(r => r.startsWith('const D='));
const D = JSON.parse(dRow.slice(dRow.indexOf('{'), dRow.lastIndexOf('}') + 1));
const blobRow = rows.find(r => r.includes('async function startup'));
const [[land, places, borders, adm, roads], details] = [...blobRow.matchAll(/unpack\('([^']+)'\)/g)]
  .map(m => JSON.parse(zlib.gunzipSync(Buffer.from(m[1], 'base64')).toString()));

// ---- Line metadata (same logic as the HTML) ----
const modes = { M: 'Metro', B: 'Metrobús', X: 'Mexibús', L: 'Tren Ligero', C: 'Cablebús', T: 'Trolebús', S: 'Tren Suburbano' };
const prefix = { M: 'M', B: 'MB', X: 'MX', L: 'TL', C: 'CB', T: 'T', S: 'S' };
const colors = { S: 'a32345 742755', M: 'e9498c 0666bb 958203 4caea9 f2c716 cf2926 e66c0d 00885b 643d32 b99044 9d3894 127c6c', B: 'bf2033 822b92 768a0b e78a14 274582 ce477c 226446', X: '14844b 0e795e d32757 a4244c 008dc5 087887 d88600', L: '7149b7', C: '009abd 007b92 008d9b', T: '1d67aa 24509d 146793 324ba0 2861a5 245185 0b6197 3754b0 235391 28689a 15499c 234180 116092 235aaa 24548e' };
const keys = Object.keys(modes).flatMap(m => Object.keys(D).filter(k => k[0] == m).sort((a, b) => a.slice(1).localeCompare(b.slice(1), 'es', { numeric: true })));
const title = k => k == 'S1' ? 'Suburbano a Cuautitlán' : k == 'S2' ? 'Suburbano al AIFA' : modes[k[0]] + ' ' + k.slice(1);
const code = k => k == 'S2' ? 'SA' : k == 'MA' ? 'M·A' : k == 'MB' ? 'M·B' : prefix[k[0]] + k.slice(1);
const short = k => k == 'S1' ? 'Cuautitlán' : k == 'S2' ? 'AIFA' : k.slice(1);
const fixedEnds = { 'B4': 'Buenavista · AICM · Alameda Oriente', 'B7': 'Indios Verdes / La Villa – Campo Marte', 'C2': 'Constitución de 1917 – Santa Marta', 'C1': 'Indios Verdes – Cuautepec / Tlalpexco', 'T8': 'Circuito Politécnico', 'T5': 'San Felipe de Jesús – Hidalgo / La Diana', 'T0': 'Chapultepec – C.U. · El Chapulín', 'L1': 'Tasqueña – Xochimilco · El Ajolote' };
const ends = k => fixedEnds[k] || D[k][0].s[0][0] + ' – ' + D[k][0].s.at(-1)[0];
const lines = keys.map(k => {
  const m = k[0], i = Object.keys(D).filter(x => x[0] == m).length && keys.filter(x => x[0] == m).indexOf(k);
  return {
    k, m, title: title(k), code: code(k), short: short(k), ends: ends(k),
    color: colors[m].split(' ')[i],
    darkText: ['M4', 'M5', 'M12', 'B4', 'X4'].includes(k),
    trips: D[k].map(v => ({ v: v.v || null, s: v.s, p: v.p })),
  };
});
fs.writeFileSync(out + '/lines.json', JSON.stringify({ modes, lines }));

// ---- Name table ----
const names = [], nameIdx = new Map();
const nid = n => { if (!n) return -1; if (!nameIdx.has(n)) { nameIdx.set(n, names.length); names.push(n) } return nameIdx.get(n) };

// ---- Binary geometry ----
// Section: u32 n, n × [i32 cls, i32 name, i32 start, i32 len], u32 total, total × i32 coords
const landSorted = [...land].sort((a, b) => b[2] - a[2]);
const sections = [
  landSorted.map(([c, n, , , a]) => [c, nid(n), a]),
  borders.map(([c, a]) => [c, -1, a]),
  [...roads, ...details].map(([c, n, a]) => [c, nid(n), a]),
];
const chunks = [Buffer.from('CDMB'), u32(1)];
for (const sec of sections) {
  let total = 0;
  const head = Buffer.alloc(4 + sec.length * 16);
  head.writeUInt32LE(sec.length, 0);
  sec.forEach(([c, n, a], i) => { const o = 4 + i * 16; head.writeInt32LE(c, o); head.writeInt32LE(n, o + 4); head.writeInt32LE(total, o + 8); head.writeInt32LE(a.length, o + 12); total += a.length });
  const coords = Buffer.alloc(total * 4); let o = 0;
  for (const [, , a] of sec) for (const v of a) { coords.writeInt32LE(Math.round(v), o); o += 4 }
  chunks.push(head, u32(total), coords);
}
fs.writeFileSync(out + '/base.bin', Buffer.concat(chunks));
function u32(v) { const b = Buffer.alloc(4); b.writeUInt32LE(v); return b }

fs.writeFileSync(out + '/labels.json', JSON.stringify({
  names,
  land: landSorted.map(([c, n, size, p]) => [size, p[0], p[1]]),
  places, adm,
}));
console.log('ok', keys.length, 'lines;', names.length, 'names');
