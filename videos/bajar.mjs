// Prepares one item for the video: node bajar.mjs datos.json carpeta
// Writes objeto.json (3D parts, glow, effects, where it is worn) and its pictures, and extras.json with the other
// objects of the story: the gift it came in, or its family. The pictures of the price ranking go in lista-<id>.png.
import { execFile } from "node:child_process";
import { copyFile, mkdir, readFile, writeFile } from "node:fs/promises";
import { promisify } from "node:util";
import { asset, assetId, readMesh, readModel, walk } from "./rbx.mjs";
import { json } from "./red.mjs";

const [dataFile, folder] = process.argv.slice(2);
const data = JSON.parse(await readFile(dataFile));
await mkdir(folder, { recursive: true });

// Where each attachment sits on a classic R6 body, measured from the middle of the torso.
const BODY = {
  HatAttachment: [0, 2.1, 0], HairAttachment: [0, 2.1, 0], FaceFrontAttachment: [0, 1.5, -0.6], FaceCenterAttachment: [0, 1.5, 0],
  NeckAttachment: [0, 1, 0], BodyFrontAttachment: [0, 0, -0.5], BodyBackAttachment: [0, 0, 0.5], LeftCollarAttachment: [-1, 1, 0], RightCollarAttachment: [1, 1, 0],
  WaistFrontAttachment: [0, -1, -0.5], WaistCenterAttachment: [0, -1, 0], WaistBackAttachment: [0, -1, 0.5], LeftShoulderAttachment: [-1.5, 1, 0], RightShoulderAttachment: [1.5, 1, 0],
};
const EFFECTS = ["ParticleEmitter", "Fire", "Sparkles"];
// What the narrator may say about the effects: only what the model names clearly. An emitter called "Emitter1" stays unsaid.
const TRAITS = { snow: /snow/i, fire: /fire|flame|ember/i, smoke: /smoke/i, mist: /mist|fog|cold/i, sparkles: /spark|glitter|twinkle/i, bubbles: /bubble/i, lightning: /lightning|electric/i, stars: /^stars?\b/i, petals: /petal/i, leaves: /lea(f|ves)/i, hearts: /heart/i };
const traits = (effects, look) => [...(look?.clear ? ["clear"] : []), ... Object.keys(TRAITS).filter((k) => effects.some((e) => (e.type === "ParticleEmitter" ? TRAITS[k].test(e.Name) : k === e.type.toLowerCase()))), ...(look?.glow ? ["glow"] : [])];

// See-through, not just cut out: much of the picture has a middle alpha.
async function halfClear(picture) {
  const { stdout } = await promisify(execFile)("ffmpeg", ["-v", "error", "-i", picture, "-vf", "format=rgba,alphaextract,scale=64:64:flags=neighbor", "-f", "rawvideo", "-pix_fmt", "gray", "-"], { encoding: "buffer" });
  return stdout.filter((a) => a > 25 && a < 230).length > stdout.length / 5;
}

async function save(id, name) {
  await writeFile(`${folder}/${name}.png`, await asset(id));
  return `${name}.png`;
}

async function build(id, prefix, modern) {
  const all = [...walk(readModel(await asset(id, modern)))];
  const handle = all.find(({ node }) => node.props.Name === "Handle" && /Part$/.test(node.type)).node;
  const spot = handle.children.find((n) => n.type === "Attachment" && BODY[n.props.Name]);
  const special = handle.children.find((n) => n.type === "SpecialMesh");
  const source = special ?? handle, get = (...names) => names.map((n) => assetId(source.props[n])).find(Boolean);
  const mesh = await readMesh(await asset(get("MeshId", "MeshContent")));
  const surface = handle.children.find((n) => n.type === "SurfaceAppearance");
  const texture = assetId(surface?.props.ColorMapContent ?? surface?.props.ColorMap) ?? get("TextureId", "TextureContent", "TextureID");
  const map = async (name) => { const x = assetId(surface?.props[`${name}Content`] ?? surface?.props[name]); return x ? save(x, `${prefix}${name}`).catch(() => null) : null; };
  const glow = surface?.props.EmissiveStrength > 0 ? await map("EmissiveMask") : null;
  const look = surface && {
    glow, glowStrength: surface.props.EmissiveStrength, glowTint: surface.props.EmissiveTint,
    normal: await map("NormalMap"), metal: await map("MetalnessMap"), rough: await map("RoughnessMap"),
    // 0: the picture over the part's color, 1: its alpha is transparency, 2: its alpha says how much to tint, 3: opaque.
    alpha: surface.props.AlphaMode ?? 0, color: surface.props.Color ?? [1, 1, 1], part: handle.props.Color3uint8 ?? handle.props.Color ?? [1, 1, 1],
  };
  const picture = await save(texture, `${prefix}textura`);
  if (look) look.clear = look.alpha === 1 && (await halfClear(`${folder}/${picture}`));
  const size = handle.props.size ?? handle.props.Size ?? [1, 1, 1];
  let scale = special?.props.Scale ?? [1, 1, 1];
  if (!special) {
    // A MeshPart is stretched to its Size.
    const range = [0, 1, 2].map((k) => { let a = Infinity, b = -Infinity; for (let i = k; i < mesh.position.length; i += 3) { a = Math.min(a, mesh.position[i]); b = Math.max(b, mesh.position[i]); } return b - a; });
    scale = range.map((r, i) => (r ? size[i] / r : 1));
  }
  const effects = [];
  for (const { node, parent } of all) {
    if (!EFFECTS.includes(node.type) || node.props.Enabled === false) continue;
    const effect = { type: node.type, ...node.props, frame: parent.type === "Attachment" ? parent.props.CFrame : null, area: parent.type === "Attachment" ? [0, 0, 0] : size };
    const picture = assetId(node.props.TextureContent ?? node.props.Texture);
    try {
      effect.picture = picture && (await save(picture, `${prefix}efecto${effects.length}`));
      effects.push(effect);
    } catch (e) {
      console.log(`effect left out: ${e.message}`);
    }
  }
  // Where Roblox puts the camera for the catalog picture, measured from the item. Old items don't say.
  const seen = all.find(({ node }) => node.props.Name === "ThumbnailCameraValue")?.node.props.Value ?? null;
  return { seen, mesh, look, texture: picture, scale, offset: special?.props.Offset ?? [0, 0, 0], tint: special?.props.VertexColor ?? [1, 1, 1], worn: spot.props.Name, body: BODY[spot.props.Name], attach: spot.props.CFrame, effects, traits: traits(effects, look) };
}

// The catalog picture: escena.js compares the 3D item with it, and shows it instead when they don't look alike.
async function official(id, prefix) {
  const { data: found } = await json(`https://thumbnails.roblox.com/v1/assets?assetIds=${id}&size=700x700&format=Png`);
  if (found?.[0]?.state !== "Completed") throw new Error(`no catalog picture for ${id} yet`);
  await writeFile(`${folder}/${prefix}oficial.png`, Buffer.from(await fetch(found[0].imageUrl).then((r) => r.arrayBuffer())));
  return `${prefix}oficial.png`;
}

async function prepare(id, prefix) {
  const picture = await official(id, prefix);
  // Current version first: the classic one has no glow. Then the classic one.
  for (const modern of [true, false]) {
    try { return { ...(await build(id, prefix, modern)), official: picture }; } catch (e) { console.log(`${id}, ${modern ? "current" : "classic"} version: ${e.message}`); }
  }
  // Some creators' models are private. They need clips filmed in Studio (filmado.json): hacer_video.mjs stops without them,
  // because a video never shows a hat as a flat picture. The official picture is still used for its colors.
  return { flat: true, texture: picture, effects: [] };
}
const object = await prepare(data.item.id, "");
await writeFile(`${folder}/objeto.json`, JSON.stringify(object));
// A script written by hand (guiones.json) names its own relatives and pictures: the avatar of a well-known player or a game's icon.
const story = Object.entries(JSON.parse(await readFile(new URL("guiones.json", import.meta.url)))[data.item.id] ?? {}).flatMap(([lang, lines]) => (lang === data.lang ? lines : []));
for (const ref of new Set(story.map((l) => l[2]).filter((x) => typeof x === "string"))) {
  const [kind, id] = ref.split(":");
  if (kind === "asset") continue;
  if (kind === "texture") { await copyFile(`${folder}/${object.texture}`, `${folder}/${kind}-${id}.png`); continue; }
  const { data: found } = await json(`https://thumbnails.roblox.com/v1/${{ user: "users/avatar?userIds=", place: "places/gameicons?placeIds=", asset: "assets?assetIds=" }[kind]}${id}&size=${{ user: "720x720", place: "512x512", asset: "700x700" }[kind]}&format=Png`);
  if (found?.[0]?.state !== "Completed") throw new Error(`no picture for ${ref}`);
  await writeFile(`${folder}/${kind}-${id}.png`, Buffer.from(await fetch(found[0].imageUrl).then((r) => r.arrayBuffer())));
}
const { gift, family } = data.facts ?? {}, extras = {};
// "asset:<id>" is shown in 3D too, never as a picture (the item itself needs no second copy).
const relatives = story.map((l) => (typeof l[2] === "string" && l[2].startsWith("asset:") ? Number(l[2].slice(6)) : l[2])).filter((x) => typeof x === "number" && x !== data.item.id);
for (const id of new Set(relatives)) extras[id] = await prepare(id, `extra-${id}-`);
for (const x of gift?.id ? [gift] : family ? [family, family.top, family.rare].filter(Boolean) : []) extras[x.id] = await prepare(x.id, `extra-${x.id}-`);
await writeFile(`${folder}/extras.json`, JSON.stringify(extras));
if (family?.ranking) {
  const { data: pictures } = await json(`https://thumbnails.roblox.com/v1/assets?assetIds=${family.ranking.map((x) => x.id).join(",")}&size=420x420&format=Png`);
  for (const p of pictures) {
    if (p.state !== "Completed") throw new Error(`no catalog picture for ${p.targetId} yet`);
    await writeFile(`${folder}/lista-${p.targetId}.png`, Buffer.from(await fetch(p.imageUrl).then((r) => r.arrayBuffer())));
  }
}
console.log(data.item.name, object.flat ? "picture" : `${object.mesh.position.length / 9} triangles, worn at ${object.worn}`, `| effects: ${object.effects.map((e) => e.type).join(", ") || "none"} | glow: ${Boolean(object.look?.glow)} | extras: ${Object.keys(extras).join(", ") || "none"}`);
