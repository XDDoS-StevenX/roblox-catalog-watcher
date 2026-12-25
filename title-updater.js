// Título en vivo del juego (10 dic 2026). Sale Hangout pone "[5 ITEMS OUT]" en su nombre y así se nota en la
// lista de juegos que hoy hay algo nuevo. Aquí el bot cuenta los accesorios nuevos de las últimas 24 h y cambia el
// nombre del lugar raíz con Open Cloud: "Sale Place [3 NEW ITEMS]". Sin novedades vuelve a "Sale Place".
//
// (25 dic 2026) Apagado por defecto: Steven eligio dejar solo "Sale Place". Apagado, el bot quita la etiqueta que
// hubiera puesto y no vuelve a tocar el nombre. Se enciende con la variable LIVE_TITLE=on. LIVE_TITLE_DRY_RUN=true solo escribe en el log lo que haría.
// Evento: variables LIVE_TITLE_EVENT ("PLUS DAYS") y LIVE_TITLE_EVENT_UNTIL ("2026-12-15") -> "Sale Place [PLUS DAYS] [3 NEW ITEMS]".
// Necesita el permiso universe.place:write. Las API keys del Creator Hub no lo ofrecen, así que se usa la app OAuth
// (roblox-oauth.js) cuando están ROBLOX_OAUTH_CLIENT_ID/SECRET; si no, se intenta con la API key.
// Roblox responde 409 mientras el lugar está abierto en Team Create: se reintenta en el job siguiente.

import { thumbnailItemFlags } from "./thumbnail-updater.js";

const PLACE_ID = "114156549404224";
const HOUR = 60 * 60 * 1000;
const WINDOW = 24 * HOUR;
const MIN_GAP = 30 * 60 * 1000; // no cambiar el nombre más de una vez cada 30 min
const LANA = /\blana['’]?s\s+life\b/i;

export function liveTitleEnabled() {
  return process.env.LIVE_TITLE === "on";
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
    // Solo lo que vale la pena: a la venta y con precio. Fuera de venta, gratis y premios de evento no cuentan.
    if (!(item.forSale === true || item.forSale === "inferred")) return false;
    if (!(Number(item.price) > 0)) return false;
    if (thumbnailItemFlags(item).eventPrize) return false;
    return isAccessory(item);
  }).length;
}

// Evento de Roblox (Plus Days, Black Friday...): no hay API pública con sus fechas, así que se pone a mano con las
// variables del repo LIVE_TITLE_EVENT ("PLUS DAYS") y, opcional, LIVE_TITLE_EVENT_UNTIL ("2026-12-15", último día, UTC).
export function activeEvent(now = Date.now()) {
  const name = String(process.env.LIVE_TITLE_EVENT || "").replace(/[\[\]]/g, "").trim().toUpperCase().slice(0, 24);
  if (!name) return "";
  const until = String(process.env.LIVE_TITLE_EVENT_UNTIL || "").trim();
  if (/^\d{4}-\d{2}-\d{2}$/.test(until) && now >= Date.parse(`${until}T00:00:00Z`) + 24 * HOUR) return "";
  return name;
}

const MAX_NAME = 50;

export function titleFor(count, base = liveTitleBase(), event = "") {
  const tags = [];
  if (event) tags.push(`[${event}]`);
  if (count > 0) {
    const shown = count > 99 ? "99+" : String(count);
    tags.push(`[${shown} NEW ITEM${count === 1 ? "" : "S"}]`);
  }
  let title = [base, ...tags].join(" ");
  if (title.length > MAX_NAME && event && count > 0) {
    title = `${base} [${event}] [${count > 99 ? "99+" : count} NEW]`;
  }
  if (title.length > MAX_NAME) title = event ? `${base} [${event}]` : base;
  return title;
}

export async function updateLiveTitle(state, { apiKey, getAuthHeaders, universeId, save, isAccessory, now = Date.now(), fetchImpl = fetch }) {
  const dryRun = process.env.LIVE_TITLE_DRY_RUN === "true";
  const media = (state.liveTitle ??= {});
  const enabled = liveTitleEnabled();
  if (!enabled && !media.current) return { changed: false }; // el bot nunca cambio el nombre: no hay nada que quitar
  const event = enabled ? activeEvent(now) : "";
  const wanted = titleFor(enabled ? countNewItems(state, isAccessory, now) : 0, liveTitleBase(), event);
  if (media.current === wanted) return { changed: false, title: wanted };
  // volver al nombre base o cambiar de evento no espera; subir o bajar el número sí respeta el mínimo entre cambios
  const sameEvent = (media.event ?? "") === event;
  if (sameEvent && wanted !== titleFor(0, liveTitleBase(), event) && media.changedAt && now - media.changedAt < MIN_GAP) {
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
  media.event = event;
  media.changedAt = now;
  console.log(`[Title] Nombre del juego: "${wanted}"`);
  await save();
  return { changed: true, title: wanted };
}
