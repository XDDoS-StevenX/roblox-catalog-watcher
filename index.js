import "dotenv/config";
import fs from "node:fs/promises";
import path from "node:path";
import http from "node:http";
import { checkNews } from "./news-watcher.js";
import { dailyMediaEnabled, thumbnailItemFlags, updateDailyMedia } from "./thumbnail-updater.js";
import { liveTitleEnabled, updateLiveTitle } from "./title-updater.js";
import { pickDropAlert } from "./drop-alerts.js";
import { oauthConfigured, getAccessToken, keepOAuthAlive } from "./roblox-oauth.js";

const {
  ROBLOX_API_KEY,
  UNIVERSE_ID,
  MESSAGING_TOPIC = "ItemCatalogUpdate",
  DISCORD_WEBHOOK_URL,
  // Opcional. ID del rol de Discord a mencionar en cada notificacion (clic
  // derecho en el rol con "Modo desarrollador" activado -> Copiar ID). Si
  // no se define, los mensajes salen sin mencion, igual que antes.
  DISCORD_ROLE_ID,
  // Legacy: query unico (accesorios). Se sigue soportando si no defines los
  // nuevos CATALOG_QUERY_ACCESSORIES / CATALOG_QUERY_BUNDLES, para no romper
  // el secret que ya tenias guardado.
  CATALOG_QUERY,
  // Nuevos: queries separados por categoria. Se fusionan en cada tick sin
  // duplicar items (por id). Si CATALOG_QUERY_ACCESSORIES no esta definido,
  // se usa CATALOG_QUERY como fallback para esa categoria.
  CATALOG_QUERY_ACCESSORIES,
  CATALOG_QUERY_BUNDLES,
  // Opcional (julio 2026). Query nueva contra el endpoint v2 del catalogo
  // (descubierto capturando la request real de la pagina web con
  // DevTools). Corre en paralelo a las de v1 de arriba -- ver comentario
  // junto a SEARCH_URL_V2 mas abajo para el contexto completo. Formato
  // de ejemplo (parametros v2, distintos a los de v1):
  // "taxonomy=XXXXXXXXXX&creatorName=Roblox&salesTypeFilter=1&sortType=3&includeNotForSale=true&limit=120"
  CATALOG_QUERY_V2_BROAD,
  // Opcional (julio 2026). Igual que CATALOG_QUERY_V2_BROAD pero con la
  // taxonomy especifica de Bundles ("Characters", id kfHzJwaNYM8s2CWRqYUhRa)
  // -- confirmado con DevTools que bundles usa una taxonomy DISTINTA a la
  // de accesorios/backgrounds, asi que no hay un query v2 "universal" que
  // cubra todas las categorias con un solo taxonomy id; hace falta una
  // query v2 por categoria, igual que en v1.
  CATALOG_QUERY_BUNDLES_V2,
  POLL_INTERVAL_MS = "45000",
  MAX_PAGES = "3",
  // Precio (R$) desde el cual un item se marca como "alto valor" para el
  // panel de items destacados en el juego. Se manda al game via el campo
  // "isHighValue" en cada payload de MessagingService.
  FEATURED_MIN_PRICE = "1000",
  // Opcional. Si se definen ambas, el estado se guarda en Upstash Redis
  // (capa gratuita, sin tarjeta) en vez de en el archivo local — asi
  // sobrevive a redeploys/restarts de Render, que tienen filesystem
  // efimero. Se consiguen en https://console.upstash.com -> tu database
  // -> "REST API" (URL y token, no el endpoint de Redis normal).
  UPSTASH_REDIS_REST_URL,
  UPSTASH_REDIS_REST_TOKEN,
  // Integracion Rolimons (opcional). Si no estan definidas las 3, esta
  // fuente extra simplemente se salta sin romper nada (mismo criterio que
  // CATALOG_QUERY_BUNDLES). Requiere un bot de Discord propio (no un
  // webhook -- los webhooks solo pueden postear, no leer mensajes) con
  // permiso "View Channel" + "Read Message History" en los 2 canales.
  DISCORD_BOT_TOKEN,
  ROLIMONS_CHANNEL_ID, // canal de "New Item" de Rolimons
  ROLIMONS_LIMITED_CHANNEL_ID, // canal de "New Limited" de Rolimons
  // (15 nov 2026) Avisos de Roblox (Experience Notifications) cuando sale un item nuevo, para los
  // jugadores que tocaron "Notify me" en el tablero del juego (DataStore DropNotifySubs_v1). Opcional:
  // si no esta definido, se salta sin romper nada. Es el Asset ID del texto del aviso (Creator
  // Dashboard > Engagement > Notifications > ... > Copy Asset ID). La ROBLOX_API_KEY necesita ademas
  // los permisos "user.user-notification:write" y "universe-datastores.objects:list".
  DROP_NOTIFY_MESSAGE_ID,
} = process.env;

const STATE_KEY = "roblox-catalog-watcher:state";
const USE_UPSTASH = Boolean(UPSTASH_REDIS_REST_URL && UPSTASH_REDIS_REST_TOKEN);

// Lista de queries a correr esta corrida, cada uno con una etiqueta para
// los logs. Se descartan los que no tengan valor (ej. si no configuraste
// CATALOG_QUERY_BUNDLES todavia, simplemente no se corre esa categoria).
const CATALOG_QUERIES = [
  { label: "accessories", query: CATALOG_QUERY_ACCESSORIES || CATALOG_QUERY, apiVersion: "v1" },
  { label: "bundles", query: CATALOG_QUERY_BUNDLES, apiVersion: "v1" },
  // Query nueva (opcional) contra el endpoint v2 descubierto en julio 2026.
  // Corre EN PARALELO a las de v1 de arriba, no las reemplaza. Pensada
  // para agarrar tipos de item nuevos que v1 todavia no indexa bien (ej.
  // "Background"). Si CATALOG_QUERY_V2_BROAD no esta configurado, se
  // salta sin romper nada (mismo patron que CATALOG_QUERY_BUNDLES).
  { label: "v2-broad", query: CATALOG_QUERY_V2_BROAD, apiVersion: "v2" },
  // Bundles vía v2 (julio 2026) -- misma logica que v2-broad pero con
  // taxonomy de Bundles/Characters. Corre en paralelo a "bundles" (v1) de
  // arriba, no lo reemplaza -- mismo criterio conservador usado con
  // v2-broad.
  { label: "bundles-v2", query: CATALOG_QUERY_BUNDLES_V2, apiVersion: "v2" },
].filter((q) => q.query);

for (const [key, val] of Object.entries({
  ROBLOX_API_KEY,
  UNIVERSE_ID,
  DISCORD_WEBHOOK_URL,
})) {
  if (!val) {
    console.error(`Falta la variable de entorno ${key}. Revisa tu .env`);
    process.exit(1);
  }
}

if (CATALOG_QUERIES.length === 0) {
  console.error(
    "Falta definir al menos un query de catalogo: CATALOG_QUERY_ACCESSORIES, CATALOG_QUERY_BUNDLES, o el legacy CATALOG_QUERY."
  );
  process.exit(1);
}

const STATE_FILE = path.resolve("./state.json");
// Se usa roproxy.com en vez de catalog.roblox.com porque Roblox bloquea
// las IPs compartidas de GitHub Actions. roproxy es un espejo comunitario
// muy usado por desarrolladores de Roblox para este mismo problema.
const SEARCH_URL = "https://catalog.roproxy.com/v1/search/items/details";
// v2 (julio 2026): descubierto capturando con DevTools la request real que
// hace la pagina web del catalogo (Category/CreatorTargetId/SortType de v1
// se reemplazan por taxonomy/creatorName/salesTypeFilter/sortType en v2).
// Se agrega COMO QUERY ADICIONAL, en paralelo a las de v1 que ya
// funcionaban bien -- no se reemplaza nada, para no arriesgar perder
// cobertura de lo que ya detectaba bien. v2 permite Limit hasta 120 (vs
// el maximo de 30 de v1), y su indice parece incluir tipos de item mas
// nuevos (ej. taxonomia "Background") que el buscador v1 no encontraba
// -- confirmado con un caso real: item id 101873719747781, tipo
// "Background", visible en la busqueda de la pagina web (v2) pero
// ausente en v1 incluso consultando directo a catalog.roblox.com sin
// proxy de por medio.
const SEARCH_URL_V2 = "https://catalog.roproxy.com/v2/search/items/details";
const DETAILS_URL = "https://catalog.roproxy.com/v1/catalog/items/details";
// (10 dic 2026) RADAR DE RE-VENTAS. Las busquedas de arriba ordenan por fecha de creacion, asi que un
// clasico de Roblox que vuelve a la venta (Plus Days: BiggerHead, Viridian Antlers; hoy Teapot Hat,
// Workclock Headphones...) nunca aparece en ellas: el bot no los vio jamas. Esta busqueda ordena por
// "mas vendidos" de los ultimos dias (SortType=1 + SortAggregation=1, la misma que usa la web del
// catalogo) solo de items de Roblox: un clasico re-lanzado sube al tope en minutos porque todos lo
// compran. Probado contra catalog.roproxy.com el 10 dic 2026. RELIST_RADAR_QUERY=off lo apaga.
const RELIST_RADAR_QUERY =
  process.env.RELIST_RADAR_QUERY ||
  "Category=11&CreatorName=Roblox&IncludeNotForSale=true&Limit=30&SortType=1&SortAggregation=1";
const RELIST_RADAR_PAGES = Math.max(1, Number(process.env.RELIST_RADAR_PAGES) || 2);
// (10 dic 2026, v2) Lo mismo para bundles (el v1 no acepta categoria de bundles con este orden; el v2 con la
// taxonomy "Characters" si). Caso real que se escapo: Fragmented Robloxian, en la sorpresa del 9 dic.
const RELIST_RADAR_BUNDLES_QUERY =
  process.env.RELIST_RADAR_BUNDLES_QUERY ||
  "taxonomy=kfHzJwaNYM8s2CWRqYUhRa&creatorName=Roblox&includeNotForSale=true&limit=30&sortType=1&sortAggregation=1";
// LISTA DE FUERA DE VENTA (10 dic 2026, v2). El radar solo no distingue "volvio a la venta" de "siempre estuvo
// a la venta y hoy se vende mucho" (Spring Fairy, Sparkling Angel Wings, Ice Dragon Slayer salieron como
// "Back On Sale" sin serlo). El bot arma de a poco una lista de los items de Roblox que estan FUERA de venta
// (los mas favoritos primero) y solo avisa un clasico desconocido si estaba en esa lista. Ademas revisa esa
// lista por tandas en cada corrida, asi encuentra re-ventas aunque no lleguen a los mas vendidos.
const SEARCH_IDS_URL = "https://catalog.roproxy.com/v1/search/items";
const POOL_ASSETS_QUERY = "Category=11&CreatorName=Roblox&IncludeNotForSale=true&Limit=120&SortType=2";
const POOL_ASSET_PAGES = 60; // 60 x 120 = 7200 accesorios de Roblox, ordenados por favoritos
const POOL_BUNDLES_QUERY = "taxonomy=kfHzJwaNYM8s2CWRqYUhRa&creatorName=Roblox&includeNotForSale=true&limit=30&sortType=2";
const POOL_BUNDLE_PAGES = 15; // 450 bundles
const POOL_REFRESH_MS = 24 * 60 * 60 * 1000; // se vuelve a recorrer una vez por dia
const POOL_ROTATE_BATCH = 120; // ids de la lista revisados por corrida (1 consulta)
const RELIST_RADAR_EVERY_MS = 60 * 1000; // 1 vez por minuto (2 consultas), para no sumar 429
const RELIST_RADAR_MAX_PER_RUN = 10; // tope de avisos por corrida; el resto sale en la siguiente
// Un item que nunca vimos y se creo hace mas de esto se trata como "vuelve a la venta"; uno mas
// nuevo entra al flujo normal de "item nuevo" (paso 1).
const RETURNING_MIN_AGE_MS = 90 * 24 * 60 * 60 * 1000;
// Roblox exige un token CSRF (header x-csrf-token) incluso para este
// endpoint de solo lectura. El primer POST sin token (o con uno vencido)
// responde 403 "XSRF token invalid" pero trae el token valido en el header
// de la MISMA respuesta 403 — hay que reintentar una vez con ese token.
// Se cachea en memoria porque el token es valido por un buen rato (no hay
// que pedirlo en cada corrida).
let cachedCsrfToken = null;
// Se loguea una sola vez, al primer chequeo exitoso, el objeto crudo de un
// item para confirmar en logs que priceStatus (u otro campo) realmente
// viene como se espera. Verificacion extra, no afecta la logica.
let loggedSampleDetailsItem = false;
// Mitigacion inmediata anti-spam: aunque el guardado de estado fallara o se
// retrasara, esto evita re-notificar el mismo "relisted" en cada tick dentro
// de la vida de este proceso (se resetea si el proceso se reinicia, pero es
// mejor que repetir cada 15s indefinidamente).
const notifiedRelistedThisProcess = new Set();
const MESSAGING_URL = (universeId, topic) =>
  `https://apis.roblox.com/messaging-service/v1/universes/${universeId}/topics/${topic}`;

// Mapa de assetType (numerico, campo "assetType" que trae la API de
// catalogo) a nombre legible + parte del avatar donde se coloca. Cubre los
// tipos de accesorio mas comunes en el catalogo oficial de Roblox. Si un
// item trae un assetType que no esta en esta lista, se usa un fallback
// generico (ver getAssetTypeInfo) en vez de romper.
const ASSET_TYPE_INFO = {
  8: { name: "Hat", bodySlot: "Head" },
  17: { name: "Head", bodySlot: "Head (body part)" },
  18: { name: "Face", bodySlot: "Head (body part)" },
  19: { name: "Gear", bodySlot: "Held / Tool" },
  41: { name: "Hair Accessory", bodySlot: "Head" },
  42: { name: "Face Accessory", bodySlot: "Face" },
  43: { name: "Neck Accessory", bodySlot: "Neck" },
  44: { name: "Shoulder Accessory", bodySlot: "Shoulders" },
  45: { name: "Front Accessory", bodySlot: "Front Torso" },
  46: { name: "Back Accessory", bodySlot: "Back" },
  47: { name: "Waist Accessory", bodySlot: "Waist" },
  57: { name: "Ear Accessory", bodySlot: "Head (ears)" },
  58: { name: "Eye Accessory", bodySlot: "Face (eyes)" },
  64: { name: "T-Shirt Accessory", bodySlot: "Torso" },
  65: { name: "Shirt Accessory", bodySlot: "Torso" },
  66: { name: "Pants Accessory", bodySlot: "Legs" },
  67: { name: "Jacket Accessory", bodySlot: "Torso" },
  68: { name: "Sweater Accessory", bodySlot: "Torso" },
  69: { name: "Shorts Accessory", bodySlot: "Legs" },
  70: { name: "Left Shoe Accessory", bodySlot: "Feet (left)" },
  71: { name: "Right Shoe Accessory", bodySlot: "Feet (right)" },
  72: { name: "Dress/Skirt Accessory", bodySlot: "Legs" },
  76: { name: "Eyebrow Accessory", bodySlot: "Face" },
  77: { name: "Eyelash Accessory", bodySlot: "Face" },
  // (12 nov 2026) Tipos nuevos de Roblox que NO son accesorios (ver NON_ACCESSORY_TYPES)
  88: { name: "Face Makeup", bodySlot: "Face (makeup)" },
  89: { name: "Lip Makeup", bodySlot: "Face (makeup)" },
  90: { name: "Eye Makeup", bodySlot: "Face (makeup)" },
  92: { name: "Avatar Background", bodySlot: "None" },
};

// (12 nov 2026) Fondos de avatar (92) y maquillaje (88 cara, 89 labios, 90 ojos): Roblox los publica en el
// catalogo, pero no son accesorios que se puedan probar o lucir en el juego. El 11 nov el bot aviso 12 fondos
// ("Lavender", "Charcoal", "Teal"...) como "Type 92" y quedaron primeros en el catalogo del juego. Ahora se
// guardan como conocidos SIN avisar a Discord ni al juego, y no entran a las revisiones de relist / lanzamiento.
const NON_ACCESSORY_TYPES = new Set([88, 89, 90, 92]);
const isNonAccessory = (it) => it != null && NON_ACCESSORY_TYPES.has(it.assetTypeId);
const isAvatarAccessory = (it) => !isNonAccessory(it) &&
  (Number(it.assetTypeId) === 8 || ASSET_TYPE_INFO[it.assetTypeId]?.name.endsWith(" Accessory"));

function getAssetTypeInfo(assetTypeId) {
  if (assetTypeId == null) return { name: null, bodySlot: null };
  return ASSET_TYPE_INFO[assetTypeId] ?? { name: `Type ${assetTypeId}`, bodySlot: "Unknown" };
}

// ---------- Persistencia ----------
// Si UPSTASH_REDIS_REST_URL/TOKEN estan definidos, el estado vive en Upstash
// Redis (gratis, sobrevive a redeploys/restarts de Render). Si no, cae al
// archivo local de siempre (efimero en Render, pero funciona igual en local
// o en GitHub Actions, donde el propio workflow hace commit de state.json).
async function upstashGet(key) {
  const res = await fetch(`${UPSTASH_REDIS_REST_URL}/get/${encodeURIComponent(key)}`, {
    headers: { Authorization: `Bearer ${UPSTASH_REDIS_REST_TOKEN}` },
  });
  if (!res.ok) throw new Error(`Upstash GET fallo: ${res.status}`);
  const data = await res.json();
  return data.result ?? null; // string (json) o null si la key no existe
}

async function upstashSet(key, value) {
  const res = await fetch(`${UPSTASH_REDIS_REST_URL}/set/${encodeURIComponent(key)}`, {
    method: "POST",
    headers: {
      Authorization: `Bearer ${UPSTASH_REDIS_REST_TOKEN}`,
      "Content-Type": "text/plain",
    },
    body: value,
  });
  if (!res.ok) throw new Error(`Upstash SET fallo: ${res.status}`);
}

// CAMBIO (Octubre 2026): ultimo JSON que se sabe que esta en Upstash (el que se
// cargo al inicio o el que se guardo con exito). saveState lo compara para no
// reescribir el estado entero cuando no cambio nada (ahorra ancho de banda).
let lastPersistedJson = null;

async function loadState() {
  if (USE_UPSTASH) {
    // CAMBIO (Octubre 2026): si Upstash falla (ej. base suspendida, token
    // invalido), se LANZA el error. Antes se atrapaba y se seguia con un
    // estado vacio, lo que hacia que TODO item reciente se anunciara de
    // nuevo en cada corrida y que el estado real pudiera ser pisado.
    // Ahora la corrida termina en rojo y no manda nada a Discord ni al juego.
    const raw = await upstashGet(STATE_KEY);
    if (raw) {
      const parsed = JSON.parse(raw);
      lastPersistedJson = JSON.stringify(parsed); // misma serializacion que usa saveState
      console.log(
        `Estado cargado de Upstash: ${Object.keys(parsed.known ?? {}).length} item(s) conocido(s), lastFullRecheckAt=${parsed.lastFullRecheckAt ?? "nunca"}`
      );
      return parsed;
    }
    console.log("Estado cargado de Upstash: vacio (key no existe todavia)");
    return { known: {}, pendingGameSync: [] };
  }
  try {
    const raw = await fs.readFile(STATE_FILE, "utf-8");
    return JSON.parse(raw);
  } catch {
    return { known: {}, pendingGameSync: [] }; // known[itemId] = { name, price, forSale: true }
  }
}

async function saveState(state) {
  // CAMBIO (Octubre 2026): JSON compacto (sin sangria) para reducir el peso de
  // cada lectura/escritura en Upstash, y los errores de guardado ya no se
  // tragan en silencio: se lanzan para que la corrida termine en rojo.
  const json = JSON.stringify(state);
  if (USE_UPSTASH) {
    // Si el estado es identico al que ya esta en Upstash, no se escribe nada.
    if (json === lastPersistedJson) {
      console.log("Estado sin cambios: no se guarda en Upstash");
      return;
    }
    await upstashSet(STATE_KEY, json);
    lastPersistedJson = json; // solo tras un guardado exitoso (si falla, upstashSet lanza)
    console.log(
      `Estado guardado en Upstash: ${Object.keys(state.known ?? {}).length} item(s) conocido(s), lastFullRecheckAt=${state.lastFullRecheckAt ?? "nunca"}, ${json.length} bytes`
    );
    return;
  }
  await fs.writeFile(STATE_FILE, json);
}

// ---------- Roblox: descubrir items de la categoria ----------
function sleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

async function fetchCatalogPage(query, cursor, baseUrl = SEARCH_URL, attempt = 1) {
  const url = new URL(baseUrl);
  for (const [k, v] of new URLSearchParams(query)) {
    url.searchParams.set(k, v);
  }
  if (cursor) url.searchParams.set("cursor", cursor);

  const res = await fetch(url, {
    headers: {
      // User-Agent tipo navegador normal: algunas APIs bloquean con mas
      // severidad patrones que se identifican claramente como bot/script.
      "User-Agent":
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36",
      Accept: "application/json",
    },
  });

  if (res.status === 429 && attempt < 3) {
    const retryAfter = Number(res.headers.get("retry-after")) || attempt * 5;
    console.log(`429 recibido, reintentando en ${retryAfter}s (intento ${attempt}/3)...`);
    await sleep(retryAfter * 1000);
    return fetchCatalogPage(query, cursor, baseUrl, attempt + 1);
  }

  if (!res.ok) {
    throw new Error(`Catalog search fallo: ${res.status} ${await res.text()}`);
  }
  return res.json();
}

// (24 dic 2026) Senal de "venta de evento": un clasico a la venta solo en la tienda y en experiencias
// elegidas. Sirve aunque el item no este en la lista de fuera de venta (state.relistPool), que a veces
// queda incompleta por los 403/429 del endpoint de detalles: asi se perdieron los de 12 Days of Joy.
function isEventSale(it) {
  return it?.saleLocationType === "ShopAndExperiencesById";
}

// Convierte un item crudo de la busqueda del catalogo al formato interno del bot.
// (10 dic 2026) Se separo de fetchCurrentItems para reusarlo en el radar de re-ventas.
function normalizeSearchItem(it) {
  // El campo real que devuelve este endpoint es "priceStatus" (ej.
  // "Free", "Off Sale", o vacio/undefined cuando tiene precio normal).
  // Se revisan tambien nombres alternativos por si la API cambia.
  let forSale;
  if (typeof it.priceStatus === "string") {
    forSale = !/off\s*sale/i.test(it.priceStatus);
  } else if (typeof it.isForSale === "boolean") {
    forSale = it.isForSale;
  } else if (typeof it.purchasable === "boolean") {
    forSale = it.purchasable;
  } else if (typeof it.isPurchasable === "boolean") {
    forSale = it.isPurchasable;
  } else if (it.isOffSale === true) {
    // (10 dic 2026) campo nuevo de la API: viene true en los retirados de venta.
    forSale = false;
  } else if (typeof it.price === "number") {
    // Los Bundles (via este query especifico) no traen NINGUNO de los
    // campos de arriba. Como mejor senal disponible, se infiere que
    // esta a la venta si trae un precio numerico. Es una inferencia,
    // no una confirmacion directa de la API — se marca como
    // "inferred" (no "true") para que el embed lo muestre distinto
    // ("Likely Yes") en vez de afirmarlo con la misma certeza que un
    // campo explicito.
    forSale = "inferred";
  } else {
    forSale = undefined;
  }

  // assetType numerico (solo presente cuando itemType es "Asset", no
  // en Bundles). Se resuelve a nombre legible ("Hat") y a la parte del
  // avatar donde se coloca ("Head") via ASSET_TYPE_INFO.
  const assetTypeId = typeof it.assetType === "number" ? it.assetType : null;
  const { name: assetTypeName, bodySlot } = getAssetTypeInfo(assetTypeId);

  // Taxonomia (ej. "Animation Bundle"): solo presente en Bundles via
  // este query. Es informacion real y util para el campo "Item Tags"
  // del embed, a diferencia de itemStatus que casi siempre viene
  // vacio para Bundles.
  const taxonomyTags = Array.isArray(it.taxonomy)
    ? it.taxonomy.map((t) => t.taxonomyName).filter(Boolean)
    : [];

  return {
    id: it.id,
    name: it.name,
    description: it.description ?? "",
    price: it.price ?? null,
    itemType: it.itemType ?? "Asset",
    assetTypeId,
    assetTypeName,
    bodySlot,
    forSale,
    taxonomyTags,
    createdUtc: it.itemCreatedUtc ?? null,
    isLimited: Array.isArray(it.itemRestrictions)
      ? it.itemRestrictions.some((r) => /limited/i.test(r))
      : false,
    // "Limited" = solo tiempo/cupo dinamico. "LimitedUnique" = cupo fijo
    // desde el inicio (coleccionable numerado). Guardamos cual es porque
    // cambia como se interpreta unitsAvailableForConsumption.
    isLimitedUnique: Array.isArray(it.itemRestrictions)
      ? it.itemRestrictions.some((r) => /limitedunique/i.test(r))
      : false,
    itemStatus: Array.isArray(it.itemStatus) ? it.itemStatus : [],
    favoriteCount: typeof it.favoriteCount === "number" ? it.favoriteCount : null,
    // Fecha limite de venta (null si no tiene). Campo real de la API:
    // "offSaleDeadline".
    offSaleDeadline: it.offSaleDeadline ?? null,
    // (24 dic 2026) Donde se puede comprar. Los clasicos que Roblox vuelve a vender en un evento
    // ("12 Days of Joy": Snowman Santa, Crown of Festive Lights, Candy Cane Antlers) vienen con
    // "ShopAndExperiencesById"; los que siempre estuvieron a la venta (Spring Fairy...) con
    // "ShopAndAllExperiences" o "ShopOnly". Ver isEventSale.
    saleLocationType: typeof it.saleLocationType === "string" ? it.saleLocationType : null,
    // Cupo restante para items Limited/LimitedUnique. null = sin cupo
    // fijo o el campo no vino en esta respuesta.
    unitsAvailableForConsumption:
      typeof it.unitsAvailableForConsumption === "number"
        ? it.unitsAvailableForConsumption
        : null,
  };
}

async function fetchCurrentItems() {
  // Map en vez de array para poder deduplicar por id: si el mismo item
  // apareciera en mas de un query (no deberia pasar entre accesorios y
  // bundles, pero por seguridad), el primero que lo encuentra gana y los
  // siguientes se ignoran.
  const itemsById = new Map();
  const maxPages = Number(MAX_PAGES);

  for (const { label, query, apiVersion } of CATALOG_QUERIES) {
    let cursor = undefined;
    let fetched = 0;
    const baseUrl = apiVersion === "v2" ? SEARCH_URL_V2 : SEARCH_URL;

    for (let page = 0; page < maxPages; page++) {
      const data = await fetchCatalogPage(query, cursor, baseUrl);
      for (const it of data.data ?? []) {
        if (itemsById.has(it.id)) continue;

        // Filtro de seguridad: solo items creados por la cuenta oficial de
        // Roblox (creatorTargetId "1" — la cuenta oficial es tecnicamente un
        // "User" con ese ID, no existe un CreatorType "Roblox" en la API).
        const isOfficialRoblox = String(it.creatorTargetId) === "1";
        if (!isOfficialRoblox) continue;

        itemsById.set(it.id, normalizeSearchItem(it));
        fetched++;
      }
      cursor = data.nextPageCursor;
      if (!cursor) break;
    }
    console.log(`Query "${label}": ${fetched} item(s) nuevo(s) en esta corrida`);
  }
  return [...itemsById.values()];
}

async function fetchRelistRadar() {
  if (/^off$/i.test(RELIST_RADAR_QUERY)) return [];
  const out = [];
  let cursor;
  for (let page = 0; page < RELIST_RADAR_PAGES; page++) {
    const data = await fetchCatalogPage(RELIST_RADAR_QUERY, cursor, SEARCH_URL);
    for (const it of data.data ?? []) {
      if (String(it.creatorTargetId) !== "1") continue; // solo la cuenta oficial de Roblox
      out.push(normalizeSearchItem(it));
    }
    cursor = data.nextPageCursor;
    if (!cursor) break;
  }
  if (!/^off$/i.test(RELIST_RADAR_BUNDLES_QUERY)) {
    cursor = undefined;
    for (let page = 0; page < RELIST_RADAR_PAGES; page++) {
      const data = await fetchCatalogPage(RELIST_RADAR_BUNDLES_QUERY, cursor, SEARCH_URL_V2);
      for (const it of data.data ?? []) {
        if (String(it.creatorTargetId) !== "1") continue;
        out.push(normalizeSearchItem(it));
      }
      cursor = data.nextPageCursor;
      if (!cursor) break;
    }
  }
  return out;
}

// ---------- Lista de items de Roblox fuera de venta (ver POOL_ASSETS_QUERY) ----------
// Se guarda compacta en state.relistPool: { a: "id,id,..." (accesorios), b: "id,..." (bundles), stage,
// cursor, pages, builtAt, rot }. stage: "assets" -> "bundles" -> "done".
function poolSets(state) {
  const p = (state.relistPool ??= { a: "", b: "", stage: "assets", cursor: null, pages: 0, builtAt: 0, rot: 0 });
  const toSet = (s) => new Set((s || "").split(",").filter(Boolean));
  return { p, assets: toSet(p.a), bundles: toSet(p.b) };
}
function savePoolSets(p, assets, bundles) {
  p.a = [...assets].join(",");
  p.b = [...bundles].join(",");
}
// Avanza UNA pagina de la construccion de la lista (2 consultas como mucho). Devuelve true si cambio algo.
async function advancePool(state) {
  const { p, assets, bundles } = poolSets(state);
  if (p.stage === "done") {
    if (Date.now() - (p.builtAt || 0) < POOL_REFRESH_MS) return false;
    Object.assign(p, { stage: "assets", cursor: null, pages: 0 }); // repaso diario (se conservan los ids)
  }
  if (p.stage === "assets") {
    const url = new URL(SEARCH_IDS_URL);
    for (const [k, v] of new URLSearchParams(POOL_ASSETS_QUERY)) url.searchParams.set(k, v);
    if (p.cursor) url.searchParams.set("cursor", p.cursor);
    const res = await fetch(url, { headers: { "User-Agent": detailsHeaders()["User-Agent"], Accept: "application/json" } });
    if (!res.ok) throw new Error(`lista fuera de venta (busqueda) ${res.status}`);
    const data = await res.json();
    const items = (data.data ?? []).filter((x) => x.itemType === "Asset");
    const status = await checkStillForSale(items.map((x) => ({ id: Number(x.id), itemType: "Asset" })));
    for (const x of items) {
      const s = status[x.id]?.purchasable;
      // Solo se agrega: un id sale de la lista nunca (si vuelve a la venta lo cubre state.known).
      if (s === false) assets.add(String(x.id));
    }
    p.pages += 1;
    p.cursor = data.nextPageCursor || null;
    if (!p.cursor || p.pages >= POOL_ASSET_PAGES) Object.assign(p, { stage: "bundles", cursor: null, pages: 0 });
  } else if (p.stage === "bundles") {
    const data = await fetchCatalogPage(POOL_BUNDLES_QUERY, p.cursor, SEARCH_URL_V2);
    for (const raw of data.data ?? []) {
      if (String(raw.creatorTargetId) !== "1") continue;
      const it = normalizeSearchItem(raw);
      if (it.forSale === false) bundles.add(String(it.id));
    }
    p.pages += 1;
    p.cursor = data.nextPageCursor || null;
    if (!p.cursor || p.pages >= POOL_BUNDLE_PAGES) {
      Object.assign(p, { stage: "done", cursor: null, pages: 0, builtAt: Date.now() });
      console.log(`[Lista fuera de venta] completa: ${assets.size} accesorio(s) y ${bundles.size} bundle(s)`);
    }
  }
  savePoolSets(p, assets, bundles);
  return true;
}

// Revisa la siguiente tanda de accesorios de la lista contra el endpoint de detalles. Devuelve los que
// ahora estan a la venta (items normalizados, listos para el paso 2.7).
async function rotatePool(state) {
  const { p, assets } = poolSets(state);
  if (p.stage !== "done" && !p.builtAt) return []; // primero se termina de armar
  const ids = [...assets].filter((id) => state.known[id]?.forSale !== true);
  if (ids.length === 0) return [];
  const start = (p.rot || 0) % ids.length;
  const batch = ids.slice(start, start + POOL_ROTATE_BATCH);
  p.rot = start + batch.length >= ids.length ? 0 : start + batch.length;
  const live = await fetchItemFullDetails(batch);
  return live.filter((it) => it.forSale !== false && it.forSale !== undefined && typeof it.price === "number" && it.price > 0);
}

// ---------- Roblox: revisar si items ya conocidos siguen a la venta ----------
// items: [{ id, itemType }]. Antes esto forzaba itemType "Asset" para todo,
// lo cual da resultados invalidos para bundles (itemType "Bundle").
function detailsHeaders(csrfToken) {
  return {
    "Content-Type": "application/json",
    "User-Agent":
      "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36",
    Accept: "application/json",
    Referer: "https://www.roblox.com/catalog",
    Origin: "https://www.roblox.com",
    ...(csrfToken ? { "x-csrf-token": csrfToken } : {}),
  };
}

async function postDetailsChunk(chunk, csrfToken) {
  return fetch(DETAILS_URL, {
    method: "POST",
    headers: detailsHeaders(csrfToken),
    body: JSON.stringify({
      items: chunk.map(({ id, itemType }) => ({ itemType: itemType || "Asset", id })),
    }),
  });
}

async function checkStillForSale(items) {
  if (items.length === 0) return {};
  const chunks = [];
  for (let i = 0; i < items.length; i += 120) {
    chunks.push(items.slice(i, i + 120));
  }

  const result = {};
  for (const chunk of chunks) {
    let res = await postDetailsChunk(chunk, cachedCsrfToken);

    // Token ausente o vencido: Roblox lo entrega en el header de esta misma
    // respuesta 403. Se cachea y se reintenta con el token nuevo.
    //
    // NOTA (julio 2026, v2): el fix anterior (subir de 1 a 3 intentos)
    // seguia fallando de forma intermitente porque el loop se rendia en
    // cuanto el header "x-csrf-token" del reintento devolvia EL MISMO
    // valor que el que ya se habia probado -- pero Roblox a veces emite
    // el mismo token en 403 consecutivos muy rapidos entre si (parece
    // tener su propia ventana de cache de milisegundos para la emision
    // del token), sin que eso signifique que el token sea invalido de
    // forma permanente. Rendirse en ese caso tiraba a la basura intentos
    // que todavia quedaban disponibles. Fix: solo abortar si Roblox NO
    // manda ningun token en absoluto (ahi si no hay nada mas que probar).
    // Si manda un token (igual o distinto al anterior), se reintenta
    // igual, con una pausa corta entre intentos para darle tiempo a que
    // el token realmente rote del lado de Roblox.
    let attempts = 0;
    while (res.status === 403 && attempts < 3) {
      attempts += 1;
      const freshToken = res.headers.get("x-csrf-token");
      if (!freshToken) break;
      cachedCsrfToken = freshToken;
      await sleep(300 * attempts); // pausa creciente: 300ms, 600ms, 900ms
      res = await postDetailsChunk(chunk, cachedCsrfToken);
    }

    if (!res.ok) {
      const bodyText = await res.text().catch(() => "(no se pudo leer el cuerpo)");
      console.error(
        `Details check fallo: ${res.status} ${res.statusText} — body: ${bodyText.slice(0, 300)}`
      );
      continue;
    }
    const data = await res.json();
    if (!loggedSampleDetailsItem && (data.data ?? []).length > 0) {
      loggedSampleDetailsItem = true;
      console.log("Muestra cruda de un item (verificacion de campos):", JSON.stringify(data.data[0]));
    }
    for (const it of data.data ?? []) {
      // Mismo orden de prioridad que fetchCurrentItems: priceStatus es el
      // campo real confirmado de la API. "purchasable"/"isPurchasable" eran
      // nombres de respaldo sin confirmar — al no existir en la respuesta
      // real, el "?? false" anterior marcaba TODO como fuera de venta.
      // Ahora, si no hay ninguna senal clara, se deja undefined (desconocido)
      // en vez de asumir false, para no generar falsos "removed from sale".
      let forSale;
      if (typeof it.priceStatus === "string") {
        forSale = !/off\s*sale/i.test(it.priceStatus);
      } else if (typeof it.isForSale === "boolean") {
        forSale = it.isForSale;
      } else if (typeof it.purchasable === "boolean") {
        forSale = it.purchasable;
      } else if (typeof it.isPurchasable === "boolean") {
        forSale = it.isPurchasable;
      } else if (it.isOffSale === true) {
        forSale = false;
      } else if ((it.itemType ?? "Asset") === "Asset" && typeof it.price === "number" && it.price > 0) {
        // (10 dic 2026) Un accesorio de pago A LA VENTA no trae priceStatus en este endpoint (solo los
        // gratis traen "Free" y los retirados "Off Sale" + isOffSale:true). Antes quedaba undefined, asi
        // que los pasos 2.5 (relist) y 2.6 (lanzamiento) nunca veian volver a la venta un item de pago.
        // Confirmado con DEBUG_CHECK_IDS: Teapot Hat / Workclock Headphones a la venta sin priceStatus.
        // Solo Assets: los Bundles fuera de venta a veces vienen sin ningun campo de estado.
        forSale = true;
      } else {
        forSale = undefined;
      }
      result[it.id] = {
        purchasable: forSale,
        // (Oct 2026) precio actual: sirve para confirmar el lanzamiento de un item "upcoming"
        price: typeof it.price === "number" ? it.price : null,
        offSaleDeadline: it.offSaleDeadline ?? null,
        unitsAvailableForConsumption:
          typeof it.unitsAvailableForConsumption === "number"
            ? it.unitsAvailableForConsumption
            : null,
      };
    }
  }
  return result;
}

// ---------- Integracion Rolimons (opcional) ----------
// Rolimons corre su propio bot en Discord que detecta items nuevos y
// Limiteds, tipicamente antes que nosotros (no depende del mismo indice de
// busqueda por categoria que usa catalog.roproxy.com, que tiene el retraso
// de cache de Roblox ya documentado). Un webhook no puede LEER mensajes,
// asi que esto necesita un bot propio (token distinto al webhook) con
// permiso de ver esos 2 canales.
const ROLIMONS_ENABLED = Boolean(DISCORD_BOT_TOKEN && (ROLIMONS_CHANNEL_ID || ROLIMONS_LIMITED_CHANNEL_ID));
let loggedSampleRolimonsHydration = false; // igual que loggedSampleDetailsItem: verificar una vez que los campos vengan como se espera

// Roblox pone el ID numerico real del item en la URL del catalogo. Los
// campos "Collectible Item ID"/"Collectible Product ID" que a veces trae el
// embed de Rolimons son UUIDs internos (con guiones y letras) del sistema
// de Limiteds, NO el ID de catalogo -- este regex los ignora solos porque
// busca solo digitos.
const ROLIMONS_ID_PATTERN = /roblox\.com\/catalog\/(\d+)/i;

function extractItemIdsFromDiscordMessage(message) {
  const found = new Set();
  const sources = [message.content || ""];
  for (const embed of message.embeds || []) {
    if (embed.title) sources.push(embed.title);
    if (embed.description) sources.push(embed.description);
    if (embed.url) sources.push(embed.url);
    for (const field of embed.fields || []) sources.push(`${field.name} ${field.value}`);
  }
  for (const text of sources) {
    const m = text.match(ROLIMONS_ID_PATTERN);
    if (m) found.add(m[1]);
  }
  return [...found];
}

// Cursor de "ultimo mensaje visto" guardado DENTRO del mismo objeto state
// (se persiste junto con todo lo demas en el saveState(state) de siempre,
// no hace falta un cliente Redis aparte).
async function pollDiscordChannel(state, channelId, cursorField) {
  if (!DISCORD_BOT_TOKEN || !channelId) return [];

  const url = new URL(`https://discord.com/api/v10/channels/${channelId}/messages`);
  url.searchParams.set("limit", "50");
  if (state[cursorField]) url.searchParams.set("after", state[cursorField]);

  let res;
  try {
    res = await fetch(url, { headers: { Authorization: `Bot ${DISCORD_BOT_TOKEN}` } });
  } catch (err) {
    console.error(`[Rolimons] Error de red consultando canal ${channelId}:`, err.message);
    return [];
  }
  if (!res.ok) {
    console.error(`[Rolimons] Discord API fallo (canal ${channelId}): ${res.status} ${await res.text()}`);
    return [];
  }

  const messages = await res.json(); // vienen del mas nuevo al mas viejo
  if (messages.length === 0) return [];

  // Snowflakes de Discord son ordenables como string por tiempo de creacion
  state[cursorField] = messages[0].id;

  const allIds = new Set();
  for (const msg of messages) {
    for (const id of extractItemIdsFromDiscordMessage(msg)) allIds.add(id);
  }
  console.log(`[Rolimons] Canal ${channelId}: ${messages.length} mensaje(s) nuevo(s), ${allIds.size} item ID(s) extraidos.`);
  return [...allIds];
}

// Pide los detalles completos de items sueltos por ID (no vienen de una
// busqueda por categoria, asi que no tenemos su fila de fetchCurrentItems
// todavia). Reusa el mismo endpoint/CSRF que checkStillForSale, pero
// extrae TODOS los campos que necesita el pipeline normal de "item nuevo"
// (name, price, isLimited, assetType, etc.), no solo forSale/deadline/units
// como hace checkStillForSale.
async function fetchItemFullDetails(ids) {
  if (ids.length === 0) return [];
  // itemType real desconocido de antemano (Rolimons no lo manda en un campo
  // separado, solo en el titulo). "Asset" cubre el caso mas comun
  // (accesorios); si algun dia Rolimons postea un Bundle en estos canales,
  // esa fila puntual puede volver con datos vacios -- se veria en el log de
  // muestra de abajo si pasa.
  const chunk = ids.map((id) => ({ id: Number(id), itemType: "Asset" }));

  let res = await postDetailsChunk(chunk, cachedCsrfToken);
  let attempts = 0;
  while (res.status === 403 && attempts < 3) {
    attempts += 1;
    const freshToken = res.headers.get("x-csrf-token");
    if (!freshToken) break;
    cachedCsrfToken = freshToken;
    await sleep(300 * attempts);
    res = await postDetailsChunk(chunk, cachedCsrfToken);
  }
  if (!res.ok) {
    console.error(`[Rolimons] fetchItemFullDetails fallo: ${res.status} ${await res.text().catch(() => "")}`);
    return [];
  }

  const data = await res.json();
  const rawItems = data.data ?? [];
  if (!loggedSampleRolimonsHydration && rawItems.length > 0) {
    loggedSampleRolimonsHydration = true;
    console.log("[Rolimons] Muestra cruda de un item hidratado (verificar campos):", JSON.stringify(rawItems[0]));
  }

  // Mismo mapeo de campos que fetchCurrentItems, aplicado a este endpoint
  // en vez de al de busqueda -- si algun nombre de campo difiere entre los
  // 2 endpoints, va a saltar a la vista en el log de muestra de arriba.
  return rawItems.map((it) => {
    let forSale;
    if (typeof it.priceStatus === "string") forSale = !/off\s*sale/i.test(it.priceStatus);
    else if (typeof it.isForSale === "boolean") forSale = it.isForSale;
    else if (typeof it.purchasable === "boolean") forSale = it.purchasable;
    else if (typeof it.isPurchasable === "boolean") forSale = it.isPurchasable;
    else if (it.isOffSale === true) forSale = false;
    else if (typeof it.price === "number") forSale = "inferred";
    else forSale = undefined;

    const assetTypeId = typeof it.assetType === "number" ? it.assetType : null;
    const { name: assetTypeName, bodySlot } = getAssetTypeInfo(assetTypeId);

    return {
      id: it.id,
      name: it.name,
      description: it.description ?? "",
      price: it.price ?? null,
      itemType: it.itemType ?? "Asset",
      assetTypeId,
      assetTypeName,
      bodySlot,
      forSale,
      taxonomyTags: [],
      createdUtc: it.itemCreatedUtc ?? null,
      isLimited: Array.isArray(it.itemRestrictions)
        ? it.itemRestrictions.some((r) => /limited/i.test(r))
        : false,
      isLimitedUnique: Array.isArray(it.itemRestrictions)
        ? it.itemRestrictions.some((r) => /limitedunique/i.test(r))
        : false,
      itemStatus: Array.isArray(it.itemStatus) ? it.itemStatus : [],
      favoriteCount: typeof it.favoriteCount === "number" ? it.favoriteCount : null,
      offSaleDeadline: it.offSaleDeadline ?? null,
      unitsAvailableForConsumption:
        typeof it.unitsAvailableForConsumption === "number" ? it.unitsAvailableForConsumption : null,
    };
  });
}

// Candidatos del canal de "New Item": ids que Rolimons ya vio y todavia no
// estan en el catalogo de esta corrida (current) ni en state.known. Se
// hidratan y devuelven en el MISMO formato que fetchCurrentItems, para que
// tick() los pueda concatenar a "current" y listo -- pasan por exactamente
// el mismo camino de siempre (filtro de frescura, embed, notify, state.known).
async function fetchRolimonsNewItemRows(state, alreadyPresentIds) {
  if (!ROLIMONS_ENABLED || !ROLIMONS_CHANNEL_ID) return [];
  const seenIds = await pollDiscordChannel(state, ROLIMONS_CHANNEL_ID, "rolimonsNewCursor");

  // (27 nov 2026) COLA DE REINTENTO. Antes, el cursor del canal avanzaba apenas se leia el
  // mensaje de Rolimons: si en ESA corrida Roblox todavia no devolvia el item (pasa con items
  // de evento recien subidos, ej. Wings of Ascension: Rolimons lo vio 12:23 y el bot recien lo
  // detecto 13:22 por la busqueda normal), el aviso de Rolimons se perdia para siempre. Ahora
  // cada id visto queda en state.rolimonsRetry hasta que se procese o pasen 6 horas.
  state.rolimonsRetry ??= {};
  const now = Date.now();
  for (const id of seenIds) {
    if (!state.rolimonsRetry[id] && !state.known[id]) state.rolimonsRetry[id] = now;
  }
  for (const [id, firstSeen] of Object.entries(state.rolimonsRetry)) {
    if (state.known[id] || alreadyPresentIds.has(id) || now - firstSeen > ROLIMONS_RETRY_MS) {
      delete state.rolimonsRetry[id];
    }
  }
  const toHydrate = Object.keys(state.rolimonsRetry);
  if (toHydrate.length === 0) return [];
  console.log(`[Rolimons] ${toHydrate.length} candidato(s) de Rolimons a hidratar:`, toHydrate.join(", "));

  let rows = [];
  try {
    rows = await fetchItemFullDetails(toHydrate);
  } catch (err) {
    console.error("[Rolimons] fetchItemFullDetails lanzo error:", err.message);
  }
  // Los que el endpoint del catalogo no devolvio se piden a la API de economia (la misma que usa
  // GetProductInfo en Roblox), que contesta por cualquier asset aunque todavia no este indexado.
  const got = new Set(rows.map((r) => String(r.id)));
  const missing = toHydrate.filter((id) => !got.has(id));
  if (missing.length > 0) {
    const extra = await fetchEconomyDetails(missing);
    rows = rows.concat(extra);
  }
  const stillMissing = toHydrate.filter((id) => !rows.some((r) => String(r.id) === id));
  console.log(
    `[Rolimons] Hidratados ${rows.length}/${toHydrate.length}.` +
      (stillMissing.length > 0 ? ` En espera para la proxima corrida: ${stillMissing.join(", ")}` : "")
  );
  return rows;
}

// Plan B de hidratacion: economy API (via roproxy), un id por pedido. Devuelve filas en el mismo
// formato que fetchItemFullDetails. Si un item no responde, simplemente no aparece (queda en la
// cola de reintento).
const ROLIMONS_RETRY_MS = 6 * 60 * 60 * 1000;
async function fetchEconomyDetails(ids) {
  const rows = [];
  for (const id of ids.slice(0, 10)) {
    try {
      const res = await fetch(`https://economy.roproxy.com/v2/assets/${id}/details`, {
        headers: { Accept: "application/json" },
      });
      if (!res.ok) {
        console.log(`[Rolimons] economy details ${id}: ${res.status}`);
        continue;
      }
      const it = await res.json();
      if (!it || !it.Name) continue;
      const assetTypeId = typeof it.AssetTypeId === "number" ? it.AssetTypeId : null;
      const { name: assetTypeName, bodySlot } = getAssetTypeInfo(assetTypeId);
      const price = typeof it.PriceInRobux === "number" ? it.PriceInRobux : null;
      rows.push({
        id: Number(id),
        name: it.Name,
        description: it.Description ?? "",
        price,
        itemType: "Asset",
        assetTypeId,
        assetTypeName,
        bodySlot,
        forSale: typeof it.IsForSale === "boolean" ? it.IsForSale : price != null ? "inferred" : false,
        taxonomyTags: [],
        createdUtc: it.Created ?? null,
        isLimited: it.IsLimited === true || it.IsLimitedUnique === true,
        isLimitedUnique: it.IsLimitedUnique === true,
        // la etiqueta "New" evita que el filtro de antiguedad lo descarte: Rolimons solo postea items nuevos
        itemStatus: ["New"],
        favoriteCount: null,
        offSaleDeadline: null,
        unitsAvailableForConsumption: typeof it.Remaining === "number" ? it.Remaining : null,
      });
      await sleep(300);
    } catch (err) {
      console.error(`[Rolimons] economy details ${id} fallo:`, err.message);
    }
  }
  return rows;
}

// ---------- Notificaciones ----------
function robloxThumbnailUrl(assetId) {
  return `https://www.roblox.com/asset-thumbnail/image?assetId=${assetId}&width=150&height=150&format=png`;
}

function robloxItemUrl(assetId) {
  return `https://www.roblox.com/catalog/${assetId}`;
}

async function fetchThumbnailUrl(id, itemType) {
  try {
    // Los bundles NO son assets — tienen su propio namespace de IDs y su
    // propio endpoint de thumbnails. Usar el endpoint de assets con un ID de
    // bundle devuelve una imagen equivocada (o la misma para todos), que es
    // justo el bug reportado.
    const url =
      itemType === "Bundle"
        ? `https://thumbnails.roproxy.com/v1/bundles/thumbnail?bundleIds=${id}&size=150x150&format=png&isCircular=false`
        : `https://thumbnails.roproxy.com/v1/assets?assetIds=${id}&size=150x150&format=png&isCircular=false`;
    const res = await fetch(url, {
      headers: {
        "User-Agent":
          "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36",
      },
    });
    if (!res.ok) return null;
    const data = await res.json();
    return data?.data?.[0]?.imageUrl ?? null;
  } catch {
    return null;
  }
}

// Envia UN mensaje "Item Update" con todos los embeds de esta corrida,
// agrupados por categoria (Bundles primero, luego Accesorios/Assets). Cada
// grupo lleva un embed "divisor" a modo de encabezado de seccion. Discord
// permite max 10 embeds por mensaje, asi que si hay mas se manda en varios
// mensajes seguidos (solo el primero menciona el rol, para no spamear ping).
function sectionHeaderEmbed(label, count) {
  return {
    title: label,
    description: `${count} update${count === 1 ? "" : "s"} detected this run`,
    color: 0x2f3136,
  };
}

// Comparte la política de reintentos del webhook entre el digest y las noticias.
async function sendDiscordWebhook(payload, {
  webhookUrl = DISCORD_WEBHOOK_URL,
  label = "digest",
  logError = console.error,
  timeoutMs,
} = {}) {
  for (let attempt = 1; attempt <= 3; attempt++) {
    try {
      const res = await fetch(webhookUrl, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(payload),
        ...(timeoutMs && { signal: AbortSignal.timeout(timeoutMs) }),
      });
      if (res.ok) return true;
      if (res.status === 429) {
        const body = await res.json().catch(() => ({}));
        const waitMs = Math.min(15000, Math.ceil((body.retry_after ?? 2) * 1000) + 200);
        logError(`Discord 429 (rate limit), esperando ${waitMs}ms (intento ${attempt}/3)`);
        await sleep(waitMs);
      } else {
        logError(`Discord rechazo el ${label}: ${res.status} ${await res.text().catch(() => "")}`);
        break; // 4xx/5xx que no es rate limit: no tiene sentido reintentar en el acto
      }
    } catch (err) {
      logError("Error notificando a Discord:", err);
      await sleep(1000);
    }
  }
  return false;
}

// Devuelve los embeds que NO se pudieron entregar (para reintentarlos en la
// proxima corrida en vez de perderlos). Antes solo se atrapaban errores de red
// y un 400/429/5xx de Discord se perdia en silencio.
async function sendDigest(embeds) {
  if (embeds.length === 0) return [];
  const chunks = [];
  for (let i = 0; i < embeds.length; i += 10) chunks.push(embeds.slice(i, i + 10));

  const failed = [];
  for (let i = 0; i < chunks.length; i++) {
    const mention = i === 0 && Boolean(DISCORD_ROLE_ID);
    const delivered = await sendDiscordWebhook({
      content: mention ? `<@&${DISCORD_ROLE_ID}>` : undefined,
      allowed_mentions: mention ? { roles: [DISCORD_ROLE_ID] } : { parse: [] },
      embeds: chunks[i],
    });
    if (!delivered) failed.push(...chunks[i]);
    if (i < chunks.length - 1) await sleep(1200); // margen para el rate limit de webhooks
  }
  return failed;
}

async function notifyRoblox(payload) {
  const res = await fetch(MESSAGING_URL(UNIVERSE_ID, MESSAGING_TOPIC), {
    method: "POST",
    headers: {
      "x-api-key": ROBLOX_API_KEY,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({ message: JSON.stringify(payload) }),
  });
  if (!res.ok) {
    console.error(`MessagingService fallo: ${res.status} ${await res.text()}`);
    return false;
  }
  return true;
}

// ---------- Avisos de lanzamientos (Experience Notifications, 15 nov 2026) ----------
// El bot es el UNICO que manda estos avisos (el juego ya no): ve todos los lanzamientos, haya o no
// gente jugando. Roblox entrega como mucho 1 aviso por dia por jugador de este juego, solo a mayores
// de 13 que dieron permiso; por eso se manda una sola tanda por dia (UTC). Que item la recibe y cuanto
// espera uno menor se decide en drop-alerts.js.
const DROP_NOTIFY_STORE = "DropNotifySubs_v1";
const DROP_NOTIFY_MAX_PER_RUN = 5000;

// Suscriptores: las claves del DataStore que llena el juego (una por UserId).
async function listDropSubscribers() {
  const ids = [];
  let cursor = "";
  for (let page = 0; page < 100; page++) {
    const url = new URL(`https://apis.roblox.com/datastores/v1/universes/${UNIVERSE_ID}/standard-datastores/datastore/entries`);
    url.searchParams.set("datastoreName", DROP_NOTIFY_STORE);
    url.searchParams.set("limit", "100");
    if (cursor) url.searchParams.set("cursor", cursor);
    const res = await fetch(url, { headers: { "x-api-key": ROBLOX_API_KEY } });
    if (!res.ok) {
      throw new Error(`listar suscriptores fallo: ${res.status} ${await res.text()}`);
    }
    const data = await res.json();
    for (const k of data.keys ?? []) {
      const id = Number(k.key);
      if (Number.isInteger(id) && id > 0) ids.push(id);
    }
    cursor = data.nextPageCursor ?? "";
    if (!cursor) break;
  }
  return ids;
}

async function sendDropNotification(userId, item) {
  const price = Number(item.price ?? 0).toLocaleString("en-US");
  const kind = item.itemType === "Bundle" ? ":Bundle" : "";
  const res = await fetch(`https://apis.roblox.com/cloud/v2/users/${userId}/notifications`, {
    method: "POST",
    headers: { "x-api-key": ROBLOX_API_KEY, "Content-Type": "application/json" },
    body: JSON.stringify({
      source: { universe: `universes/${UNIVERSE_ID}` },
      payload: {
        messageId: DROP_NOTIFY_MESSAGE_ID,
        type: "MOMENT",
        parameters: {
          itemName: { stringValue: String(item.name).slice(0, 60) },
          price: { stringValue: price },
        },
        joinExperience: { launchData: `drop:${item.id}${kind}` }, // el juego abre la ficha de este item
        analyticsData: { category: "NewDrop" },
      },
    }),
  });
  return res.status;
}

// candidates: [{ id, name, price, itemType }] lanzamientos de pago de esta corrida (puede venir vacio: tambien
// hay que revisar los que estaban esperando)
async function sendDropAlerts(state, candidates) {
  if (!DROP_NOTIFY_MESSAGE_ID) return;
  const best = pickDropAlert(state, candidates);
  if (!best) return;
  let subscribers;
  try {
    subscribers = await listDropSubscribers();
  } catch (err) {
    console.error(`Avisos de lanzamiento: ${err.message} (revisa el permiso universe-datastores.objects:list de la API key)`);
    return;
  }
  if (subscribers.length === 0) {
    console.log("Avisos de lanzamiento: nadie suscrito todavia");
    state.dropAlertPending = [];
    return;
  }
  const today = new Date().toISOString().slice(0, 10);
  let sent = 0;
  let failed = 0;
  for (const userId of subscribers.slice(0, DROP_NOTIFY_MAX_PER_RUN)) {
    let status;
    try {
      status = await sendDropNotification(userId, best);
    } catch {
      status = 0;
    }
    if (status === 401 || status === 403) {
      // sin permiso: no tiene sentido seguir ni marcar el dia como hecho
      console.error(`Avisos de lanzamiento: ${status} (revisa el permiso user.user-notification:write de la API key)`);
      return;
    }
    if (status >= 200 && status < 300) sent += 1;
    else failed += 1;
    await sleep(60);
  }
  state.dropAlertLastDay = today;
  state.dropAlertPending = [];
  console.log(
    `Avisos de lanzamiento: "${best.name}" (R$ ${best.price}) a ${subscribers.length} suscriptor(es): ${sent} aceptados, ${failed} rechazados`
  );
}

// Version que, si notifyRoblox falla (ej. "publish limit exceeded" cuando se
// detectan muchos items de golpe), guarda el payload en state.pendingGameSync
// para reintentarlo en la proxima corrida en vez de perderlo silenciosamente.
// El item SI se sigue marcando como "known" (para no repetir el aviso de
// Discord cada 5 min), pero el juego recibira el dato en cuanto se reintente
// con exito.
async function notifyRobloxWithRetry(state, payload) {
  const ok = await notifyRoblox(payload);
  if (!ok) {
    state.pendingGameSync.push(payload);
  }
  // Pequena pausa entre publicaciones sucesivas para no ráfaguear el limite
  // de MessagingService cuando se detectan muchos items en una sola corrida
  // (ej. la primera vez que corre un query nuevo).
  await sleep(1100);
}

// ---------- Ciclo principal ----------
// Estado de la corrida actual, para poder guardarlo si GitHub Actions cancela o
// corta el job (SIGTERM) antes de llegar al saveState final.
let currentState = null;
let shuttingDown = false;
process.on("SIGTERM", async () => {
  if (shuttingDown) return;
  shuttingDown = true;
  console.error("SIGTERM recibido (cancelacion/timeout del job): guardando estado antes de salir...");
  try {
    if (currentState) await saveState(currentState);
  } catch (err) {
    console.error("No se pudo guardar el estado en SIGTERM:", err);
  }
  process.exit(143);
});

async function tick(preloadedState) {
  // (29 oct 2026) en modo ventana (varias corridas por job) el estado se carga UNA vez y se reusa en memoria
  const state = preloadedState ?? (await loadState());
  currentState = state;
  state.pendingGameSync ??= []; // compatibilidad con state.json de corridas viejas
  state.pendingDigest ??= []; // avisos de Discord pendientes (ver pushEmbed)
  // (12 dic 2026) Limpieza unica: los clasicos que el radar guardo o aviso entre el 10 y el 12 dic recibieron
  // firstSeenAt de "ahora", y el juego los mostro en stands y Featured como nuevos. Se les quita la fecha.
  if (!state.migReturningNoFirstSeen) {
    let fixed = 0;
    for (const k of Object.values(state.known)) {
      const radarSilent = k.onSaleAtFirstSight === true;
      const radarNew = k.returning === true && k.relistedAt && k.firstSeenAt && Math.abs(k.firstSeenAt - k.relistedAt) < 5 * 60 * 1000;
      if ((radarSilent || radarNew) && k.firstSeenAt != null) {
        k.firstSeenAt = null;
        fixed += 1;
      }
    }
    state.migReturningNoFirstSeen = true;
    console.log(`[Limpieza] ${fixed} clasico(s) del radar sin fecha de "nuevo"`);
  }
  // (12 dic 2026, 2) Igual para los silenciados por antiguos en el paso 1 (skippedAsOld): tambien tenian fecha.
  if (!state.migSkippedOldNoFirstSeen) {
    let fixed = 0;
    for (const k of Object.values(state.known)) {
      if (k.skippedAsOld === true && k.firstSeenAt != null) {
        k.firstSeenAt = null;
        fixed += 1;
      }
    }
    state.migSkippedOldNoFirstSeen = true;
    console.log(`[Limpieza] ${fixed} item(s) antiguos silenciados sin fecha de "nuevo"`);
  }
  const dropAlerts = []; // (15 nov 2026) lanzamientos de pago de esta corrida, para sendDropAlerts

  // Reintentar primero los mensajes que no pudieron publicarse en la corrida
  // anterior (ej. por "publish limit exceeded"), antes de generar mensajes
  // nuevos. Los que vuelvan a fallar se quedan en la cola para la siguiente.
  if (state.pendingGameSync.length > 0) {
    console.log(`Reintentando ${state.pendingGameSync.length} mensaje(s) pendiente(s) de la corrida anterior...`);
    const stillPending = [];
    for (const payload of state.pendingGameSync) {
      const ok = await notifyRoblox(payload);
      if (!ok) stillPending.push(payload);
      await sleep(1100);
    }
    state.pendingGameSync = stillPending;
    console.log(`Pendientes resueltos: ${state.pendingGameSync.length === 0 ? "todos" : `quedan ${stillPending.length}`}`);
  }

  let current;
  try {
    current = await fetchCurrentItems();
  } catch (err) {
    console.error("Error consultando catalogo:", err.message);
    return;
  }

  // Rolimons (opcional): candidatos que ese bot ya vio y nuestra propia
  // busqueda por categoria todavia no alcanzo. Se agregan a "current" ANTES
  // de calcular currentIds, asi entran a exactamente el mismo pipeline que
  // el resto (filtro de frescura, embed "New Item", notifyRobloxWithRetry,
  // state.known) sin ningun camino especial.
  if (!ROLIMONS_ENABLED) {
    console.log("[Rolimons] desactivado: falta DISCORD_BOT_TOKEN o ROLIMONS_CHANNEL_ID en los secrets del workflow.");
  }
  if (ROLIMONS_ENABLED) {
    try {
      const alreadyPresentIds = new Set(current.map((i) => String(i.id)));
      const rolimonsRows = await fetchRolimonsNewItemRows(state, alreadyPresentIds);
      current = current.concat(rolimonsRows);
    } catch (err) {
      console.error("[Rolimons] Error en fetchRolimonsNewItemRows:", err.message);
    }
  }

  // (10 dic 2026) Radar de re-ventas (ver RELIST_RADAR_QUERY). Solo junta candidatos aca; se confirman
  // y avisan en el paso 2.7, despues de los pasos 2.5/2.6 para no repetir un aviso que ellos ya dieron.
  // Un item de pago a la venta que nunca vimos y es reciente entra al flujo normal de "item nuevo".
  const radarReturning = [];
  const radarNow = Date.now();
  if (!/^off$/i.test(RELIST_RADAR_QUERY) && (!state.lastRelistRadarAt || radarNow - state.lastRelistRadarAt >= RELIST_RADAR_EVERY_MS)) {
    try {
      const radar = await fetchRelistRadar();
      state.lastRelistRadarAt = radarNow;
      const presentIds = new Set(current.map((i) => String(i.id)));
      const pool = poolSets(state);
      const poolReady = pool.p.stage === "done" || Boolean(pool.p.builtAt);
      state.radarBundleHits ??= {};
      for (const it of radar) {
        const id = String(it.id);
        // Lo que el radar ve fuera de venta entra a la lista (asi un item que sale y vuelve se reconoce).
        if (it.forSale === false) {
          (it.itemType === "Bundle" ? pool.bundles : pool.assets).add(id);
          delete state.radarBundleHits[id];
          continue;
        }
        const onSalePaid = it.forSale !== undefined && typeof it.price === "number" && it.price > 0;
        if (!onSalePaid || isNonAccessory(it)) continue;
        // Bundles: el endpoint de detalles no confirma bien su venta, asi que se pide verlo a la venta en
        // 2 pasadas seguidas del radar (~1 min) antes de avisar.
        if (it.itemType === "Bundle") {
          state.radarBundleHits[id] = (state.radarBundleHits[id] ?? 0) + 1;
          it.radarHits = state.radarBundleHits[id];
        }
        const k = state.known[id];
        if (k) {
          if (k.forSale === false && !k.nonAccessory) radarReturning.push(it);
          // (24 dic 2026) guardado antes sin aviso (no estaba en la lista de fuera de venta) pero es una
          // venta de evento: se avisa ahora como "vuelve a la venta".
          else if (k.onSaleAtFirstSight === true && !k.returning && !k.nonAccessory && isEventSale(it)) radarReturning.push(it);
          continue;
        }
        const created = it.createdUtc ? Date.parse(it.createdUtc) : NaN;
        if (Number.isFinite(created) && radarNow - created > RETURNING_MIN_AGE_MS) {
          if (pool.assets.has(id) || pool.bundles.has(id) || isEventSale(it)) {
            radarReturning.push(it);
          } else if (poolReady) {
            // Nunca lo vimos fuera de venta: casi seguro siempre estuvo a la venta. Se guarda sin aviso.
            console.log(`[Radar] ${it.name} (${id}) esta a la venta pero no estaba en la lista de fuera de venta: se guarda sin aviso`);
            state.known[id] = {
              name: it.name, price: it.price, forSale: true, itemType: it.itemType, assetTypeId: it.assetTypeId,
              assetTypeName: it.assetTypeName, bodySlot: it.bodySlot, taxonomyTags: it.taxonomyTags ?? [],
              isLimited: it.isLimited, isLimitedUnique: it.isLimitedUnique, offSaleDeadline: it.offSaleDeadline ?? null,
              unitsAvailableForConsumption: it.unitsAvailableForConsumption ?? null, originalUnits: null,
              isHighValue: false, firstSeenAt: null, skippedAsOld: true, onSaleAtFirstSight: true, // sin fecha: el juego no lo muestra como nuevo
            };
          }
          // Si la lista todavia se esta armando, se deja para una corrida siguiente (no se guarda nada).
        } else if (!presentIds.has(id)) {
          current.push(it);
          presentIds.add(id);
        }
      }
      savePoolSets(pool.p, pool.assets, pool.bundles);
      // Se olvidan los conteos de bundles que dejaron de verse a la venta.
      const seenOnSale = new Set(radar.filter((x) => x.itemType === "Bundle" && x.forSale !== false).map((x) => String(x.id)));
      for (const bid of Object.keys(state.radarBundleHits)) if (!seenOnSale.has(bid)) delete state.radarBundleHits[bid];
      if (radarReturning.length > 0) {
        console.log(`[Radar] ${radarReturning.length} posible(s) item(s) que vuelven a la venta: ${radarReturning.map((i) => i.name).join(", ")}`);
      }
    } catch (err) {
      console.error("[Radar] Error consultando mas vendidos:", err.message);
    }
  }
  // Lista de fuera de venta: se arma de a una pagina por corrida y, ya armada, se revisa por tandas.
  if (!/^off$/i.test(RELIST_RADAR_QUERY)) {
    try {
      await advancePool(state);
      const inRadar = new Set(radarReturning.map((x) => String(x.id)));
      for (const it of await rotatePool(state)) {
        if (!inRadar.has(String(it.id)) && !isNonAccessory(it)) radarReturning.push(it);
      }
    } catch (err) {
      console.error("[Lista fuera de venta] Error:", err.message);
    }
  }

  const currentIds = new Set(current.map((i) => String(i.id)));
  // Number("") es 0, no NaN — si el secret FEATURED_MIN_PRICE no existe,
  // GitHub Actions manda un string vacio (no "undefined"), lo que rompia el
  // default del destructuring de arriba y dejaba minValue en 0 (por eso
  // CUALQUIER item con precio se marcaba "High Value"). Este fallback cubre
  // ese caso sin depender de que el secret exista.
  const minValue = Number(FEATURED_MIN_PRICE) || 1000;
  const dateLabel = (ts) =>
    ts
      ? new Date(ts).toLocaleString("en-US", {
          year: "numeric",
          month: "2-digit",
          day: "2-digit",
          hour: "2-digit",
          minute: "2-digit",
        })
      : "None";
  const qtyLabel = (n) => (n != null ? n.toLocaleString("en-US") : "Unlimited");

  // Embeds construidos esta corrida, agrupados por itemType para el digest
  // final ("Item Update"). No se manda nada a Discord hasta el final del
  // tick; el juego (notifyRoblox) si recibe cada evento en tiempo real.
  // OJO (Octubre 2026): los embeds viven en state.pendingDigest (se guarda con
  // el resto del estado). Asi un item marcado como "known" y su aviso de Discord
  // se persisten JUNTOS: si la corrida se corta (timeout / cancelacion de
  // GitHub Actions) el aviso pendiente se manda en la siguiente corrida, y si
  // el estado no llega a guardarse el item vuelve a detectarse (nunca quedan
  // "avisos repetidos" por un estado sin guardar ni avisos perdidos).
  state.pendingDigest ??= [];
  const pushEmbed = (itemType, embed) => {
    state.pendingDigest.push({ t: itemType || "Asset", embed });
  };

  // 1) Items nuevos (aparecen ahora, no estaban en el estado).
  // OJO: "nuevo para el bot" no es lo mismo que "nuevo en Roblox". Con
  // SortType=6 (RecentlyCreated/RecentlyUpdated), items clasicos que Roblox
  // toca en bloque (ej. migraciones de metadata) tambien suben al tope del
  // ordenamiento y aparecen aqui la primera vez que el bot los ve, aunque
  // tengan anios. Se filtran por itemCreatedUtc real antes de notificar: si
  // el item es viejo, se guarda igual como conocido (para no reprocesarlo
  // cada ciclo) pero SIN disparar notificacion a Discord/juego.
  const ITEM_FRESHNESS_THRESHOLD_MS = 5 * 24 * 60 * 60 * 1000; // 5 dias
  const allNewItems = current.filter((i) => !state.known[i.id]);
  const newItems = [];

  for (const item of allNewItems) {
    const createdAt = item.createdUtc ? new Date(item.createdUtc).getTime() : null;
    const ageMs = createdAt != null && !Number.isNaN(createdAt) ? Date.now() - createdAt : null;
    // Bug reportado (Octubre 2026): Roblox crea muchos items VARIOS DIAS (o semanas)
    // antes de ponerlos a la venta, asi que itemCreatedUtc solo no sirve para
    // saber si algo "salio nuevo": un lanzamiento real se descartaba en silencio
    // como "antiguo". La etiqueta "New" que pone Roblox (itemStatus) si indica
    // lanzamiento reciente, asi que un item con esa etiqueta NUNCA se descarta.
    const hasNewTag = (item.itemStatus ?? []).some((s) => /new/i.test(s));
    // CAMBIO (29 oct 2026): Roblox sube muchos items DIAS antes y los deja ocultos hasta el lanzamiento.
    // Bloodsteel Bathelm (R$50,000), Scorched Riddling Skull y The Ashen Reaper se crearon el 21 oct, salieron
    // a la venta el 27 y el filtro de 5 dias los silencio: ni Discord ni el juego se enteraron. Un item que
    // aparece A LA VENTA y con precio se considera lanzamiento real si se creo hace menos de 90 dias (el ruido
    // de las migraciones de Roblox son items de hace anios). Los fuera de venta siguen con el limite de 5 dias.
    // Bundles: la busqueda a veces no trae una fecha valida; sin fecha creible no se descartan por edad.
    const onSaleWithPrice = item.forSale !== false && typeof item.price === "number" && item.price > 0;
    const ON_SALE_FRESHNESS_MS = 90 * 24 * 60 * 60 * 1000;
    const createdYear = createdAt != null && !Number.isNaN(createdAt) ? new Date(createdAt).getUTCFullYear() : null;
    const unknownBundleAge = item.itemType === "Bundle" && (createdYear == null || createdYear < 2006);
    const freshLimit = onSaleWithPrice ? ON_SALE_FRESHNESS_MS : ITEM_FRESHNESS_THRESHOLD_MS;
    const isStale = !unknownBundleAge && ageMs != null && ageMs > freshLimit && !hasNewTag;

    // Piezas sueltas de un bundle (Octubre 2026, Hollow Horseman): Roblox publica
    // cada pieza (Torso, Cape, Coat...) como asset, pero NO las vende por separado.
    // La API las devuelve sin priceStatus, sin flag de venta y sin precio, asi que
    // forSale quedaba undefined y se guardaban/anunciaban como "a la venta". Un
    // asset sin NINGUNA senal de venta ni precio (y no Limited) se guarda como
    // conocido fuera de venta, sin aviso a Discord ni al juego. Los items gratis
    // traen priceStatus "Free", asi que no caen aqui. Si algun dia se venden
    // sueltas, la autocorreccion (paso 2.5) las detecta como relist.
    const isLoosePiece =
      item.itemType !== "Bundle" &&
      item.forSale === undefined &&
      item.price == null &&
      !item.isLimited &&
      !item.isLimitedUnique;

    if (isNonAccessory(item)) {
      console.log(`No es un accesorio (${item.assetTypeName}), se guarda sin notificar: ${item.name} (${item.id})`);
      state.known[item.id] = {
        name: item.name,
        price: item.price ?? null,
        forSale: false,
        itemType: item.itemType,
        assetTypeId: item.assetTypeId,
        assetTypeName: item.assetTypeName,
        bodySlot: item.bodySlot,
        taxonomyTags: item.taxonomyTags ?? [],
        isLimited: false,
        isLimitedUnique: false,
        offSaleDeadline: null,
        unitsAvailableForConsumption: null,
        originalUnits: null,
        isHighValue: false,
        firstSeenAt: Date.now(),
        nonAccessory: true,
      };
      continue;
    }

    if (isLoosePiece) {
      console.log(`Asset sin precio ni venta propia (probable pieza de bundle), se guarda fuera de venta sin notificar: ${item.name} (${item.id})`);
      state.known[item.id] = {
        name: item.name,
        price: null,
        forSale: false,
        itemType: item.itemType,
        assetTypeId: item.assetTypeId,
        assetTypeName: item.assetTypeName,
        bodySlot: item.bodySlot,
        taxonomyTags: item.taxonomyTags ?? [],
        isLimited: false,
        isLimitedUnique: false,
        offSaleDeadline: item.offSaleDeadline ?? null,
        unitsAvailableForConsumption: item.unitsAvailableForConsumption ?? null,
        originalUnits: item.unitsAvailableForConsumption ?? null,
        isHighValue: false,
        firstSeenAt: Date.now(),
        loosePiece: true,
      };
      continue;
    }

    if (isStale) {
      console.log(
        `Item antiguo detectado por primera vez (creado ${item.createdUtc}, forSale=${item.forSale}, price=${item.price}, status=[${(item.itemStatus ?? []).join(",")}]), se agrega como conocido sin notificar: ${item.name} (${item.id})`
      );
      // Se guarda como conocido "silenciosamente" para que no se re-evalue
      // en cada tick, pero saltando todo el bloque de abajo (pushEmbed,
      // notifyRobloxWithRetry): nunca genera notificacion.
      state.known[item.id] = {
        name: item.name,
        price: item.price,
        forSale: item.forSale !== false,
        itemType: item.itemType,
        assetTypeId: item.assetTypeId,
        assetTypeName: item.assetTypeName,
        bodySlot: item.bodySlot,
        taxonomyTags: item.taxonomyTags ?? [],
        isLimited: item.isLimited,
        isLimitedUnique: item.isLimitedUnique,
        offSaleDeadline: item.offSaleDeadline ?? null,
        unitsAvailableForConsumption: item.unitsAvailableForConsumption ?? null,
        originalUnits: item.unitsAvailableForConsumption ?? null,
        isHighValue: false,
        // (12 dic 2026) sin fecha: firstSeenAt es lo que el juego, el titulo y la portada usan para "lo nuevo",
        // y un item silenciado por antiguo no lo es (Spring Fairy y Teapot Hat aparecieron en los stands asi).
        firstSeenAt: null,
        skippedAsOld: true, // visible en DEBUG_CHECK_IDS: lo vio pero lo silencio el filtro de frescura
      };
      continue;
    }
    newItems.push(item);
  }

  let processedNew = 0;
  for (const item of newItems) {
    // Checkpoint: si hay muchos items nuevos de golpe (cada uno tarda ~1-3 s por la
    // pausa de MessagingService + miniatura), guardar de a ratos evita que un corte
    // a mitad de corrida lo repita todo en la siguiente.
    if (processedNew > 0 && processedNew % 10 === 0) await saveState(state);
    processedNew += 1;
    console.log(`New item detected: ${item.name} (${item.id})`);
    // (29 oct 2026) PROXIMO LANZAMIENTO: Roblox lo subio pero todavia no lo vende (fuera de venta, sin precio o
    // con el provisional de R$1). Es lo que anuncia Mr. Notifier como "upcoming". Antes salia como un item
    // fuera de venta mas; ahora se marca, y el paso 2.6 lo revisa en cada corrida para avisar al momento en
    // que sale a la venta.
    const isUpcoming = item.forSale === false && (item.price == null || item.price <= 1) && item.itemType !== "Bundle";
    const saleLabel =
      item.forSale === true
        ? "Yes"
        : item.forSale === "inferred"
        ? "Likely (inferred from price)"
        : item.forSale === false
        ? "No"
        : "Unknown";
    const isNew = item.itemStatus.some((s) => /new/i.test(s));
    const allTags = [...item.itemStatus, ...(item.taxonomyTags ?? [])];
    const tagsLabel = allTags.length > 0 ? allTags.join(", ") : "None";
    // Si el item no esta a la venta, el precio que trae la API puede ser un
    // valor residual sin sentido (ej. "1"). Mostramos "None" en ese caso en
    // vez de un numero enganoso.
    const priceLabel = item.forSale === false ? "None" : item.price != null ? `${item.price} R$` : "N/A";
    const thumbnailUrl = (await fetchThumbnailUrl(item.id, item.itemType)) || robloxThumbnailUrl(item.id);
    const isHighValue = item.forSale !== false && item.price != null && item.price >= minValue;
    // Para accesorios individuales mostramos el tipo especifico (ej. "Hat",
    // "Neck Accessory"); para bundles no hay assetType, asi que cae al
    // itemType general ("Bundle").
    const typeLabel = item.assetTypeName ?? item.itemType;
    // "Units Available" solo tiene sentido para items Limited/LimitedUnique
    // con cupo real. Para items normales este campo puede venir en 0 sin
    // significar "agotado" — simplemente no aplica, y mostrar "0" ahi
    // confundia (por eso el bug reportado).
    const unitsLabel = item.isLimited || item.isLimitedUnique ? qtyLabel(item.unitsAvailableForConsumption) : "N/A (not limited)";

    pushEmbed(item.itemType, {
      title: isUpcoming ? `🔜 Upcoming Item - ${item.name}` : `✨ New Item - ${item.name}`,
      description: item.description || undefined,
      url: robloxItemUrl(item.id),
      color: item.forSale === false ? 0xf1c40f : isHighValue ? 0xe67e22 : 0x2ecc71,
      thumbnail: { url: thumbnailUrl },
      timestamp: new Date().toISOString(),
      fields: [
        { name: "🆔 ID", value: String(item.id), inline: true },
        { name: "📦 Type", value: typeLabel, inline: true },
        { name: "🧍 Body Slot", value: item.bodySlot ?? "N/A", inline: true },
        { name: "💵 Price", value: priceLabel, inline: true },
        { name: "🔒 Limited?", value: item.isLimitedUnique ? "Yes (fixed qty)" : item.isLimited ? "Yes" : "No", inline: true },
        { name: "💸 On Sale?", value: saleLabel, inline: true },
        { name: "🆕 New Tag?", value: isNew ? "Yes" : "No", inline: true },
        { name: "⏰ Sale Deadline", value: dateLabel(item.offSaleDeadline), inline: true },
        { name: "📦 Units Available", value: unitsLabel, inline: true },
        { name: "🌟 High Value?", value: isHighValue ? "Yes" : "No", inline: true },
        { name: "💎 Item Tags", value: tagsLabel, inline: false },
      ],
    });

    await notifyRobloxWithRetry(state, {
      type: "ITEM_ADDED",
      id: item.id,
      name: item.name,
      itemType: item.itemType,
      assetTypeId: item.assetTypeId,
      assetTypeName: item.assetTypeName,
      bodySlot: item.bodySlot,
      price: item.forSale === false ? null : item.price,
      // Se manda un booleano limpio al juego (Lua no deberia tener que
      // lidiar con el estado interno "inferred" que usamos solo para el
      // texto del embed de Discord). Un valor no confirmado por la API se
      // trata como "probablemente si" salvo que se demuestre lo contrario.
      forSale: item.forSale !== false,
      // Aparte, se informa si ese "true" es un dato confirmado por la API o
      // una inferencia nuestra (ej. Bundles que no traen priceStatus). El
      // juego puede usar esto para, por ejemplo, mostrar un badge "?" en
      // vez de tratarlo con la misma certeza que un item confirmado.
      forSaleConfirmed: item.forSale === true || item.forSale === false,
      isLimited: item.isLimited,
      isLimitedUnique: item.isLimitedUnique,
      offSaleDeadline: item.offSaleDeadline,
      unitsAvailableForConsumption: item.unitsAvailableForConsumption,
      unitsSold: 0,
      isHighValue,
      favoriteCount: item.favoriteCount,
      upcoming: isUpcoming || undefined,
      firstSeenAt: Date.now(), // el tablero de lanzamientos del juego lo necesita para mostrarlo al instante
    });
    if (!isUpcoming && item.forSale !== false && (item.price ?? 0) >= 1 && !isNonAccessory(item)) {
      dropAlerts.push({ id: item.id, name: item.name, price: item.price, itemType: item.itemType });
    }
    state.known[item.id] = {
      name: item.name,
      price: item.price,
      forSale: item.forSale !== false,
      itemType: item.itemType,
      assetTypeId: item.assetTypeId,
      assetTypeName: item.assetTypeName,
      bodySlot: item.bodySlot,
      taxonomyTags: item.taxonomyTags ?? [],
      isLimited: item.isLimited,
      isLimitedUnique: item.isLimitedUnique,
      offSaleDeadline: item.offSaleDeadline ?? null,
      unitsAvailableForConsumption: item.unitsAvailableForConsumption ?? null,
      // Cupo original visto la primera vez que detectamos el item. Sirve de
      // base para calcular "unidades vendidas" en LimitedUnique. OJO: si el
      // bot arranca despues de que ya se vendieron algunas, esto no sera el
      // total real desde el lanzamiento, solo desde que el bot lo detecto.
      originalUnits: item.unitsAvailableForConsumption ?? null,
      isHighValue,
      firstSeenAt: Date.now(),
      ...(isUpcoming ? { upcoming: true } : {}),
    };
  }

  // 1.5) Rolimons "New Limited": items que se volvieron Limited. Dos casos:
  //   a) Ya estaba en state.known (lo veniamos vendiendo como compra
  //      directa) -> avisar YA con isLimited=true explicito, sin esperar
  //      la revalidacion periodica de 5 min de mas abajo. El payload
  //      ITEM_RELISTED normal (bloque 2.5) NUNCA trae isLimited -- este es
  //      justo el caso que lo completa.
  //   b) Recien se agrego a state.known EN ESTE MISMO tick (bloque 1 de
  //      arriba, si tambien lo posteo el canal de "New Item") -> si ya
  //      quedo con isLimited=true real (desde itemRestrictions), no hay
  //      nada que hacer aca, se salta solo (evita el evento duplicado).
  //   c) No esta en state.known en absoluto todavia -> no se procesa aca;
  //      si es genuinamente nuevo deberia aparecer tambien en el canal de
  //      "New Item" de Rolimons y entrar por el bloque 1 normal.
  if (ROLIMONS_ENABLED && ROLIMONS_LIMITED_CHANNEL_ID) {
    try {
      const limitedIds = await pollDiscordChannel(state, ROLIMONS_LIMITED_CHANNEL_ID, "rolimonsLimitedCursor");
      for (const idStr of limitedIds) {
        const known = state.known[idStr];
        if (!known || known.isLimited === true) continue; // caso b/c de arriba

        console.log(`[Rolimons] ${known.name} (${idStr}) se volvio Limited -- avisando ya, sin esperar la revalidacion periodica.`);
        known.isLimited = true;

        const thumbnailUrl = (await fetchThumbnailUrl(idStr, known.itemType)) || robloxThumbnailUrl(idStr);
        pushEmbed(known.itemType, {
          title: `🔒 Became Limited (via Rolimons) - ${known.name}`,
          url: robloxItemUrl(idStr),
          color: 0x9b59b6,
          thumbnail: { url: thumbnailUrl },
          timestamp: new Date().toISOString(),
          fields: [
            { name: "🆔 ID", value: String(idStr), inline: true },
            { name: "📦 Type", value: known.assetTypeName ?? known.itemType, inline: true },
          ],
        });

        await notifyRobloxWithRetry(state, {
          type: "ITEM_RELISTED",
          id: Number(idStr),
          name: known.name,
          itemType: known.itemType,
          assetTypeId: known.assetTypeId,
          assetTypeName: known.assetTypeName,
          bodySlot: known.bodySlot,
          // Explicito: CatalogUpdateListener.fillLimitedFields ya prefiere
          // este campo sobre el fallback conservador cuando no viene nil,
          // no hace falta tocar nada del lado de Studio.
          isLimited: true,
          isLimitedUnique: known.isLimitedUnique === true,
        });
      }
    } catch (err) {
      console.error("[Rolimons] Error procesando canal de Limiteds:", err.message);
    }
  }

  // 2) Items que ya conociamos y hay que reconfirmar contra el endpoint de
  // detalles. Dos casos se combinan aqui:
  //   a) Items que ya no aparecen en la busqueda actual (pueden estar fuera
  //      de la primera(s) pagina(s) simplemente por orden, asi que se
  //      reconfirman antes de avisar que salieron de venta).
  //   b) Cada FULL_RECHECK_INTERVAL_MS, TODOS los items marcados forSale:true
  //      se reconfirman, incluso si siguen apareciendo en la busqueda — un
  //      item puede volverse Limited (dejar de ser comprable directo) sin
  //      desaparecer de los resultados de esa categoria, y (a) por si solo
  //      nunca lo habria detectado.
  const FULL_RECHECK_INTERVAL_MS = 5 * 60 * 1000; // 5 minutos
  const now = Date.now();
  const dueForFullRecheck =
    !state.lastFullRecheckAt || now - state.lastFullRecheckAt >= FULL_RECHECK_INTERVAL_MS;

  const idsToVerifySet = new Set(
    Object.keys(state.known).filter((id) => state.known[id].forSale && !currentIds.has(id))
  );
  // (6 nov 2026) Items "calientes": detectados hace menos de 7 dias, o con fecha de fin de venta cercana. Son los
  // que suelen salir de venta pronto y, como siguen apareciendo en la busqueda, antes solo se revisaban en la
  // revalidacion completa (cada 5 min) y con 2 confirmaciones: el aviso de salida llegaba 5-10 min tarde
  // (Alebrije Griffin Pet: ~9 min despues que Mr. Notifier). Ahora se revisan en CADA pasada (cada 30 s) y la
  // segunda confirmacion llega en la pasada siguiente. Son pocos, asi que cuesta 1 consulta mas por pasada.
  const HOT_FRESH_MS = 7 * 24 * 60 * 60 * 1000;
  const HOT_DEADLINE_MS = 24 * 60 * 60 * 1000;
  let hotCount = 0;
  for (const [id, k] of Object.entries(state.known)) {
    if (!k.forSale || k.skippedAsOld) continue;
    // (10 dic 2026) los que volvieron a la venta tambien suelen salir pronto (ventas de 24-48 h)
    const fresh = (k.firstSeenAt && now - k.firstSeenAt < HOT_FRESH_MS) || (k.relistedAt && now - k.relistedAt < HOT_FRESH_MS);
    const deadline = k.offSaleDeadline ? Date.parse(k.offSaleDeadline) : NaN;
    const nearDeadline = Number.isFinite(deadline) && Math.abs(deadline - now) < HOT_DEADLINE_MS;
    if (fresh || nearDeadline) {
      if (!idsToVerifySet.has(id)) hotCount += 1;
      idsToVerifySet.add(id);
    }
  }
  if (hotCount > 0 && !dueForFullRecheck) {
    console.log(`Revision rapida: ${hotCount} item(s) reciente(s) o con fin de venta cercano`);
  }
  if (dueForFullRecheck) {
    for (const id of Object.keys(state.known)) {
      if (state.known[id].forSale) idsToVerifySet.add(id);
    }
    state.lastFullRecheckAt = now;
    console.log(
      `Revalidacion periodica completa: revisando ${idsToVerifySet.size} item(s) conocido(s) marcados a la venta`
    );
  }
  const missingIds = [...idsToVerifySet];

  if (missingIds.length > 0) {
    const status = await checkStillForSale(
      missingIds.map((id) => ({ id: Number(id), itemType: state.known[id].itemType }))
    );
    for (const id of missingIds) {
      const stillForSale = status[id]?.purchasable;
      if (stillForSale === true) {
        delete state.known[id].removeStrikes;
      }
      if (stillForSale === false) {
        const item = state.known[id];
        // Histeresis (Octubre 2026): una sola respuesta "no comprable" de roproxy puede ser
        // un falso positivo y generaba ciclos "Removed -> Relisted" repetidos en Discord. Se
        // exige que se confirme en 2 revalidaciones seguidas antes de avisar.
        item.removeStrikes = (item.removeStrikes ?? 0) + 1;
        if (item.removeStrikes < 2) {
          console.log(`Posible salida de venta (1/2, se confirma en la proxima revalidacion): ${item.name} (${id})`);
          continue;
        }
        delete item.removeStrikes;
        console.log(`Item removed from sale: ${item.name} (${id})`);
        const thumbnailUrl = (await fetchThumbnailUrl(id, item.itemType)) || robloxThumbnailUrl(id);
        const typeLabel = item.assetTypeName ?? item.itemType;

        pushEmbed(item.itemType, {
          title: `📉 Item Removed From Sale - ${item.name}`,
          url: robloxItemUrl(id),
          color: 0xe74c3c,
          thumbnail: { url: thumbnailUrl },
          timestamp: new Date().toISOString(),
          fields: [
            { name: "🆔 ID", value: String(id), inline: true },
            { name: "📦 Type", value: typeLabel, inline: true },
            { name: "🧍 Body Slot", value: item.bodySlot ?? "N/A", inline: true },
            { name: "💵 Last Price", value: item.price != null ? `${item.price} R$` : "N/A", inline: true },
          ],
        });
        await notifyRobloxWithRetry(state, {
          type: "ITEM_REMOVED",
          id: Number(id),
          name: item.name,
          itemType: item.itemType,
          assetTypeId: item.assetTypeId,
          assetTypeName: item.assetTypeName,
          bodySlot: item.bodySlot,
        });
        state.known[id].forSale = false;
      }
      // si stillForSale es true o undefined (fallo de red), no hacemos nada:
      // seguimos considerandolo a la venta y lo reintentamos el proximo ciclo
    }
  }

  // 2.5) Autocorreccion: items marcados forSale:false (por un ITEM_REMOVED
  // anterior, sea correcto o un falso positivo de un bug ya corregido) que
  // en realidad siguen o volvieron a estar a la venta. Se revisan en la
  // misma revalidacion periodica de 5 min que el paso 2, para no sumar
  // llamadas extra a la API fuera de ese intervalo.
  // Candidatos a "lanzamiento" (ver paso 2.6): se revisan aparte, en cada corrida, asi que el 2.5 los salta.
  const UPCOMING_WINDOW_MS = 14 * 24 * 60 * 60 * 1000;
  const isUpcomingCandidate = (id) => {
    const k = state.known[id];
    if (k.forSale !== false || k.itemType === "Bundle" || k.loosePiece || k.released || k.skippedAsOld || isNonAccessory(k)) return false;
    if (!k.firstSeenAt || now - k.firstSeenAt > UPCOMING_WINDOW_MS) return false;
    return k.upcoming === true || k.price == null || k.price <= 1;
  };
  if (dueForFullRecheck) {
    const offSaleIds = Object.keys(state.known).filter(
      (id) => state.known[id].forSale === false && !isUpcomingCandidate(id) && !isNonAccessory(state.known[id])
    );
    if (offSaleIds.length > 0) {
      const relistStatus = await checkStillForSale(
        offSaleIds.map((id) => ({ id: Number(id), itemType: state.known[id].itemType }))
      );
      for (const id of offSaleIds) {
        if (relistStatus[id]?.purchasable !== true) {
          delete state.known[id].relistStrikes;
          continue;
        }
        if (relistStatus[id]?.purchasable === true && !notifiedRelistedThisProcess.has(id)) {
          const item = state.known[id];
          // Misma histeresis que en la salida de venta: 2 confirmaciones seguidas.
          item.relistStrikes = (item.relistStrikes ?? 0) + 1;
          if (item.relistStrikes < 2) {
            console.log(`Posible relist (1/2, se confirma en la proxima revalidacion): ${item.name} (${id})`);
            continue;
          }
          delete item.relistStrikes;
          notifiedRelistedThisProcess.add(id);
          console.log(`Item relisted (vuelve a la venta): ${item.name} (${id})`);
          const thumbnailUrl = (await fetchThumbnailUrl(id, item.itemType)) || robloxThumbnailUrl(id);
          const typeLabel = item.assetTypeName ?? item.itemType;

          pushEmbed(item.itemType, {
            title: `📈 Item Relisted - ${item.name}`,
            url: robloxItemUrl(id),
            color: 0x2ecc71,
            thumbnail: { url: thumbnailUrl },
            timestamp: new Date().toISOString(),
            fields: [
              { name: "🆔 ID", value: String(id), inline: true },
              { name: "📦 Type", value: typeLabel, inline: true },
              { name: "🧍 Body Slot", value: item.bodySlot ?? "N/A", inline: true },
            ],
          });
          await notifyRobloxWithRetry(state, {
            type: "ITEM_RELISTED",
            id: Number(id),
            name: item.name,
            itemType: item.itemType,
            assetTypeId: item.assetTypeId,
            assetTypeName: item.assetTypeName,
            bodySlot: item.bodySlot,
            price: typeof relistStatus[id]?.price === "number" ? relistStatus[id].price : item.price,
          });
          if (typeof relistStatus[id]?.price === "number") item.price = relistStatus[id].price;
          state.known[id].forSale = true;
        }
      }
    }
  }

  // 2.6) LANZAMIENTOS (29 oct 2026). Los items "upcoming" (vistos fuera de venta y sin precio real en los
  // ultimos 14 dias) se revisan en CADA corrida contra el endpoint de detalles, que no depende del indice de
  // busqueda de Roblox (ese tarda 10-25 min en mostrar items nuevos). Antes solo se miraban cada 5 min y con
  // 2 confirmaciones, asi que el lanzamiento llegaba 5-10 min tarde. Se confirma al instante si Roblox ya da
  // un precio real (> R$1); si no, hace falta una segunda corrida que lo confirme.
  const upcomingIds = Object.keys(state.known).filter(isUpcomingCandidate);
  if (upcomingIds.length > 0) {
    const status = await checkStillForSale(
      upcomingIds.map((id) => ({ id: Number(id), itemType: state.known[id].itemType ?? "Asset" }))
    );
    for (const id of upcomingIds) {
      const s = status[id];
      const item = state.known[id];
      if (s?.purchasable !== true) {
        delete item.releaseStrikes;
        continue;
      }
      const realPrice = typeof s.price === "number" && s.price > 1;
      item.releaseStrikes = (item.releaseStrikes ?? 0) + 1;
      if (!realPrice && item.releaseStrikes < 2) {
        console.log(`Posible lanzamiento (1/2, sin precio todavia): ${item.name} (${id})`);
        continue;
      }
      delete item.releaseStrikes;
      delete item.relistStrikes;
      notifiedRelistedThisProcess.add(id);
      item.forSale = true;
      item.released = true;
      item.releasedAt = Date.now();
      if (typeof s.price === "number") item.price = s.price;
      item.offSaleDeadline = s.offSaleDeadline ?? item.offSaleDeadline ?? null;
      item.unitsAvailableForConsumption = s.unitsAvailableForConsumption ?? item.unitsAvailableForConsumption ?? null;
      const isHighValue = typeof item.price === "number" && item.price >= minValue;
      item.isHighValue = isHighValue;
      console.log(`RELEASED (sale a la venta): ${item.name} (${id}) R$ ${item.price}`);
      const thumbnailUrl = (await fetchThumbnailUrl(id, item.itemType)) || robloxThumbnailUrl(id);
      pushEmbed(item.itemType, {
        title: `🚀 Now On Sale - ${item.name}`,
        url: robloxItemUrl(id),
        color: isHighValue ? 0xe67e22 : 0x2ecc71,
        thumbnail: { url: thumbnailUrl },
        timestamp: new Date().toISOString(),
        fields: [
          { name: "🆔 ID", value: String(id), inline: true },
          { name: "📦 Type", value: item.assetTypeName ?? item.itemType, inline: true },
          { name: "💵 Price", value: item.price != null ? `${item.price} R$` : "N/A", inline: true },
          { name: "⏰ Sale Deadline", value: dateLabel(item.offSaleDeadline), inline: true },
          { name: "🌟 High Value?", value: isHighValue ? "Yes" : "No", inline: true },
        ],
      });
      await notifyRobloxWithRetry(state, {
        type: "ITEM_RELISTED",
        released: true, // el juego lo trata como lanzamiento (cartel, stands, tablero), no como "vuelve a la venta"
        id: Number(id),
        name: item.name,
        itemType: item.itemType,
        assetTypeId: item.assetTypeId,
        assetTypeName: item.assetTypeName,
        bodySlot: item.bodySlot,
        price: item.price,
        isLimited: item.isLimited === true,
        isLimitedUnique: item.isLimitedUnique === true,
        offSaleDeadline: item.offSaleDeadline,
        unitsAvailableForConsumption: item.unitsAvailableForConsumption,
        isHighValue,
      });
      if ((item.price ?? 0) >= 1 && !isNonAccessory(item)) {
        dropAlerts.push({ id: Number(id), name: item.name, price: item.price, itemType: item.itemType });
      }
    }
  }

  // 2.7) VUELVE A LA VENTA (10 dic 2026). Candidatos del radar de mas vendidos (ver RELIST_RADAR_QUERY):
  // clasicos que el bot nunca vio (estaban fuera de venta antes de que existiera) o conocidos marcados
  // fuera de venta. El radar ya los vio a la venta; se confirma con el endpoint de detalles (otra fuente)
  // y se avisa en la misma corrida, sin esperar la revalidacion de 5 min x 2 del paso 2.5.
  const returningPending = radarReturning
    .filter((it) => {
      const k = state.known[String(it.id)];
      // Los "upcoming" los anuncia el paso 2.6 como lanzamiento, no como vuelta a la venta.
      if (k && isUpcomingCandidate(String(it.id))) return false;
      const silentEvent = k?.onSaleAtFirstSight === true && !k.returning && isEventSale(it);
      return (!k || k.forSale === false || silentEvent) && !notifiedRelistedThisProcess.has(String(it.id));
    })
    .slice(0, RELIST_RADAR_MAX_PER_RUN);
  if (returningPending.length > 0) {
    const status = await checkStillForSale(returningPending.map((it) => ({ id: Number(it.id), itemType: it.itemType })));
    for (const it of returningPending) {
      const id = String(it.id);
      let s = status[id];
      if (it.itemType === "Bundle") {
        // Bundles: confirmacion = 2 pasadas seguidas del radar viendolo a la venta (ver radarBundleHits).
        if ((it.radarHits ?? 0) < 2) {
          console.log(`[Radar] Bundle ${it.name} (${id}) a la venta (1/2), se confirma en la proxima pasada`);
          continue;
        }
        s = { purchasable: true, price: it.price, offSaleDeadline: it.offSaleDeadline, unitsAvailableForConsumption: it.unitsAvailableForConsumption };
      }
      if (s?.purchasable !== true) {
        console.log(`[Radar] ${it.name} (${id}) no se confirmo a la venta en detalles, se reintenta en la proxima corrida`);
        continue;
      }
      const prev = state.known[id];
      const price = typeof s.price === "number" && s.price > 0 ? s.price : it.price;
      const offSaleDeadline = s.offSaleDeadline ?? it.offSaleDeadline ?? null;
      const units = s.unitsAvailableForConsumption ?? it.unitsAvailableForConsumption ?? null;
      const isHighValue = typeof price === "number" && price >= minValue;
      const createdYear = it.createdUtc ? new Date(it.createdUtc).getUTCFullYear() : null;
      notifiedRelistedThisProcess.add(id);
      console.log(`VUELVE A LA VENTA: ${it.name} (${id}) R$ ${price}${prev ? " (ya conocido, estaba fuera de venta)" : ` (clasico de ${createdYear ?? "?"}, el bot no lo conocia)`}`);

      const thumbnailUrl = (await fetchThumbnailUrl(id, it.itemType)) || robloxThumbnailUrl(id);
      pushEmbed(it.itemType, {
        title: `🔁 Back On Sale - ${it.name}`,
        description: it.description || undefined,
        url: robloxItemUrl(id),
        color: isHighValue ? 0xe67e22 : 0x1abc9c,
        thumbnail: { url: thumbnailUrl },
        timestamp: new Date().toISOString(),
        fields: [
          { name: "🆔 ID", value: id, inline: true },
          { name: "📦 Type", value: it.assetTypeName ?? it.itemType, inline: true },
          { name: "🧍 Body Slot", value: it.bodySlot ?? "N/A", inline: true },
          { name: "💵 Price", value: price != null ? `${price} R$` : "N/A", inline: true },
          { name: "📅 Originally From", value: createdYear ? String(createdYear) : "Unknown", inline: true },
          { name: "⏰ Sale Deadline", value: dateLabel(offSaleDeadline), inline: true },
          { name: "🔒 Limited?", value: it.isLimitedUnique ? "Yes (fixed qty)" : it.isLimited ? "Yes" : "No", inline: true },
          { name: "🌟 High Value?", value: isHighValue ? "Yes" : "No", inline: true },
        ],
      });

      // Campos comunes para el juego. returning=true para que el juego pueda mostrarlo como "vuelve a
      // la venta" en vez de "nuevo"; si el juego no conoce el campo, lo trata como siempre.
      const gameFields = {
        id: Number(id),
        name: it.name,
        itemType: it.itemType,
        assetTypeId: it.assetTypeId,
        assetTypeName: it.assetTypeName,
        bodySlot: it.bodySlot,
        price,
        forSale: true,
        forSaleConfirmed: true,
        isLimited: it.isLimited === true,
        isLimitedUnique: it.isLimitedUnique === true,
        offSaleDeadline,
        unitsAvailableForConsumption: units,
        isHighValue,
        favoriteCount: it.favoriteCount,
        returning: true,
      };
      if (prev) {
        // El juego ya tiene este item (fuera de venta): ITEM_RELISTED con todos los campos.
        await notifyRobloxWithRetry(state, { type: "ITEM_RELISTED", ...gameFields });
      } else {
        // El juego nunca lo recibio: ITEM_ADDED para que lo cree (tablero, stands, etc.).
        // (12 dic 2026) Antes iba como ITEM_ADDED con firstSeenAt y el juego lo ponia en los stands y en
        // Featured como si fuera nuevo (Steven: "items aleatorios y viejos"). Ahora va como ITEM_RELISTED
        // sin firstSeenAt: los stands, Featured, el titulo y las portadas son solo para lanzamientos.
        await notifyRobloxWithRetry(state, { type: "ITEM_RELISTED", ...gameFields });
      }
      if (!isNonAccessory(it)) {
        dropAlerts.push({ id: Number(id), name: it.name, price, itemType: it.itemType });
      }

      state.known[id] = {
        ...(prev ?? {}),
        name: it.name,
        price,
        forSale: true,
        itemType: it.itemType,
        assetTypeId: it.assetTypeId,
        assetTypeName: it.assetTypeName,
        bodySlot: it.bodySlot,
        taxonomyTags: it.taxonomyTags ?? [],
        isLimited: it.isLimited === true,
        isLimitedUnique: it.isLimitedUnique === true,
        offSaleDeadline,
        unitsAvailableForConsumption: units,
        originalUnits: prev?.originalUnits ?? units,
        isHighValue,
        // Sin firstSeenAt nuevo: todo lo que muestra "lo ultimo" (stands, Featured, titulo, portada) usa
        // firstSeenAt, y un clasico que vuelve no es un lanzamiento. relistedAt lo mantiene "caliente".
        firstSeenAt: prev?.firstSeenAt ?? null,
        returning: true,
        relistedAt: Date.now(),
      };
      delete state.known[id].relistStrikes;
      delete state.known[id].removeStrikes;
      delete state.known[id].skippedAsOld;
      delete state.known[id].onSaleAtFirstSight;
    }
  }

  // 3) Items ya conocidos que siguen a la venta: revisamos si cambio su
  // fecha limite o su cupo restante (relevante para Limited/LimitedUnique
  // con tiempo o cantidad fija de venta, ej. bundles de temporada). Tambien
  // calculamos cuantas unidades se vendieron desde que el bot lo detecto.
  const stillOnSaleItems = current.filter(
    (i) => state.known[i.id] && state.known[i.id].forSale !== false
  );

  for (const item of stillOnSaleItems) {
    const prev = state.known[item.id];
    const deadlineChanged = (item.offSaleDeadline ?? null) !== (prev.offSaleDeadline ?? null);
    const qtyChanged =
      item.unitsAvailableForConsumption != null &&
      item.unitsAvailableForConsumption !== prev.unitsAvailableForConsumption;
    const soldOut = item.isLimitedUnique && item.unitsAvailableForConsumption === 0;

    if (!deadlineChanged && !qtyChanged) continue;

    // Throttle (Octubre 2026): en un Limited con cupo, el stock baja con CADA venta y
    // se mandaba un aviso (Discord + juego) en cada corrida. Ahora un cambio de solo
    // cantidad avisa como mucho una vez cada 30 min (salvo agotado o cambio de fecha
    // limite, que avisan al instante). prev no se actualiza al saltarse, asi el
    // cambio se reporta apenas se abre la ventana.
    const LIMIT_UPDATE_MIN_GAP_MS = 30 * 60 * 1000;
    if (!deadlineChanged && !soldOut && prev.lastLimitNotifyAt && Date.now() - prev.lastLimitNotifyAt < LIMIT_UPDATE_MIN_GAP_MS) {
      continue;
    }

    const unitsSold =
      item.isLimitedUnique && prev.originalUnits != null && item.unitsAvailableForConsumption != null
        ? Math.max(0, prev.originalUnits - item.unitsAvailableForConsumption)
        : null;

    console.log(`Limit info updated: ${item.name} (${item.id})${soldOut ? " [SOLD OUT]" : ""}`);
    const thumbnailUrl = (await fetchThumbnailUrl(item.id, item.itemType)) || robloxThumbnailUrl(item.id);
    const typeLabel = item.assetTypeName ?? item.itemType;

    pushEmbed(item.itemType, {
      title: soldOut ? `🚨 SOLD OUT - ${item.name}` : `⏳ Sale Limit Updated - ${item.name}`,
      url: robloxItemUrl(item.id),
      color: soldOut ? 0x992d22 : 0x9b59b6,
      thumbnail: { url: thumbnailUrl },
      timestamp: new Date().toISOString(),
      fields: [
        { name: "🆔 ID", value: String(item.id), inline: true },
        { name: "📦 Type", value: typeLabel, inline: true },
        { name: "⏰ Sale Deadline", value: dateLabel(item.offSaleDeadline), inline: true },
        { name: "📦 Units Remaining", value: item.isLimited || item.isLimitedUnique ? qtyLabel(item.unitsAvailableForConsumption) : "N/A (not limited)", inline: true },
        ...(unitsSold != null ? [{ name: "🛒 Units Sold (since tracked)", value: unitsSold.toLocaleString("en-US"), inline: true }] : []),
      ],
    });
    await notifyRobloxWithRetry(state, {
      type: soldOut ? "ITEM_SOLD_OUT" : "ITEM_LIMIT_UPDATE",
      id: item.id,
      name: item.name,
      itemType: item.itemType,
      assetTypeId: item.assetTypeId,
      assetTypeName: item.assetTypeName,
      bodySlot: item.bodySlot,
      offSaleDeadline: item.offSaleDeadline,
      unitsAvailableForConsumption: item.unitsAvailableForConsumption,
      unitsSold,
    });

    state.known[item.id].offSaleDeadline = item.offSaleDeadline ?? null;
    state.known[item.id].unitsAvailableForConsumption = item.unitsAvailableForConsumption ?? null;
    state.known[item.id].lastLimitNotifyAt = Date.now();
  }

  // Guarda las señales de los objetos recientes, incluidos los conocidos antes de activar las imágenes.
  if (dailyMediaEnabled()) {
    const cutoff = Date.now() - HOT_FRESH_MS;
    for (const item of current) {
      const known = state.known[item.id];
      if (known?.firstSeenAt > cutoff && isAvatarAccessory(known)) {
        Object.assign(known, thumbnailItemFlags(item));
      }
    }
  }

  // Armar y mandar el digest agrupado: Bundles primero, luego el resto.
  // Incluye lo que quedo pendiente de corridas anteriores (state.pendingDigest).
  // Orden: 1) se guarda el estado CON los avisos pendientes, 2) se envian, 3) se
  // guarda lo que haya fallado. Antes se enviaba primero y se guardaba al final:
  // si el job se cortaba o Upstash fallaba entre medias, la siguiente corrida
  // volvia a detectar los mismos items y repetia los avisos de Discord.
  await saveState(state);

  const typeOrder = ["Bundle", "Asset"];
  const digestGroups = {};
  for (const { t, embed } of state.pendingDigest) (digestGroups[t] ??= []).push(embed);
  const sortedTypes = Object.keys(digestGroups).sort(
    (a, b) => typeOrder.indexOf(a) - typeOrder.indexOf(b)
  );
  const digestEmbeds = [];
  for (const t of sortedTypes) {
    const label = t === "Bundle" ? "📦 BUNDLES" : "🎩 ACCESSORIES / ITEMS";
    digestEmbeds.push(sectionHeaderEmbed(label, digestGroups[t].length));
    digestEmbeds.push(...digestGroups[t]);
  }

  if (digestEmbeds.length > 0) {
    const failed = await sendDigest(digestEmbeds);
    // Los embeds fallidos se vuelven a guardar como pendientes (sin los encabezados de
    // seccion, que se regeneran). Tope de 60 para que un Discord caido no infle el estado.
    const failedSet = new Set(failed);
    state.pendingDigest = state.pendingDigest.filter((e) => failedSet.has(e.embed)).slice(-60);
    if (state.pendingDigest.length > 0) {
      console.error(`${state.pendingDigest.length} aviso(s) de Discord quedan pendientes para la proxima corrida`);
    }
    await saveState(state);
  }

  // (15 nov 2026) Avisos de Roblox a los suscriptores, despues del juego y de Discord.
  // Se llama siempre: un lanzamiento menor puede llevar minutos esperando su turno.
  const alertsBefore = JSON.stringify([state.dropAlertLastDay, state.dropAlertPending]);
  await sendDropAlerts(state, dropAlerts);
  if (JSON.stringify([state.dropAlertLastDay, state.dropAlertPending]) !== alertsBefore) await saveState(state);
}

// ---------- Estado del loop (para el endpoint de status/health-check) ----------
// Se usa para: 1) que Render tenga algo a lo que responder en el puerto
// asignado (requisito de los Web Services), y 2) que cron-job.org (o quien
// sea) pueda hacer ping a este mismo endpoint para evitar que el free tier
// se duerma tras ~15 min sin trafico HTTP. Mientras no se duerma, el proceso
// nunca se reinicia y state.json en memoria/disco local sobrevive entre
// ciclos (evita el problema de "todo se ve como nuevo" tras un restart).
const tickStats = {
  startedAt: new Date().toISOString(),
  tickCount: 0,
  lastTickAt: null,
  lastTickMs: null,
  lastError: null,
  intervalMs: Number(POLL_INTERVAL_MS),
};

function startStatusServer() {
  const port = Number(process.env.PORT) || 3000;
  const server = http.createServer((req, res) => {
    res.writeHead(200, { "Content-Type": "application/json" });
    res.end(JSON.stringify({ ok: true, ...tickStats }, null, 2));
  });
  server.listen(port, () => {
    console.log(`Status server escuchando en el puerto ${port} (para health-check y anti-sleep ping)`);
  });
}

// Candado anti-solapamiento: si un tick tarda mas que POLL_INTERVAL_MS
// (ej. varios items relisted/removidos seguidos, cada uno con su delay de
// publicacion), el setInterval de mas abajo NO espera a que termine — asi
// que sin este candado, dos tick() podrian correr en paralelo, cada uno
// leyendo el mismo estado viejo y pisando el guardado del otro (esto
// explicaba los "relisted" duplicados repitiendose cada 15s).
let tickInProgress = false;

async function runTickTracked() {
  if (tickInProgress) {
    console.log("Tick anterior aun en curso, se salta este intervalo para evitar solapamiento.");
    return;
  }
  tickInProgress = true;
  const start = Date.now();
  try {
    await tick();
    tickStats.lastError = null;
  } catch (err) {
    console.error("Error en tick:", err);
    tickStats.lastError = String(err?.message ?? err);
  } finally {
    tickInProgress = false;
    tickStats.tickCount += 1;
    tickStats.lastTickAt = new Date().toISOString();
    tickStats.lastTickMs = Date.now() - start;
  }
}

async function main() {
  console.log("roblox-catalog-watcher iniciado");

  // DEBUG_CHECK_IDS (opcional, julio 2026): modo de solo lectura para
  // diagnosticar si uno o mas IDs puntuales ya estan en state.known,
  // sin tocar nada (no agrega, no notifica, no guarda). Util para
  // responder "por que no me llego X a Discord" sin adivinar -- confirma
  // si el bot nunca vio el item, o si lo vio pero el filtro de frescura
  // lo silencio. Valor: lista de IDs separados por coma, ej:
  // DEBUG_CHECK_IDS=133413884007271,73754607126064
  if (process.env.DEBUG_CHECK_IDS) {
    const ids = process.env.DEBUG_CHECK_IDS.split(",").map((s) => s.trim()).filter(Boolean);
    const state = await loadState();
    console.log(`--- DEBUG_CHECK_IDS: chequeando ${ids.length} id(s) contra state.known ---`);
    for (const id of ids) {
      const entry = state.known[id];
      if (entry) {
        console.log(`  ${id}: SI esta en known -> ${JSON.stringify(entry)}`);
        if (entry.skippedAsOld) console.log(`    ^ OJO: lo vio pero el filtro de frescura lo silencio (sin aviso).`);
      } else {
        console.log(`  ${id}: NO esta en known (el bot nunca lo proceso)`);
      }
      // Datos en vivo del item, para ver por que se habria saltado (creador, fecha, estado)
      try {
        const live = await fetchItemFullDetails([id]);
        if (live.length === 0) {
          console.log(`    en vivo: la API de detalles no devolvio datos para ${id}`);
        } else {
          const it = live[0];
          const ageDays = it.createdUtc ? ((Date.now() - new Date(it.createdUtc).getTime()) / 86400000).toFixed(1) : "?";
          console.log(
            `    en vivo: name="${it.name}" type=${it.itemType} forSale=${it.forSale} price=${it.price} creado=${it.createdUtc} (${ageDays} dias) status=[${it.itemStatus.join(",")}] limited=${it.isLimited}`
          );
        }
      } catch (err) {
        console.log(`    en vivo: error consultando detalles: ${err.message}`);
      }
    }
    console.log("--- fin DEBUG_CHECK_IDS, no se modifico ningun estado ---");
    return;
  }

  // RUN_ONCE=true: corre un solo ciclo y termina (modo para GitHub Actions
  // cron u otro scheduler externo, en vez de mantener un proceso 24/7).
  if (process.env.RUN_ONCE === "true") {
    // CAMBIO (29 oct 2026): cada job de GitHub Actions corria UNA sola revision (~20 s) y quedaba quieto el
    // resto de los 2 min hasta el siguiente disparo de cron-job.org. Ahora, dentro del mismo job, se repite la
    // revision cada TICK_EVERY_SECONDS durante RUN_WINDOW_SECONDS (por defecto 3 corridas: 0 s, 30 s y 60 s).
    // El estado se lee de Upstash una sola vez por job y solo se escribe si cambio, asi que el uso de Upstash
    // no sube (baja). Con RUN_WINDOW_SECONDS=0 vuelve al comportamiento de antes.
    const windowMs = Math.max(0, Number(process.env.RUN_WINDOW_SECONDS ?? 65)) * 1000;
    const everyMs = Math.max(20, Number(process.env.TICK_EVERY_SECONDS ?? 30)) * 1000;
    const startedAt = Date.now();
    const state = await loadState();
    let runs = 0;
    while (true) {
      const tickStart = Date.now();
      await tick(state);
      runs += 1;
      const nextAt = tickStart + everyMs;
      if (nextAt - startedAt > windowMs) break;
      await sleep(Math.max(0, nextAt - Date.now()));
    }
    console.log(`Ventana completada: ${runs} revision(es) en ${Math.round((Date.now() - startedAt) / 1000)} s, saliendo.`);

    // Las noticias se consultan una vez por job, despues de guardar el catalogo.
    try {
      if (await checkNews(state, sendDiscordWebhook)) await saveState(state);
    } catch (err) {
      console.error("[News] Error procesando o guardando noticias:", err);
    }

    // Los medios se revisan una vez por job, con el catálogo ya guardado.
    if (dailyMediaEnabled()) {
      await updateDailyMedia(state, {
        apiKey: ROBLOX_API_KEY,
        save: () => saveState(state),
        isAccessory: isAvatarAccessory,
        minPrice: Number(FEATURED_MIN_PRICE) || 1000,
      });
    }

    // Título en vivo: "Sale Place [3 NEW ITEMS]" mientras haya novedades de las últimas 24 h.
    if (liveTitleEnabled()) {
      try {
        await updateLiveTitle(state, {
          apiKey: process.env.ROBLOX_PLACE_API_KEY || ROBLOX_API_KEY,
          getAuthHeaders: oauthConfigured()
            ? async () => ({ Authorization: `Bearer ${await getAccessToken()}` })
            : undefined,
          universeId: UNIVERSE_ID,
          save: () => saveState(state),
          isAccessory: isAvatarAccessory,
        });
      } catch (err) {
        console.error("[Title]", err.message);
      }
      if (oauthConfigured()) {
        await keepOAuthAlive().catch((err) => console.error("[OAuth]", err.message));
      }
    }
    return;
  }

  // Modo persistente (Render Web Service): levanta un servidor HTTP minimo
  // (requisito de Render para no matar el servicio por no bindear $PORT, y
  // ademas es el endpoint al que cron-job.org le hace ping para anti-sleep)
  // y corre el ciclo en un setInterval propio, sin depender de ningun
  // scheduler externo. Esto es lo que elimina el retraso de la cola de
  // GitHub Actions cron.
  startStatusServer();

  const interval = Number(POLL_INTERVAL_MS);
  await runTickTracked();
  setInterval(runTickTracked, interval);
}

main();
