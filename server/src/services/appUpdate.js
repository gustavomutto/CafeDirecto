// ¿Hay una versión nueva de la app? La app lo pregunta al abrirse (GET /app/version).
//
// La última versión sale sola del último Release de GitHub que ya tenga el APK adjunto
// (se consulta cada 15 minutos). Así, publicar un Release basta para que las apps avisen.
//
// Variables opcionales en Railway:
//   APP_MIN_VERSION    versión mínima que puede seguir usándose (p. ej. 3.3.0). Las anteriores
//                      deben actualizar sí o sí (para cambios que rompen la compatibilidad).
//   APP_LATEST_VERSION fija la última versión a mano (si no se quiere usar GitHub).
//   APP_DOWNLOAD_URL   enlace de descarga (por defecto, el APK del último Release).
//   APP_RELEASES_REPO  repositorio de GitHub (por defecto gustavomutto/CafeDirecto).
const REPO = process.env.APP_RELEASES_REPO || 'gustavomutto/CafeDirecto';
const ASSET = 'CafeDirecto.apk';
const CACHE_MS = 15 * 60 * 1000;

const clean = (v) => {
  const m = String(v || '').trim().replace(/^v/i, '').match(/^\d+(\.\d+){0,2}/);
  return m ? m[0] : null;
};

/** Compara versiones tipo 3.10.2: negativo si a < b, 0 si son iguales, positivo si a > b. */
function compareVersions(a, b) {
  const pa = String(a).split('.').map((n) => parseInt(n, 10) || 0);
  const pb = String(b).split('.').map((n) => parseInt(n, 10) || 0);
  for (let i = 0; i < 3; i++) {
    const d = (pa[i] || 0) - (pb[i] || 0);
    if (d !== 0) return d;
  }
  return 0;
}

let cache = { at: 0, value: null };

/** Último Release de GitHub con el APK adjunto (o null si no hay o no se pudo consultar). */
async function latestRelease({ fetchImpl = fetch, now = Date.now() } = {}) {
  if (cache.value && now - cache.at < CACHE_MS) return cache.value;
  try {
    const r = await fetchImpl(`https://api.github.com/repos/${REPO}/releases/latest`, {
      headers: { 'User-Agent': 'CafeDirecto-API', Accept: 'application/vnd.github+json' },
      signal: AbortSignal.timeout(8000),
    });
    if (!r.ok) throw new Error(`GitHub respondió ${r.status}`);
    const rel = await r.json();
    const apk = (rel.assets || []).find((a) => a.name === ASSET);
    const version = clean(rel.tag_name);
    // Un Release recién publicado aún no tiene el APK (se compila en ~10 min): todavía no se avisa.
    const value = apk && version ? { version, url: apk.browser_download_url, publishedAt: rel.published_at } : null;
    cache = { at: now, value };
    return value;
  } catch (e) {
    console.warn('No se pudo consultar la última versión en GitHub:', e.message);
    return cache.value; // la última conocida, si había
  }
}

/** Lo que responde GET /app/version. */
async function versionInfo(opts) {
  const manual = clean(process.env.APP_LATEST_VERSION);
  const rel = manual ? null : await latestRelease(opts);
  const latest = manual || rel?.version || null;
  const url = process.env.APP_DOWNLOAD_URL || rel?.url || `https://github.com/${REPO}/releases/latest/download/${ASSET}`;
  return { latest, minimum: clean(process.env.APP_MIN_VERSION), url, publishedAt: rel?.publishedAt || null };
}

const resetCache = () => { cache = { at: 0, value: null }; };

module.exports = { versionInfo, latestRelease, compareVersions, clean, resetCache };
