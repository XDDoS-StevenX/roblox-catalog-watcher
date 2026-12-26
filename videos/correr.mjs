// Videos automáticos de sombreros. Corre en su propio workflow (.github/workflows/videos.yml), aparte del bot:
// solo LEE el estado del bot y guarda lo suyo en otra clave, así que un fallo aquí no toca la detección ni los avisos.
//
//   node correr.mjs elegir     busca un objeto importante           -> trabajo/elegido.json
//   node correr.mjs hacer      junta datos y graba cada versión     -> trabajo/<versión>.mp4
//   node correr.mjs publicar   vuelve a mirar el catálogo y publica con Buffer
import { execFile, spawn } from "node:child_process";
import { appendFile, cp, mkdir, readFile, writeFile } from "node:fs/promises";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { promisify } from "node:util";
import { canales, pedidoDePost, publicar, resultado, subir } from "./buffer.mjs";
import { candidatos, clasificar, comprobar, elegirPersonaje, textoDelPost, tocaVideo, versiones } from "./elegir.mjs";
import { catalogo } from "./red.mjs";

const aqui = dirname(fileURLToPath(import.meta.url)), trabajo = join(aqui, "trabajo");
const { UPSTASH_REDIS_REST_URL: REDIS, UPSTASH_REDIS_REST_TOKEN: TOKEN } = process.env;
const ESTADO_BOT = "roblox-catalog-watcher:state", ESTADO_VIDEOS = "roblox-catalog-watcher:videos";
const leer = async (nombre) => JSON.parse(await readFile(join(trabajo, nombre)));
const escribir = (nombre, datos) => writeFile(join(trabajo, nombre), JSON.stringify(datos, null, 1));

async function redis(accion, clave, valor) {
  const res = await fetch(`${REDIS}/${accion}/${encodeURIComponent(clave)}`, {
    method: valor === undefined ? "GET" : "POST", headers: { Authorization: `Bearer ${TOKEN}` }, body: valor, signal: AbortSignal.timeout(30_000),
  });
  if (!res.ok) throw new Error(`Upstash ${accion}: HTTP ${res.status}`);
  return (await res.json()).result;
}
const cargar = async (clave) => JSON.parse((await redis("get", clave)) ?? "{}");
const guardarVideos = (videos) => redis("set", ESTADO_VIDEOS, JSON.stringify(videos));

async function elegir() {
  await mkdir(trabajo, { recursive: true });
  const manual = (process.env.VIDEO_ID ?? "").trim();
  if (!manual && !(process.env.VIDEOS === "on" && process.env.BUFFER_API_KEY && REDIS)) {
    return console.log("Apagado: falta el secreto BUFFER_API_KEY o Upstash, o la variable VIDEOS es off.");
  }
  if (manual && !/^\d+$/.test(manual)) throw new Error("VIDEO_ID debe ser el número del objeto.");
  const videos = !manual ? await cargar(ESTADO_VIDEOS) : {};
  if (!manual && versiones(process.env.VIDEOS_IDIOMAS || "en,es").some((v) => v.lang === "es") && !process.env.VIDEOS_CUENTA_ES) {
    throw new Error("Falta la variable VIDEOS_CUENTA_ES: sin ella, el video en inglés saldría también en la cuenta en español.");
  }
  let elegido = null;
  if (manual) {
    const vivo = await catalogo(manual), { tipo, no } = clasificar(vivo, Date.now() - Date.parse(vivo.itemCreatedUtc) > 90 * 864e5);
    if (no) throw new Error(`${vivo.name}: ${no}.`);
    elegido = { id: manual, tipo };
  } else if (!tocaVideo(videos)) {
    console.log("Todavía no toca: hubo un video en las últimas 20 horas o un intento hace menos de una.");
  } else {
    const lista = candidatos(await cargar(ESTADO_BOT), videos);
    console.log(`${lista.length} objeto(s) importante(s) en las últimas 48 horas.`);
    for (const it of lista.slice(0, 5)) {
      const { tipo, no } = clasificar(await catalogo(it.id), it.returning === true);
      console.log(`${it.name} (${it.id}): ${no ?? tipo}`);
      if (tipo) { elegido = { id: it.id, tipo }; break; }
    }
  }
  if (elegido) {
    await escribir("elegido.json", { ...elegido, manual: Boolean(manual), personaje: elegirPersonaje(elegido.id, videos), cielo: videos.cielo ?? null });
    if (!manual) {
      // Se cuenta el intento antes de empezar: si algo se rompe tres veces, ese objeto se deja y sigue el próximo.
      videos.intentos = { ...videos.intentos, [elegido.id]: (videos.intentos?.[elegido.id] ?? 0) + 1 };
      videos.intento = Date.now();
      await guardarVideos(videos);
    }
  }
  if (process.env.GITHUB_OUTPUT) await appendFile(process.env.GITHUB_OUTPUT, `hay=${Boolean(elegido)}\n`);
}

const correr = (programa, ...args) => new Promise((ok, no) => spawn(programa, args, { cwd: aqui, stdio: "inherit" })
  .on("error", no).on("exit", (c) => (c ? no(new Error(`${args[0]} terminó con error ${c}`)) : ok())));

// El archivo se puede publicar: dura lo esperado, tiene imagen y sonido, y no está en negro ni en silencio.
async function revisarVideo(archivo) {
  const exec = promisify(execFile);
  const { stdout } = await exec("ffprobe", ["-v", "error", "-show_entries", "format=duration:stream=codec_type,width,height", "-of", "json", archivo]);
  const { streams, format } = JSON.parse(stdout), imagen = streams.find((s) => s.codec_type === "video"), dura = Number(format.duration);
  if (!(dura >= 10 && dura <= 45)) throw new Error(`El video dura ${dura} s.`);
  if (imagen?.width !== 1080 || imagen?.height !== 1920 || !streams.some((s) => s.codec_type === "audio")) throw new Error("Al video le falta imagen o sonido.");
  const { stderr } = await exec("ffmpeg", ["-hide_banner", "-i", archivo, "-vf", "fps=2,scale=108:-1,blackdetect=d=1:pix_th=0.03", "-af", "volumedetect", "-f", "null", "-"], { maxBuffer: 1 << 26 });
  if (/black_start/.test(stderr)) throw new Error("El video tiene una parte en negro.");
  const volumen = Number(stderr.match(/mean_volume: (-?[\d.]+) dB/)?.[1]);
  if (!(volumen > -30)) throw new Error(`El video casi no suena (${volumen} dB).`);
  return dura;
}

async function hacer() {
  const { id, tipo, personaje, cielo } = await leer("elegido.json");
  const python = process.env.PYTHON || "python3", modelo = process.env.KOKORO || join(aqui, "modelo");
  await correr("node", "historia.mjs", id, tipo, "trabajo/datos.json");
  const datos = { ...(await leer("datos.json")), character: personaje, lastSky: cielo };
  const motivos = comprobar(datos, await catalogo(id));
  if (motivos.length) throw new Error(`Los datos cambiaron mientras se juntaban: ${motivos.join(", ")}.`);
  await escribir("datos.json", datos);
  await mkdir(join(trabajo, "objeto"), { recursive: true });
  await correr("node", "bajar.mjs", "trabajo/datos.json", "trabajo/objeto");
  const hechas = [];
  for (const { nombre, lang, subtitles } of versiones(process.env.VIDEOS_IDIOMAS || "en,es")) {
    await cp(join(trabajo, "objeto"), join(trabajo, nombre), { recursive: true });
    await escribir(`${nombre}.json`, { ...datos, lang, subtitles });
    await correr(python, "voz.py", `trabajo/${nombre}.json`, modelo, `trabajo/${nombre}`);
    await correr("node", "hacer_video.mjs", `trabajo/${nombre}.mp4`, `trabajo/${nombre}`);
    const dura = await revisarVideo(join(trabajo, `${nombre}.mp4`)), guion = await leer(`${nombre}/guion.json`), { sky, character } = await leer(`${nombre}/info.json`);
    hechas.push({ nombre, lang, dura, cielo: sky, personaje: character, texto: textoDelPost(datos, guion) });
    console.log(`${nombre}: ${dura.toFixed(1)} s, cielo ${sky}\n${hechas.at(-1).texto}\n`);
  }
  await escribir("listo.json", hechas);
}

async function mandar() {
  const { id, manual } = await leer("elegido.json"), datos = await leer("datos.json"), hechas = await leer("listo.json");
  if (manual || process.env.VIDEOS !== "on") return console.log("Prueba: el video queda hecho y no se publica.");
  const motivos = comprobar(datos, await catalogo(id));
  if (motivos.length) throw new Error(`No se publica: ${motivos.join(", ")}.`);
  const todos = await canales(process.env.VIDEOS_CUENTA_ES), envios = [];
  for (const version of hechas) {
    // Si no aparece la cuenta de un idioma, su nombre pudo cambiar y su video acabaría en la otra: mejor no publicar nada.
    if (!todos.some((c) => c.lang === version.lang)) throw new Error(`En Buffer no aparece la cuenta para la versión "${version.nombre}". Cuentas: ${todos.map((c) => c.name).join(", ") || "ninguna"}.`);
    const suyos = todos.filter((c) => c.lang === version.lang && !c.isDisconnected && !c.isLocked);
    if (!suyos.length) console.log(`::warning::Hay que reconectar en Buffer la cuenta para la versión "${version.nombre}".`);
    envios.push(...suyos.map((canal) => ({ canal, version })));
  }
  for (const c of todos.filter((x) => x.isDisconnected || x.isLocked)) console.log(`::warning::La cuenta ${c.service} hay que reconectarla en Buffer.`);
  if (!envios.length) throw new Error("No hay cuentas donde publicar.");
  // Todo lo que puede fallar sin consecuencias va primero.
  const subidos = new Map();
  for (const { canal, version } of envios) {
    const clave = `${canal.organizationId} ${version.nombre}`;
    if (!subidos.has(clave)) subidos.set(clave, await subir(join(trabajo, `${version.nombre}.mp4`), canal.organizationId));
  }
  // Se anota como hecho ANTES de publicar: si algo se corta a la mitad, es mejor perder un video que repetirlo.
  const videos = await cargar(ESTADO_VIDEOS);
  if (videos.hechos?.[id]) return console.log("Este objeto ya tenía video.");
  videos.hechos = Object.fromEntries([...Object.entries(videos.hechos ?? {}), [id, Date.now()]].slice(-500));
  videos.ultimo = Date.now();
  videos.cielo = hechas[0].cielo;
  // El que salió de verdad: con algunos sombreros se cambia, y con una imagen no sale ninguno.
  if (hechas[0].personaje) videos.personajes = [...(videos.personajes ?? []), hechas[0].personaje].slice(-4);
  delete videos.intentos?.[id];
  await guardarVideos(videos);
  const fallos = [];
  for (const { canal, version } of envios) {
    try {
      const post = await publicar(pedidoDePost(canal, subidos.get(`${canal.organizationId} ${version.nombre}`), version.texto, `${datos.item.name} #shorts`));
      const { status, error, link } = await resultado(post);
      console.log(`${canal.service} (${version.nombre}): ${status} ${link ?? ""}`);
      if (status === "error") fallos.push(`${canal.service} (${version.nombre}): ${error}`);
    } catch (e) {
      fallos.push(`${canal.service} (${version.nombre}): ${e.message}`);
    }
  }
  // En rojo, GitHub avisa por correo.
  if (fallos.length) throw new Error(`Algún post no salió:\n${fallos.join("\n")}`);
}

const pasos = { elegir, hacer, publicar: mandar };
const paso = pasos[process.argv[2]];
if (!paso) throw new Error(`Uso: node correr.mjs ${Object.keys(pasos).join(" | ")}`);
await paso().catch((e) => { console.error(e.message); process.exitCode = 1; });
