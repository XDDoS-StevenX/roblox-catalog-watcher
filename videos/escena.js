import * as THREE from "three";

const W = 1080, H = 1920;
const query = new URLSearchParams(location.search), folder = query.get("folder");
const json = (u) => fetch(u).then((r) => r.json());
const image = async (u) => { const i = new Image(); i.src = u; await i.decode(); return i; };
const [script, object, skies] = await Promise.all([json(`${folder}/guion.json`), json(`${folder}/objeto.json`), json("cielos.json")]);
const extraObjects = await json(`${folder}/extras.json`);
// Roblox keeps the parts of some items private. Those are filmed in Studio, in 3D and with their live effects, one frame of
// video at a time and cut out (filmado.json says which clips and how many studs they show).
const film = await fetch(`${folder}/filmado.json`).then((r) => (r.ok ? r.json() : null));
// What is filmed in Studio has Roblox's own effects: nothing of it is drawn here.
if (film?.item) Object.assign(object, { flat: true, effects: [] });
for (const id in film?.extras) Object.assign(extraObjects[id], { flat: true, effects: [] });
const { lines, events, seconds, item } = script;
// Another item is never a flat picture: it takes the stage in 3D, in its own line. The item itself is just shown.
for (const l of lines) {
  const id = Number(l.picture?.match(/^asset:(\d+)$/)?.[1]);
  if (id) Object.assign(l, { picture: undefined }, id === item.id ? { shot: "item" } : { shot: "origin", extra: id });
  else if (l.picture && l.shot !== "hook") l.shot = "item";
}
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
  const list = await Promise.all(Object.entries(skies.cielos).filter(([, s]) => !s.dark).map(async ([name, s]) => {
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
// Measured on official catalog pictures, so colors come out as in Roblox.
const ambient = new THREE.AmbientLight(0xffffff, 1.2);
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
const startYaw = sides.sort((a, b) => b.detail - a.detail)[0].yaw + 0.5 + (script.variant?.yaw ?? 0);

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

const halos = new Map();
// The color picture of a SurfaceAppearance as Roblox reads it.
async function surface(url, { alpha, color, part }) {
  const img = await image(url), page = Object.assign(document.createElement("canvas"), { width: img.width, height: img.height }), x = page.getContext("2d");
  x.drawImage(img, 0, 0);
  const data = x.getImageData(0, 0, img.width, img.height), d = data.data;
  for (let i = 0; i < d.length; i += 4) {
    const a = d[i + 3] / 255;
    for (let k = 0; k < 3; k++) {
      const tinted = d[i + k] * color[k];
      d[i + k] = alpha === 0 ? mix(part[k] * 255, tinted, a) : alpha === 2 ? mix(d[i + k], tinted, a) : tinted;
    }
    if (alpha !== 1) d[i + 3] = 255;
  }
  x.putImageData(data, 0, 0);
  const picture = new THREE.CanvasTexture(page);
  Object.assign(picture, { colorSpace: THREE.SRGBColorSpace, anisotropy: 4 });
  picture.wrapS = picture.wrapT = THREE.RepeatWrapping;
  return picture;
}

// Mean light of a texture, 0 to 255.
const brightness = (picture) => { const data = pixels(picture, 32, 32); let sum = 0; for (let i = 0; i < data.length; i += 4) sum += data[i] + data[i + 1] + data[i + 2]; return sum / (data.length / 4) / 3; };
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
  // Old black items are only read by their shine, silver in the official pictures: without it they are a black stain.
  // Their light is painted on one side, so they also face the camera.
  const painted = !l && brightness(map.image) * Math.max(...o.tint) < 60;
  if (painted) material = new THREE.MeshPhongMaterial({ map, color, side: THREE.DoubleSide, specular: 0xb8bcc8, shininess: 9, envMap: reflections, combine: THREE.AddOperation, reflectivity: 0.22 });
  if (l) {
    const maps = await pictures({ normalMap: l.normal, metalnessMap: l.metal, roughnessMap: l.rough }, plain);
    const picture = await surface(`${from}/${o.texture}`, l);
    // Little shine on what is not metal, or black parts turn gray.
    material = new THREE.MeshPhysicalMaterial({ specularIntensity: 0.2, map: picture, side: THREE.DoubleSide, ...maps, metalness: l.metal ? 1 : 0, roughness: l.rough ? 1 : 0.9, envMap: reflections, envMapIntensity: l.metal ? 0.5 : 0.1, transparent: Boolean(l.clear), alphaTest: !l.clear && l.alpha === 1 ? 0.4 : 0 });
    if (l.glow) {
      Object.assign(material, { emissiveMap: await loadTexture(`${from}/${l.glow}`), emissive: new THREE.Color().setRGB(...l.glowTint, THREE.SRGBColorSpace), emissiveIntensity: l.glowStrength });
      // As in Roblox: the mask is a gray picture, and its light multiplies the item's own color instead of covering it.
      material.onBeforeCompile = (x) => { x.fragmentShader = x.fragmentShader.replace("#include <emissivemap_fragment>", "totalEmissiveRadiance *= texture2D(emissiveMap, vEmissiveMapUv).r * diffuseColor.rgb;"); };
      // Its halo, as in the catalog pictures. Glass and ice have none there.
      if (!l.clear) {
        const only = new THREE.MeshBasicMaterial({ map: picture, color: material.emissive, side: THREE.DoubleSide });
        only.onBeforeCompile = (x) => {
          x.uniforms.mask = { value: material.emissiveMap };
          x.fragmentShader = `uniform sampler2D mask;\n${x.fragmentShader.replace("#include <map_fragment>", `#include <map_fragment>\ndiffuseColor.rgb *= texture2D(mask, vMapUv).r * ${Math.min(3, l.glowStrength).toFixed(2)};`)}`;
        };
        halos.set(material, only);
      }
    }
  }
  const shape = geometry(o.mesh), mesh = new THREE.Mesh(shape, material);
  mesh.scale.set(...o.scale);
  mesh.position.set(...o.offset);
  const frame = new THREE.Matrix4().makeTranslation(...o.body).multiply(frameOf(o.attach).invert());
  handle.matrix.copy(frame);
  handle.add(mesh);
  group.add(handle);
  group.updateMatrixWorld(true);
  const box = new THREE.Box3().setFromObject(mesh, true), size = box.getSize(new THREE.Vector3());
  return { group, frame, painted, low: box.min.y, top: box.max.y, middle: box.getCenter(new THREE.Vector3()), radius: Math.max(Math.hypot(size.x, size.z) / 2, size.y / 2) };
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
  bacon: { skin: [242, 243, 243], clothes: "bacon", hair: "bacon-pelo", face: "recursos/personajes/bacon-face.png" },
};
// Left corner of each side in a clothes template; every part is 128 tall and 64 deep.
const TEMPLATE = {
  torso: { right: [165, 74], left: [361, 74], top: [231, 8], bottom: [231, 204], back: [427, 74], front: [231, 74] },
  rightLimb: { right: [151, 355], left: [19, 355], top: [217, 289], bottom: [217, 485], back: [85, 355], front: [217, 355] },
  leftLimb: { right: [506, 355], left: [374, 355], top: [308, 289], bottom: [308, 485], back: [440, 355], front: [308, 355] },
};
// The body group keeps Roblox axes (it faces -Z). Each piece hangs from its joint, as in Roblox, so Roblox's own animations fit.
const [{ joints: JOINTS, pieces: MESHES }, GESTURES] = await Promise.all(["cuerpos", "gestos"].map((x) => json(`recursos/personajes/${x}.json`)));
async function dress(who, extra = false) {
  const rig = who === "bacon" ? "R15" : "R6", body = new THREE.Group(), pieces = {}; // the bacon hair came with the R15 body; the noob and the guest are older
  body.matrixAutoUpdate = false;
  scene.add(body);
  const css = (rgb) => `rgb(${rgb.join(",")})`, look = CHARACTERS[who];
  const [shirt, pants] = look.clothes ? await Promise.all(["shirt", "pants"].map((x) => image(`recursos/personajes/${look.clothes}-${x}.png`))) : [];
  const piece = (name, ...things) => { const g = (pieces[name] = new THREE.Group()); g.matrixAutoUpdate = false; g.add(...things); body.add(g); };
  const cloth = (o) => { const map = new THREE.CanvasTexture(o); map.colorSpace = THREE.SRGBColorSpace; map.anisotropy = 4; return map; };
  const arms = look.arms ?? look.skin, legs = look.legs ?? look.skin;
  if (rig === "R6") {
    const block = (name, kind, layers, color, w, deep) => {
      // Box sides in three.js order: +x, -x, +y, -y, +z, -z. The character's right hand is on +x and it looks at -z.
      const sides = ["right", "left", "top", "bottom", "back", "front"].map((side) => {
        const wide = side === "right" || side === "left" ? 64 : w * 64, tall = side === "top" || side === "bottom" ? 64 : 128;
        const o = Object.assign(document.createElement("canvas"), { width: wide * 2, height: tall * 2 }), p = o.getContext("2d");
        p.fillStyle = css(color);
        p.fillRect(0, 0, o.width, o.height);
        if (tall === 64) { p.translate(o.width, o.height); p.rotate(Math.PI); }
        for (const l of layers.filter(Boolean)) p.drawImage(l, ...TEMPLATE[kind][side], wide, tall, 0, 0, o.width, o.height);
        return new THREE.MeshLambertMaterial({ map: cloth(o) });
      });
      piece(name, new THREE.Mesh(new THREE.BoxGeometry(w - (w > 1 ? 0.02 : deep === 0.98 ? 0.02 : 0.05), 1.98, deep), sides));
    };
    // No two sides may share a plane, or they flicker where they cross: the torso is the thickest, then the arms, then the legs.
    block("Torso", "torso", [pants, shirt], look.torso ?? look.skin, 2, 1);
    block("Right Arm", "rightLimb", [shirt], arms, 1, 0.965);
    block("Left Arm", "leftLimb", [shirt], arms, 1, 0.965);
    block("Right Leg", "rightLimb", [pants], legs, 1, 0.93);
    block("Left Leg", "leftLimb", [pants], legs, 1, 0.93);
  } else {
    // The R15 body wears the same templates, laid out the way its meshes read them.
    const sheet = (w, h, color, paint) => {
      const o = Object.assign(document.createElement("canvas"), { width: w * 4, height: h * 4 }), p = o.getContext("2d");
      p.scale(4, 4);
      p.fillStyle = css(color);
      p.fillRect(0, 0, w, h);
      paint((layer, from, [w1, h1], x, y, w2 = w1, h2 = h1) => { if (layer) p.drawImage(layer, ...from, w1, h1, x, y, w2, h2); });
      return new THREE.MeshLambertMaterial({ map: cloth(o) });
    };
    const torso = sheet(388, 272, look.torso ?? look.skin, (put) => {
      const T = TEMPLATE.torso;
      for (const l of [pants, shirt]) {
        put(l, T.top, [128, 64], 2, 10);
        for (const [side, x, w] of [["front", 2, 128], ["left", 130, 64], ["back", 194, 128], ["right", 322, 64]]) put(l, T[side], [w, 128], x, 74);
        put(l, T.bottom, [128, 64], 2, 202);
        for (const y of [36, 204]) put(l, T.back, [64, 40], 132, y, 68, 36); // inside the waist
      }
    });
    const limb = (kind, layer, color, leg) => sheet(264, 284, color, (put) => {
      const T = TEMPLATE[kind];
      if (leg) put(layer, T.front, [64, 60], 0, 0, 264, 284); // inside the joints
      else put(layer, T.front, [64, 40], 64, 20, 44, 46);
      put(layer, T.top, [64, 64], 2, 2);
      ["right", "front", "left", "back"].forEach((side, i) => put(layer, T[side], [64, leg ? 111 : 128], 2.5 + 64 * i, 66.5));
      if (!leg) return;
      ["left", "front", "right"].forEach((side, i) => put(layer, [T[side][0], T[side][1] + 111], [64, 17], 2.5 + 64 * i, 217.5));
      put(layer, [T.back[0], T.back[1] + 111], [64, 17], 2.5, 237);
      put(layer, T.bottom, [64, 64], 198, 218);
    });
    const skins = { Right: { Arm: limb("rightLimb", shirt, arms), Leg: limb("rightLimb", pants, legs, true) }, Left: { Arm: limb("leftLimb", shirt, arms), Leg: limb("leftLimb", pants, legs, true) } };
    for (const [name, m] of Object.entries(MESHES)) {
      const g = new THREE.BufferGeometry(), side = name.startsWith("Left") ? "Left" : "Right";
      for (const [key, n] of [["position", 3], ["normal", 3], ["uv", 2]]) g.setAttribute(key, new THREE.Float32BufferAttribute(m[key], n));
      g.setIndex(m.index);
      piece(name, new THREE.Mesh(g, /Torso/.test(name) ? torso : skins[side][/Leg|Foot/.test(name) ? "Leg" : "Arm"]));
    }
  }
  const headShape = await headGeometry(), color = new THREE.Color().setRGB(...(look.head ?? look.skin).map((v) => v / 255), THREE.SRGBColorSpace), things = [new THREE.Group()];
  // A hollow pumpkin glows from inside in its official picture: a head in there would show through its mouth.
  if (extra || !script.variant?.headless) things.push(new THREE.Mesh(headShape, new THREE.MeshLambertMaterial({ color })), new THREE.Mesh(headShape, new THREE.MeshLambertMaterial({ map: await loadTexture(look.face), transparent: true, polygonOffset: true, polygonOffsetFactor: -1 })));
  // Under a hood or a pumpkin there is no room for hair.
  const hair = look.hair && !coversHead && !script.variant?.headless;
  if (hair) things.push(onPiece(rig, "Head", (await build(await json(`recursos/personajes/${look.hair}/objeto.json`), `recursos/personajes/${look.hair}`)).group));
  piece("Head", ...things);
  // The bacon hair would swallow a crown or a small hat: it goes on top of the hair, as players place it.
  return { who, rig, body, pieces, lift: hair && object.worn === "HatAttachment" ? script.variant?.lift ?? (main.top < 3 ? 0.4 : 0) : 0 };
}
// Where a piece is, in the body, for a pose: { piece: turn and place } on top of how its joint is made.
const STILL = {}, jointOf = (rig, name) => {
  const [parent, a, b, turn] = JOINTS[rig][name], spin = new THREE.Matrix4();
  if (turn) spin.set(turn[0], turn[1], turn[2], 0, turn[3], turn[4], turn[5], 0, turn[6], turn[7], turn[8], 0, 0, 0, 0, 1);
  return { parent, before: spin.clone().setPosition(...a), after: spin.clone().setPosition(...b).invert() };
};
const joints = {};
function pieceAt(rig, name, act) {
  if (name === "HumanoidRootPart") return new THREE.Matrix4();
  joints[rig] ??= Object.fromEntries(Object.keys(JOINTS[rig]).map((x) => [x, jointOf(rig, x)]));
  const { parent, before, after } = joints[rig][name], m = pieceAt(rig, parent, act).multiply(before), a = act[name];
  if (a) m.multiply(new THREE.Matrix4().compose(a.at, a.turn, new THREE.Vector3(1, 1, 1)));
  return m.multiply(after);
}
// Items are built around the middle of the body: hung from a piece, they keep their place on it.
function onPiece(rig, name, thing) {
  const g = new THREE.Group();
  g.matrixAutoUpdate = false;
  g.matrix.copy(pieceAt(rig, name, STILL).invert());
  g.add(thing);
  return g;
}
// A picture can't be worn. Something that covers the whole head, or is hair itself, goes on the bald noob.
const coversHead = !main.flat && /^(Hat|Hair|Face)/.test(object.worn) && (object.worn === "HairAttachment" || main.low < 1.35);
const wornBehind = /Back/.test(object.worn ?? "");
const character = main.flat ? (film?.worn ? "filmed" : null) : script.character === "noob" ? "noob" : "bacon";
// Who is on in each line: the bacon wears the item; `cast` in the variant gives a line to another ({ "5": "noob" }).
const cast = new Map(), guests = [];
const actorOf = (l) => cast.get(script.variant?.cast?.[lines.findIndex((x) => x.start >= l.start && x.end <= l.end)] ?? character), carrierOf = (rig) => (/^(Hat|Hair|Face)/.test(object.worn ?? "Hat") ? "Head" : rig === "R15" ? "UpperTorso" : "Torso");
if (character && !main.flat) for (const who of new Set([character, ...Object.values(script.variant?.cast ?? {})])) {
  const actor = await dress(who), carrier = carrierOf(actor.rig), worn = main.group.clone();
  worn.position.y += actor.lift;
  actor.pieces[carrier].add(onPiece(actor.rig, carrier, worn));
  cast.set(who, actor);
}
// A second character comes along at the end only when the story needs it (`extra` in the variant).
if (character && script.variant?.extra) guests.push(await dress(script.variant.extra, true));
// The other objects of the story (a gift, relatives) take the stage in their own lines.
const extras = new Map();
for (const [id, o] of Object.entries(extraObjects)) {
  const built = await build(o), stage = new THREE.Group();
  stage.matrixAutoUpdate = false;
  stage.add(built.group);
  scene.add(stage);
  // What goes on the neck, the face or the back is thin seen from the side: it sways, and always showing
  // its whole width it needs some room at the edges.
  const sways = built.flat || built.painted || /Neck|Face|Front|Back/.test(o.worn ?? "");
  // A tall one would reach its own name.
  const tall = built.top - built.low > 1.8 * built.radius;
  const burns = Boolean(o.effects?.some((e) => e.type === "Fire")); // it moves and its flames go up: smaller too
  extras.set(Number(id), { ...built, stage, size: ((sways && !built.flat ? 0.86 : built.flat ? 0.8 : burns ? 0.76 : tall ? 0.82 : 1) * unit) / built.radius, sways, burns });
}
const extraOf = (line) => (line.shot === "origin" ? extras.get(line.extra) : undefined);
// The item is off the stage while a relative, the character or the price ranking is on.
const WORN = ["wear", "ask", "game"]; // the character has the item on
const away = (line) => Boolean(extraOf(line)) || Boolean(line.picture) || line.shot === "rank" || (Boolean(character) && WORN.includes(line.shot));

// ---------- Roblox particles, computed for any moment ----------
function classicEffect(e) {
  const flat = (value) => [{ time: 0, value, spread: 0 }, { time: 1, value, spread: 0 }];
  const common = { Acceleration: [0, 0, 0], Drag: 0, SpreadAngle: [20, 20], EmissionDirection: 1, LockedToPart: false, Rotation: [0, 360], RotSpeed: [-60, 60], TimeScale: 1, ZOffset: 0, LightEmission: 1, Brightness: 1 };
  if (e.type === "Fire") {
    const size = e.size_xml ?? e.Size ?? 5, heat = e.heat_xml ?? e.Heat ?? 9;
    // Measured on the official picture of Frozen Horns of the Frigid Planes (size 3, heat 8). It covers what is behind
    // it: added light would vanish on a bright sky.
    return { ...common, extraEdge: e.extraEdge, frame: e.frame, area: [size * 0.12, 0, size * 0.12], picture: "/recursos/fire_main.png", Rate: 60, Lifetime: [0.8, 1.5], Speed: [heat * 0.15, heat * 0.24], SpreadAngle: [6, 6], LightEmission: 0, Brightness: 1.8,
      Size: [{ time: 0, value: size * 0.5, spread: 0 }, { time: 1, value: size * 0.16, spread: 0 }], Color: [{ time: 0, value: e.Color }, { time: 0.7, value: e.Color }, { time: 1, value: e.SecondaryColor }], Transparency: [{ time: 0, value: 1, spread: 0 }, { time: 0.12, value: 0.25, spread: 0 }, { time: 0.7, value: 0.4, spread: 0 }, { time: 1, value: 1, spread: 0 }] };
  }
  if (e.type === "Sparkles")
    return { ...common, frame: e.frame, area: [1.5, 1.5, 1.5], picture: "/recursos/sparkles_main.png", Rate: 22, Lifetime: [0.8, 1.6], Speed: [1.5, 3], SpreadAngle: [180, 180], Acceleration: [0, -2, 0],
      Size: flat(0.45), Color: flat(e.SparkleColor ?? e.Color), Transparency: [{ time: 0, value: 0.2, spread: 0 }, { time: 1, value: 1, spread: 0 }] };
  return { ...common, ...e };
}
const random = (k, j) => { const s = Math.sin(k * 127.1 + j * 311.7 + 74.7) * 43758.5453; return s - Math.floor(s); };
const DIRECTIONS = [[1, 0, 0], [0, 1, 0], [0, 0, 1], [-1, 0, 0], [0, -1, 0], [0, 0, -1]];
const ROOM = 400;
// The classic flame is painted orange. Pale, it takes the color of each Fire as it is.
async function paleFlame(url) {
  const picture = await image(url), n = picture.width, sheet = Object.assign(document.createElement("canvas"), { width: n, height: picture.height }), paint = sheet.getContext("2d");
  paint.drawImage(picture, 0, 0);
  const all = paint.getImageData(0, 0, n, picture.height), d = all.data;
  let most = 1;
  for (let i = 0; i < d.length; i += 4) if (d[i + 3] > 60) most = Math.max(most, d[i], d[i + 1], d[i + 2]);
  for (let i = 0; i < d.length; i += 4) d.fill(150 + (105 * Math.max(d[i], d[i + 1], d[i + 2])) / most, i, i + 3);
  paint.putImageData(all, 0, 0);
  return Object.assign(new THREE.CanvasTexture(sheet), { colorSpace: THREE.SRGBColorSpace });
}
// The fire of a relative is part of it too: its particles move in its own stage. In its official picture the classic orange
// one is pale yellow inside: a second, narrower flame over the first gives that.
const isOrange = (e) => e.Color[0] > 0.9 && Math.abs(e.Color[1] - 0.545) < 0.02 && Math.abs(e.Color[2] - 0.275) < 0.02;
for (const [id, o] of Object.entries(extraObjects)) for (const x of (o.effects ?? []).filter((x) => x.type === "Fire")) {
  const e = { ...classicEffect(x), owner: extras.get(Number(id)) }, all = (value) => [{ time: 0, value }, { time: 1, value }];
  effects.push(isOrange(x) ? { ...e, Color: all([1, 0.42, 0.06]) } : e);
  if (isOrange(x)) effects.push({ ...e, inside: true, Color: all([1, 0.9, 0.42]), Lifetime: e.Lifetime.map((v) => v * 0.85), Size: e.Size.map((k) => ({ ...k, value: k.value * 0.72 })) });
}
for (const e of effects) {
  const g = new THREE.BufferGeometry();
  for (const [name, n] of [["position", 3], ["uv", 2], ["color", 4]]) g.setAttribute(name, new THREE.BufferAttribute(new Float32Array(ROOM * 6 * n), n));
  const url = e.picture?.startsWith("/") ? e.picture : e.picture ? `${folder}/${e.picture}` : "/recursos/sparkles_main.png";
  const add = e.LightEmission >= 0.5;
  e.points = new THREE.Mesh(g, new THREE.MeshBasicMaterial({
    map: url.endsWith("fire_main.png") ? await paleFlame(url) : await loadTexture(url), vertexColors: true, transparent: true, depthWrite: false, side: THREE.DoubleSide,
    // Light only adds color: it leaves the layer's own opacity alone.
    ...(add && { blending: THREE.CustomBlending, blendSrc: THREE.SrcAlphaFactor, blendDst: THREE.OneFactor, blendSrcAlpha: THREE.ZeroFactor, blendDstAlpha: THREE.OneFactor }),
  }));
  e.points.frustumCulled = false;
  if (e.inside) e.points.renderOrder = 1;
  if (e.extraEdge) e.points.renderOrder = -1; // the wider flame that colors the edges stays behind the main one
  scene.add(e.points);
}
function particles(e, t, startAt) {
  const { position, uv, color } = e.points.geometry.attributes;
  const clock = (t + 6) * e.TimeScale, longest = Math.max(...e.Lifetime);
  const right = new THREE.Vector3().setFromMatrixColumn(camera.matrixWorld, 0), up = new THREE.Vector3().setFromMatrixColumn(camera.matrixWorld, 1), toward = new THREE.Vector3().setFromMatrixColumn(camera.matrixWorld, 2);
  const local = frameOf(e.frame), axis = new THREE.Vector3(...DIRECTIONS[e.EmissionDirection]), inward = e.ShapeInOut === 1 ? -1 : 1;
  // Particles born before the character came in follow it from where it stops.
  const pair = !e.owner && pairLine(lineAt(t)), since = pair ? pair.start + 0.25 : wearing(t) ? Math.min(t, wearLine(t).start + 0.4) : -Infinity;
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
    const when = e.LockedToPart ? t : Math.max(born, e.owner ? extraStart(e.owner, t) + 0.25 : since), scale = pair ? 0.5 : e.owner?.size ?? 1;
    const m = (e.owner ? extraPose(e.owner, lineAt(t), when) : pair ? pairPose(when, pair.start) : (wearing(t) ? carried : pose)(when)).multiply(e.owner?.frame ?? itemFrame).multiply(local);
    at.applyMatrix4(m);
    go.transformDirection(m);
    const lambda = e.Drag * Math.LN2, reach = lambda ? (1 - Math.exp(-lambda * age)) / lambda : age;
    at.addScaledVector(go, mix(...e.Speed, random(k, 8)) * reach * scale);
    at.addScaledVector(new THREE.Vector3(...e.Acceleration), lambda ? (age - reach) / lambda : (age * age) / 2);
    const swing = random(k, 9) * 2 - 1, size = (colorAt(e.Size, n) + swing * colorAt(e.Size, n, "spread")) * (e.type === "ParticleEmitter" ? 1.8 : 1) * scale; // 1.8: measured on the official catalog picture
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
  // The item swings like on a display, from three quarters to three quarters: its back and its side say little about it.
  const { mirror, open } = script.variant ?? {}, entrance = open === "turn" ? 2 * Math.PI * (1 - ease(t / 1.3)) : 0;
  const angle = entrance + (mirror ? -1 : 1) * (main.flat ? 0.5 * Math.sin(t * 0.9) : 0.8 * Math.sin(0.75 * t - 0.6 + lines.reduce((a, l) => a + 0.5 * ease((t - l.start) / 0.7), 0))); // a quick turn with every new line
  const lean = new THREE.Euler(0.42 + 0.12 * Math.sin(t * 0.8), Math.PI + angle, 0.12 * Math.sin(t * 0.7), "XYZ");
  const spot = new THREE.Vector3(0.05 * Math.sin(t * 0.7), 0.08 * Math.sin(t * 1.05), 0).multiplyScalar(unit);
  return new THREE.Matrix4().compose(spot, new THREE.Quaternion().setFromEuler(lean), new THREE.Vector3(1, 1, 1)).multiply(new THREE.Matrix4().makeTranslation(...main.middle.clone().negate()));
}
// The character shows up in the question and stays until the end; in longer stories, right after the hook too.
const worns = [];
if (character) for (const l of lines) {
  if (!WORN.includes(l.shot)) continue;
  if (worns.at(-1)?.end === l.start) worns.at(-1).end = l.end;
  else worns.push({ start: l.start, end: l.end });
}
const wearLine = (t) => worns.find((l) => t >= l.start && (t < l.end || l.end === seconds)), wearing = (t) => Boolean(wearLine(t));
// The character floats, drops into place from above (rising, its head would cross the words) and turns around once
// to show the item.
// It makes room for the guest of the last line, and the camera stays between both.
const far = () => (WEAR.d + 3.4) / 11.4; // the same places on screen when the camera is farther
function room(t) {
  const last = guests.length && lines.find((x) => x.shot === "game" && t >= x.start);
  return last ? 1.1 * far() * ease((t - last.start - 0.3) / 0.6) * (script.lang === "es" ? -1 : 1) : 0;
}
function standing(t) {
  const { start, end } = wearLine(t), u = t - start, s = spins.find((x) => x >= start && x < end) ?? Infinity, turn = t < s || script.variant?.headless ? 0 : -(1 - ease((t - s) / 1.1)) * Math.PI * 2;
  const spot = new THREE.Vector3(room(t) + 0.14 * Math.sin(t * 0.7), 0.2 * Math.sin(t * 1.05) + 4.5 * (1 - pop(u / 0.4)), 0);
  const lean = new THREE.Euler(0.12 + 0.1 * Math.sin(t * 0.8 + 1), (wornBehind ? 0.5 : Math.PI) + 0.3 * Math.sin(t * 0.95 - 0.7) + turn, 0.12 * Math.sin(t * 0.75), "YXZ");
  return new THREE.Matrix4().compose(spot, new THREE.Quaternion().setFromEuler(lean), new THREE.Vector3(1, 1, 1));
}
// What the character does while the voice speaks: Roblox's own gestures over its calm animation. A video may name them
// for a line (`acts` in its variant); if not, it celebrates the item when it puts it on, asks with its hands and says goodbye dancing.
const gesturesOf = (rig) => ({
  ...GESTURES[rig],
  // The classic body never had this one.
  ...(rig === "R6" && { shrug: { seconds: 1.7, make: (u) => {
    const k = ease(u / 0.3) * (1 - ease((u - 1.35) / 0.35)), up = k * (1 + 0.08 * Math.sin(u * 9)), turn = (x, y, z) => ({ turn: new THREE.Quaternion().setFromEuler(new THREE.Euler(x, y, z)), at: new THREE.Vector3() });
    return { "Right Arm": turn(-1.2 * up, 0, 0), "Left Arm": turn(-1.2 * up, 0, 0), Head: turn(0, 0.22 * k, 0) };
  } } }),
}), gestures = { R6: gesturesOf("R6"), R15: gesturesOf("R15") };
const DANCES = ["dance2", "dance3"], dancingOf = (rig) => rig === "R6" || script.variant?.headless ? "dance2" : DANCES[(item.id + (script.lang === "es" ? 1 : 0)) % 2]; // "dance" takes the hands to the face, and on the blocky body "dance3" too
// With the blocky body, some gestures put an arm in front of the face and the neck: not when the item is there.
const hidesOf = (rig) => rig === "R6" && (script.variant?.headless || /Neck/.test(object.worn ?? ""));
const acts = [];
if (character && !main.flat) for (const l of lines.filter((x) => WORN.includes(x.shot))) {
  const { rig } = actorOf(l), hides = hidesOf(rig), dancing = dancingOf(rig);
  const list = [script.variant?.acts?.[lines.indexOf(l)] ?? { wear: ["cheer"], ask: hides ? ["shrug"] : ["shrug", "point"], game: ["wave", dancing] }[l.shot]].flat();
  let start = l.start + (worns.some((w) => w.start === l.start) ? 0.3 : 0.05);
  for (const name of list) {
    const g = gestures[rig][name], loop = name.startsWith("dance"), left = l.end - start;
    if (!g) throw new Error(`no gesture ${name}`);
    if (left < (loop ? 0.8 : 0.7 * g.seconds)) continue;
    acts.push({ g, start, end: loop ? l.end + (l.end === seconds ? 1 : 0) : Math.min(l.end + 0.2, start + g.seconds), loop });
    start = acts.at(-1).end - 0.1;
  }
}
function gestureAt(g, u, loop) {
  if (g.make) return g.make(u);
  const n = Math.round(g.seconds * GESTURES.fps), f = loop ? (((u * GESTURES.fps) % n) + n) % n : clamp(u / g.seconds) * n, a = Math.floor(f), b = Math.min(n, a + 1), out = {};
  for (const [name, track] of Object.entries(g.tracks)) {
    const w = track.length / (n + 1), at = (i) => new THREE.Quaternion(...track.slice(i * w, i * w + 4)), place = (i) => new THREE.Vector3(...(w === 7 ? track.slice(i * w + 4, i * w + 7) : [0, 0, 0]));
    out[name] = { turn: at(a).slerp(at(b), f - a), at: place(a).lerp(place(b), f - a) };
  }
  return out;
}
const acted = new Map();
function acting(t, rig = actorOf(wearLine(t)).rig) {
  const key = Math.round(t * 1000);
  if (acted.has(key)) return acted.get(key);
  let now = gestureAt(gestures[rig].idle, t, true);
  for (const { g, start, end, loop } of acts) {
    const k = Math.min(ease((t - start) / 0.22), 1 - ease((t - end + 0.2) / 0.25));
    if (t < start || t > end + 0.1 || k <= 0) continue;
    const next = gestureAt(g, t - start, loop), mixed = {}, none = { turn: new THREE.Quaternion(), at: new THREE.Vector3() };
    for (const name of new Set([...Object.keys(now), ...Object.keys(next)])) { const a = now[name] ?? none, b = next[name] ?? none; mixed[name] = { turn: a.turn.clone().slerp(b.turn, k), at: a.at.clone().lerp(b.at, k) }; }
    now = mixed;
  }
  if (acted.size > 3000) acted.clear();
  acted.set(key, now);
  return now;
}
// Where the item is while it is worn: it goes with the piece that carries it.
const carried = (t) => {
  const { rig, lift } = actorOf(wearLine(t)), carrier = carrierOf(rig);
  return standing(t).multiply(pieceAt(rig, carrier, acting(t))).multiply(pieceAt(rig, carrier, STILL).invert()).multiply(new THREE.Matrix4().makeTranslation(0, lift, 0));
};
// The guest pops up behind one shoulder, a step back so it never covers the item, when the game is named: it waves and then dances.
function beside(t, l) {
  const side = script.lang === "es" ? 1 : -1, u = t - l.start - 0.5, wave = gestures.R6.wave, k = Math.min(ease(u / 0.22), 1 - ease((u - wave.seconds + 0.2) / 0.25));
  const spot = new THREE.Vector3(side * 1.9 * far(), 0.5 + 0.15 * Math.sin(t * 1.3 + 1) - 9 * (1 - pop(u / 0.45)), -4), a = gestureAt(gestures.R6.dance2, Math.max(0, u - wave.seconds + 0.2), true), b = gestureAt(wave, u, false), act = {}, none = { turn: new THREE.Quaternion(), at: new THREE.Vector3() };
  for (const name of new Set([...Object.keys(a), ...Object.keys(b)])) { const x = a[name] ?? none, y = b[name] ?? none; act[name] = { turn: x.turn.clone().slerp(y.turn, k), at: x.at.clone().lerp(y.at, k) }; }
  return [new THREE.Matrix4().compose(spot, new THREE.Quaternion().setFromEuler(new THREE.Euler(0.1, Math.PI + 0.2 * side + 0.2 * Math.sin(t * 0.9), 0.06 * Math.sin(t))), new THREE.Vector3(1, 1, 1)), act];
}
// Two sentences about the same object: it stays, it does not pop in again.
const extraStart = (extra, t) => {
  let i = lines.findLastIndex((l) => extraOf(l) === extra && l.start <= t + 0.001);
  while (extraOf(lines[i - 1] ?? {}) === extra) i--;
  return lines[i].start;
};
// Two objects that people mix up: from the line where that is told, both on screen, the item above and the other below.
const pairLine = (at) => { const from = script.variant?.fitted?.[lines[at].extra]?.pair; return at >= (from ?? Infinity) ? lines[from] : undefined; };
function pairPose(t, start) {
  const small = 0.5 * Math.max(0.01, pop((t - start) / 0.25));
  return new THREE.Matrix4().compose(new THREE.Vector3(0, 0.3 * unit, 0), new THREE.Quaternion().setFromEuler(new THREE.Euler(0.3, Math.PI + 0.35 * Math.sin(t), 0)), new THREE.Vector3(small, small, small)).multiply(new THREE.Matrix4().makeTranslation(...main.middle.clone().negate()));
}
function extraPose(extra, at, t) {
  const line = lines[at], since = Math.max(0, t - extraStart(extra, t));
  const shake = script.facts.gift ? 0.12 * Math.sin(t * 34) * clamp((t - line.end + 0.9) / 0.6) : 0, size = extra.size * Math.max(0.01, pop(since / 0.25));
  const pair = pairLine(at), near = pair ? 0.46 : script.variant?.fitted?.[line.extra]?.near ?? 1;
  const lean = new THREE.Euler(0.38 + 0.08 * Math.sin(t), Math.PI + (extra.sways || extra.burns || pair ? 0.4 * Math.sin(t) : since * 0.7 - 0.6), 0.1 * Math.sin(t * 0.9) + shake, "XYZ");
  // One on fire moves from side to side, so that the flames trail behind it.
  const walk = extra.burns ? 0.22 * unit * Math.sin(since * 2.6) : 0;
  return new THREE.Matrix4().compose(new THREE.Vector3(walk, pair ? -0.5 * unit : 0, 0), new THREE.Quaternion().setFromEuler(lean), new THREE.Vector3(size * near, size * near, size * near)).multiply(new THREE.Matrix4().makeTranslation(...extra.middle.clone().negate()));
}
// Camera per shot. Distances count in item sizes and the item sits a little above the middle.
const SHOTS = {
  hook: { d: 5.2, y: -0.32 }, item: { d: 5.3, y: -0.28 }, quote: { d: 4.8, y: -0.25 }, origin: { d: 5, y: -0.28 }, reveal: { d: 5.6, y: -0.28 },
  wear: { d: 5.2, y: -0.2 }, price: { d: 6, y: -0.12 }, change: { d: 5.6, y: -0.1 }, effect: { d: 5.2, y: -0.2 }, ask: { d: 5.4, y: -0.28 }, rank: { d: 5.6, y: -0.28 }, game: { d: main.flat ? 9.5 : 8, y: 0.65 },
};
const NO_SHOT = { d: 5, y: -0.3 };
// A picture fills its square, so its tip would reach the name: smaller and a little lower.
if (main.flat) for (const name of ["hook", "item", "quote", "price", "change", "effect", "wear", "ask"]) Object.assign(SHOTS[name], { d: 6.4, y: -0.12 });
// The character's own camera, in studs: close when there are effects to see, and far enough for tall items.
const high = main.flat ? 0 : Math.max(0, main.middle.y + main.radius - 2.8);
// Something small, like a crown, gets the camera closer, with the head at the same height on screen.
const tiny = character && !main.flat && !ownLight && main.radius < 1.5;
const WEAR = tiny ? { d: 8, y: 1.31 } : ownLight ? { d: 7.6 + 2.4 * high, y: 1.68 + 0.4 * high } : { d: 10.5 + 2 * high, y: 1.1 + 0.4 * high };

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
  const second = Boolean(extraOf(lines[lineAt(t)]));
  const dimmed = script.variant?.fitted?.[lines[lineAt(t)].extra]?.dark;
  if (dimmed) { c.fillStyle = "rgba(12,22,96,0.6)"; c.fillRect(0, 0, W, H); }
  // Glass and ice take the color of what is behind them. On a dark sky, a darker one keeps them readable; on a bright one,
  // a white cloud right behind the item does it, like the light background of its official picture.
  if (ownLight && dark) { c.fillStyle = `rgba(0,0,0,${object.look?.clear ? 0.55 : 0.3})`; c.fillRect(0, 0, W, H); }
  if (!dark && object.look?.clear && !second) {
    const cloud = c.createRadialGradient(W / 2, 760, 60, W / 2, 760, 640);
    cloud.addColorStop(0, "rgba(255,255,255,0.52)");
    cloud.addColorStop(0.45, "rgba(255,255,255,0.4)");
    cloud.addColorStop(1, "rgba(255,255,255,0)");
    c.fillStyle = cloud;
    c.fillRect(0, 0, W, H);
  }
  const [r, g, b] = (second ? [0.8, 0.85, 1] : glowColor ?? [1, 1, 1]).map((v) => Math.round(255 * mix(v, 1, 0.15)));
  const size = 760 + 40 * Math.sin(t * 1.3) + 260 * shine, glow = c.createRadialGradient(W / 2, 830, 0, W / 2, 830, size);
  glow.addColorStop(0, `rgba(${r},${g},${b},${(dimmed ? 0.12 : second ? 0.5 : object.look?.clear ? 0.1 : ownLight ? 0.22 : glowColor ? 0.5 : dark ? 0.28 : 0.45) + 0.3 * shine})`);
  glow.addColorStop(1, `rgba(${r},${g},${b},0)`);
  c.globalCompositeOperation = "lighter";
  c.fillStyle = glow;
  c.fillRect(0, 0, W, H);
  c.globalCompositeOperation = "source-over";
}
// The key fact (a year, how many exist) lands huge behind the item. A long number goes in front and higher, or the item would hide digits.
const flames = effects.some((e) => !e.owner && e.picture?.endsWith("fire_main.png")); // tall ones would cover a number behind them
// Two numbers, one above the other, with the digits they share in yellow: "618.033.988|1,618033988".
function matching(rows) {
  const digits = rows[0].replace(/\D/g, "");
  c.textAlign = "left";
  rows.forEach((text, row) => {
    c.font = "800 100px Inter";
    c.font = `800 ${Math.min(150, 84000 / c.measureText(text).width)}px Inter`;
    const from = row ? text.indexOf(digits) : 0;
    let x = -c.measureText(text).width / 2;
    [...text].forEach((letter, i) => {
      outlined(letter, x, row ? 85 : -75, i >= from && /\d/.test(letter) ? "#ffe100" : "#fff", 22);
      x += c.measureText(letter).width;
    });
  });
}
function stamp(t, front) {
  for (const e of events.filter((x) => x.type === "stamp" && t >= x.time && t < x.until && front === (x.text.length > 4 || x.text.startsWith("x") || flames) && !events.some((n) => ["name", "price", "stamp"].includes(n.type) && n.time > x.time && t >= n.time))) {
    const u = t - e.time, s = mix(1.7, 1, ease(u / 0.18)) * (1 + 0.03 * u);
    c.globalAlpha = Math.min(1, u / 0.08) * clamp((e.until - t) / 0.2);
    scaled(W / 2, front ? 330 : 310, s, () => {
      c.textAlign = "center";
      c.textBaseline = "middle";
      const rows = e.text.split("|");
      if (rows.length === 2) return matching(rows);
      c.font = "800 100px Inter";
      c.font = `800 ${Math.min(main.flat ? 190 : 280, 84000 / c.measureText(e.text).width)}px Inter`;
      outlined(e.text, 0, 0, "#fff", 26);
    });
    c.globalAlpha = 1;
  }
}
function priceTag(t) {
  // Signs burst out of the tag every time Robux are named.
  for (const start of when("coin")) {
    if (lines[lineAt(start)].shot === "rank") continue; // they would cover the names in the list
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
// Who or what the story talks about: a well-known player's avatar, a game's icon or the item's own flat texture with round
// corners, or another item's catalog picture, with its effects. Flames reach the edge of that picture, so its edges fade out.
const portraits = new Map(await Promise.all([...new Set(lines.map((l) => l.picture).filter(Boolean))].map(async (ref) => {
  const picture = await image(`${folder}/${ref.replace(":", "-")}.png`);
  if (!ref.startsWith("asset")) return [ref, picture];
  const n = picture.width, soft = Object.assign(document.createElement("canvas"), { width: n, height: n }), paint = soft.getContext("2d");
  paint.drawImage(picture, 0, 0);
  paint.globalCompositeOperation = "destination-in";
  const fade = paint.createLinearGradient(0, 0, 0, n * 0.22);
  fade.addColorStop(0, "rgba(0,0,0,0)");
  fade.addColorStop(1, "#000");
  paint.fillStyle = fade;
  paint.fillRect(0, 0, n, n);
  return [ref, soft];
})));
function portrait(t) {
  const at = lineAt(t), line = lines[at];
  if (!line.picture || film?.pictures?.[line.picture]) return;
  let first = at;
  while (lines[first - 1]?.picture === line.picture) first--;
  const u = t - lines[first].start, icon = /^(place|texture)/.test(line.picture), size = line.picture.startsWith("texture") ? 760 : icon ? 560 : line.picture.startsWith("user") ? 1180 : 940;
  c.save();
  c.translate(W / 2, 830 + 14 * Math.sin(t * 1.6));
  c.rotate(0.035 * Math.sin(t * 1.1));
  scaled(0, 0, pop(u / 0.25) * (1 + 0.02 * u), () => {
    c.shadowColor = "rgba(20,40,110,0.55)";
    c.shadowBlur = 28;
    c.shadowOffsetY = 10;
    if (icon) {
      c.fillStyle = "#fff";
      c.beginPath();
      c.roundRect(-size / 2 - 14, -size / 2 - 14, size + 28, size + 28, 74);
      c.fill();
      c.shadowColor = "transparent";
      c.beginPath();
      c.roundRect(-size / 2, -size / 2, size, size, 62);
      c.clip();
    }
    c.drawImage(portraits.get(line.picture), -size / 2, -size / 2, size, size);
  });
  c.restore();
}
// In Spanish, what an English name means goes under it.
const meanings = script.lang === "es" ? await json("recursos/traducciones.json") : {};
function halves(text) {
  const words = text.split(" "), cuts = words.slice(1).map((_, i) => [words.slice(0, i + 1).join(" "), words.slice(i + 1).join(" ")]);
  return cuts.sort((a, b) => Math.max(...a.map((x) => x.length)) - Math.max(...b.map((x) => x.length)))[0] ?? [text];
}
function label(t) {
  const e = events.find((x) => x.type === "name" && t >= x.time && t < x.until);
  if (!e || events.some((x) => ["stamp", "price"].includes(x.type) && x.time > e.time && t >= x.time)) return;
  const meaning = meanings[e.text];
  scaled(W / 2, meaning ? 282 : 330, pop((t - e.time) / 0.22), () => {
    c.textAlign = "center";
    c.textBaseline = "middle";
    const rows = [[e.text, 800, 92, 900, "#fff", 18], ...(meaning ? [[meaning, 700, 54, 940, "#ffe14d", 13]] : [])].flatMap(([text, weight, size, width, fill, stroke]) => {
      c.font = `${weight} ${size}px Inter`;
      // A very long one goes in two rows: in one it would be too small to read.
      const parts = c.measureText(text).width > 1.5 * width ? halves(text) : [text];
      const fitted = Math.min(size, ...parts.map((x) => (size * width) / c.measureText(x).width));
      return parts.map((x) => ({ x, font: `${weight} ${fitted}px Inter`, fill, stroke, step: fitted * 1.08 }));
    });
    let y = rows.length > 2 ? -112 : 0;
    rows.forEach((row, i) => {
      if (i) y += row.fill !== rows[i - 1].fill ? 80 : row.step;
      c.font = row.font;
      outlined(row.x, 0, y, row.fill, row.stroke);
    });
  });
}
// The family by price: three rows around the item, from the cheapest up, and its place lights up when the voice says it.
// The item goes before others at its price, and every row has its own number.
const order = [...(script.facts.family?.ranking ?? [])].sort((a, b) => a.now - b.now || (b.id === item.id) - (a.id === item.id)), place = order.findIndex((x) => x.id === item.id);
const rowPictures = new Map(await Promise.all((lines.some((l) => l.shot === "rank") ? order : []).map(async (x) => [x.id, await image(`${folder}/lista-${x.id}.png`)])));
function ladder(t) {
  const e = events.find((x) => x.type === "rank" && t >= x.time && t < x.until);
  if (!e) return;
  const [said] = when("place"), [tied = Infinity] = when("tie"), [near = Infinity] = when("near"), number = new Intl.NumberFormat(script.lang === "es" ? "de-DE" : "en-US");
  const count = Math.min(3, order.length), from = Math.max(0, Math.min(place - (order[place + 1]?.now === order[place].now ? 0 : 1), order.length - count)), top = 300, tall = both ? 280 : 320;
  c.textBaseline = "middle";
  // It travels up the list, from the cheaper ones to the item's own rows.
  const travel = from * ease((t - e.time) / Math.max(0.6, said - e.time));
  c.save();
  c.beginPath();
  c.rect(0, top, W, count * tall);
  c.clip();
  order.forEach((x, i) => {
    const y = top + (i - travel + 0.5) * tall;
    if (y < top - tall || y > top + (count + 1) * tall) return;
    const own = i === place && t >= said, next = order.findIndex((o) => o.now > order[place].now), beside = t >= near ? i === next : t >= tied && x.now === order[place].now;
    const s = own ? 1 + 0.04 * pop((t - said) / 0.25) : 1;
    c.save();
    c.globalAlpha = clamp((t - e.time) / 0.25) * (t >= Math.min(tied, near) && !own && !beside ? 0.35 : 1);
    c.translate(W / 2, y);
    c.scale(s, s);
    c.fillStyle = "rgba(24,52,140,0.68)";
    c.beginPath();
    c.roundRect(-490, -tall / 2 + 10, 980, tall - 20, 30);
    c.fill();
    // A gold frame, not a gold row: see-through items would take its color.
    if (own) { c.strokeStyle = "#ffb800"; c.lineWidth = 16; c.stroke(); }
    c.textAlign = "center";
    c.font = "800 92px Inter";
    outlined(String(i + 1), -420, 0, "#fff", 16);
    const size = tall - 50;
    // A dark tile, so pale and see-through items stand out.
    c.fillStyle = "rgba(6,14,52,0.72)";
    c.beginPath();
    c.roundRect(-365, -size / 2, size, size, 24);
    c.fill();
    c.drawImage(rowPictures.get(x.id), -365, -size / 2, size, size);
    c.textAlign = "left";
    c.font = "800 66px Inter";
    c.font = `800 ${Math.min(66, (66 * 560) / c.measureText(x.name).width)}px Inter`;
    outlined(x.name, -90, -52, "#fff", 13);
    drawSign(-40, 52, 80);
    c.font = "800 84px Inter";
    outlined(number.format(x.now), 34, 56, "#fff", 15);
    c.restore();
  });
  c.restore();
}
function search(t) {
  const [start] = when("search"), u = t - start;
  if (!(u >= 0)) return;
  c.save();
  c.translate(0, -260 * (1 - ease(u / 0.3)));
  c.fillStyle = "#fff";
  c.fillRect(110, 200, 860, 116);
  // A gray edge, so that the box is seen on a white sky too.
  c.strokeStyle = "#8b8f94";
  c.lineWidth = 4;
  c.strokeRect(112, 202, 856, 112);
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
const chunks = [], both = script.subtitles === "both", CAPTION = { y: both ? 1240 : 1400, worn: both ? 1240 : 1490, wide: 800 };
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
// The words change together with the picture: a name never stays on screen over the next thing.
const shownFrom = chunks.map((k) => lines.find((l) => l.start <= k[0].start && k[0].start - l.start < 0.25)?.start ?? k[0].start - 0.04);
function captions(t) {
  const i = Math.max(0, shownFrom.findLastIndex((from) => from <= t));
  if (t > chunks[i].at(-1).end + 0.45) return;
  const words = chunks[i].map((w) => ({ ...w, money: /^robux/i.test(w.text), text: w.text.replace(/[.,]+$/, "").toUpperCase() }));
  const size = 104, icon = 150;
  c.font = `800 ${size}px Inter`;
  const gap = size * 0.28, widths = words.map((w) => c.measureText(w.text).width + (w.money ? icon + 22 : 0));
  const total = widths.reduce((a, b) => a + b, 0) + gap * (words.length - 1), fit = Math.min(1, CAPTION.wide / total);
  scaled(W / 2, wearing(t) ? CAPTION.worn : CAPTION.y, (0.8 + 0.2 * pop((t - shownFrom[i] + 0.04) / 0.16)) * fit, () => {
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

// Glow spills around what gives light (fire, sparks, lit parts): that alone, blurred at quarter size and added on top.
const small = Object.assign(document.createElement("canvas"), { width: W / 4, height: H / 4 }), sc = small.getContext("2d");
const black = new THREE.MeshBasicMaterial({ color: 0x000000, side: THREE.DoubleSide });
function bloom() {
  if (!glowing && !halos.size) return;
  const kept = [];
  scene.traverse((o) => {
    if (!o.isMesh || effects.some((e) => e.points === o)) return;
    kept.push([o, o.material]);
    o.material = halos.get(o.material) ?? black;
  });
  renderer.render(scene, camera);
  for (const [o, m] of kept) o.material = m;
  c.globalCompositeOperation = "lighter";
  for (const [radius, strength] of [[3, 0.3], [12, 0.3]]) {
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

// The words never cover the item: each shot backs away until the whole item, as it really turns, fits above the
// captions, and at the end also below the picture of the game.
async function outline(x, o) {
  const points = [];
  if (x.flat) {
    const data = pixels(await image(`${folder}/${o.texture}`), 24, 24);
    for (let i = 0; i < 576; i++) if (data[i * 4 + 3] > 40) points.push(new THREE.Vector3(2.5 - ((i % 24) + 0.5) * (5 / 24), 2.5 - (Math.floor(i / 24) + 0.5) * (5 / 24), 0));
  } else {
    x.group.updateMatrixWorld(true);
    x.group.traverse((m) => {
      if (!m.isMesh) return;
      const p = m.geometry.attributes.position, step = Math.max(1, Math.floor(p.count / 700));
      // Only the item's own transforms: what is above the group moves with time.
      const local = new THREE.Matrix4();
      for (let n = m; n && n !== x.group; n = n.parent) { if (n.matrixAutoUpdate) n.updateMatrix(); local.premultiply(n.matrix); }
      for (let i = 0; i < p.count; i += step) points.push(new THREE.Vector3().fromBufferAttribute(p, i).applyMatrix4(local));
    });
  }
  return points;
}
const LIMIT = { bottom: CAPTION.y - 75, gameTop: 800 }, itemPoints = await outline(main, object), LENS = H / 2 / Math.tan((20 * Math.PI) / 180);
const fits = lines.map((line) => {
  const shot = SHOTS[line.shot];
  if (away(line)) return { d: unit * shot.d, y: unit * shot.y };
  const seen = [];
  for (let k = 0; k <= 12; k++) { const m = pose(mix(line.start, line.end, k / 12)); for (const p of itemPoints) seen.push(p.clone().applyMatrix4(m)); }
  let { d, y } = shot;
  d *= unit; y *= unit;
  for (let n = 0; n < 80; n++) {
    let high = Infinity, low = -Infinity;
    for (const p of seen) { const at = H / 2 - (LENS * (p.y - y)) / (d - p.z); high = Math.min(high, at); low = Math.max(low, at); }
    if (line.shot === "game") {
      // Centered in the space that is left.
      const room = LIMIT.bottom - LIMIT.gameTop;
      y += (((LIMIT.gameTop + LIMIT.bottom) / 2 - (high + low) / 2) * d) / LENS;
      if (low - high <= room && Math.abs((high + low) / 2 - (LIMIT.gameTop + LIMIT.bottom) / 2) < 4) break;
      if (low - high > room) d *= 1.04;
    } else {
      if (low <= LIMIT.bottom) break;
      // First up, while there is room above; then away.
      if (high > 200) y -= (Math.min(low - LIMIT.bottom, high - 200) * d) / LENS + 0.001; else d *= 1.04;
    }
  }
  return { d, y };
});

// In the ranking the item shows its own model: the catalog picture of something with smoke or snow is hard to read small.
if (rowPictures.size && !main.flat) {
  const turned = new THREE.Matrix4().compose(new THREE.Vector3(), new THREE.Quaternion().setFromEuler(new THREE.Euler(0.3, Math.PI - 0.5, 0, "XYZ")), new THREE.Vector3(1, 1, 1)).multiply(new THREE.Matrix4().makeTranslation(...main.middle.clone().negate()));
  for (const actor of [...cast.values(), ...guests]) actor.body.visible = false;
  for (const x of [...extras.values()]) x.stage.visible = false;
  for (const e of effects) e.points.visible = false;
  show.matrix.copy(turned);
  const far = unit * 7;
  camera.position.set(0, 0, far);
  camera.lookAt(0, 0, 0);
  renderer.render(scene, camera);
  const half = Math.min(W / 2, Math.max(...itemPoints.map((p) => { const q = p.clone().applyMatrix4(turned); return (LENS * Math.max(Math.abs(q.x), Math.abs(q.y))) / (far - q.z); })) * 1.05);
  const own = Object.assign(document.createElement("canvas"), { width: 420, height: 420 });
  const small = own.getContext("2d");
  if (object.look?.clear) small.filter = "brightness(1.7)"; // a see-through item takes the color of the dark tile
  small.drawImage(renderer.domElement, W / 2 - half, H / 2 - half, half * 2, half * 2, 0, 0, 420, 420);
  rowPictures.set(item.id, own);
}

// How close the 3D item is to its official catalog picture: color distance (0 is the same; 10 is easy to see) and how
// see-through it is. The picture also has particles and no camera data on old items, so the pose is searched for.
async function likeness(built, o) {
  const N = 72, real = pixels(await image(`${folder}/${o.official}`), N, N), eye = new THREE.PerspectiveCamera(o.seen ? 70 : 30, 1, 0.1, 200);
  // The picture shows the flames of a Fire and ours is compared without them: they would pass for part of the item.
  for (const fire of o.effects.filter((e) => e.type === "Fire")) {
    const [, fa, fb] = lab(fire.Color), hue = Math.atan2(fb, fa);
    for (let i = 0; i < real.length; i += 4) {
      const [l, a, b] = lab([real[i] / 255, real[i + 1] / 255, real[i + 2] / 255]), apart = Math.abs(Math.atan2(Math.sin(Math.atan2(b, a) - hue), Math.cos(Math.atan2(b, a) - hue)));
      if (l > 55 && Math.hypot(a, b) > 20 && apart < 0.9) real[i + 3] = 0;
    }
  }
  const alone = new THREE.Scene(), middle = built.middle.clone(), turns = [];
  alone.add(ambient.clone(), sun.clone());
  const holder = built.group.parent;
  alone.add(built.group);
  const camera = o.seen && built.frame.clone().multiply(frameOf(o.seen));
  const place = (turn) => {
    if (camera) return camera.decompose(eye.position, eye.quaternion, new THREE.Vector3());
    eye.position.copy(middle).addScaledVector(turn, built.radius * 5.2);
    eye.lookAt(middle);
  };
  if (camera) turns.push(null);
  else for (let yaw = 0; yaw < 360; yaw += 15) for (const up of [-0.1, 0.15, 0.35, 0.6]) turns.push(new THREE.Vector3(Math.sin((yaw * Math.PI) / 180), up, Math.cos((yaw * Math.PI) / 180)).normalize());
  // What a full pixel of the item counts, so that see-through ones also fit.
  const solid = [...real.filter((_, i) => i % 4 === 3 && real[i] > 25)].sort((a, b) => a - b).at(-20);
  const views = [];
  renderer.setSize(420, 420);
  const [smallest, largest, far] = camera ? [0.6, 3.2, 8] : [0.6, 2.2, 8];
  for (const turn of turns) {
    place(turn);
    renderer.render(alone, eye);
    const ours = pixels(renderer.domElement, N, N);
    let best = { score: -Infinity };
    for (let size = smallest; size < largest; size += 0.1) for (let dx = -far; dx <= far; dx += 2) for (let dy = -far; dy <= far; dy += 2) {
      let inside = 0, n = 0, all = 0;
      for (let y = 0; y < N; y += 2) for (let x = 0; x < N; x += 2) {
        const u = Math.round((x - N / 2 - dx) / size + N / 2), v = Math.round((y - N / 2 - dy) / size + N / 2);
        const hit = u >= 0 && v >= 0 && u < N && v < N && ours[(v * N + u) * 4 + 3] > 25, a = real[(y * N + x) * 4 + 3];
        all += a;
        if (hit) { inside += a; n++; }
      }
      const score = (2 * inside) / (n * solid + all);
      if (score > best.score) best = { score, size, dx, dy, ours, turn };
    }
    views.push(best);
  }
  // Compared as they are seen, over that gray, only where both have the item.
  const seen = (d, i) => lab([74, 80, 104].map((v, k) => mix(v, d[i + k], d[i + 3] / 255) / 255));
  const average = (list) => [0, 1, 2].map((k) => list.reduce((s, p) => s + p[k], 0) / list.length);
  for (const view of views) {
    const mine = [], theirs = [];
    for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) {
      const u = Math.round((x - N / 2 - view.dx) / view.size + N / 2), v = Math.round((y - N / 2 - view.dy) / view.size + N / 2), i = (y * N + x) * 4, j = (v * N + u) * 4;
      if (u < 0 || v < 0 || u >= N || v >= N || view.ours[j + 3] < 25 || real[i + 3] < 25) continue;
      mine.push(seen(view.ours, j));
      theirs.push(seen(real, i));
    }
    Object.assign(view, { a: average(mine), b: average(theirs) });
    view.difference = Math.hypot(...view.a.map((v, k) => v - view.b[k]));
  }
  // A bow tie has the same outline from the front and from behind: among outlines that fit about as well, the colors decide.
  const closest = Math.max(...views.map((x) => x.score)), best = views.filter((x) => x.score > closest - 0.04).sort((x, y) => x.difference - y.difference)[0];
  // Both side by side on the same gray: ours, the official one.
  const sheet = Object.assign(document.createElement("canvas"), { width: 840, height: 420 }), side = sheet.getContext("2d"), wide = 420 * best.size;
  place(best.turn);
  renderer.render(alone, eye);
  side.fillStyle = "#4a5068";
  side.fillRect(0, 0, 840, 420);
  side.drawImage(await image(`${folder}/${o.official}`), 420, 0, 420, 420);
  side.beginPath();
  side.rect(0, 0, 420, 420);
  side.clip();
  side.drawImage(renderer.domElement, 210 + (best.dx * 420) / N - wide / 2, 210 + (best.dy * 420) / N - wide / 2, wide, wide);
  renderer.setSize(W, H);
  holder.add(built.group);
  const round = (v) => Math.round(v * 10) / 10;
  return { difference: round(best.difference), fit: Math.round(best.score * 100), size: round(best.size), ours: best.a.map(round).join(" "), official: best.b.map(round).join(" "), sheet: sheet.toDataURL("image/jpeg", 0.92).slice(23) };
}
const alike = {};
if (query.get("compare")) {
if (!main.flat) alike[item.id] = await likeness(main, object);
for (const id in extraObjects) if (!extraObjects[id].flat) alike[id] = await likeness(extras.get(Number(id)), extraObjects[id]);
}

// ---------- What was filmed in Studio ----------
// A clip: { folder, frames, half, up }: half is half of its width in studs, and up is how high its camera was.
const reel = new Map(), layer = Object.assign(document.createElement("canvas"), { width: W, height: H }), brush = layer.getContext("2d");
const clipPicture = (clip, n) => `/${clip.folder}/${String(clamp(Math.round(n), clip.first ?? 0, clip.frames - 1)).padStart(4, "0")}.webp`;
// Which clips are on at this moment: [clip, frame, view, strength]. A view says what fits in the picture: { half, up }.
function filmed(t) {
  if (!film) return [];
  const at = lineAt(t), line = lines[at], start = (same) => { let i = at; while (i > 0 && same(lines[i - 1])) i--; return lines[i].start; };
  // Two objects side by side: the item goes above, and the other one below.
  const pair = film.item && pairLine(at);
  if (pair) {
    const two = [film.item, film.extras?.[line.extra]].filter(Boolean), size = 0.55 * Math.max(0.01, pop((t - pair.start) / 0.25));
    return two.map((clip) => [clip, (t - pair.start) * 30, { ...clip.view, ...clip.pair, size }, 1]);
  }
  const other = film.pictures?.[line.picture] ?? (extraOf(line) && film.extras?.[line.extra]);
  if (other) {
    const since = t - start((l) => (line.picture ? l.picture === line.picture : extraOf(l) === extraOf(line)));
    return [[other, (other.from ?? 0) + since * 30, { ...other.view, size: Math.max(0.01, pop(since / 0.25)) }, 1]];
  }
  if (wearing(t) && film.worn) {
    const i = film.worn.findLastIndex((x) => x.start <= t + 0.001), now = film.worn[i], before = film.worn[i - 1], k = before ? ease((t - now.start) / 0.45) : 1;
    const from = before?.base === now.base ? before.view : now.view, view = { half: mix(from.half, now.view.half, k), up: mix(from.up, now.view.up, k) + 7 * (1 - pop((t - wearLine(t).start) / 0.4)) };
    const n = (t - now.base) * 30, list = [[now, n, view, 1]], blend = 0.12;
    if (before?.base === now.base && t < now.start + blend) return [[before, n, view, 1 - (t - now.start) / blend], [now, n, view, (t - now.start) / blend]];
    return list;
  }
  if (away(line) || !film.item) return [];
  const run = start((l) => !away(l)), first = run === 0, shot = SHOTS[line.shot].d, last = at && !away(lines[at - 1]) ? SHOTS[lines[at - 1].shot].d : shot;
  const zoom = (6.4 / mix(last, shot, ease((t - line.start) / 0.45))) * (1 + 0.012 * (t - line.start)) * (first ? 1 + 0.12 * (1 - ease(t / 1.6)) : Math.max(0.5, pop((t - run) / 0.3)));
  return [[film.item, (film.item.offsets?.[lines.filter((l, i) => l.start <= run && !away(l) && (i === 0 || away(lines[i - 1]))).length - 1] ?? 0) + (t - run) * 30, { ...film.item.view, size: zoom }, 1]];
}
async function ready(t) {
  const names = new Set(filmed(t).map(([clip, n]) => clipPicture(clip, n)));
  for (const x of reel.keys()) if (!names.has(x)) reel.delete(x);
  await Promise.all([...names].map(async (x) => reel.has(x) || reel.set(x, await image(x))));
}
function drawFilm(t) {
  const list = filmed(t);
  if (!list.length) return;
  brush.clearRect(0, 0, W, H);
  brush.globalCompositeOperation = "lighter"; // two halves of a crossfade add up to one whole
  for (const [clip, n, view, strength] of list) {
    const p = reel.get(clipPicture(clip, n)), size = view.size ?? 1, stud = (W / (2 * view.half)) * size, w = 2 * clip.half * stud, k = w / p.width, middle = p.height - (clip.tall ?? 1872) / 2;
    brush.globalAlpha = strength;
    // `y` is where the middle of the view goes on the screen.
    brush.drawImage(p, W / 2 - w / 2, (view.y ?? H / 2) - (clip.up - view.up) * stud - middle * k, w, p.height * k);
  }
  brush.globalAlpha = 1;
  c.drawImage(layer, 0, 0);
}

function draw(t) {
  const at = lineAt(t), line = lines[at], u = t - line.start;
  const worn = wearing(t), shot = fits[at], before = at && !away(line) && !away(lines[at - 1]) ? fits[at - 1] : at ? shot : { d: unit * NO_SHOT.d, y: unit * NO_SHOT.y }, k = ease(u / 0.45);
  const punch = when("coin").reduce((m, s) => m + (t >= s ? 0.035 * Math.exp(-(t - s) * 7) : 0), 0);
  // With the game's search on top, the character steps back and down.
  const aside = worn && line.shot === "game" ? k : 0;
  const y = worn ? WEAR.y + (tiny ? 0.85 : 0.1 + 0.4 * high) * aside : mix(before.y, shot.y, k), d = worn ? WEAR.d + 3.4 * aside : mix(before.d, shot.d, k);
  // The camera follows the subject, softly, so close shots keep it in frame; what sits on a shoulder pulls it to that side.
  const x = 0.8 * (worn ? new THREE.Vector3(0.6 * main.middle.x, 2, 0).applyMatrix4(standing(t)) : main.middle.clone().applyMatrix4(pose(t))).x - (worn ? 0.8 * room(t) : 0);
  // variant.open: the item can come in close and the camera pulls back, or start far and rush in.
  const opening = { close: 1 - 0.12 * (1 - ease(t / 1.6)), far: 1 + 0.35 * (1 - ease(t / 0.7)) }[script.variant?.open] ?? 1;
  camera.position.set(x, y, d * opening * (1 - 0.012 * u - punch));
  camera.lookAt(x, y, 0);
  camera.updateMatrixWorld();
  skyCamera.rotation.set(0.24 + 0.03 * Math.sin(t * 0.5), startYaw - t * 0.05, 0.02 * Math.sin(t * 0.4), "YXZ");

  // Big from the first frame: a short drop into place.
  shown.position.y = 0.45 * unit * (1 - clamp(t / landing) ** 2);
  show.matrix.copy(pose(t));
  // While the second object or the character is on, the item waits; then it comes back with a pop.
  const extra = extraOf(line), showExtra = Boolean(extra), ranking = line.shot === "rank", back = lines.findLast((l) => away(l) && l.end <= t + 0.001)?.end;
  show.visible = !away(line) && !film?.item;
  const star = worn && !main.flat ? actorOf(wearLine(t)) : null, final = worn && line.shot === "game" && u > 0.5;
  for (const actor of cast.values()) actor.body.visible = actor === star;
  for (const actor of guests) {
    actor.body.visible = final;
    if (!final) continue;
    const [place, act] = beside(t, line);
    actor.body.matrix.copy(place);
    for (const [name, g] of Object.entries(actor.pieces)) g.matrix.copy(pieceAt(actor.rig, name, act));
  }
  if (show.visible && back !== undefined && t - back < 0.3) show.matrix.multiply(new THREE.Matrix4().makeTranslation(...main.middle)).multiply(new THREE.Matrix4().makeScale(...Array(3).fill(Math.max(0.5, pop((t - back) / 0.3))))).multiply(new THREE.Matrix4().makeTranslation(...main.middle.clone().negate()));
  if (star) {
    star.body.matrix.copy(standing(t));
    const act = acting(t);
    for (const [name, g] of Object.entries(star.pieces)) g.matrix.copy(pieceAt(star.rig, name, act));
  }
  // What was filmed is drawn later: its catalog picture must not stay behind it.
  for (const x of extras.values()) x.stage.visible = x === extra && !film?.extras?.[line.extra];
  // Something made for the item is shown on it: the item faces the camera and the add-on's picture goes in front.
  const fitted = showExtra && extra.flat && !film?.extras?.[line.extra] ? script.variant?.fitted?.[line.extra] : undefined;
  if (fitted) {
    const since = t - line.start, pulse = Math.max(0.01, pop(since / 0.2)), sway = 0.12 * Math.sin(t * 1.6);
    show.visible = true;
    show.matrix.copy(new THREE.Matrix4().compose(new THREE.Vector3(), new THREE.Quaternion().setFromEuler(new THREE.Euler(0.2, Math.PI + sway, 0)), new THREE.Vector3(1, 1, 1))).multiply(new THREE.Matrix4().makeTranslation(...main.middle.clone().negate()));
    const size = (fitted.size * unit * pulse) / 2.5;
    extra.stage.matrix.compose(new THREE.Vector3((fitted.x ?? 0) * unit, (fitted.y ?? 0) * unit, 1.3 * unit), new THREE.Quaternion().setFromEuler(new THREE.Euler(0, Math.PI + sway, 0)), new THREE.Vector3(size, size, size));
  } else if (showExtra) {
    const pair = pairLine(at);
    if (pair) {
      show.visible = !film?.item;
      show.matrix.copy(pairPose(t, pair.start));
    }
    extra.stage.matrix.copy(extraPose(extra, at, t));
  }
  for (const e of effects) { e.points.visible = e.owner ? e.owner === extra && !fitted && t > extraStart(extra, t) + 0.1 : t >= landing && (!showExtra || Boolean(pairLine(at))) && !ranking && !line.picture; if (e.points.visible) particles(e, t, e.owner ? extraStart(extra, t) : landing); }

  renderer.render(skyScene, skyCamera);
  // A night sky is lifted: Steven found dark videos hard to see.
  c.filter = `brightness(${skies.cielos[sky.name].bright ?? 1})`;
  c.drawImage(renderer.domElement, 0, 0);
  c.filter = "none";
  // Behind Roblox's own words the sky dims a little: the videos have to stay bright.
  for (const e of events.filter((x) => x.type === "dark" && t >= x.time - 0.3 && t < x.until + 0.3)) {
    c.fillStyle = `rgba(0,0,0,${0.15 * Math.min(clamp((t - e.time + 0.3) / 0.4), clamp((e.until + 0.3 - t) / 0.4))})`;
    c.fillRect(0, 0, W, H);
  }
  backdrop(t);
  stamp(t, false);
  renderer.render(scene, camera);
  // A soft shadow separates pale items and snow from a bright sky.
  if (!dark) c.filter = "drop-shadow(0 4px 10px rgba(20,60,150,0.6))";
  c.drawImage(renderer.domElement, 0, 0);
  drawFilm(t);
  c.filter = "none";
  if (!showExtra && !ranking && !line.picture) bloom();
  ladder(t);
  portrait(t);
  stamp(t, true);
  label(t);
  priceTag(t);
  search(t);
  translation(t);
  captions(t);
}

// What would come out flat: hacer_video.mjs refuses to make that video.
const flat = [...(main.flat && !film?.item ? [item.id] : []), ...lines.filter((l) => extraOf(l)?.flat && !film?.extras?.[l.extra]).map((l) => l.extra), ...lines.filter((l) => l.picture?.startsWith("user") && !film?.pictures?.[l.picture]).map((l) => l.picture)];
window.info = { seconds, flat: [...new Set(flat)], character: main.flat ? film?.worn?.[0]?.who : character, sky: sky.name, scores: sky.all?.map((s) => `${s.name} ${s.score}`).join(", ") };
window.frame = async (t, quality = 0.93) => { await ready(t); draw(t); return page.toDataURL("image/jpeg", quality).slice(23); };
window.likeness = alike;
window.ready = true;
