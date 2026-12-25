// Looks up the true facts of one item: node historia.mjs id tipo datos.json   (tipo: new, returning or limited)
//
// Where each fact comes from:
//   Roblox catalog (official): name, description, price, cheapest resale, copies, date, favorites, the gift named in the description.
//   Roblox wiki (written by fans): only dated tables and the family of the item, and only when the page's
//   id and price match the catalog. If they don't match, or there is no page, the story does without them.
import { writeFile } from "node:fs/promises";
import { catalogo as catalog, json as get } from "./red.mjs";

const [id, kind, file] = process.argv.slice(2);
async function wiki(title) {
  const q = new URLSearchParams({ action: "query", prop: "revisions", rvprop: "content", rvslots: "main", format: "json", formatversion: "2", redirects: "1", titles: title });
  try {
    const { query } = await get(`https://roblox.fandom.com/api.php?${q}`, {}, { espejo: false });
    return query.pages[0].revisions?.[0].slots.main.content ?? null;
  } catch (e) {
    console.log(`Wiki: ${e.message}. The story goes on with the catalog only.`);
    return null;
  }
}
const field = (page, name) => page.match(new RegExp(`\\|\\s*${name}\\s*=\\s*([^\\n|}]*)`))?.[1].trim();
const amount = (s) => Number(String(s ?? "").replace(/\D/g, ""));
const today = new Date().toISOString().slice(0, 10);
const day = (s) => { const d = new Date(`${s} UTC`); return Number.isNaN(+d) ? null : d.toISOString().slice(0, 10); };
const days = (a, b) => (new Date(b) - new Date(a)) / 864e5;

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
  // The first item of its family, checked against the catalog's own date.
  const series = page.match(/\[\[([^|\]]+ \(series\))/)?.[1], family = series && (await wiki(series)), first = family && day(field(family, "first"));
  if (first && days(first, item.created) > 365) {
    const names = [...new Set([...family.matchAll(/^\*\s*\[\[catalog:([^|\]]+)/gim)].map((m) => m[1].replaceAll("_", " ")))].slice(0, 8);
    for (const name of names) {
      const p = await wiki(`Catalog:${name}`), x = p && (await catalog(amount(field(p, "id"))).catch(() => null));
      if (x?.creatorName === "Roblox" && Math.abs(days(first, x.itemCreatedUtc)) < 8) {
        facts.family = { id: x.id, name: x.name.trim(), year: Number(first.slice(0, 4)), lowestPrice: x.itemRestrictions.length ? x.lowestResalePrice : null };
        break;
      }
    }
  }
}
await writeFile(file, JSON.stringify({ today, kind, item, facts, wiki: Boolean(same) }, null, 1));
console.log(item.name, "| wiki:", Boolean(same), "|", JSON.stringify(facts));
