// Looks up the true facts of one item: node historia.mjs id tipo datos.json   (tipo: new, returning or limited)
//
// Where each fact comes from:
//   Roblox catalog (official): name, description, price, cheapest resale, copies, date, favorites, the gift named in the description.
//   Roblox wiki (written by fans): only dated tables and the family of the item, and only when the page's
//   id and price match the catalog. If they don't match, or there is no page, the story does without them.
import { readFile, writeFile } from "node:fs/promises";
import { catalogo as catalog, catalogoVarios, json as get } from "./red.mjs";

const [id, kind, file] = process.argv.slice(2);
const wiki = async (title) => (await wikiPages([title]))[0] ?? null;
async function wikiPages(titles) {
  const q = new URLSearchParams({ action: "query", prop: "revisions", rvprop: "content", rvslots: "main", format: "json", formatversion: "2", redirects: "1", titles: titles.join("|") });
  try {
    const { query } = await get(`https://roblox.fandom.com/api.php?${q}`, {}, { espejo: false });
    return query.pages.map((p) => p.revisions?.[0].slots.main.content).filter(Boolean);
  } catch (e) {
    console.log(`Wiki: ${e.message}. The story goes on with the catalog only.`);
    return [];
  }
}
const field = (page, name) => page.match(new RegExp(`\\|\\s*${name}\\s*=\\s*([^\\n|}]*)`))?.[1].trim();
const amount = (s) => Number(String(s ?? "").replace(/\D/g, ""));
const today = new Date().toISOString().slice(0, 10);
const day = (s) => { const d = new Date(`${s} UTC`); return Number.isNaN(+d) ? null : d.toISOString().slice(0, 10); };
const days = (a, b) => (new Date(b) - new Date(a)) / 864e5;

// The family of the item. The fan wiki only says which items belong to it; names, dates, prices and copies are the official ones.
async function relatives(series, page) {
  const others = /similar|other|shard|shade|cancel|related|see also|gallery|ugc|bundle|trivia/i, titles = new Set();
  let skip = 0;
  for (const line of page.split("\n")) {
    const [, marks, title] = line.match(/^(=+)\s*(.*?)\s*=+\s*$/) ?? [];
    if (marks && (!skip || marks.length <= skip)) skip = others.test(title) ? marks.length : 0;
    const name = !skip && line.match(/^\*\s*\[\[catalog:([^|\]]+)/i)?.[1];
    if (name) titles.add(name.replaceAll("_", " ").trim());
  }
  const list = [...titles].slice(0, 50), pages = await wikiPages(list.map((t) => `Catalog:${t}`));
  const ids = new Set([Number(id), ...pages.map((p) => amount(field(p, "id"))).filter(Boolean)]);
  const items = [], official = await catalogoVarios([...ids]).catch((e) => { console.log(`Family: ${e.message}`); return []; });
  // Without every member there is no ranking.
  const complete = titles.size <= 50 && pages.length === list.length && pages.every((p) => amount(field(p, "id"))) && official.length === ids.size;
  for (const x of official) {
    if (x.creatorName !== "Roblox" || x.assetType !== found.assetType) continue;
    const limited = x.itemRestrictions.length > 0, resale = x.lowestResalePrice;
    const now = limited ? (x.hasResellers && resale > 0 && resale < 1e9 ? resale : null) : x.price > 0 && !x.isOffSale && !/off\s*sale/i.test(x.priceStatus ?? "") ? x.price : null;
    items.push({ id: x.id, name: x.name.trim(), created: x.itemCreatedUtc.slice(0, 10), now, copies: limited ? x.totalQuantity : null });
  }
  items.sort((a, b) => a.created.localeCompare(b.created));
  const [first] = items, start = day(field(page, "first"));
  // The oldest one must be the one the wiki calls the first, and clearly older than this item.
  if (!first || first.id === Number(id) || !start || Math.abs(days(start, first.created)) >= 8 || days(first.created, item.created) < 365) return undefined;
  const result = { title: series.replace(/ \(series\)$/, ""), id: first.id, name: first.name, year: Number(first.created.slice(0, 4)), lowestPrice: first.now };
  const priced = items.filter((x) => x.now).sort((a, b) => a.now - b.now || a.created.localeCompare(b.created));
  // Its place among them only counts when every member could be checked.
  if (!complete || priced.length < 4 || !priced.some((x) => x.id === Number(id))) return result;
  const used = [first.id, Number(id)], top = priced.at(-1);
  if (!used.includes(top.id)) { result.top = top; used.push(top.id); }
  const rare = items.filter((x) => x.copies > 0 && x.copies <= 1000 && !used.includes(x.id)).sort((a, b) => a.copies - b.copies)[0];
  if (rare) result.rare = rare;
  return { ...result, ranking: priced };
}

const found = await catalog(id);
const item = { id: Number(id), name: found.name.trim(), description: found.description, price: found.price, created: found.itemCreatedUtc.slice(0, 10), favorites: found.favoriteCount, type: found.assetType };
if (kind === "limited") Object.assign(item, { lowestPrice: found.lowestResalePrice || found.lowestPrice, quantity: found.totalQuantity });
const facts = {};

// Official description, only when it is short and can be read aloud.
const clean = found.description.replace(/\s*This (avatar )?item (came|was)[^.]*\./g, "").split(/\s*\n+\s*/).filter(Boolean).map((l) => (/[.,?!]$/.test(l) ? l : `${l}.`)).join(" ");
if (/^[A-Za-z][A-Za-z ,.?!'’-]*$/.test(clean) && clean.split(" ").length <= 16) facts.quote = clean;

const gift = found.description.match(/came out of the (.+?) on ([A-Z][a-z]+ \d+)(?:st|nd|rd|th)?, (\d{4})/);
if (gift) facts.gift = { date: day(`${gift[2]}, ${gift[3]}`) };

const page = await wiki(`Catalog:${item.name}`);
const same = page && amount(field(page, "id")) === item.id && (!amount(field(page, "original price")) || amount(field(page, "original price")) === item.price || kind === "limited");
if (same) {
  const table = page.match(/Release history[\s\S]*?\{\{Availability history([\s\S]*?)\}\}/)?.[1] ?? "";
  const sales = [];
  let place = "";
  for (let n = 1; n < 20; n++) {
    const k = n === 1 ? "" : n;
    place = field(table, `location${k}`) ?? place;
    const from = day(field(table, `from${k}`));
    if (!from) break;
    sales.push({ place, from, until: day(field(table, `until${k}`)) });
  }
  // When it went on sale. The catalog only gives the day Roblox made the item, sometimes years before (Frozen Horns of
  // the Frigid Planes: made in 2012, sold in 2017), so a year is told only when both sources agree on it.
  const [out] = sales, intro = day(page.match(/published in the \[\[(?:marketplace|catalog|avatar shop)[^\]]*\]\][^.]*? on \[*([A-Z][a-z]+ \d+, \d{4})/i)?.[1]);
  if (out && out.from.slice(0, 4) === item.created.slice(0, 4) && (!intro || intro.slice(0, 4) === out.from.slice(0, 4))) item.released = out.from;
  // The same for the original price: the catalog's and the wiki's must be equal.
  if (amount(field(page, "original price")) === item.price) item.priceChecked = true;
  const shop = sales.filter((s) => s.place === "marketplace"), last = shop.at(-1);
  if (kind === "returning" && last && days(last.from, today) < 10) {
    // "First time on sale" needs both: the official description says gift, and the table has a single sale.
    if (shop.length === 1 && facts.gift && sales.every((s) => s === last || ["opened", "gift"].includes(s.place))) facts.firstSale = last.from;
    else if (shop.length > 1 && shop.at(-2).until && days(shop.at(-2).until, today) > 365) facts.lastSale = shop.at(-2).until;
  }
  const box = facts.gift && page.match(/came out (?:of|from) (?:the )?\[\[Catalog:([^|\]]+)/i)?.[1];
  const boxPage = box && (await wiki(`Catalog:${box}`));
  if (boxPage) {
    const boxItem = await catalog(amount(field(boxPage, "id"))).catch(() => null);
    if (boxItem?.creatorName === "Roblox" && boxItem.description.includes(item.name)) facts.gift.id = boxItem.id;
  }
  const series = page.match(/\[\[([^|\]]+ \(series\))/)?.[1], family = series && (await wiki(series));
  if (family) facts.family = await relatives(series, family);
}
// How to call it and a line of its story, checked by hand, for hats picked by hand.
const note = JSON.parse(await readFile(new URL("notas.json", import.meta.url)))[id];
if (note) facts.note = note;
if (note?.released) item.released = note.released;
if (!item.released) console.log("Without a confirmed release date: no year is said.");
await writeFile(file, JSON.stringify({ today, kind, item, facts, wiki: Boolean(same) }, null, 1));
console.log(item.name, "| wiki:", Boolean(same), "|", JSON.stringify(facts));
