// node --test pruebas.mjs. Sin red: el Buffer y el Upstash de aquí son de mentira.
import assert from "node:assert/strict";
import { mkdtemp, writeFile } from "node:fs/promises";
import { createServer } from "node:http";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { test } from "node:test";
import { candidatos, clasificar, comprobar, elegirPersonaje, PERSONAJES, textoDelPost, tocaVideo, versiones } from "./elegir.mjs";

const ahora = Date.parse("2026-12-25T18:00:00Z"), hace = (h) => ahora - h * 36e5;
const base = { name: "Antlers", price: 5000, forSale: true, itemType: "Asset", assetTypeId: 8, firstSeenAt: hace(2) };
const ids = (known, videos = {}) => candidatos({ known }, videos, ahora).map((x) => x.id);
const vivo = { name: "Antlers", creatorName: "Roblox", creatorTargetId: 1, price: 5000, itemRestrictions: [] };
const vivoLimited = { ...vivo, itemRestrictions: ["LimitedUnique"], totalQuantity: 100, unitsAvailableForConsumption: 0, hasResellers: true, lowestPrice: 9000, lowestResalePrice: 9000 };

test("elige accesorios importantes, nuevos o que vuelven", () => {
  assert.deepEqual(ids({ 1: base }), ["1"]);
  assert.deepEqual(ids({ 1: { ...base, firstSeenAt: undefined, returning: true, relistedAt: hace(3) } }), ["1"]);
  assert.deepEqual(ids({ 1: { ...base, price: 0, isLimited: true, forSale: false } }), ["1"]);
  assert.deepEqual(ids({ 1: { ...base, assetTypeId: 42, assetTypeName: "Face Accessory" } }), ["1"]);
});

test("deja fuera lo que no merece video", () => {
  const malos = {
    2: { price: 999 }, 3: { forSale: false }, 4: { firstSeenAt: hace(60) }, 5: { firstSeenAt: hace(0.1) }, 6: { upcoming: true }, 7: { itemType: "Bundle" },
    8: { lanasLife: true }, 9: { eventPrize: true }, 10: { assetTypeId: 11, assetTypeName: "Shirt" }, 11: { firstSeenAt: undefined }, 12: { nonAccessory: true },
  };
  assert.deepEqual(ids(Object.fromEntries(Object.entries(malos).map(([id, x]) => [id, { ...base, ...x }]))), []);
  assert.deepEqual(ids({ 1: base }, { hechos: { 1: 5 } }), []);
  assert.deepEqual(ids({ 113717396025516: base }), []);
  assert.deepEqual(ids({ 1: base }, { intentos: { 1: 3 } }), []);
});

test("ordena: Limited, clásicos que vuelven, precio", () => {
  assert.deepEqual(ids({ 1: base, 2: { ...base, price: 9000 }, 3: { ...base, returning: true, relistedAt: hace(1) }, 4: { ...base, isLimited: true } }), ["4", "3", "2", "1"]);
});

test("como mucho un video al día", () => {
  assert.equal(tocaVideo({}, ahora), true);
  assert.equal(tocaVideo({ ultimo: hace(5) }, ahora), false);
  assert.equal(tocaVideo({ ultimo: hace(21) }, ahora), true);
  assert.equal(tocaVideo({ intento: hace(0.5) }, ahora), false);
  assert.equal(tocaVideo({ intento: hace(1) }, ahora), true);
});

test("clasifica con el catálogo en vivo", () => {
  assert.equal(clasificar(vivo).tipo, "new");
  assert.equal(clasificar(vivo, true).tipo, "returning");
  assert.equal(clasificar(vivoLimited).tipo, "limited");
  assert.ok(clasificar({ ...vivo, priceStatus: "Off Sale" }).no);
  assert.ok(clasificar({ ...vivo, price: 0 }).no);
  assert.ok(clasificar({ ...vivo, creatorName: "Otro" }).no);
  assert.ok(clasificar({ ...vivoLimited, hasResellers: false }).no);
  assert.ok(clasificar({ ...vivoLimited, lowestPrice: 9_999_999_999, lowestResalePrice: 9_999_999_999 }).no);
});

test("no publica si algo cambió desde que se grabó", () => {
  const datos = { kind: "new", item: { name: "Antlers", price: 5000 } }, limited = { kind: "limited", item: { name: "Antlers", price: 5000, lowestPrice: 9000, quantity: 100 } };
  assert.deepEqual(comprobar(datos, vivo), []);
  assert.equal(comprobar(datos, { ...vivo, price: 6000 }).length, 1);
  assert.equal(comprobar(datos, { ...vivo, isOffSale: true }).length, 1);
  assert.ok(comprobar(datos, vivoLimited).length);
  assert.deepEqual(comprobar(limited, { ...vivoLimited, lowestResalePrice: 9100 }), []);
  assert.equal(comprobar(limited, { ...vivoLimited, lowestResalePrice: 12000 }).length, 1);
});

test("no repite los dos últimos personajes", () => {
  for (let id = 1; id < 40; id++) {
    const p = elegirPersonaje(String(id), { personajes: ["gray", "noob", "bacon"] });
    assert.ok(PERSONAJES.includes(p) && !["noob", "bacon"].includes(p));
  }
});

test("idiomas y texto del post", () => {
  assert.deepEqual(versiones("en, es").map((v) => v.lang), ["en", "es"]);
  assert.deepEqual(versiones("both"), [{ nombre: "both", lang: "en", subtitles: "both" }]);
  assert.throws(() => versiones("fr"));
  for (const lang of ["en", "es"]) {
    const texto = textoDelPost({ item: { name: "Antlers" } }, { lang, lines: [{ words: [{ text: "Hola" }, { text: "mundo." }] }] });
    assert.match(texto, /^Antlers\. Hola mundo\.\n/);
    assert.ok(texto.match(/#/g).length <= 5);
  }
});

test("Buffer: canales por idioma, subida, post y rechazo", async (t) => {
  const pedidos = [];
  let rechaza = false;
  const servidor = createServer((req, res) => {
    const partes = [];
    req.on("data", (d) => partes.push(d)).on("end", () => {
      const cuerpo = Buffer.concat(partes);
      assert.equal(req.headers.authorization, "Bearer clave");
      const responder = (x, c = 200) => res.writeHead(c, { "content-type": "application/json" }).end(JSON.stringify(x));
      if (req.url === "/uploads") { pedidos.push({ subida: req.headers, largo: cuerpo.length }); return responder({ id: "a1", status: "ready" }, 201); }
      const { query, variables } = JSON.parse(cuerpo);
      pedidos.push({ query, variables });
      if (query.includes("account")) return responder({ data: { account: { organizations: [{ id: "o1" }] } } });
      if (query.includes("channels")) return responder({ data: { channels: [{ id: "c1", name: "hats", service: "tiktok" }, { id: "c2", name: "Gorros", service: "tiktok" }, { id: "c3", name: "x", service: "twitter" }] } });
      if (query.includes("createPost")) return responder({ data: { createPost: rechaza ? { __typename: "InvalidInputError", message: "no" } : { post: { id: "p1" } } } });
      return responder({ data: { post: { status: "sent", externalLink: "https://x", error: null } } });
    });
  }).listen(0, "127.0.0.1");
  t.after(() => servidor.close());
  await new Promise((r) => servidor.once("listening", r));
  const raiz = `http://127.0.0.1:${servidor.address().port}`;
  Object.assign(process.env, { BUFFER_API_URL: raiz, BUFFER_UPLOADS_URL: `${raiz}/uploads`, BUFFER_API_KEY: "clave" });
  const b = await import("./buffer.mjs");
  const lista = await b.canales("@gorros");
  assert.deepEqual(lista.map((c) => [c.id, c.lang]), [["c1", "en"], ["c2", "es"]]);
  const archivo = join(await mkdtemp(join(tmpdir(), "p-")), "v.mp4");
  await writeFile(archivo, "video");
  assert.equal(await b.subir(archivo, "o1"), "a1");
  assert.equal(pedidos.at(-1).largo, 5);
  const pedido = b.pedidoDePost(lista[0], "a1", "texto", "título");
  assert.equal(pedido.metadata.tiktok.isAiGenerated, true);
  assert.equal(await b.publicar(pedido), "p1");
  assert.equal((await b.resultado("p1", [])).status, "sent");
  rechaza = true;
  await assert.rejects(b.publicar(pedido), /rechazó/);
});
