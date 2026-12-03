import { randomUUID } from "node:crypto";
import { mkdir, readFile, writeFile } from "node:fs/promises";
import { setTimeout as delay } from "node:timers/promises";

const HOUR = 60 * 60 * 1000;
const PLACE_ID = "114156549404224";
const GROUP_ID = "34400714";
const CLOUD = "https://apis.roblox.com/assets/v1/";
const ASSET_THUMBNAILS = "https://thumbnails.roblox.com/v1/assets";
const SOURCE = new URL("./thumbnail/", import.meta.url);
const ARTIFACTS = new URL("./thumbnail-artifacts/", import.meta.url);
const LANA = /\blana['’]?s\s+life\b/i;
const EVENT_PRIZE = /\b(?:event\s+(?:prize|reward)|(?:prize|reward|earn|obtain|unlock|win)\b[^.!?]*\bevent\b)/i;

export function dailyMediaEnabled() {
  return process.env.DAILY_THUMBNAIL === "on" || process.env.DAILY_ICON === "on";
}

// Conserva las señales de catálogo que se necesitan para elegir y rotular los objetos.
export function thumbnailItemFlags(item) {
  const tags = [item.taxonomyTags, item.itemStatus].filter(Array.isArray).flat();
  const text = [item.name, item.description, ...tags].filter((value) => typeof value === "string").join(" ");
  return {
    ...(item.lanasLife || LANA.test(text) ? { lanasLife: true } : {}),
    ...(item.eventPrize || EVENT_PRIZE.test(text) ? { eventPrize: true } : {}),
  };
}

function recentAccessories(state, isAccessory, now, maxAge) {
  return Object.entries(state.known ?? {})
    .filter(([id, item]) => {
      if (!/^\d+$/.test(id) || !item || (item.itemType != null && item.itemType !== "Asset")) return false;
      if (item.upcoming || item.nonAccessory || item.loosePiece || item.skippedAsOld || item.purged) return false;
      if (!Number.isFinite(item.firstSeenAt) || item.firstSeenAt <= now - maxAge || item.firstSeenAt > now) return false;
      return isAccessory(item) && !thumbnailItemFlags(item).lanasLife;
    })
    .map(([id, item]) => ({ ...item, id }));
}

function newestFirst(a, b) {
  return b.firstSeenAt - a.firstSeenAt || a.id.localeCompare(b.id);
}

function onSale(item) {
  return item.forSale === true || item.forSale === "inferred";
}

function thumbnailOrder(a, b) {
  if (onSale(a) !== onSale(b)) return Number(onSale(b)) - Number(onSale(a));
  if (onSale(a) && a.price !== b.price) {
    const difference = (b.price ?? -1) - (a.price ?? -1);
    if (difference) return difference;
  }
  return newestFirst(a, b);
}

async function request(url, options) {
  const res = await fetch(url, { signal: AbortSignal.timeout(10_000), ...options });
  if (!res.ok) {
    const data = await res.json().catch(() => null);
    const message = data?.message ?? data?.errors?.[0]?.message;
    throw new Error(`${options?.method ?? "GET"} ${new URL(url).pathname}: HTTP ${res.status}${message ? ` ${message}` : ""}`);
  }
  return res;
}

async function officialImages(items, loadImage) {
  const url = new URL(ASSET_THUMBNAILS);
  url.search = new URLSearchParams({
    assetIds: items.map(({ id }) => id).join(","),
    size: "420x420",
    format: "Png",
    isCircular: "false",
  });
  const { data } = await (await request(url)).json();
  const byId = new Map(data?.map((entry) => [String(entry.targetId), entry]));
  const images = items.map(({ id }) => {
    const entry = byId.get(id);
    if (entry?.state !== "Completed" || !entry.imageUrl) {
      throw new Error(`Miniatura de ${id} aún no disponible (${entry?.state ?? "sin respuesta"}).`);
    }
    return entry.imageUrl;
  });
  return Promise.all(images.map(async (imageUrl) => loadImage(Buffer.from(await (await request(imageUrl)).arrayBuffer()))));
}

function drawContained(ctx, image, box) {
  const scale = Math.min(box.width / image.width, box.height / image.height);
  const width = image.width * scale;
  const height = image.height * scale;
  ctx.drawImage(image, box.x + (box.width - width) / 2, box.y + (box.height - height) / 2, width, height);
}

function checkBox(box) {
  if (!box || ![box.x, box.y, box.width, box.height].every(Number.isFinite) || box.width <= 0 || box.height <= 0) {
    throw new Error("La especificación debe definir una caja con x, y, width y height válidos.");
  }
}

function splitName(ctx, words, width) {
  const lines = [];
  let line = "";
  for (const word of words) {
    const next = line ? `${line} ${word}` : word;
    if (line && ctx.measureText(next).width > width) {
      lines.push(line);
      line = word;
    } else {
      line = next;
    }
  }
  return [...lines, line];
}

function drawName(ctx, name, box) {
  const { width, height, maxFontSize, minFontSize, color, lineHeight = 1 } = box;
  const words = name.trim().toUpperCase().split(/\s+/);
  ctx.fillStyle = color;
  ctx.textAlign = "center";
  ctx.textBaseline = "middle";
  for (let size = maxFontSize; size >= minFontSize; size -= 1) {
    ctx.font = `${size}px "Daily Black"`;
    const lines = splitName(ctx, words, width);
    const spacing = size * lineHeight;
    if (lines.length <= 2 && size + (lines.length - 1) * spacing <= height &&
        lines.every((line) => ctx.measureText(line).width <= width)) {
      lines.forEach((line, index) => ctx.fillText(line, box.x + width / 2,
        box.y + height / 2 + (index - (lines.length - 1) / 2) * spacing));
      return;
    }
  }

  // Un nombre que no cabe al tamaño mínimo conserva el texto que entra y termina con puntos suspensivos.
  const characters = Array.from(words.join(" "));
  const lineCapacity = height >= minFontSize * (1 + lineHeight) ? 2 : 1;
  const lines = [];
  for (let row = 0; row < lineCapacity; row++) {
    let line = "";
    while (characters.length > 0) {
      const next = line + characters[0];
      const suffix = row === lineCapacity - 1 && characters.length > 1 ? "…" : "";
      if (ctx.measureText(next + suffix).width > width) break;
      line += characters.shift();
    }
    lines.push(line.trim());
    if (characters.length === 0) break;
  }
  if (characters.length > 0) lines[lines.length - 1] += "…";
  lines.forEach((line, index) => ctx.fillText(line, box.x + width / 2,
    box.y + height / 2 + (index - (lines.length - 1) / 2) * minFontSize * lineHeight));
}

function drawPrice(ctx, item, icon, box) {
  const hasPrice = onSale(item) && Number.isFinite(item.price);
  const label = hasPrice ? item.price.toLocaleString("en-US")
    : thumbnailItemFlags(item).eventPrize ? "Event prize" : "Off sale";
  ctx.font = `${box.fontSize}px "Daily Bold"`;
  ctx.fillStyle = box.color;
  ctx.textAlign = "left";
  ctx.textBaseline = "middle";
  const iconWidth = hasPrice ? box.iconSize + box.gap : 0;
  const textWidth = Math.min(ctx.measureText(label).width, box.width - iconWidth);
  const left = box.x + (box.width - textWidth - iconWidth) / 2;
  const middle = box.y + box.height / 2;
  if (hasPrice) ctx.drawImage(icon, left, middle - box.iconSize / 2, box.iconSize, box.iconSize);
  ctx.fillText(label, left + iconWidth, middle, textWidth);
}

async function renderThumbnail(items) {
  const spec = JSON.parse(await readFile(new URL("daily_spec.json", SOURCE), "utf8"));
  if (!Array.isArray(spec.slots) || spec.slots.length !== 3) {
    throw new Error("daily_spec.json debe definir las tres vitrinas en slots.");
  }
  for (const { image, name, price } of spec.slots) {
    [image, name, price].forEach(checkBox);
    if (!(name.maxFontSize >= name.minFontSize && name.minFontSize > 0 && name.color &&
          price.fontSize > 0 && price.iconSize > 0 && price.gap >= 0 &&
          price.iconSize + price.gap < price.width && price.color)) {
      throw new Error("daily_spec.json no define todas las reglas de texto y precio.");
    }
  }
  const { createCanvas, loadImage, GlobalFonts } = await import("@napi-rs/canvas");
  const [bold, black, template, robux] = await Promise.all([
    readFile(new URL("SourceSans3-Bold.ttf", SOURCE)),
    readFile(new URL("SourceSans3-Black.ttf", SOURCE)),
    readFile(new URL("daily_template.png", SOURCE)).then(loadImage),
    readFile(new URL("robux_hex_40.png", SOURCE)).then(loadImage),
  ]);
  if (!GlobalFonts.register(bold, "Daily Bold") || !GlobalFonts.register(black, "Daily Black")) {
    throw new Error("No se pudieron registrar las fuentes Source Sans 3.");
  }
  if (template.width !== 1920 || template.height !== 1080) throw new Error("La plantilla debe medir 1920 × 1080.");
  const images = await officialImages(items, loadImage);
  const canvas = createCanvas(template.width, template.height);
  const ctx = canvas.getContext("2d");
  ctx.drawImage(template, 0, 0);
  for (const [index, slot] of spec.slots.entries()) {
    drawContained(ctx, images[index], slot.image);
    drawName(ctx, items[index].name, slot.name);
    drawPrice(ctx, items[index], robux, slot.price);
  }
  return canvas.encode("png");
}

async function renderIcon(item) {
  const spec = JSON.parse(await readFile(new URL("icon_spec.json", SOURCE), "utf8"));
  checkBox(spec.item);
  const { createCanvas, loadImage } = await import("@napi-rs/canvas");
  const [background, overlay] = await Promise.all([
    readFile(new URL("icon_background.png", SOURCE)).then(loadImage),
    readFile(new URL("icon_overlay.png", SOURCE)).then(loadImage),
  ]);
  if (background.width !== background.height || background.width !== overlay.width || background.height !== overlay.height) {
    throw new Error("El fondo y la capa superior del icono deben ser cuadrados y del mismo tamaño.");
  }
  const [image] = await officialImages([item], loadImage);
  const canvas = createCanvas(background.width, background.height);
  const ctx = canvas.getContext("2d");
  ctx.drawImage(background, 0, 0);
  drawContained(ctx, image, spec.item);
  ctx.drawImage(overlay, 0, 0);
  return canvas.encode("png");
}

// Open Cloud requiere application/json para la parte request y image/png para fileContent.
function multipart(payload, png) {
  const boundary = randomUUID();
  const parts = [Buffer.from(`--${boundary}\r\nContent-Disposition: form-data; name="request"\r\n` +
    `Content-Type: application/json\r\n\r\n${JSON.stringify(payload)}\r\n`)];
  if (png) {
    parts.push(Buffer.from(`--${boundary}\r\nContent-Disposition: form-data; name="fileContent"; filename="image.png"\r\n` +
      "Content-Type: image/png\r\n\r\n"), png, Buffer.from("\r\n"));
  }
  parts.push(Buffer.from(`--${boundary}--\r\n`));
  return {
    headers: { "Content-Type": `multipart/form-data; boundary=${boundary}` },
    body: Buffer.concat(parts),
  };
}

async function cloudRequest(apiKey, path, { method, payload, png } = {}) {
  const form = payload ? multipart(payload, png) : {};
  const res = await request(new URL(path, CLOUD), {
    method,
    ...form,
    redirect: "error",
    headers: { "x-api-key": apiKey, ...form.headers },
  });
  return res.status === 204 ? {} : res.json();
}

function operationPath(path) {
  if (typeof path !== "string" || !/^operations\/[\w-]+$/.test(path)) {
    throw new Error("Open Cloud no devolvió una ruta de operación válida.");
  }
  return path;
}

async function pollOperation(apiKey, path) {
  for (let attempt = 0; attempt < 3; attempt++) {
    if (attempt > 0) await delay(1200);
    const operation = await cloudRequest(apiKey, path);
    if (operation.done) return operation;
  }
  throw new Error(`Operación ${path} todavía pendiente. Se retomará en la próxima corrida.`);
}

function assetId(value) {
  if ((typeof value === "string" && /^\d+$/.test(value)) || (Number.isSafeInteger(value) && value > 0)) {
    return String(value);
  }
  throw new Error("Open Cloud no devolvió un ID de asset válido.");
}

function assetPath(id) {
  return id == null ? "" : `assets/${id}`;
}

async function getImageId(settings, media, pending) {
  if (pending.operation) {
    const result = await pollOperation(settings.apiKey, pending.operation);
    if (result.error) {
      delete media.pending;
      await settings.save();
      throw new Error(result.error.message ?? "Roblox rechazó la creación de la imagen.");
    }
    pending.assetId = assetId(result.response?.assetId);
    pending.moderation = result.response?.moderationResult?.moderationState;
    delete pending.operation;
    await settings.save();
  } else if (pending.moderation === "Reviewing") {
    const asset = await cloudRequest(settings.apiKey, assetPath(pending.assetId));
    pending.moderation = asset.moderationResult?.moderationState;
  }
  if (pending.moderation === "Rejected") {
    pending.rejected = true;
    await settings.save();
    throw new Error(`Roblox rechazó la imagen ${pending.assetId} en moderación.`);
  }
  if (pending.moderation === "Reviewing") {
    throw new Error(`La imagen ${pending.assetId} sigue en moderación. Se usará el mismo asset en la próxima corrida.`);
  }
}

async function getPlaceMedia(apiKey, field) {
  const metadata = await cloudRequest(apiKey, `assets/${PLACE_ID}?readMask=${field}`);
  if (field === "previews") {
    const previews = metadata.previews ?? [];
    if (!Array.isArray(previews)) throw new Error("Open Cloud devolvió una lista de previews inválida.");
    return previews;
  }
  const icon = metadata.icon ?? "";
  if (icon !== "" && (typeof icon !== "string" || !/^assets\/\d+$/.test(icon))) {
    throw new Error("Open Cloud devolvió un icono inválido.");
  }
  return icon;
}

function desiredMedia(field, current, previousId, pending) {
  const image = assetPath(pending.assetId);
  if (field === "icon") return image;
  const oldImage = assetPath(previousId);
  const remaining = current.filter(({ asset }) => asset !== image && (!oldImage || asset !== oldImage));
  return [{ asset: image, altText: "JUST DROPPED — New Roblox accessories" }, ...remaining];
}

function isApplied(field, current, previousId, pending) {
  const image = assetPath(pending.assetId);
  if (field === "icon") return current === image;
  const oldImage = assetPath(previousId);
  return current[0]?.asset === image &&
    !current.slice(1).some(({ asset }) => asset === image || (oldImage && asset === oldImage));
}

async function finishUpdate(settings, media, pending) {
  media.lastUpdatedAt = Date.now();
  if (pending.restore) {
    delete media.assetId;
  } else {
    media.selection = pending.selection;
    media.assetId = pending.assetId;
    if (pending.dropAt) media.publishedDropAt = pending.dropAt;
  }
  delete media.pending;
  await settings.save();
  console.log(`${settings.label} ${pending.restore ? "Icono base restaurado." : `Actualizado con el asset ${pending.assetId}.`}`);
}

async function finishPatch(settings, media, pending) {
  const result = await pollOperation(settings.apiKey, pending.patchOperation);
  if (result.error) {
    delete pending.patchOperation;
    await settings.save();
    throw new Error(result.error.message ?? "Roblox no pudo actualizar el place.");
  }
  await finishUpdate(settings, media, pending);
}

async function publishMedia(settings, media, field, candidate) {
  let pending = media.pending;
  if (pending?.patchOperation) {
    await finishPatch(settings, media, pending);
    return;
  }
  // Comprueba si Roblox aplicó un PATCH cuya respuesta se perdió antes de reemplazar el pendiente.
  if (pending?.patchStarted && pending.selection !== candidate?.selection) {
    const current = await getPlaceMedia(settings.apiKey, field);
    if (isApplied(field, current, media.assetId, pending)) {
      await finishUpdate(settings, media, pending);
      return;
    }
    if (!candidate) {
      delete media.pending;
      await settings.save();
    }
  }
  if (!candidate) return;
  if (pending?.selection !== candidate.selection) {
    pending = { selection: candidate.selection, dropAt: candidate.dropAt };
    if (candidate.restore) {
      pending.restore = true;
      pending.assetId = media.baseAssetId;
    } else {
      const png = await candidate.render();
      const result = await cloudRequest(settings.apiKey, "assets", {
        method: "POST",
        payload: {
          assetType: "Image",
          displayName: candidate.title,
          description: `${candidate.title} · Roblox Catalog Watcher`,
          creationContext: { creator: { groupId: GROUP_ID }, assetPrivacy: "OpenUse" },
        },
        png,
      });
      pending.operation = operationPath(result.path);
    }
    media.pending = pending;
    await settings.save();
  }
  if (pending.rejected) return;
  if (!pending.restore) await getImageId(settings, media, pending);
  const current = await getPlaceMedia(settings.apiKey, field);
  if (field === "icon" && !Object.hasOwn(media, "baseAssetId")) {
    media.baseAssetId = current ? current.slice("assets/".length) : null;
    await settings.save();
  }
  if (isApplied(field, current, media.assetId, pending)) {
    await finishUpdate(settings, media, pending);
    return;
  }
  pending.patchStarted = true;
  await settings.save();
  const result = await cloudRequest(settings.apiKey, `assets/${PLACE_ID}?updateMask=${field}`, {
    method: "PATCH",
    payload: { assetId: PLACE_ID, [field]: desiredMedia(field, current, media.assetId, pending) },
  });
  if (result.error) throw new Error(result.error.message ?? "Roblox no pudo actualizar el place.");
  if (result.path?.startsWith("operations/") && !result.done) {
    pending.patchOperation = operationPath(result.path);
    await settings.save();
    await finishPatch(settings, media, pending);
    return;
  }
  await finishUpdate(settings, media, pending);
}

function due(media, selection, now, interval) {
  return media.selection !== selection && now - (media.lastUpdatedAt ?? 0) >= interval;
}

async function saveArtifact(settings, media, candidate, filename) {
  const png = await candidate.render();
  await mkdir(ARTIFACTS, { recursive: true });
  await writeFile(new URL(filename, ARTIFACTS), png);
  media.dryRun = {
    selection: candidate.selection,
    lastUpdatedAt: Date.now(),
    ...(candidate.dropAt ? { publishedDropAt: candidate.dropAt } : {}),
  };
  await settings.save();
  console.log(`${settings.label} PNG de prueba guardado en thumbnail-artifacts/${filename}.`);
}

async function updateThumbnail(state, settings, isAccessory, now) {
  const items = recentAccessories(state, isAccessory, now, 7 * 24 * HOUR).sort(thumbnailOrder).slice(0, 3);
  const media = state.dailyThumb ?? {};
  const selection = items.map(({ id }) => id).join(",");
  const history = settings.dryRun ? media.dryRun ?? {} : media;
  const candidate = items.length === 3 && due(history, selection, now, 20 * HOUR)
    ? { selection, title: "JUST DROPPED", render: () => renderThumbnail(items) }
    : null;
  if (!candidate && (settings.dryRun || !media.pending)) return;
  state.dailyThumb = media;
  if (settings.dryRun) {
    await saveArtifact(settings, media, candidate, "daily-thumbnail.png");
  } else {
    await publishMedia(settings, media, "previews", candidate);
  }
}

async function updateIcon(state, settings, isAccessory, minPrice, now) {
  const [item] = recentAccessories(state, isAccessory, now, 48 * HOUR)
    .filter((entry) => (onSale(entry) && entry.price >= minPrice) || entry.isLimited || entry.isLimitedUnique)
    .sort(newestFirst);
  const media = state.dailyIcon ?? {};
  const history = settings.dryRun ? media.dryRun ?? {} : media;
  let candidate = item && due(history, item.id, now, 6 * HOUR) && item.firstSeenAt >= (history.publishedDropAt ?? 0)
    ? { selection: item.id, dropAt: item.firstSeenAt, title: "NEW!", render: () => renderIcon(item) }
    : null;

  if (settings.dryRun) {
    if (candidate) {
      state.dailyIcon = media;
      await saveArtifact(settings, media, candidate, "daily-icon.png");
    }
    return;
  }

  if (!item && !media.assetId && !media.pending) return;
  state.dailyIcon = media;
  if (item && item.firstSeenAt > (media.lastDropAt ?? 0)) {
    media.lastDropAt = item.firstSeenAt;
    await settings.save();
  }
  if (!item && media.assetId && Object.hasOwn(media, "baseAssetId") &&
      now - (media.lastDropAt ?? media.publishedDropAt) >= 48 * HOUR &&
      now - media.lastUpdatedAt >= 6 * HOUR) {
    candidate = { selection: "base", restore: true };
  }
  await publishMedia(settings, media, "icon", candidate);
}

export async function updateDailyMedia(state, { apiKey, save, isAccessory, minPrice }) {
  const now = Date.now();
  const common = { apiKey, save, dryRun: process.env.DAILY_THUMBNAIL_DRY_RUN === "true" };
  if (process.env.DAILY_THUMBNAIL === "on") {
    try {
      await updateThumbnail(state, { ...common, label: "[Thumb]" }, isAccessory, now);
    } catch (err) {
      console.error("[Thumb]", err.message);
    }
  }
  if (process.env.DAILY_ICON === "on") {
    try {
      await updateIcon(state, { ...common, label: "[Icon]" }, isAccessory, minPrice, now);
    } catch (err) {
      console.error("[Icon]", err.message);
    }
  }
}
