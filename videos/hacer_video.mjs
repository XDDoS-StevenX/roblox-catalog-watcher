// node hacer_video.mjs salida.mp4 carpeta [--stills t1,t2,...] [--sky name] [--until seconds]
// The folder, inside this one, comes from bajar.mjs and voz.py. Needs recursos/cielos (cielos.mjs), ffmpeg, and the packages three and playwright.
import { spawn } from "node:child_process";
import { createReadStream, existsSync } from "node:fs";
import { mkdtemp, rm, writeFile } from "node:fs/promises";
import { createServer } from "node:http";
import { createRequire } from "node:module";
import { tmpdir } from "node:os";
import { dirname, extname, join, normalize } from "node:path";
import { fileURLToPath } from "node:url";

const require = createRequire(import.meta.url);
const here = dirname(fileURLToPath(import.meta.url));
const { chromium } = require("playwright");
const three = dirname(require.resolve("three"));
const [out, folder, ...rest] = process.argv.slice(2);
const option = (name) => rest[rest.indexOf(name) + 1] && rest.includes(name) ? rest[rest.indexOf(name) + 1] : "";
const list = option("--stills"), chosenSky = option("--sky"), until = Number(option("--until")) || Infinity;
const FPS = 30, WORKERS = 3;
const TYPES = { ".html": "text/html", ".js": "text/javascript", ".json": "application/json", ".png": "image/png", ".jpg": "image/jpeg", ".webp": "image/webp" };

const server = createServer((req, res) => {
  const path = normalize(decodeURIComponent(new URL(req.url, "http://x").pathname));
  const file = path.startsWith("/three/") ? join(three, path.slice(7)) : join(here, path);
  if (!existsSync(file)) return res.writeHead(404).end();
  res.setHeader("content-type", TYPES[extname(file)] ?? "application/octet-stream");
  createReadStream(file).pipe(res);
}).listen(0, "127.0.0.1");
await new Promise((r) => server.once("listening", r));

async function open(extra = "") {
  const browser = await chromium.launch();
  const page = await browser.newPage();
  page.on("pageerror", (e) => { console.error(e); process.exit(1); });
  await page.goto(`http://127.0.0.1:${server.address().port}/escena.html?folder=${encodeURIComponent(folder)}&sky=${chosenSky}${extra}`);
  await page.waitForFunction(() => window.ready, null, { timeout: 60000 });
  return { browser, page };
}
// Every 3D item is compared with its official catalog picture first. A video never shows a hat with colors it does not have,
// nor a flat picture in place of the hat: when one fails, no video is made. The comparison stays in comparacion-<id>.jpg.
const DIFFERENT = 25;
async function check() {
  const { browser, page } = await open("&compare=1"), wrong = [];
  for (const [id, { sheet, ...x }] of Object.entries(await page.evaluate(() => window.likeness))) {
    await writeFile(join(here, folder, `comparacion-${id}.jpg`), Buffer.from(sheet, "base64"));
    console.log(`${id} against its official picture: ${x.difference} (limit ${DIFFERENT}), fit ${x.fit}, size ${x.size}, ours ${x.ours}, official ${x.official}`);
    if (!(x.difference <= DIFFERENT)) { wrong.push(id); console.log(`::error::${id}: the 3D model does not look like its official picture.`); }
  }
  const { flat } = await page.evaluate(() => window.info);
  if (flat.length) console.log(`::error::Only a flat picture of ${flat.join(", ")}: film it in 3D first (filmado.json).`);
  await browser.close();
  if (wrong.length || flat.length) throw new Error("not every item is in 3D and faithful: no video is made");
}
const run = (args) => new Promise((ok, no) => spawn("ffmpeg", ["-v", "error", "-y", ...args], { stdio: "inherit" }).on("exit", (c) => (c ? no(new Error("ffmpeg failed")) : ok())));

const frames = await mkdtemp(join(tmpdir(), "video-"));
const shoot = async (page, t, i) => writeFile(join(frames, `${String(i).padStart(5, "0")}.jpg`), Buffer.from(await page.evaluate((x) => window.frame(x), t), "base64"));
try {
  await check();
  if (list) {
    const { browser, page } = await open();
    console.log(await page.evaluate(() => window.info));
    const times = list.split(",").map(Number);
    for (const [i, t] of times.entries()) await shoot(page, t, i);
    await browser.close();
    await run(["-i", join(frames, "%05d.jpg"), "-vf", `scale=360:-1,tile=5x${Math.ceil(times.length / 5)}`, "-frames:v", "1", out]);
  } else {
    let next = 0;
    await Promise.all(Array.from({ length: WORKERS }, async () => {
      const { browser, page } = await open();
      const info = await page.evaluate(() => window.info), total = Math.round(Math.min(info.seconds, until) * FPS);
      await writeFile(join(here, folder, "info.json"), JSON.stringify(info));
      while (next < total) { const i = next++; await shoot(page, i / FPS, i); }
      await browser.close();
    }));
    await run(["-framerate", String(FPS), "-i", join(frames, "%05d.jpg"), "-i", join(here, folder, "audio.wav"),
      "-c:v", "libx264", "-preset", "medium", "-crf", "20", "-pix_fmt", "yuv420p", "-af", "loudnorm=I=-14:TP=-1.5", "-ar", "48000", "-c:a", "aac", "-b:a", "192k", "-shortest", "-movflags", "+faststart", out]);
  }
} finally {
  await rm(frames, { recursive: true });
  server.close();
}
