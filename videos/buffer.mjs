// Publica con la API de Buffer (https://developers.buffer.com). La clave viene del secreto BUFFER_API_KEY.
import { readFile } from "node:fs/promises";
import { basename } from "node:path";
import { setTimeout as delay } from "node:timers/promises";

const API = process.env.BUFFER_API_URL || "https://api.buffer.com";
const SUBIDAS = process.env.BUFFER_UPLOADS_URL || "https://uploads.buffer.com/uploads";
const clave = () => {
  if (!process.env.BUFFER_API_KEY) throw new Error("Falta el secreto BUFFER_API_KEY.");
  return `Bearer ${process.env.BUFFER_API_KEY}`;
};

async function consulta(query, variables) {
  const res = await fetch(API, {
    method: "POST",
    headers: { Authorization: clave(), "Content-Type": "application/json" },
    body: JSON.stringify({ query, variables }),
    signal: AbortSignal.timeout(60_000),
  });
  const cuerpo = await res.json().catch(() => null);
  if (!res.ok || cuerpo?.errors?.length) throw new Error(`Buffer: HTTP ${res.status} ${cuerpo?.errors?.map((e) => e.message).join("; ") ?? ""}`.trim());
  return cuerpo.data;
}

// Canales de TikTok y YouTube conectados, cada uno con su idioma. `cuentaEs` es el usuario de la cuenta en español.
export async function canales(cuentaEs = "") {
  const { account } = await consulta("query { account { organizations { id } } }");
  const limpio = (s) => String(s ?? "").trim().replace(/^@/, "").toLowerCase(), espanol = cuentaEs.split(",").map(limpio).filter(Boolean);
  const lista = [];
  for (const { id: organizationId } of account.organizations) {
    const { channels } = await consulta("query($input: ChannelsInput!) { channels(input: $input) { id name service isDisconnected isLocked } }", { input: { organizationId } });
    lista.push(...channels.filter((c) => ["tiktok", "youtube"].includes(c.service)).map((c) => ({ ...c, organizationId, lang: espanol.includes(limpio(c.name)) ? "es" : "en" })));
  }
  return lista;
}

export async function subir(archivo, organizationId) {
  const datos = await readFile(archivo), b64 = (s) => Buffer.from(s).toString("base64");
  const res = await fetch(SUBIDAS, {
    method: "POST",
    headers: {
      Authorization: clave(), "Tus-Resumable": "1.0.0", "Content-Type": "application/offset+octet-stream", "Upload-Length": String(datos.length),
      "Upload-Metadata": `filename ${b64(basename(archivo))},organizationId ${b64(organizationId)}`,
    },
    body: datos,
    signal: AbortSignal.timeout(180_000),
  });
  const cuerpo = await res.json().catch(() => null);
  if (!res.ok || !cuerpo?.id) throw new Error(`Buffer no aceptó el video: HTTP ${res.status} ${JSON.stringify(cuerpo ?? {}).slice(0, 300)}`);
  return cuerpo.id;
}

export function pedidoDePost(canal, assetId, texto, titulo) {
  // La voz es de IA y el video promociona un juego propio: TikTok y YouTube piden decirlo.
  const metadata = canal.service === "tiktok"
    ? { tiktok: { isAiGenerated: true, isBrandOrganic: true } }
    : { youtube: { title: titulo.slice(0, 100), categoryId: "20", isAiGenerated: true, madeForKids: false, privacy: "public", type: "short" } };
  return { channelId: canal.id, text: texto, assets: [{ video: { id: assetId } }], schedulingType: "automatic", mode: "shareNow", needsApproval: false, aiAssisted: true, metadata };
}

export async function publicar(pedido) {
  const { createPost } = await consulta(
    "mutation($input: CreatePostInput!) { createPost(input: $input) { __typename ... on PostActionSuccess { post { id } } ... on MutationError { message } } }",
    { input: pedido },
  );
  if (!createPost.post?.id) throw Object.assign(new Error(`Buffer rechazó el post: ${createPost.message ?? createPost.__typename}`), { rechazado: true });
  return createPost.post.id;
}

// Espera a que TikTok conteste. Devuelve { status, error, link }.
export async function resultado(id, esperas = [20, 40, 60, 60]) {
  let post;
  for (const s of [0, ...esperas]) {
    await delay(s * 1000);
    ({ post } = await consulta("query($input: PostInput!) { post(input: $input) { status externalLink error { message } } }", { input: { id } }));
    if (["sent", "error"].includes(post.status)) break;
  }
  return { status: post.status, error: post.error?.message ?? null, link: post.externalLink ?? null };
}
