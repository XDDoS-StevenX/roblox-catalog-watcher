// Qué objeto merece el video de hoy y si sus datos siguen siendo ciertos. Sin red: se prueba en pruebas.mjs.
import { thumbnailItemFlags } from "../thumbnail-updater.js";

const HORA = 60 * 60 * 1000;
export const ESPERA_ENTRE_VIDEOS = 20 * HORA; // como mucho uno al día
const ENTRE_INTENTOS = 50 * 60 * 1000; // si uno falla, se le da tiempo a lo que esté caído
// Ya publicados a mano: el estado de los videos no los conoce.
const A_MANO = new Set(["113717396025516"]); // Frostfall Valkyrie, 25 dic 2026
const NOVEDAD = 48 * HORA;
const REPOSO = 20 * 60 * 1000; // el catálogo cambia mucho en los primeros minutos
const INTENTOS = 3;
export const PRECIO_MINIMO = 1000;
const PRECIO_ABSURDO = 1_000_000_000; // hay reventas a 9.999.999.999 que nadie va a pagar
export const PERSONAJES = ["noob", "bacon", "red", "guest", "gray"];

const esAccesorio = (it) => Number(it.assetTypeId) === 8 || / Accessory$/.test(it.assetTypeName ?? "");
const fecha = (it) => (it.returning ? it.relistedAt : it.firstSeenAt);

export function candidatos(state, videos, ahora = Date.now()) {
  return Object.entries(state.known ?? {})
    .filter(([id, it]) => {
      if (!/^\d+$/.test(id) || !it || (it.itemType != null && it.itemType !== "Asset") || !esAccesorio(it)) return false;
      if (it.upcoming || it.nonAccessory || it.loosePiece || it.skippedAsOld || it.purged) return false;
      const edad = ahora - fecha(it);
      if (!(edad >= REPOSO && edad <= NOVEDAD)) return false;
      const { lanasLife, eventPrize } = thumbnailItemFlags(it);
      if (lanasLife || eventPrize) return false;
      if (!(it.forSale === true || it.forSale === "inferred") && !it.isLimited) return false;
      if (!(it.isLimited || Number(it.price) >= PRECIO_MINIMO)) return false;
      return !videos.hechos?.[id] && !A_MANO.has(id) && (videos.intentos?.[id] ?? 0) < INTENTOS;
    })
    .map(([id, it]) => ({ id, ...it }))
    // Primero los Limited, después los clásicos que vuelven, después el precio.
    .sort((a, b) => Number(b.isLimited ?? 0) - Number(a.isLimited ?? 0) || Number(b.returning ?? 0) - Number(a.returning ?? 0) || (b.price ?? 0) - (a.price ?? 0));
}

export function tocaVideo(videos, ahora = Date.now()) {
  return ahora - (videos.ultimo ?? 0) >= ESPERA_ENTRE_VIDEOS && ahora - (videos.intento ?? 0) >= ENTRE_INTENTOS;
}

// Con los datos en vivo del catálogo: qué tipo de historia es, o por qué no se puede contar.
export function clasificar(vivo, vuelve = false) {
  const limitado = (vivo.itemRestrictions ?? []).some((r) => /limited/i.test(r));
  const reventa = vivo.lowestResalePrice || vivo.lowestPrice;
  if (vivo.creatorName !== "Roblox" || vivo.creatorTargetId !== 1) return { no: "no es de Roblox" };
  if (limitado && vivo.totalQuantity > 0 && vivo.hasResellers && reventa > 0 && reventa < PRECIO_ABSURDO) return { tipo: "limited" };
  if (vivo.isOffSale || /off\s*sale/i.test(vivo.priceStatus ?? "")) return { no: "ya no está a la venta" };
  if (!(vivo.price > 0)) return { no: "no tiene precio" };
  if (limitado && vivo.totalQuantity > 0 && vivo.unitsAvailableForConsumption === 0) return { no: "agotado y sin reventa" };
  return { tipo: vuelve ? "returning" : "new" };
}

// Lo que dice el video contra el catálogo de este momento. Devuelve los motivos para no publicarlo.
export function comprobar(datos, vivo) {
  const { item, kind } = datos, motivos = [], ahora = clasificar(vivo, kind === "returning");
  if (ahora.no) motivos.push(ahora.no);
  else if (ahora.tipo !== kind) motivos.push(`cambió de ${kind} a ${ahora.tipo}`);
  if (vivo.name?.trim() !== item.name) motivos.push("cambió de nombre");
  if (vivo.price !== item.price) motivos.push(`el precio pasó de ${item.price} a ${vivo.price}`);
  if (kind === "limited") {
    const reventa = vivo.lowestResalePrice || vivo.lowestPrice;
    // La reventa se mueve a cada rato: se acepta un 3 %.
    if (!(Math.abs(reventa - item.lowestPrice) <= item.lowestPrice * 0.03)) motivos.push(`la reventa pasó de ${item.lowestPrice} a ${reventa}`);
    if (vivo.totalQuantity !== item.quantity) motivos.push("cambió la cantidad de copias");
  }
  return motivos;
}

// Ni el cielo del video anterior ni ninguno de los dos últimos personajes.
export function elegirPersonaje(id, videos) {
  const libres = PERSONAJES.filter((p) => !(videos.personajes ?? []).slice(-2).includes(p));
  return libres[Number(BigInt(id) % BigInt(libres.length))];
}

// "en", "es", "en,es" (dos videos) o "both" (uno, con los dos textos).
export function versiones(texto = "en") {
  const lista = texto.split(",").map((s) => s.trim().toLowerCase()).filter(Boolean);
  const malas = lista.filter((v) => !["en", "es", "both"].includes(v));
  if (malas.length || !lista.length) throw new Error(`VIDEOS_IDIOMAS no válido: "${texto}". Usa en, es, "en,es" o both.`);
  return [...new Set(lista)].map((v) => ({ nombre: v, lang: v === "es" ? "es" : "en", subtitles: v === "both" ? "both" : "one" }));
}

export function textoDelPost(datos, guion) {
  const es = guion.lang === "es";
  const gancho = guion.lines[0].words.map((w) => w.text).join(" ");
  const cierre = es ? "Entérate de los sombreros nuevos y pruébatelos gratis en Sale Place." : "See new hats as they drop and try them on free in Sale Place.";
  const etiquetas = es ? "#roblox #robloxespañol #sombrerosroblox #saleplace" : "#roblox #robloxhats #robloxitems #saleplace";
  return `${datos.item.name}. ${gancho}\n${cierre}\n${etiquetas}`;
}
