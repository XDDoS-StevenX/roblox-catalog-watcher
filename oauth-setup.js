// Canje único del código de autorización OAuth (workflow "Roblox OAuth setup").
import { exchangeCode, oauthConfigured } from "./roblox-oauth.js";

const raw = (process.env.OAUTH_CODE || "").trim();
// Se acepta el código solo o la dirección completa copiada del navegador.
let code = raw;
const m = raw.match(/[?&]code=([^&#\s]+)/);
if (m) code = decodeURIComponent(m[1]);
const redirectUri = process.env.OAUTH_REDIRECT_URI;

if (!oauthConfigured()) {
  console.error("Faltan ROBLOX_OAUTH_CLIENT_ID, ROBLOX_OAUTH_CLIENT_SECRET o los secretos de Upstash");
  process.exit(1);
}
if (!code) {
  console.error("Falta el código");
  process.exit(1);
}
try {
  const { scope, resources } = await exchangeCode(code, redirectUri);
  console.log(`Autorizado. Permisos: ${scope}`);
  const universes = resources?.resource_infos?.flatMap((r) => r?.resources?.universe?.ids ?? []) ?? [];
  console.log(`Juegos autorizados: ${universes.join(", ") || "(Roblox no los listó)"}`);
} catch (err) {
  console.error(`No se pudo canjear el código: ${err.message}`);
  console.error("Si dice invalid_grant, el código venció (dura 1 minuto): vuelve a abrir el enlace y corre el workflow más rápido.");
  process.exit(1);
}
