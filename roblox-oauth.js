// OAuth 2.0 de Roblox para el título en vivo (10 dic 2026).
// Las API keys del Creator Hub no ofrecen el permiso universe.place:write (cambiar el nombre del juego),
// pero una app OAuth sí puede pedirlo. Steven la autoriza una vez (workflow "Roblox OAuth setup") y el bot
// guarda el refresh token en Upstash. Roblox entrega un refresh token nuevo en cada uso (el anterior deja
// de servir) y cada uno dura 90 días, así que el bot lo renueva al menos cada 20 días aunque no cambie nada.
//
// Secretos: ROBLOX_OAUTH_CLIENT_ID, ROBLOX_OAUTH_CLIENT_SECRET (de la app OAuth), más los de Upstash.

const TOKEN_URL = "https://apis.roblox.com/oauth/v1/token";
const RESOURCES_URL = "https://apis.roblox.com/oauth/v1/token/resources";
const STORE_KEY = "roblox-catalog-watcher:oauth-place";
const KEEPALIVE = 20 * 24 * 60 * 60 * 1000;

export const OAUTH_SCOPES = "openid universe.place:write";

export function oauthConfigured() {
  return Boolean(process.env.ROBLOX_OAUTH_CLIENT_ID && process.env.ROBLOX_OAUTH_CLIENT_SECRET
    && process.env.UPSTASH_REDIS_REST_URL && process.env.UPSTASH_REDIS_REST_TOKEN);
}

async function storeGet() {
  const res = await fetch(`${process.env.UPSTASH_REDIS_REST_URL}/get/${encodeURIComponent(STORE_KEY)}`, {
    headers: { Authorization: `Bearer ${process.env.UPSTASH_REDIS_REST_TOKEN}` },
  });
  if (!res.ok) throw new Error(`Upstash GET fallo: ${res.status}`);
  const raw = (await res.json()).result;
  return raw ? JSON.parse(raw) : null;
}

async function storeSet(value) {
  const res = await fetch(`${process.env.UPSTASH_REDIS_REST_URL}/set/${encodeURIComponent(STORE_KEY)}`, {
    method: "POST",
    headers: { Authorization: `Bearer ${process.env.UPSTASH_REDIS_REST_TOKEN}`, "Content-Type": "text/plain" },
    body: JSON.stringify(value),
  });
  if (!res.ok) throw new Error(`Upstash SET fallo: ${res.status}`);
}

async function tokenRequest(fields) {
  const body = new URLSearchParams({
    client_id: process.env.ROBLOX_OAUTH_CLIENT_ID,
    client_secret: process.env.ROBLOX_OAUTH_CLIENT_SECRET,
    ...fields,
  });
  const res = await fetch(TOKEN_URL, {
    method: "POST",
    headers: { "content-type": "application/x-www-form-urlencoded" },
    body,
    signal: AbortSignal.timeout(15_000),
  });
  const text = await res.text();
  if (!res.ok) throw new Error(`token HTTP ${res.status}: ${text.slice(0, 300)}`);
  const data = JSON.parse(text);
  if (!data.access_token || !data.refresh_token) throw new Error("respuesta sin tokens");
  return data;
}

async function saveTokens(data, extra = {}) {
  await storeSet({ refreshToken: data.refresh_token, scope: data.scope, savedAt: Date.now(), ...extra });
}

// Canjea el código de autorización (vale 1 minuto y un solo uso) y guarda el refresh token.
export async function exchangeCode(code, redirectUri) {
  const data = await tokenRequest({ grant_type: "authorization_code", code, redirect_uri: redirectUri });
  await saveTokens(data);
  let resources = null;
  try {
    const res = await fetch(RESOURCES_URL, {
      method: "POST",
      headers: { "content-type": "application/x-www-form-urlencoded" },
      body: new URLSearchParams({
        token: data.access_token,
        client_id: process.env.ROBLOX_OAUTH_CLIENT_ID,
        client_secret: process.env.ROBLOX_OAUTH_CLIENT_SECRET,
      }),
    });
    resources = await res.json();
  } catch { /* solo informativo */ }
  return { scope: data.scope, resources };
}

let cachedAccess = null; // { token, expiresAt } dentro de esta corrida

async function refresh() {
  const stored = await storeGet();
  if (!stored?.refreshToken) throw new Error("la app OAuth no está autorizada todavía (corre el workflow Roblox OAuth setup)");
  const data = await tokenRequest({ grant_type: "refresh_token", refresh_token: stored.refreshToken });
  // El refresh token anterior ya no sirve: guardar el nuevo antes de cualquier otra cosa.
  await saveTokens(data);
  cachedAccess = { token: data.access_token, expiresAt: Date.now() + (Number(data.expires_in) || 900) * 1000 - 60_000 };
  return cachedAccess.token;
}

export async function getAccessToken() {
  if (cachedAccess && cachedAccess.expiresAt > Date.now()) return cachedAccess.token;
  return refresh();
}

// Renueva el refresh token si lleva más de 20 días sin usarse, para que no venza a los 90.
export async function keepOAuthAlive() {
  const stored = await storeGet();
  if (!stored?.refreshToken) return false;
  if (Date.now() - (stored.savedAt || 0) < KEEPALIVE) return false;
  await refresh();
  console.log("[OAuth] Refresh token renovado (mantenimiento)");
  return true;
}
