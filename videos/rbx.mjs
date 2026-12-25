// Reads what the video needs from Roblox files: models (XML and binary) and meshes.
import zlib from "node:zlib";
import { pedir } from "./red.mjs";

// With `modern`, accessories come in the version current avatars wear: it keeps the glow and materials the classic one loses.
export async function asset(id, modern = false) {
  const res = await pedir(`https://assetdelivery.roblox.com/v1/asset/?id=${id}`, modern ? { headers: { "Roblox-AssetFormat": "avatar_meshpart_accessory" } } : {});
  return Buffer.from(await res.arrayBuffer());
}

export const assetId = (url) => String(url ?? "").match(/(\d+)\s*$/)?.[1];

function lz4(src, size) {
  const out = Buffer.alloc(size);
  let i = 0, o = 0;
  const more = (n) => { if (n === 15) { let b; do n += b = src[i++]; while (b === 255); } return n; };
  while (i < src.length) {
    const token = src[i++];
    const literal = more(token >> 4);
    src.copy(out, o, i, i + literal);
    i += literal; o += literal;
    if (i >= src.length) break;
    const back = src.readUInt16LE(i);
    i += 2;
    for (let n = more(token & 15) + 4; n > 0; n--, o++) out[o] = out[o - back];
  }
  return out;
}

// Binary models: https://dom.rojo.space/binary.html
function readBinary(buf) {
  const classes = new Map(), nodes = new Map();
  let at = 32, roots = [];
  for (;;) {
    const name = buf.toString("latin1", at, at + 4);
    const packed = buf.readUInt32LE(at + 4), size = buf.readUInt32LE(at + 8);
    const body = buf.subarray(at + 16, at + 16 + (packed || size));
    at += 16 + body.length;
    if (name.startsWith("END")) break;
    const d = !packed ? body : body.readUInt32LE(0) === 0xfd2fb528 ? zlib.zstdDecompressSync(body) : lz4(body, size);
    let p = 0;
    const u32 = () => (p += 4, d.readUInt32LE(p - 4));
    const str = () => { const n = u32(); p += n; return d.toString("utf8", p - n, p); };
    const f32 = () => (p += 4, d.readFloatLE(p - 4));
    const woven = (n) => { const v = Array.from({ length: n }, (_, i) => ((d[p + i] << 24) | (d[p + n + i] << 16) | (d[p + 2 * n + i] << 8) | d[p + 3 * n + i]) >>> 0); p += 4 * n; return v; };
    const ints = (n) => woven(n).map((v) => (v >>> 1) ^ -(v & 1));
    const refs = (n) => { let s = 0; return ints(n).map((v) => (s += v)); };
    const bits = new DataView(new ArrayBuffer(4));
    const floats = (n) => woven(n).map((v) => { bits.setUint32(0, ((v >>> 1) | (v << 31)) >>> 0); return bits.getFloat32(0); });
    const zip = (...lists) => lists[0].map((_, i) => lists.map((l) => l[i]));
    if (name === "INST") {
      const id = u32(), type = str(), service = d[p++], ids = refs(u32());
      void service;
      classes.set(id, ids);
      ids.forEach((r) => nodes.set(r, { type, props: {}, children: [] }));
    } else if (name === "PROP") {
      const ids = classes.get(u32()), prop = str(), kind = d[p++], n = ids.length;
      const each = (f) => Array.from({ length: n }, f);
      const read = {
        0x01: () => each(str),
        0x02: () => each(() => d[p++] === 1),
        0x03: () => ints(n),
        0x04: () => floats(n),
        0x0c: () => zip(floats(n), floats(n), floats(n)),
        0x0d: () => zip(floats(n), floats(n)),
        0x0e: () => zip(floats(n), floats(n), floats(n)),
        0x10: () => {
          const turns = each(() => { const k = d[p++]; return k ? k : Array.from({ length: 9 }, f32); });
          return zip(floats(n), floats(n), floats(n)).map((position, i) => ({ position, rotation: axisAligned(turns[i]) }));
        },
        0x12: () => woven(n),
        0x15: () => each(() => Array.from({ length: u32() }, () => ({ time: f32(), value: f32(), spread: f32() }))),
        0x16: () => each(() => Array.from({ length: u32() }, () => { const k = { time: f32(), value: [f32(), f32(), f32()] }; f32(); return k; })),
        0x17: () => each(() => [f32(), f32()]),
        0x1a: () => { const c = [0, 1, 2].map(() => { p += n; return [...d.subarray(p - n, p)].map((v) => v / 255); }); return zip(...c); },
        0x22: () => {
          const source = ints(n), uris = Array.from({ length: u32() }, str);
          let k = 0;
          return source.map((s) => (s === 1 ? uris[k++] : ""));
        },
      }[kind];
      if (read) read().forEach((v, i) => (nodes.get(ids[i]).props[prop] = v));
    } else if (name === "PRNT") {
      p++;
      const n = u32(), children = refs(n), parents = refs(n);
      children.forEach((c, i) => (parents[i] === -1 ? roots : nodes.get(parents[i]).children).push(nodes.get(c)));
    }
  }
  return roots;
}

function axisAligned(k) {
  if (Array.isArray(k)) return k;
  const axis = (i) => { const v = [0, 0, 0]; v[i % 3] = i < 3 ? 1 : -1; return v; };
  const x = axis(Math.floor((k - 1) / 6)), y = axis((k - 1) % 6);
  const z = [x[1] * y[2] - x[2] * y[1], x[2] * y[0] - x[0] * y[2], x[0] * y[1] - x[1] * y[0]];
  return [x[0], y[0], z[0], x[1], y[1], z[1], x[2], y[2], z[2]];
}

function readXml(text) {
  const root = { children: [] }, stack = [root];
  const parts = /<Item class="(\w+)"|<\/Item>|<(\w+) name="([^"]+)"\s*(?:\/>|>([\s\S]*?)<\/\2>)/g;
  for (const [all, type, kind, name, body = ""] of text.matchAll(parts)) {
    if (type) {
      const node = { type, props: {}, children: [] };
      stack.at(-1).children.push(node);
      stack.push(node);
    } else if (all === "</Item>") stack.pop();
    else {
      const get = (k) => Number(body.match(new RegExp(`<${k}>(.*?)</${k}>`))?.[1] ?? 0);
      const numbers = () => body.trim().split(/\s+/).map(Number);
      const groups = (n) => { const v = numbers(); return Array.from({ length: v.length / n }, (_, i) => v.slice(i * n, i * n + n)); };
      stack.at(-1).props[name] = {
        string: () => body, bool: () => body === "true", float: () => Number(body), int: () => Number(body), token: () => Number(body),
        Content: () => body.replace(/<[^>]+>/g, "").replace(/^null$/, "").trim(),
        Vector3: () => [get("X"), get("Y"), get("Z")], Vector2: () => [get("X"), get("Y")],
        Color3: () => (body.includes("<R>") ? [get("R"), get("G"), get("B")] : [16, 8, 0].map((s) => ((Number(body) >> s) & 255) / 255)),
        CoordinateFrame: () => ({ position: [get("X"), get("Y"), get("Z")], rotation: ["00", "01", "02", "10", "11", "12", "20", "21", "22"].map((k) => get(`R${k}`)) }),
        NumberSequence: () => groups(3).map(([time, value, spread]) => ({ time, value, spread })),
        ColorSequence: () => groups(5).map(([time, r, g, b]) => ({ time, value: [r, g, b] })),
        NumberRange: numbers,
      }[kind]?.();
    }
  }
  return root.children;
}

export const readModel = (buf) => (buf.toString("latin1", 0, 8) === "<roblox!" ? readBinary(buf) : readXml(buf.toString("utf8")));

export function* walk(nodes, parent = null) {
  for (const node of nodes) {
    yield { node, parent };
    yield* walk(node.children, node);
  }
}

// Triangles of the most detailed level, as plain lists.
export async function readMesh(buf) {
  const version = buf.toString("latin1", 8, 12), mesh = { position: [], normal: [], uv: [] };
  if (version.startsWith("1.")) {
    const n = buf.toString("latin1").split(/\r?\n/)[2].match(/-?[\d.]+(?:e-?\d+)?/gi).map(Number);
    const k = version === "1.00" ? 0.5 : 1;
    for (let i = 0; i + 8 < n.length; i += 9) {
      mesh.position.push(n[i] * k, n[i + 1] * k, n[i + 2] * k);
      mesh.normal.push(n[i + 3], n[i + 4], n[i + 5]);
      mesh.uv.push(n[i + 6], n[i + 7]);
    }
    return mesh;
  }
  const at = 13, major = Number(version[0]);
  let vertexSize = 40, vertices, faces, start, lods = [];
  if (major >= 6) {
    let p = at;
    let core, table;
    while (p < buf.length) {
      const name = buf.toString("latin1", p, p + 8).replace(/\0/g, ""), kind = buf.readUInt32LE(p + 8), size = buf.readUInt32LE(p + 12);
      if (name === "COREMESH") core = { kind, body: buf.subarray(p + 16, p + 16 + size) };
      if (name === "LODS") table = buf.subarray(p + 16, p + 16 + size);
      p += 16 + size;
    }
    if (table) lods = Array.from({ length: table.readUInt32LE(3) }, (_, i) => table.readUInt32LE(7 + 4 * i));
    if (core.kind === 2) return dracoMesh(core.body.subarray(4), lods);
    buf = core.body;
    vertices = buf.readUInt32LE(0);
    start = 4;
    faces = buf.readUInt32LE(4 + vertices * 40);
    return triangles(buf, start, 40, vertices, start + vertices * 40 + 4, faces, lods);
  }
  const header = buf.readUInt16LE(at);
  if (major === 2) {
    vertexSize = buf[at + 2];
    vertices = buf.readUInt32LE(at + 4);
    faces = buf.readUInt32LE(at + 8);
    return triangles(buf, at + header, vertexSize, vertices, at + header + vertices * vertexSize, faces, lods);
  }
  let count;
  if (major === 3) {
    vertexSize = buf[at + 2];
    count = buf.readUInt16LE(at + 6);
    vertices = buf.readUInt32LE(at + 8);
    faces = buf.readUInt32LE(at + 12);
  } else {
    vertices = buf.readUInt32LE(at + 4);
    faces = buf.readUInt32LE(at + 8);
    count = buf.readUInt16LE(at + 12);
    if (buf.readUInt16LE(at + 14) > 0) start = vertices * 8; // bone weights sit between vertices and faces
  }
  const facesAt = at + header + vertices * vertexSize + (start ?? 0);
  lods = Array.from({ length: count }, (_, i) => buf.readUInt32LE(facesAt + faces * 12 + 4 * i));
  return triangles(buf, at + header, vertexSize, vertices, facesAt, faces, lods);
}

function triangles(buf, vertexAt, size, vertices, facesAt, faces, lods) {
  const mesh = { position: [], normal: [], uv: [] };
  const last = lods.length > 1 && lods[1] > 0 ? lods[1] : faces;
  for (let i = 0; i < last * 3; i++) {
    const p = vertexAt + size * buf.readUInt32LE(facesAt + 4 * i);
    const v = Array.from({ length: 8 }, (_, k) => buf.readFloatLE(p + 4 * k));
    mesh.position.push(v[0], v[1], v[2]);
    mesh.normal.push(v[3], v[4], v[5]);
    mesh.uv.push(v[6], 1 - v[7]);
  }
  return mesh;
}

async function dracoMesh(body, lods) {
  const { default: draco3d } = await import("draco3d");
  const draco = await draco3d.createDecoderModule({});
  const decoder = new draco.Decoder(), data = new draco.Mesh();
  const status = decoder.DecodeArrayToMesh(new Int8Array(body), body.length, data);
  if (!status.ok()) throw new Error(`draco: ${status.error_msg()}`);
  const read = (type, width) => {
    const attribute = decoder.GetAttribute(data, decoder.GetAttributeId(data, type));
    const list = new draco.DracoFloat32Array();
    decoder.GetAttributeFloatForAllPoints(data, attribute, list);
    return (i) => Array.from({ length: width }, (_, k) => list.GetValue(i * width + k));
  };
  const position = read(draco.POSITION, 3), normal = read(draco.NORMAL, 3), uv = read(draco.TEX_COORD, 2);
  const mesh = { position: [], normal: [], uv: [] }, corner = new draco.DracoInt32Array();
  const last = lods.length > 1 && lods[1] > 0 ? lods[1] : data.num_faces();
  for (let f = 0; f < last; f++) {
    decoder.GetFaceFromMesh(data, f, corner);
    for (let k = 0; k < 3; k++) {
      const i = corner.GetValue(k), [u, v] = uv(i);
      mesh.position.push(...position(i));
      mesh.normal.push(...normal(i));
      mesh.uv.push(u, 1 - v);
    }
  }
  return mesh;
}
