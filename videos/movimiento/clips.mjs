// node movimiento/clips.mjs -> movimiento/clips.luau: Roblox's own emotes as tables, to rehearse the acting without Studio (ensayo.py)
import { writeFile } from "node:fs/promises";
import { asset, assetId, readModel, walk } from "../rbx.mjs";
// emote animation ids (the emotes themselves, all by Roblox: Get Out 3934984583, Point2 3576823880, Tantrum 5104374556, Disagree 4849495710, Agree 4849487550, ...)
export const MOVES = { getout: 10714345862, point2: 10714395441, tantrum: 10714340558, disagree: 10714065135, agree: 10713954623, confused: 4940561610, sad: 10714392876, shrug: 10714374484, shy: 10714369325, cower: 4940563117, bored: 10713992055, haha: 10714350889, beckon: 10713984554, happy: 10714352626, hello: 10714359093, sneaky: 10714358528, dizzy: 10714066964, walk15: 913402848, run15: 913376220, idle: 507766388 };
const r = (v) => Math.round(v * 1e4) / 1e4;
const out = [];
for (const [name, id] of Object.entries(MOVES)) {
  const nodes = readModel(await asset(id)), tr = {}; let len = 0;
  for (const { node } of walk(nodes)) if (node.type === "Keyframe") { len = Math.max(len, node.props.Time); for (const { node: p } of walk(node.children)) if (p.type === "Pose" && p.props.Weight !== 0 && p.props.Name !== "HumanoidRootPart") (tr[p.props.Name] ??= []).push([node.props.Time, ...p.props.CFrame.position, ...p.props.CFrame.rotation]); }
  for (const l of Object.values(tr)) l.sort((a, b) => a[0] - b[0]);
  out.push(`${name}={len=${r(len)},tr={${Object.entries(tr).map(([n, l]) => `${n}={${l.map((k) => `{${k.map(r).join()}}`).join()}}`).join()}}}`);
  console.log(name, r(len), Object.keys(tr).length);
}
await writeFile(new URL("clips.luau", import.meta.url), "return {" + out.join(",\n") + "}\n");
