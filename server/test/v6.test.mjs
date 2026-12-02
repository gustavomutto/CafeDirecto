// Pruebas v3.3: aviso de versión nueva de la app (GET /app/version).
import { createRequire } from 'node:module';
const require = createRequire(import.meta.url);
const U = require('../src/services/appUpdate.js');

const B = process.env.API_URL || 'http://localhost:3999'; let ok = 0, fail = 0;
const check = (c, m) => { c ? ok++ : (fail++, console.log('FAIL', m)); };
const fakeGitHub = (body, status = 200) => async () => ({ ok: status < 400, status, json: async () => body });

// Comparar versiones
check(U.compareVersions('3.2.0', '3.3.0') < 0, '3.2.0 < 3.3.0');
check(U.compareVersions('3.10.0', '3.9.9') > 0, '3.10.0 > 3.9.9 (numérico, no texto)');
check(U.compareVersions('3.3', '3.3.0') === 0, '3.3 == 3.3.0');
check(U.clean('v3.3.0') === '3.3.0' && U.clean('basura') === null, 'limpia la etiqueta');

// Release con APK → se avisa
U.resetCache();
let rel = await U.latestRelease({ fetchImpl: fakeGitHub({ tag_name: 'v3.3.0', published_at: '2026-12-02T16:00:00Z',
  assets: [{ name: 'CafeDirecto.apk', browser_download_url: 'https://github.com/x/y/releases/download/v3.3.0/CafeDirecto.apk' }] }) });
check(rel && rel.version === '3.3.0' && rel.url.endsWith('/v3.3.0/CafeDirecto.apk'), 'release con APK');

// Release recién publicado sin APK todavía → no se avisa
U.resetCache();
rel = await U.latestRelease({ fetchImpl: fakeGitHub({ tag_name: 'v3.4.0', assets: [] }) });
check(rel === null, 'sin APK todavía no se avisa');

// GitHub caído → se usa lo último conocido
U.resetCache();
await U.latestRelease({ fetchImpl: fakeGitHub({ tag_name: 'v3.3.0', assets: [{ name: 'CafeDirecto.apk', browser_download_url: 'u' }] }), now: 0 });
rel = await U.latestRelease({ fetchImpl: fakeGitHub({}, 503), now: 60 * 60 * 1000 });
check(rel && rel.version === '3.3.0', 'GitHub caído: última conocida');

// La API responde aunque no pueda consultar GitHub (en las pruebas no hay internet)
const r = await fetch(B + '/app/version'); const j = await r.json();
check(r.status === 200 && 'latest' in j && 'minimum' in j && typeof j.url === 'string' && j.url.includes('CafeDirecto.apk'), 'GET /app/version');

console.log('ok', ok, 'fail', fail); process.exitCode = fail ? 1 : 0;
