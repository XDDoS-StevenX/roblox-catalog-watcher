// node personajes.mjs
// Writes what the characters need, from Roblox's own files: recursos/personajes/cuerpos.json (the R15 body that players know
// as the bacon hair, piece by piece, and the joints of both rigs) and gestos.json (Roblox's own animations, sampled).
import { writeFile } from "node:fs/promises";
import { asset, assetId, readMesh, readModel, walk } from "./rbx.mjs";

const FPS = 20;
// The joints of each rig: piece -> [the piece it hangs from, where on that one, where on itself], with positions as in Studio.
const FACING = [-1, 0, 0, 0, 0, 1, 0, 1, 0], RIGHT = [0, 0, 1, 0, 1, 0, -1, 0, 0], LEFT = [0, 0, -1, 0, 1, 0, 1, 0, 0];
const R15 = {
  LowerTorso: ["HumanoidRootPart", [0, -1, 0], [0, -0.3282, -0.02013]], UpperTorso: ["LowerTorso", [0, 0.07182, -0.02013], [0, -0.6504, 0.01925]],
  Head: ["UpperTorso", [0, 0.9496, 0.01925], [0, -0.5, 0]],
  RightUpperArm: ["UpperTorso", [0.916, 0.6032, 0.01925], [-0.2318, 0.3387, -0.07464]], LeftUpperArm: ["UpperTorso", [-0.916, 0.6032, 0.01925], [0.2316, 0.3387, -0.07464]],
  RightLowerArm: ["RightUpperArm", [0.1062, -0.2393, -0.07464], [-0.1397, 0.2952, 0.0009]], LeftLowerArm: ["LeftUpperArm", [-0.1068, -0.2391, -0.07464], [0.1392, 0.2954, 0.0009]],
  RightHand: ["RightLowerArm", [0.0683, -0.4508, -0.2041], [-0.04431, 0.2333, 0.1241]], LeftHand: ["LeftLowerArm", [-0.06858, -0.4505, -0.2041], [0.04404, 0.2336, 0.1241]],
  RightUpperLeg: ["LowerTorso", [0.5, -0.3282, -0.02015], [0.1096, 0.4356, -0.01027]], LeftUpperLeg: ["LowerTorso", [-0.5, -0.3282, -0.02013], [-0.1096, 0.4356, -0.01028]],
  RightLowerLeg: ["RightUpperLeg", [0.1096, -0.5227, -0.01027], [0.07993, 0.2835, -0.01023]], LeftLowerLeg: ["LeftUpperLeg", [-0.1096, -0.5228, -0.01028], [-0.07993, 0.2834, -0.01028]],
  RightFoot: ["RightLowerLeg", [0.07993, -0.2849, -0.01022], [0.07993, 0.06118, 0.1845]], LeftFoot: ["LeftLowerLeg", [-0.07993, -0.2849, -0.01028], [-0.07993, 0.06117, 0.1844]],
};
const R6 = {
  Torso: ["HumanoidRootPart", [0, 0, 0], [0, 0, 0], FACING], Head: ["Torso", [0, 1, 0], [0, -0.5, 0], FACING],
  "Right Arm": ["Torso", [1, 0.5, 0], [-0.5, 0.5, 0], RIGHT], "Left Arm": ["Torso", [-1, 0.5, 0], [0.5, 0.5, 0], LEFT],
  "Right Leg": ["Torso", [1, -1, 0], [0.5, 1, 0], RIGHT], "Left Leg": ["Torso", [-1, -1, 0], [-0.5, 1, 0], LEFT],
};
const PIECES = {
  UpperTorso: 8650168468, LowerTorso: 8650168573, RightUpperArm: 8650168398, RightLowerArm: 8650168400, RightHand: 8650168401, LeftUpperArm: 8650168402, LeftLowerArm: 8650168418,
  LeftHand: 8650168403, LeftUpperLeg: 8650168539, LeftLowerLeg: 8650168545, LeftFoot: 8650168537, RightUpperLeg: 8650168571, RightLowerLeg: 8650168540, RightFoot: 8650168542,
};
// The classic chat commands and emotes, with their catalog ids.
const GESTURES = {
  R15: { idle: 507766388, wave: 507770239, point: 507770453, cheer: 507770677, laugh: 507770818, dance: 507771019, dance2: 507776043, dance3: 507777268, shrug: 3576968026, tilt: 3360692915, stadium: 3360686498, applaud: 5915779043, hello: 3576686446, salute: 3360689775, walk: 507777826 },
  R6: { idle: 180435571, wave: 128777973, point: 128853357, cheer: 129423030, laugh: 129423131, dance: 182435998, dance2: 182436842, dance3: 182436935, walk: 180426354 },
};

const round = (v, n = 1e4) => Math.round(v * n) / n || 0;
function quaternion([a, b, c, d, e, f, g, h, i]) {
  const t = a + e + i;
  let q;
  if (t > 0) { const s = Math.sqrt(t + 1) * 2; q = [(h - f) / s, (c - g) / s, (d - b) / s, s / 4]; }
  else if (a > e && a > i) { const s = Math.sqrt(1 + a - e - i) * 2; q = [s / 4, (b + d) / s, (c + g) / s, (h - f) / s]; }
  else if (e > i) { const s = Math.sqrt(1 + e - a - i) * 2; q = [(b + d) / s, s / 4, (f + h) / s, (c - g) / s]; }
  else { const s = Math.sqrt(1 + i - a - e) * 2; q = [(c + g) / s, (f + h) / s, s / 4, (d - b) / s]; }
  return q;
}
function between(p, q, k) {
  const near = p.reduce((s, v, i) => s + v * q[i], 0) < 0 ? -1 : 1, r = p.map((v, i) => v + (near * q[i] - v) * k), size = Math.hypot(...r);
  return r.map((v) => v / size);
}
async function gesture(id, joints) {
  let nodes = readModel(await asset(id));
  const link = [...walk(nodes)].find((x) => x.node.type === "Animation");
  if (link) nodes = readModel(await asset(assetId(link.node.props.AnimationId)));
  const tracks = {};
  let end = 0;
  for (const { node } of walk(nodes)) {
    if (node.type !== "Keyframe") continue;
    end = Math.max(end, node.props.Time);
    for (const { node: pose } of walk(node.children)) if (pose.type === "Pose" && joints[pose.props.Name] && pose.props.Weight !== 0) (tracks[pose.props.Name] ??= []).push({ time: node.props.Time, at: pose.props.CFrame.position, turn: quaternion(pose.props.CFrame.rotation) });
  }
  const frames = Math.round(Math.min(end, 5) * FPS), out = {};
  for (const [name, keys] of Object.entries(tracks)) {
    keys.sort((a, b) => a.time - b.time);
    const sampled = Array.from({ length: frames + 1 }, (_, f) => {
      const t = f / FPS, next = keys.findIndex((k) => k.time > t), b = keys[next < 0 ? keys.length - 1 : next], a = keys[next < 0 ? keys.length - 1 : Math.max(0, next - 1)], k = b.time > a.time ? Math.max(0, (t - a.time) / (b.time - a.time)) : 0;
      return [...between(a.turn, b.turn, k), ...a.at.map((v, i) => v + (b.at[i] - v) * k)].map((v) => round(v, 1e3));
    });
    // Only the hips move from their place; the rest just turns.
    const moves = sampled.some((s) => Math.hypot(...s.slice(4)) > 0.01);
    if (moves || sampled.some((s) => Math.abs(s[3]) < 0.9995)) out[name] = sampled.map((s) => (moves ? s : s.slice(0, 4))).flat();
  }
  return { seconds: frames / FPS, tracks: out };
}

const pieces = {};
for (const [name, id] of Object.entries(PIECES)) {
  const mesh = await readMesh(await asset(id)), corners = new Map(), points = { position: [], normal: [], uv: [] }, index = [];
  for (let i = 0; i < mesh.position.length / 3; i++) {
    const p = mesh.position.slice(3 * i, 3 * i + 3).map((v) => round(v)), n = mesh.normal.slice(3 * i, 3 * i + 3).map((v) => round(v, 1e3)), u = mesh.uv.slice(2 * i, 2 * i + 2).map((v) => round(v)), key = [p, n, u].join();
    if (!corners.has(key)) { corners.set(key, corners.size); points.position.push(...p); points.normal.push(...n); points.uv.push(...u); }
    index.push(corners.get(key));
  }
  pieces[name] = { ...points, index };
}
await writeFile("recursos/personajes/cuerpos.json", JSON.stringify({ joints: { R15, R6 }, pieces }));
const gestures = { fps: FPS };
for (const [rig, list] of Object.entries(GESTURES)) {
  gestures[rig] = {};
  for (const [name, id] of Object.entries(list)) gestures[rig][name] = await gesture(id, { R15, R6 }[rig]);
}
await writeFile("recursos/personajes/gestos.json", JSON.stringify(gestures));
for (const rig of ["R15", "R6"]) console.log(rig, Object.entries(gestures[rig]).map(([n, g]) => `${n} ${g.seconds}s ${Object.keys(g.tracks).length}`).join(", "));
