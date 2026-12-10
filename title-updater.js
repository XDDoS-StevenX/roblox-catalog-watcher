// Título en vivo del juego (10 dic 2026). Sale Hangout pone "[5 ITEMS OUT]" en su nombre y así se nota en la
// lista de juegos que hoy hay algo nuevo. Aquí el bot cuenta los accesorios nuevos de las últimas 24 h y cambia el
// nombre del lugar raíz con Open Cloud: "Sale Place [3 NEW ITEMS]". Sin novedades vuelve a "Sale Place".
//
// Encendido por defecto; se apaga con la variable LIVE_TITLE=off. LIVE_TITLE_DRY_RUN=true solo escribe en el log lo que haría.
// Necesita el permiso universe.place:write. Las API keys del Creator Hub no lo ofrecen, así que se usa la app OAuth
// (roblox-oauth.js) cuando están ROBLOX_OAUTH_CLIENT_ID/SECRET; si no, se intenta con la API key.
// Roblox responde 409 mientras el lugar está abierto en Team Create: se reintenta en el job siguiente.

const PLACE_ID = "114156549404224";
const HOUR = 60 * 60 * 1000;
const WINDOW = 24 * HOUR;
const MIN_GAP = 30 * 60 * 1000; // no cambiar el nombre más de una vez cada 30 min
const LANA = /\blana['’]?s\s+life\b/i;

export function liveTitleEnabled() {
  return process.env.LIVE_TITLE !== "off";
}

export function liveTitleBase() {
  return (process.env.LIVE_TITLE_BASE || "Sale Place").trim();
}

export function countNewItems(state, isAccessory, now = Date.now()) {
  return Object.entries(state.known ?? {}).filter(([id, item]) => {
    if (!/^\d+$/.test(id) || !item) return false;
    if (item.itemType != null && item.itemType !== "Asset") return false;
    if (item.upcoming || item.nonAccessory || item.loosePiece || item.skippedAsOld || item.purged) return false;
    if (!Number.isFinite(item.firstSeenAt) || item.firstSeenAt <= now - WINDOW || item.firstSeenAt > now) return false;
    if (item.lanasLife || LANA.test(String(item.name ?? ""))) return false;
    return isAccessory(item);
  }).length;
}

export function titleFor(count, base = liveTitleBase()) {
  if (count <= 0) return base;
  const shown = count > 99 ? "99+" : String(count);
  return `${base} [${shown} NEW ITEM${count === 1 ? "" : "S"}]`;
}

export async function updateLiveTitle(state, { apiKey, getAuthHeaders, universeId, save, isAccessory, now = Date.now(), fetchImpl = fetch }) {
  const dryRun = process.env.LIVE_TITLE_DRY_RUN === "true";
  const media = (state.liveTitle ??= {});
  const wanted = titleFor(countNewItems(state, isAccessory, now));
  if (media.current === wanted) return { changed: false, title: wanted };
  // volver al nombre base no espera; subir o bajar el número sí respeta el mínimo entre cambios
  if (wanted !== liveTitleBase() && media.changedAt && now - media.changedAt < MIN_GAP) {
    return { changed: false, title: media.current, waiting: true };
  }
  if (dryRun) {
    console.log(`[Title] (prueba) cambiaría el nombre a "${wanted}"`);
    return { changed: false, title: wanted, dryRun: true };
  }
  if ((!apiKey && !getAuthHeaders) || !universeId) {
    console.warn("[Title] Falta la autorización (OAuth o API key) o UNIVERSE_ID");
    return { changed: false, title: media.current };
  }
  const url = `https://apis.roblox.com/cloud/v2/universes/${universeId}/places/${PLACE_ID}?updateMask=displayName`;
  const res = await fetchImpl(url, {
    method: "PATCH",
    headers: { ...(getAuthHeaders ? await getAuthHeaders() : { "x-api-key": apiKey }), "content-type": "application/json" },
    body: JSON.stringify({ displayName: wanted }),
    signal: AbortSignal.timeout(10_000),
  });
  if (res.status === 409) {
    console.log("[Title] El lugar está abierto en Team Create; se reintenta en el job siguiente");
    return { changed: false, title: media.current, conflict: true };
  }
  if (res.status === 401 || res.status === 403) {
    const detail = await res.text().catch(() => "");
    console.warn(`[Title] HTTP ${res.status}: sin permiso universe.place:write sobre el juego. Roblox dice: ${detail.slice(0, 300)}`);
    return { changed: false, title: media.current, error: res.status };
  }
  if (!res.ok) {
    const text = await res.text().catch(() => "");
    console.error(`[Title] HTTP ${res.status}: ${text.slice(0, 200)}`);
    return { changed: false, title: media.current, error: res.status };
  }
  media.current = wanted;
  media.changedAt = now;
  console.log(`[Title] Nombre del juego: "${wanted}"`);
  await save();
  return { changed: true, title: wanted };
}
