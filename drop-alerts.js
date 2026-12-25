// Que lanzamiento se lleva el aviso del dia (25 dic 2026). Roblox entrega como mucho 1 aviso por dia por jugador, y
// el bot lo gastaba en el primero que veia: ese dia salio "Gingerbread Pal" (R$ 200) y dos minutos despues la
// Frostfall Valkyrie (R$ 50.000) se quedo sin aviso.
//
// Ahora los lanzamientos esperan en state.dropAlertPending y se avisa del mas caro. Uno grande sale en el acto; uno
// menor espera por si llega algo mejor. En los logs del 9 al 25 dic las tandas seguidas llegaron con 2 a 10 minutos
// de diferencia, asi que 15 min las cubre, y a los de menos de R$ 1.000 se les da una hora.

const MIN = 60 * 1000;
const DAY = 24 * 60 * MIN;
const BIG_PRICE = 10_000;
const MID_PRICE = 1_000;
const MID_WAIT = 15 * MIN;
const SMALL_WAIT = 60 * MIN;
const DAY_END_MARGIN = 10 * MIN; // se avisa antes de medianoche UTC para no gastar el aviso del dia siguiente
const MAX_AGE = 3 * 60 * MIN; // si el envio falla durante horas, ya no es noticia

const utcDay = (ms) => new Date(ms).toISOString().slice(0, 10);

export function alertDueAt(item) {
  const price = item.price ?? 0;
  if (price >= BIG_PRICE) return item.at;
  const dayEnd = (Math.floor(item.at / DAY) + 1) * DAY - DAY_END_MARGIN;
  return Math.max(item.at, Math.min(item.at + (price >= MID_PRICE ? MID_WAIT : SMALL_WAIT), dayEnd));
}

// Suma los lanzamientos de esta corrida a los que esperan y devuelve el que toca avisar ahora, o null.
// Quien envia el aviso marca state.dropAlertLastDay y vacia state.dropAlertPending.
export function pickDropAlert(state, candidates, now = Date.now()) {
  if (state.dropAlertLastDay === utcDay(now)) {
    if (candidates.length > 0) {
      console.log(`Avisos de lanzamiento: ya se mando la tanda de hoy (${utcDay(now)}), se salta`);
    }
    state.dropAlertPending = [];
    return null;
  }

  const waiting = new Map();
  for (const item of [...(state.dropAlertPending ?? []), ...candidates.map((c) => ({ ...c, at: now }))]) {
    if (now - item.at > MAX_AGE) continue;
    if (state.known?.[item.id]?.forSale === false) continue; // se retiro de la venta mientras esperaba
    waiting.set(String(item.id), { ...item, at: waiting.get(String(item.id))?.at ?? item.at });
  }
  state.dropAlertPending = [...waiting.values()].sort((a, b) => (b.price ?? 0) - (a.price ?? 0));

  const best = state.dropAlertPending[0];
  if (!best) return null;
  const waitMs = alertDueAt(best) - now;
  if (waitMs > 0) {
    if (candidates.length > 0) {
      console.log(
        `Avisos de lanzamiento: "${best.name}" (R$ ${best.price}) espera ${Math.ceil(waitMs / MIN)} min por si sale algo mejor`
      );
    }
    return null;
  }
  return best;
}
