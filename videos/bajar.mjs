// Prepares one item for the video: node bajar.mjs datos.json carpeta
// Writes objeto.json (3D parts, glow, effects, where it is worn) and its pictures, and extra.json for the second
// object of the story: the gift it came in, or the first item of its family.
import { mkdir, readFile, writeFile } from "node:fs/promises";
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
    normal: await map("NormalMap"), metal: await map("MetalnessMap"), rough: await map("RoughnessMap"), cut: surface.props.AlphaMode === 1,
  };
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
  return { mesh, look, texture: await save(texture, `${prefix}textura`), scale, offset: special?.props.Offset ?? [0, 0, 0], tint: special?.props.VertexColor ?? [1, 1, 1], worn: spot.props.Name, body: BODY[spot.props.Name], attach: spot.props.CFrame, effects };
}

async function prepare(id, prefix) {
  // Current version first: the classic one has no glow. Then the classic one.
  for (const modern of [true, false]) {
    try { return await build(id, prefix, modern); } catch (e) { console.log(`${id}, ${modern ? "current" : "classic"} version: ${e.message}`); }
  }
  // Some creators' models are private: use the official catalog picture, which is always public.
  const { data: found } = await json(`https://thumbnails.roblox.com/v1/assets?assetIds=${id}&size=700x700&format=Png`);
  if (found?.[0]?.state !== "Completed") throw new Error(`no catalog picture for ${id} yet`);
  await writeFile(`${folder}/${prefix}textura.png`, Buffer.from(await fetch(found[0].imageUrl).then((r) => r.arrayBuffer())));
  return { flat: true, texture: `${prefix}textura.png`, effects: [] };
}
const object = await prepare(data.item.id, "");
await writeFile(`${folder}/objeto.json`, JSON.stringify(object));
const extra = data.facts?.gift?.id ?? data.facts?.family?.id;
if (extra) await writeFile(`${folder}/extra.json`, JSON.stringify(await prepare(extra, "extra-")));
console.log(data.item.name, object.flat ? "picture" : `${object.mesh.position.length / 9} triangles, worn at ${object.worn}`, `| effects: ${object.effects.map((e) => e.type).join(", ") || "none"} | glow: ${Boolean(object.look?.glow)} | extra: ${extra ?? "none"}`);
