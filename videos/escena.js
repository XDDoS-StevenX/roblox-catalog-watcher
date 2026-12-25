import * as THREE from "three";

const W = 1080, H = 1920;
const query = new URLSearchParams(location.search), folder = query.get("folder");
const json = (u) => fetch(u).then((r) => r.json());
const image = async (u) => { const i = new Image(); i.src = u; await i.decode(); return i; };
const [script, object, skies] = await Promise.all([json(`${folder}/guion.json`), json(`${folder}/objeto.json`), json("cielos.json")]);
const extraObject = await fetch(`${folder}/extra.json`).then((x) => (x.ok ? x.json() : null)).catch(() => null);
const { lines, events, seconds, item } = script;
const [gamePicture, robux] = await Promise.all([image("recursos/juego.jpg"), image("recursos/robux-viejo.png")]);
await Promise.all([document.fonts.load("800 90px Inter"), document.fonts.load("600 50px Inter")]);

const clamp = (x, a = 0, b = 1) => Math.min(b, Math.max(a, x));
const mix = (a, b, k) => a + (b - a) * k;
const ease = (x) => 1 - (1 - clamp(x)) ** 3;
const pop = (x) => { const k = clamp(x) - 1; return 1 + 2.7 * k ** 3 + 1.7 * k ** 2; };
const when = (type) => events.filter((e) => e.type === type).map((e) => e.time);

// ---------- Colors and the choice of sky (rules in cielos.json) ----------
function pixels(img, w = 48, h = 48, sy = 0, sh = img.height) {
  const c = Object.assign(document.createElement("canvas"), { width: w, height: h }).getContext("2d", { willReadFrequently: true });
  c.drawImage(img, 0, sy, img.width, sh, 0, 0, w, h);
  return c.getImageData(0, 0, w, h).data;
}
// Average color; vivid pixels count more, so a red and white hat reads as red.
function mainColor(data) {
  const sum = [0, 0, 0];
  let total = 0;
  for (let i = 0; i < data.length; i += 4) {
    const rgb = [data[i], data[i + 1], data[i + 2]], weight = (data[i + 3] / 255) * (10 + Math.max(...rgb) - Math.min(...rgb));
    rgb.forEach((v, k) => (sum[k] += v * weight));
    total += weight;
  }
  return sum.map((v) => v / total / 255);
}
function lab(rgb) {
  const [r, g, b] = rgb.map((v) => (v > 0.04045 ? ((v + 0.055) / 1.055) ** 2.4 : v / 12.92));
  const f = (v) => (v > 0.008856 ? Math.cbrt(v) : 7.787 * v + 16 / 116);
  const x = f((0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047), y = f(0.2126 * r + 0.7152 * g + 0.0722 * b), z = f((0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883);
  return [116 * y - 16, 500 * (x - y), 200 * (y - z)];
}
const texturePicture = await image(`${folder}/${object.texture}`);
const colorAt = (keys, n, field = "value") => {
  const i = Math.max(1, keys.findIndex((k) => k.time >= n)), a = keys[i - 1], b = keys[i];
  const k = b.time === a.time ? 1 : (n - a.time) / (b.time - a.time);
  return Array.isArray(a[field]) ? a[field].map((v, j) => mix(v, b[field][j], k)) : mix(a[field], b[field], k);
};
const effects = object.effects.map(classicEffect);
const glowing = effects.find((e) => e.LightEmission >= 0.5);
const itemColor = mainColor(pixels(texturePicture));
const glowColor = glowing ? [0.2, 0.5, 0.8].map((n) => colorAt(glowing.Color, n)).reduce((a, b) => a.map((v, i) => v + b[i] / 3), [0, 0, 0]) : null;

async function chooseSky() {
  if (query.get("sky")) return { name: query.get("sky") };
  const words = `${item.name} ${item.description ?? ""}`.toLowerCase().match(/[a-z]+/g);
  const list = await Promise.all(Object.entries(skies.cielos).filter(([, s]) => !glowing || s.dark).map(async ([name, s]) => {
    const side = await image(`recursos/cielos/${name}/ft.jpg`);
    const sky = mainColor(pixels(side, 32, 16, 0, side.height / 2));
    const contrast = Math.hypot(...lab(glowColor ?? itemColor).map((v, i) => v - lab(sky)[i]));
    const theme = s.words.some((w) => words.includes(w)) ? 30 : 0;
    return { name, score: Math.round(Math.min(contrast, 70) + theme - (s.penalty ?? 0) - (name === script.lastSky ? 40 : 0)) };
  }));
  return list.sort((a, b) => b.score - a.score).map((s, _, all) => ({ ...s, all }))[0];
}
const sky = await chooseSky();

// ---------- 3D scene ----------
const renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true, preserveDrawingBuffer: true });
renderer.setSize(W, H);
const scene = new THREE.Scene(), camera = new THREE.PerspectiveCamera(40, W / H, 0.1, 500);
const dark = skies.cielos[sky.name].dark;
// Items that shine by themselves get less outside light, so the glow stands out.
const ownLight = Boolean(glowing || object.look?.glow);
const ambient = new THREE.AmbientLight(0xffffff, 2);
scene.add(ambient);
const sun = new THREE.DirectionalLight(0xffffff, 1.9);
sun.position.set(-4, 8, 7);
scene.add(sun);
// The turn starts at the side with the most to see (moon, clouds, galaxies).
const sides = await Promise.all(["ft", "lf", "bk", "rt"].map(async (f, i) => {
  const side = await image(`recursos/cielos/${sky.name}/${f}.jpg`), data = pixels(side, 32, 32, 0, side.height * 0.6);
  const light = Array.from({ length: 1024 }, (_, k) => data[k * 4] + data[k * 4 + 1] + data[k * 4 + 2]), mean = light.reduce((a, b) => a + b) / 1024;
  return { yaw: (-i * Math.PI) / 2, detail: light.reduce((a, v) => a + (v - mean) ** 2, 0) };
}));
const startYaw = sides.sort((a, b) => b.detail - a.detail)[0].yaw + 0.5;

const loader = new THREE.TextureLoader();
async function loadTexture(url) {
  const t = await loader.loadAsync(url);
  t.colorSpace = THREE.SRGBColorSpace;
  t.anisotropy = 4;
  return t;
}

const skyScene = new THREE.Scene(), skyCamera = new THREE.PerspectiveCamera(66, W / H, 0.1, 500);
{
  const faces = await Promise.all(["rt", "lf", "up", "dn", "bk", "ft"].map(async (f) => {
    const map = await loadTexture(`recursos/cielos/${sky.name}/${f}.jpg`);
    map.generateMipmaps = false;
    map.minFilter = THREE.LinearFilter;
    // Roblox stores the top and bottom faces a quarter turn away from this box.
    map.center.set(0.5, 0.5);
    map.rotation = { up: Math.PI / 2, dn: -Math.PI / 2 }[f] ?? 0;
    return new THREE.MeshBasicMaterial({ map });
  }));
  const box = new THREE.BoxGeometry(100, 100, 100);
  box.scale(-1, 1, 1);
  skyScene.add(new THREE.Mesh(box, faces.map((m) => Object.assign(m, { side: THREE.DoubleSide }))));
}

function geometry({ position, normal, uv }) {
  const g = new THREE.BufferGeometry();
  g.setAttribute("position", new THREE.Float32BufferAttribute(position, 3));
  g.setAttribute("normal", new THREE.Float32BufferAttribute(normal, 3));
  g.setAttribute("uv", new THREE.Float32BufferAttribute(uv, 2));
  return g;
}
async function headGeometry() {
  const v = new DataView(await fetch("recursos/head.mesh").then((r) => r.arrayBuffer())), at = 13;
  const head = v.getUint16(at, true), size = v.getUint8(at + 2), vertices = v.getUint32(at + 4, true), faces = v.getUint32(at + 8, true);
  const out = { position: [], normal: [], uv: [] };
  for (let f = 0; f < faces * 3; f++) {
    const p = at + head + size * v.getUint32(at + head + size * vertices + f * 4, true);
    const n = Array.from({ length: 8 }, (_, i) => v.getFloat32(p + i * 4, true));
    out.position.push(n[0], n[1], n[2]);
    out.normal.push(n[3], n[4], n[5]);
    out.uv.push(n[6], 1 - n[7]);
  }
  return geometry(out);
}
const frameOf = (cf) => {
  if (!cf) return new THREE.Matrix4();
  const [a, b, c, d, e, f, g, h, i] = cf.rotation, [x, y, z] = cf.position;
  return new THREE.Matrix4().set(a, b, c, x, d, e, f, y, g, h, i, z, 0, 0, 0, 1);
};

// Reflections: shiny items mirror the sky they float in.
const reflections = new THREE.PMREMGenerator(renderer).fromScene(skyScene, 0.02).texture;
const pictures = async (names, load = loadTexture) => Object.fromEntries(await Promise.all(Object.entries(names).filter(([, n]) => n).map(async ([k, n]) => [k, await load(`${folder}/${n}`)])));
const plain = (u) => loader.loadAsync(u);
const glowing3d = [];

// An item in the axes of a classic body, with its middle and its size.
async function build(o, from = folder) {
  const group = new THREE.Group(), handle = new THREE.Group();
  handle.matrixAutoUpdate = false;
  if (o.flat) {
    const m = new THREE.Mesh(new THREE.PlaneGeometry(5, 5), new THREE.MeshBasicMaterial({ map: await loadTexture(`${from}/${o.texture}`), transparent: true, side: THREE.DoubleSide }));
    m.rotation.y = Math.PI;
    group.add(m);
    return { group, frame: new THREE.Matrix4(), middle: new THREE.Vector3(), radius: 2.1, flat: true };
  }
  const map = await loadTexture(`${from}/${o.texture}`), color = new THREE.Color(...o.tint), l = o.look;
  let material = new THREE.MeshLambertMaterial({ map, color, side: THREE.DoubleSide });
  if (l) {
    const maps = await pictures({ normalMap: l.normal, metalnessMap: l.metal, roughnessMap: l.rough }, plain);
    material = new THREE.MeshStandardMaterial({ map, color, side: THREE.DoubleSide, ...maps, metalness: l.metal ? 1 : 0, roughness: l.rough ? 1 : 0.6, envMap: reflections, envMapIntensity: l.metal ? 1.2 : 0.4, alphaTest: l.cut ? 0.4 : 0 });
    if (l.glow) {
      const emissiveMap = await loadTexture(`${folder}/${l.glow}`);
      Object.assign(material, { emissiveMap, emissive: new THREE.Color().setRGB(...l.glowTint, THREE.SRGBColorSpace), emissiveIntensity: Math.min(8, l.glowStrength * 0.7) });
    }
  }
  const shape = geometry(o.mesh), mesh = new THREE.Mesh(shape, material);
  mesh.scale.set(...o.scale);
  mesh.position.set(...o.offset);
  const frame = new THREE.Matrix4().makeTranslation(...o.body).multiply(frameOf(o.attach).invert());
  handle.matrix.copy(frame);
  handle.add(mesh);
  group.add(handle);
  if (o.look?.glow) glowing3d.push({ material, only: new THREE.MeshBasicMaterial({ map: material.emissiveMap, color: material.emissive, side: THREE.DoubleSide }) });
  group.updateMatrixWorld(true);
  const box = new THREE.Box3().setFromObject(mesh, true), size = box.getSize(new THREE.Vector3());
  return { group, frame, low: box.min.y, top: box.max.y, middle: box.getCenter(new THREE.Vector3()), radius: Math.max(Math.hypot(size.x, size.z) / 2, size.y / 2) };
}

// The item is always shown alone, on `show`. Near the end one classic character tries it on, on `body`.
const show = new THREE.Group(), shown = new THREE.Group(), main = await build(object), itemFrame = main.frame, unit = main.radius;
show.matrixAutoUpdate = false;
shown.add(main.group);
show.add(shown);
scene.add(show);

// Classic characters. The skin is Roblox's own color; clothes are the official templates.
const CHARACTERS = {
  noob: { head: [245, 205, 48], arms: [245, 205, 48], torso: [13, 105, 172], legs: [75, 151, 75], face: "recursos/face.png" },
  bacon: { skin: [163, 162, 165], clothes: "bacon", hair: "bacon-pelo", face: "recursos/personajes/bacon-face.png" },
  // The first Roblox players got plain colors at random.
  red: { head: [204, 142, 105], arms: [204, 142, 105], torso: [196, 40, 28], legs: [13, 105, 172], face: "recursos/face.png" },
  gray: { head: [163, 162, 165], arms: [163, 162, 165], torso: [75, 151, 75], legs: [105, 64, 40], face: "recursos/face.png" },
  guest: { skin: [242, 243, 243], clothes: "guest", hair: "guest-pelo", face: "recursos/face.png" },
};
// Left corner of each side in a clothes template; every part is 128 tall and 64 deep.
const TEMPLATE = {
  torso: { right: [165, 74], left: [361, 74], top: [231, 8], bottom: [231, 204], back: [427, 74], front: [231, 74] },
  rightLimb: { right: [151, 355], left: [19, 355], top: [217, 289], bottom: [217, 485], back: [85, 355], front: [217, 355] },
  leftLimb: { right: [506, 355], left: [374, 355], top: [308, 289], bottom: [308, 485], back: [440, 355], front: [308, 355] },
};
// The body group keeps Roblox axes (it faces -Z); limbs hang from their joints so they can drift.
const body = new THREE.Group(), limbs = {};
body.matrixAutoUpdate = false;
scene.add(body);
// Hair would swallow a small hat or its glow, so then the character goes without.
const hidesInHair = object.worn === "HatAttachment" && (ownLight || main.top < 3);
async function dress(who) {
  const css = (rgb) => `rgb(${rgb.join(",")})`, look = CHARACTERS[who];
  const [shirt, pants] = look.clothes ? await Promise.all(["shirt", "pants"].map((x) => image(`recursos/personajes/${look.clothes}-${x}.png`))) : [];
  const block = (kind, layers, color, x, y, w) => {
    // Box sides in three.js order: +x, -x, +y, -y, +z, -z. The character's right hand is on +x and it looks at -z.
    const sides = ["right", "left", "top", "bottom", "back", "front"].map((side) => {
      const wide = side === "right" || side === "left" ? 64 : w * 64, tall = side === "top" || side === "bottom" ? 64 : 128;
      const o = Object.assign(document.createElement("canvas"), { width: wide * 2, height: tall * 2 }), p = o.getContext("2d");
      p.fillStyle = css(color);
      p.fillRect(0, 0, o.width, o.height);
      if (tall === 64) { p.translate(o.width, o.height); p.rotate(Math.PI); }
      for (const l of layers.filter(Boolean)) p.drawImage(l, ...TEMPLATE[kind][side], wide, tall, 0, 0, o.width, o.height);
      const map = new THREE.CanvasTexture(o);
      map.colorSpace = THREE.SRGBColorSpace;
      map.anisotropy = 4;
      return new THREE.MeshLambertMaterial({ map });
    });
    const joint = new THREE.Group(), m = new THREE.Mesh(new THREE.BoxGeometry(w - 0.02, 1.98, 0.98), sides);
    joint.position.set(x, y + 0.5, 0);
    m.position.y = -0.5;
    joint.add(m);
    body.add(joint);
    return joint;
  };
  block("torso", [pants, shirt], look.torso ?? look.skin, 0, 0, 2);
  const arms = look.arms ?? look.skin, legs = look.legs ?? look.skin;
  limbs.right = block("rightLimb", [shirt], arms, 1.5, 0, 1);
  limbs.left = block("leftLimb", [shirt], arms, -1.5, 0, 1);
  limbs.legRight = block("rightLimb", [pants], legs, 0.5, -2, 1);
  limbs.legLeft = block("leftLimb", [pants], legs, -0.5, -2, 1);
  const headShape = await headGeometry(), head = new THREE.Group(), color = new THREE.Color().setRGB(...(look.head ?? look.skin).map((v) => v / 255), THREE.SRGBColorSpace);
  head.position.y = 1.5;
  head.add(new THREE.Mesh(headShape, new THREE.MeshLambertMaterial({ color })));
  head.add(new THREE.Mesh(headShape, new THREE.MeshLambertMaterial({ map: await loadTexture(look.face), transparent: true, polygonOffset: true, polygonOffsetFactor: -1 })));
  body.add(head);
  if (look.hair && !hidesInHair) body.add((await build(await json(`recursos/personajes/${look.hair}/objeto.json`), `recursos/personajes/${look.hair}`)).group);
}
// A picture can't be worn. Something that covers the whole head, or is hair itself, goes on the bald noob.
const coversHead = !main.flat && /^(Hat|Hair|Face)/.test(object.worn) && (object.worn === "HairAttachment" || main.low < 1.35);
const wornBehind = /Back/.test(object.worn ?? "");
const character = main.flat ? null : coversHead || (wornBehind && script.character === "guest") ? "noob" : (script.character ?? "noob");
if (character) {
  await dress(character);
  body.add(main.group.clone());
}
// The second object of the story takes the stage in its own lines.
const extra = extraObject && (await build(extraObject)), stage = new THREE.Group();
stage.matrixAutoUpdate = false;
if (extra) { stage.add(extra.group); scene.add(stage); }
const extraSize = extra ? unit / extra.radius : 1;


// ---------- Roblox particles, computed for any moment ----------
function classicEffect(e) {
  const flat = (value) => [{ time: 0, value, spread: 0 }, { time: 1, value, spread: 0 }];
  const common = { Acceleration: [0, 0, 0], Drag: 0, SpreadAngle: [20, 20], EmissionDirection: 1, LockedToPart: false, Rotation: [0, 360], RotSpeed: [-60, 60], TimeScale: 1, ZOffset: 0, LightEmission: 1, Brightness: 1 };
  if (e.type === "Fire") {
    const size = e.size_xml ?? e.Size ?? 5, heat = e.heat_xml ?? e.Heat ?? 9;
    return { ...common, frame: e.frame, area: [size * 0.16, 0, size * 0.16], picture: "/recursos/fire_main.png", Rate: 45, Lifetime: [0.7, 1.4], Speed: [heat * 0.07, heat * 0.13], SpreadAngle: [8, 8], Brightness: 2.6,
      Size: [{ time: 0, value: size * 0.32, spread: 0 }, { time: 1, value: size * 0.1, spread: 0 }], Color: [{ time: 0, value: e.Color }, { time: 1, value: e.SecondaryColor }], Transparency: [{ time: 0, value: 1, spread: 0 }, { time: 0.15, value: 0.1, spread: 0 }, { time: 1, value: 1, spread: 0 }] };
  }
  if (e.type === "Sparkles")
    return { ...common, frame: e.frame, area: [1.5, 1.5, 1.5], picture: "/recursos/sparkles_main.png", Rate: 22, Lifetime: [0.8, 1.6], Speed: [1.5, 3], SpreadAngle: [180, 180], Acceleration: [0, -2, 0],
      Size: flat(0.45), Color: flat(e.SparkleColor ?? e.Color), Transparency: [{ time: 0, value: 0.2, spread: 0 }, { time: 1, value: 1, spread: 0 }] };
  return { ...common, ...e };
}
const random = (k, j) => { const s = Math.sin(k * 127.1 + j * 311.7 + 74.7) * 43758.5453; return s - Math.floor(s); };
const DIRECTIONS = [[1, 0, 0], [0, 1, 0], [0, 0, 1], [-1, 0, 0], [0, -1, 0], [0, 0, -1]];
const ROOM = 400;
for (const e of effects) {
  const g = new THREE.BufferGeometry();
  for (const [name, n] of [["position", 3], ["uv", 2], ["color", 4]]) g.setAttribute(name, new THREE.BufferAttribute(new Float32Array(ROOM * 6 * n), n));
  const url = e.picture?.startsWith("/") ? e.picture : e.picture ? `${folder}/${e.picture}` : "/recursos/sparkles_main.png";
  const add = e.LightEmission >= 0.5;
  e.points = new THREE.Mesh(g, new THREE.MeshBasicMaterial({
    map: await loadTexture(url), vertexColors: true, transparent: true, depthWrite: false, side: THREE.DoubleSide,
    // Light only adds color: it leaves the layer's own opacity alone.
    ...(add && { blending: THREE.CustomBlending, blendSrc: THREE.SrcAlphaFactor, blendDst: THREE.OneFactor, blendSrcAlpha: THREE.ZeroFactor, blendDstAlpha: THREE.OneFactor }),
  }));
  e.points.frustumCulled = false;
  scene.add(e.points);
}
function particles(e, t, startAt) {
  const { position, uv, color } = e.points.geometry.attributes;
  const clock = (t + 6) * e.TimeScale, longest = Math.max(...e.Lifetime);
  const right = new THREE.Vector3().setFromMatrixColumn(camera.matrixWorld, 0), up = new THREE.Vector3().setFromMatrixColumn(camera.matrixWorld, 1), toward = new THREE.Vector3().setFromMatrixColumn(camera.matrixWorld, 2);
  const local = frameOf(e.frame), axis = new THREE.Vector3(...DIRECTIONS[e.EmissionDirection]), inward = e.ShapeInOut === 1 ? -1 : 1;
  let used = 0;
  for (let k = Math.ceil((clock - longest) * e.Rate); k <= clock * e.Rate && used < ROOM; k++) {
    const age = clock - k / e.Rate, life = mix(...e.Lifetime, random(k, 1)), n = age / life, born = t - age / e.TimeScale;
    if (n >= 1 || born < startAt - 6) continue;
    const half = e.area.map((v) => v / 2), at = new THREE.Vector3();
    if (e.Shape === 3 || e.Shape === 2) {
      const turn = random(k, 2) * Math.PI * 2, r = e.ShapeStyle === 1 ? 1 : Math.sqrt(random(k, 3));
      at.set(half[0] * r * Math.cos(turn), e.Shape === 2 ? half[1] * (random(k, 4) * 2 - 1) : 0, half[2] * r * Math.sin(turn));
    } else if (e.Shape === 1) {
      at.set(random(k, 2) - 0.5, random(k, 3) - 0.5, random(k, 4) - 0.5).normalize().multiply(new THREE.Vector3(...half)).multiplyScalar(e.ShapeStyle === 1 ? 1 : Math.cbrt(random(k, 5)));
    } else at.set(...half.map((v, i) => (e.ShapeStyle === 1 && axis.getComponent(i) ? v * axis.getComponent(i) : v * (random(k, 2 + i) * 2 - 1))));
    const go = axis.clone().multiplyScalar(inward), side = Math.abs(axis.y) ? new THREE.Vector3(1, 0, 0) : new THREE.Vector3(0, 1, 0);
    const spread = (j, limit) => ((random(k, j) * 2 - 1) * Math.abs(limit) * Math.PI) / 180;
    go.applyAxisAngle(side, spread(6, e.SpreadAngle[0])).applyAxisAngle(side.clone().cross(axis), spread(7, e.SpreadAngle[1]));
    const m = (wearing(t) ? standing : pose)(e.LockedToPart ? t : born).multiply(itemFrame).multiply(local);
    at.applyMatrix4(m);
    go.transformDirection(m);
    const lambda = e.Drag * Math.LN2, reach = lambda ? (1 - Math.exp(-lambda * age)) / lambda : age;
    at.addScaledVector(go, mix(...e.Speed, random(k, 8)) * reach);
    at.addScaledVector(new THREE.Vector3(...e.Acceleration), lambda ? (age - reach) / lambda : (age * age) / 2);
    const swing = random(k, 9) * 2 - 1, size = (colorAt(e.Size, n) + swing * colorAt(e.Size, n, "spread")) * (e.type === "ParticleEmitter" ? 1.8 : 1); // 1.8: measured on the official catalog picture
    const alpha = 1 - clamp(colorAt(e.Transparency, n) + swing * colorAt(e.Transparency, n, "spread"));
    const spin = ((mix(...e.Rotation, random(k, 10)) + mix(...e.RotSpeed, random(k, 11)) * age) * Math.PI) / 180;
    at.addScaledVector(toward, e.ZOffset);
    const grid = 2 ** (e.FlipbookLayout ?? 0), cells = grid * grid, step = Math.floor(age * mix(...(e.FlipbookFramerate ?? [0, 0]), random(k, 12)));
    const cell = [step % cells, Math.min(cells - 1, Math.floor(n * cells)), (() => { const q = step % Math.max(1, 2 * cells - 2); return q < cells ? q : 2 * cells - 2 - q; })(), Math.floor(random(k * 31 + step, 13) * cells)][e.FlipbookMode ?? 0];
    const [r, g, b] = new THREE.Color().setRGB(...colorAt(e.Color, n), THREE.SRGBColorSpace).multiplyScalar(e.Brightness);
    [[-1, -1], [1, -1], [1, 1], [-1, -1], [1, 1], [-1, 1]].forEach(([x, y], i) => {
      const cx = ((x * Math.cos(spin) - y * Math.sin(spin)) * size) / 2, cy = ((x * Math.sin(spin) + y * Math.cos(spin)) * size) / 2, v = used * 6 + i;
      position.setXYZ(v, at.x + right.x * cx + up.x * cy, at.y + right.y * cx + up.y * cy, at.z + right.z * cx + up.z * cy);
      uv.setXY(v, ((cell % grid) + (x + 1) / 2) / grid, 1 - (Math.floor(cell / grid) + (1 - y) / 2) / grid);
      color.setXYZW(v, r, g, b, alpha);
    });
    used++;
  }
  e.points.geometry.setDrawRange(0, used * 6);
  for (const a of [position, uv, color]) a.needsUpdate = true;
}

// ---------- Movement ----------
const lineAt = (t) => Math.max(0, lines.findLastIndex((l) => l.start <= t));
const [landing] = when("land"), spins = when("spin");
function pose(t) {
  // The item turns like on a display and leans toward the viewer.
  const angle = main.flat ? 0.5 * Math.sin(t * 0.9) : 0.45 * t - 0.5 + lines.reduce((a, l) => a + 0.6 * ease((t - l.start) / 0.7), 0); // a quick turn with every new line
  const lean = new THREE.Euler(0.42 + 0.12 * Math.sin(t * 0.8), Math.PI + angle, 0.12 * Math.sin(t * 0.7), "XYZ");
  const spot = new THREE.Vector3(0.05 * Math.sin(t * 0.7), 0.08 * Math.sin(t * 1.05), 0).multiplyScalar(unit);
  return new THREE.Matrix4().compose(spot, new THREE.Quaternion().setFromEuler(lean), new THREE.Vector3(1, 1, 1)).multiply(new THREE.Matrix4().makeTranslation(...main.middle.clone().negate()));
}
const wearLine = lines.find((l) => l.shot === "ask"), wearing = (t) => Boolean(character) && t >= wearLine.start && t < wearLine.end;
// The character floats, rises into place and turns around once to show the item. The guest never shows its back,
// which asks people to sign up.
function standing(t) {
  const u = t - wearLine.start, [s = Infinity] = spins, turn = t < s || character === "guest" ? 0 : -(1 - ease((t - s) / 1.1)) * Math.PI * 2;
  const spot = new THREE.Vector3(0.14 * Math.sin(t * 0.7), 0.2 * Math.sin(t * 1.05) - 7 * (1 - pop(u / 0.4)), 0);
  const lean = new THREE.Euler(0.12 + 0.1 * Math.sin(t * 0.8 + 1), (wornBehind ? 0.5 : Math.PI) + 0.45 * Math.sin(t * 0.95 - 0.7) + turn, 0.12 * Math.sin(t * 0.75), "YXZ");
  return new THREE.Matrix4().compose(spot, new THREE.Quaternion().setFromEuler(lean), new THREE.Vector3(1, 1, 1));
}
// Camera per shot. Distances count in item sizes and the item sits a little above the middle.
const SHOTS = {
  hook: { d: 6, y: -0.35 }, item: { d: 5.3, y: -0.28 }, quote: { d: 4.8, y: -0.25 }, origin: { d: 5.8, y: -0.3 }, reveal: { d: 5.6, y: -0.28 },
  price: { d: 6, y: -0.12 }, change: { d: 5.6, y: -0.1 }, effect: { d: 4.3, y: -0.2 }, ask: { d: 5.4, y: -0.28 }, game: { d: main.flat ? 9.5 : 8, y: 0.65 },
};
const NO_SHOT = { d: 5, y: -0.3 };
// The character's own camera, in studs: close when there are effects to see, and far enough for tall items.
const high = main.flat ? 0 : Math.max(0, main.middle.y + main.radius - 2.8);
const WEAR = ownLight ? { d: 7.6 + 2.4 * high, y: 1.7 + 0.4 * high } : { d: 10.5 + 2 * high, y: 1.1 + 0.4 * high };

// ---------- Drawing over the scene ----------
const page = Object.assign(document.createElement("canvas"), { width: W, height: H });
const c = page.getContext("2d");
function scaled(x, y, s, f) {
  if (s <= 0.01) return;
  c.save();
  c.translate(x, y);
  c.scale(s, s);
  f();
  c.restore();
}
function outlined(text, x, y, fill, stroke) {
  c.lineJoin = "round";
  c.lineWidth = stroke;
  c.strokeStyle = "#000";
  c.strokeText(text, x, y);
  c.fillStyle = fill;
  c.fillText(text, x, y);
}
// The old Robux sign used in the game, cut out with a white edge so it reads on any sky.
const sign = (() => {
  const w = 369, h = 236, edge = 14;
  const o = Object.assign(document.createElement("canvas"), { width: w + 2 * edge, height: h + 2 * edge }), x = o.getContext("2d");
  const put = (dx, dy) => x.drawImage(robux, 26, 0, w, h, edge + dx, edge + dy, w, h);
  for (let a = 0; a < 24; a++) put(edge * 0.85 * Math.cos((a * Math.PI) / 12), edge * 0.85 * Math.sin((a * Math.PI) / 12));
  x.globalCompositeOperation = "source-in";
  x.fillStyle = "#fff";
  x.fillRect(0, 0, o.width, o.height);
  x.globalCompositeOperation = "source-over";
  put(0, 0);
  return o;
})();
const drawSign = (x, y, h) => { const w = (h * sign.width) / sign.height; c.drawImage(sign, x - w / 2, y - h / 2, w, h); };

function backdrop(t) {
  const shine = [...when("shine"), ...when("open")].reduce((m, s) => Math.max(m, t >= s ? Math.exp(-(t - s) * 1.2) : 0), 0);
  const second = Boolean(extra) && lines[lineAt(t)].shot === "origin";
  if (ownLight) { c.fillStyle = "rgba(0,0,0,0.3)"; c.fillRect(0, 0, W, H); }
  const [r, g, b] = (second ? [0.8, 0.85, 1] : glowColor ?? [1, 1, 1]).map((v) => Math.round(255 * mix(v, 1, 0.15)));
  const size = 760 + 40 * Math.sin(t * 1.3) + 260 * shine, glow = c.createRadialGradient(W / 2, 830, 0, W / 2, 830, size);
  glow.addColorStop(0, `rgba(${r},${g},${b},${(second ? 0.5 : ownLight ? 0.22 : glowColor ? 0.5 : dark ? 0.28 : 0.45) + 0.3 * shine})`);
  glow.addColorStop(1, `rgba(${r},${g},${b},0)`);
  c.globalCompositeOperation = "lighter";
  c.fillStyle = glow;
  c.fillRect(0, 0, W, H);
  c.globalCompositeOperation = "source-over";
}
// The key fact (a year, how many exist) lands huge behind the item. A long number goes in front and higher, or the item would hide digits.
function stamp(t, front) {
  for (const e of events.filter((x) => x.type === "stamp" && t >= x.time && t < x.until && front === x.text.length > 4)) {
    const u = t - e.time, s = mix(1.7, 1, ease(u / 0.18)) * (1 + 0.03 * u);
    c.globalAlpha = Math.min(1, u / 0.08) * clamp((e.until - t) / 0.2);
    scaled(W / 2, front ? 330 : 470, s, () => {
      c.textAlign = "center";
      c.textBaseline = "middle";
      c.font = "800 100px Inter";
      c.font = `800 ${Math.min(430, 96000 / c.measureText(e.text).width)}px Inter`;
      outlined(e.text, 0, 0, "#fff", 26);
    });
    c.globalAlpha = 1;
  }
}
function priceTag(t) {
  // Signs burst out of the tag every time Robux are named.
  for (const start of when("coin")) {
    const u = t - start;
    if (u < 0 || u > 1.5) continue;
    for (let i = 0; i < 18; i++) {
      const go = (i % 2 ? 1 : -1) * (250 + 750 * random(i, start)), up = -350 - 750 * random(i, start + 1);
      c.save();
      c.globalAlpha = clamp((1.5 - u) / 0.4);
      c.translate(W / 2 + (i % 2 ? 1 : -1) * 150 + go * u * 0.7, 380 + up * u + 1500 * u * u);
      c.rotate((random(i, start + 2) - 0.5) * 5 * u);
      drawSign(0, 0, mix(56, 104, random(i, start + 3)) * pop(u / 0.15));
      c.restore();
    }
  }
  const shown = events.filter((e) => e.type === "price" && t >= e.time && t < e.until);
  shown.forEach((e) => {
    const newer = events.find((x) => x.type === "price" && x.time > e.time && t >= x.time);
    const u = t - e.time, moved = newer ? ease((t - newer.time) / 0.25) : 0;
    c.save();
    c.translate(W / 2, mix(340, 190, moved) + 8 * Math.sin(t * 2.2) * (1 - moved));
    c.rotate(0.025 * Math.sin(t * 1.5) * (1 - moved));
    scaled(0, 0, pop(u / 0.22) * mix(1, 0.5, moved), () => {
      c.font = "800 168px Inter";
      const text = e.text, w = c.measureText(text).width, icon = 235, all = w + icon + 34, k = Math.min(1, 900 / all);
      c.scale(k, k);
      drawSign(-all / 2 + icon / 2, 0, 160);
      c.textAlign = "left";
      c.textBaseline = "middle";
      outlined(text, -all / 2 + icon + 34, 6, "#fff", 30);
      if (moved) {
        c.fillStyle = "#ff2f3a";
        c.strokeStyle = "#000";
        c.lineWidth = 10;
        c.strokeRect(-all / 2 + icon + 14, -8, (w + 40) * moved, 20);
        c.fillRect(-all / 2 + icon + 14, -8, (w + 40) * moved, 20);
      }
    });
    c.restore();
  });
}
function label(t) {
  const e = events.find((x) => x.type === "name" && t >= x.time && t < x.until);
  if (!e || events.some((x) => x.type === "stamp" && x.time > e.time && t >= x.time)) return;
  scaled(W / 2, 330, pop((t - e.time) / 0.22), () => {
    c.textAlign = "center";
    c.textBaseline = "middle";
    c.font = "800 92px Inter";
    c.font = `800 ${Math.min(92, (92 * 900) / c.measureText(e.text).width)}px Inter`;
    outlined(e.text, 0, 0, "#fff", 18);
  });
}
function search(t) {
  const [start] = when("search"), u = t - start;
  if (!(u >= 0)) return;
  c.save();
  c.translate(0, -260 * (1 - ease(u / 0.3)));
  c.fillStyle = "#fff";
  c.fillRect(110, 200, 860, 116);
  c.fillStyle = "#191b1d";
  c.font = "600 60px Inter";
  c.textAlign = "left";
  c.textBaseline = "middle";
  const typed = "Sale Place".slice(0, when("type").filter((x) => x <= t).length);
  c.fillText(typed, 150, 260);
  if (u % 1 < 0.5) c.fillRect(156 + c.measureText(typed).width, 228, 4, 60);
  c.restore();
  const [found] = when("found");
  if (t >= found) scaled(W / 2, 575, pop((t - found) / 0.25), () => {
    c.fillStyle = "#fff";
    c.fillRect(-360, -210, 720, 420);
    c.drawImage(gamePicture, -346, -196, 692, 392);
  });
}

// Captions: up to three words at a time, never across a sentence.
const chunks = [];
for (const line of lines) {
  let now = [];
  for (const w of line.words) {
    if (/^\d+[.,]\d/.test(w.text) && now.length) { chunks.push(now); now = []; }
    now.push(w);
    if (now.length === 3 || now.reduce((n, x) => n + x.text.length + 1, 0) > 13 || /[.,?!]$/.test(w.text)) { chunks.push(now); now = []; }
  }
  if (now.length) chunks.push(now);
}
// TikTok covers the right edge with its buttons and everything under about y = 1480 with the description.
const both = script.subtitles === "both", CAPTION = { y: both ? 1240 : 1400, wide: 800 };
// The other language: the whole sentence, smaller and in another color.
function translation(t) {
  const { translation: text, start } = lines[lineAt(t)];
  if (!both || !text) return;
  c.font = "600 54px Inter";
  const rows = [""];
  for (const word of text.split(" ")) {
    if (rows.at(-1) && c.measureText(`${rows.at(-1)} ${word}`).width > CAPTION.wide) rows.push("");
    rows[rows.length - 1] = `${rows.at(-1)} ${word}`.trim();
  }
  c.globalAlpha = clamp((t - start) / 0.15);
  c.textAlign = "center";
  c.textBaseline = "middle";
  rows.forEach((row, i) => outlined(row, W / 2, CAPTION.y + 95 + i * 62, "#8fe3ff", 12));
  c.globalAlpha = 1;
}
function captions(t) {
  const i = Math.max(0, chunks.findLastIndex((k) => k[0].start - 0.04 <= t));
  if (t > chunks[i].at(-1).end + 0.45) return;
  const words = chunks[i].map((w) => ({ ...w, money: /^robux/i.test(w.text), text: w.text.replace(/[.,]+$/, "").toUpperCase() }));
  const size = 104, icon = 150;
  c.font = `800 ${size}px Inter`;
  const gap = size * 0.28, widths = words.map((w) => c.measureText(w.text).width + (w.money ? icon + 22 : 0));
  const total = widths.reduce((a, b) => a + b, 0) + gap * (words.length - 1), fit = Math.min(1, CAPTION.wide / total);
  scaled(W / 2, CAPTION.y, (0.8 + 0.2 * pop((t - chunks[i][0].start + 0.08) / 0.16)) * fit, () => {
    c.textAlign = "left";
    c.textBaseline = "middle";
    let x = -total / 2;
    words.forEach((w, k) => {
      const next = words[k + 1], active = (k === 0 || t >= w.start - 0.04) && (!next || t < next.start - 0.04);
      outlined(w.text, x, 0, active ? "#ffe100" : "#fff", size * 0.2);
      if (w.money) scaled(x + widths[k] - icon / 2, -4, active ? 1 + 0.18 * Math.exp(-(t - w.start) * 5) : 1, () => drawSign(0, 0, 100));
      x += widths[k] + gap;
    });
  });
}

// Glow spills around the lit parts: the glow and particles alone, blurred at quarter size and added on top.
const small = Object.assign(document.createElement("canvas"), { width: W / 4, height: H / 4 }), sc = small.getContext("2d");
const black = new THREE.MeshBasicMaterial({ color: 0x000000, side: THREE.DoubleSide });
function bloom() {
  if (!glowing && !glowing3d.length) return;
  const kept = [];
  scene.traverse((o) => {
    if (!o.isMesh || effects.some((e) => e.points === o)) return;
    kept.push([o, o.material]);
    o.material = glowing3d.find((g) => g.material === o.material)?.only ?? black;
  });
  renderer.render(scene, camera);
  for (const [o, m] of kept) o.material = m;
  c.globalCompositeOperation = "lighter";
  for (const [radius, strength] of [[3, 0.75], [12, 0.75]]) {
    sc.globalCompositeOperation = "source-over";
    sc.filter = "none";
    sc.fillStyle = "#000";
    sc.fillRect(0, 0, small.width, small.height);
    sc.filter = `blur(${radius}px)`;
    sc.drawImage(renderer.domElement, 0, 0, small.width, small.height);
    c.globalAlpha = strength;
    c.drawImage(small, 0, 0, W, H);
  }
  c.globalAlpha = 1;
  c.globalCompositeOperation = "source-over";
}

function draw(t) {
  const at = lineAt(t), line = lines[at], u = t - line.start;
  const worn = wearing(t), shot = SHOTS[line.shot], before = at ? SHOTS[lines[at - 1].shot] : NO_SHOT, k = ease(u / 0.45);
  const punch = when("coin").reduce((m, s) => m + (t >= s ? 0.035 * Math.exp(-(t - s) * 7) : 0), 0);
  const y = worn ? WEAR.y : unit * mix(before.y, shot.y, k), d = worn ? WEAR.d : unit * mix(before.d, shot.d, k);
  // The camera follows the subject, softly, so close shots keep it in frame; what sits on a shoulder pulls it to that side.
  const x = 0.8 * (worn ? new THREE.Vector3(0.6 * main.middle.x, 2, 0).applyMatrix4(standing(t)) : main.middle.clone().applyMatrix4(pose(t))).x;
  camera.position.set(x, y, d * (1 - 0.012 * u - punch));
  camera.lookAt(x, y, 0);
  camera.updateMatrixWorld();
  skyCamera.rotation.set(0.24 + 0.03 * Math.sin(t * 0.5), startYaw - t * 0.05, 0.02 * Math.sin(t * 0.4), "YXZ");

  // Big from the first frame: a short drop into place.
  shown.position.y = 0.45 * unit * (1 - clamp(t / landing) ** 2);
  show.matrix.copy(pose(t));
  // While the second object or the character is on, the item waits; then it comes back with a pop.
  const showExtra = Boolean(extra) && line.shot === "origin", back = lines.findLast((l) => (l.shot === "origin" || (character && l.shot === "ask")) && l.end <= t + 0.001)?.end;
  show.visible = !showExtra && !worn;
  body.visible = worn;
  if (show.visible && back !== undefined && t - back < 0.3) show.matrix.multiply(new THREE.Matrix4().makeTranslation(...main.middle)).multiply(new THREE.Matrix4().makeScale(...Array(3).fill(Math.max(0.05, pop((t - back) / 0.3))))).multiply(new THREE.Matrix4().makeTranslation(...main.middle.clone().negate()));
  if (worn) {
    body.matrix.copy(standing(t));
    limbs.right.rotation.set(0.25 * Math.sin(t * 0.9 + 0.5), 0, 0.45 + 0.25 * Math.sin(t * 0.8));
    limbs.left.rotation.set(0.25 * Math.sin(t * 0.85 + 2.4), 0, -0.45 - 0.25 * Math.sin(t * 0.8 + 0.8));
    limbs.legRight.rotation.x = 0.2 + 0.38 * Math.sin(t * 0.9 + 1.2);
    limbs.legLeft.rotation.x = 0.1 + 0.38 * Math.sin(t * 0.9 + 3.6);
  }
  ambient.intensity = ownLight && !showExtra ? (worn ? 1.3 : 0.6) : dark ? 1.75 : 2;
  sun.intensity = ownLight && !showExtra ? (worn ? 1.5 : 0.9) : showExtra ? 2.8 : 1.9;
  stage.visible = showExtra;
  if (showExtra) {
    const shake = script.facts.gift ? 0.12 * Math.sin(t * 34) * clamp((t - line.end + 0.9) / 0.6) : 0, size = extraSize * Math.max(0.01, pop(u / 0.25));
    const lean = new THREE.Euler(0.38 + 0.08 * Math.sin(t), Math.PI + (extra.flat ? 0.4 * Math.sin(t) : u * 0.7 - 0.6), 0.1 * Math.sin(t * 0.9) + shake, "XYZ");
    stage.matrix.compose(new THREE.Vector3(), new THREE.Quaternion().setFromEuler(lean), new THREE.Vector3(size, size, size)).multiply(new THREE.Matrix4().makeTranslation(...extra.middle.clone().negate()));
  }
  for (const e of effects) { e.points.visible = t >= landing && !showExtra; if (e.points.visible) particles(e, t, landing); }

  renderer.render(skyScene, skyCamera);
  c.drawImage(renderer.domElement, 0, 0);
  // Behind Roblox's own words the sky goes dark.
  for (const e of events.filter((x) => x.type === "dark" && t >= x.time - 0.3 && t < x.until + 0.3)) {
    c.fillStyle = `rgba(0,0,0,${0.62 * Math.min(clamp((t - e.time + 0.3) / 0.4), clamp((e.until + 0.3 - t) / 0.4))})`;
    c.fillRect(0, 0, W, H);
  }
  backdrop(t);
  stamp(t, false);
  renderer.render(scene, camera);
  c.drawImage(renderer.domElement, 0, 0);
  if (!showExtra) bloom();
  stamp(t, true);
  label(t);
  priceTag(t);
  search(t);
  translation(t);
  captions(t);
}

window.info = { seconds, character, sky: sky.name, scores: sky.all?.map((s) => `${s.name} ${s.score}`).join(", ") };
window.frame = (t, quality = 0.93) => { draw(t); return page.toDataURL("image/jpeg", quality).slice(23); };
window.ready = true;
