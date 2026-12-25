// Pedidos a Roblox. Roblox rechaza a veces las direcciones de GitHub Actions, así que si roblox.com falla
// se usa roproxy.com, el mismo espejo que ya usa index.js.
import { setTimeout as delay } from "node:timers/promises";

export async function pedir(url, options = {}, { espejo = true, intentos = 3 } = {}) {
  const urls = espejo ? [url, url.replace(".roblox.com/", ".roproxy.com/")] : [url];
  let ultimo;
  for (let i = 0; i < intentos; i++) {
    for (const u of new Set(urls)) {
      try {
        const res = await fetch(u, { signal: AbortSignal.timeout(20_000), ...options });
        if (res.ok) return res;
        ultimo = new Error(`${new URL(u).host}${new URL(u).pathname}: HTTP ${res.status}`);
        ultimo.status = res.status;
        // Privado o inexistente: insistir no cambia nada.
        if (/assetdelivery/.test(u) ? [401, 404, 409].includes(res.status) : res.status === 404) throw Object.assign(ultimo, { final: true });
      } catch (e) {
        if (e.final) throw e;
        ultimo = e;
      }
    }
    if (i < intentos - 1) await delay(1500 * 2 ** i);
  }
  throw ultimo;
}

export const json = async (url, options, extra) => (await pedir(url, options, extra)).json();
export const catalogo = (id) => json(`https://catalog.roblox.com/v1/catalog/items/${id}/details?itemType=Asset`);
