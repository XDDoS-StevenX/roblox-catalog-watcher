const CHECK_INTERVAL_MS = 20 * 60 * 1000;
const REQUEST_TIMEOUT_MS = 10_000;
const MAX_SEEN = 300;

// Palabras clave para YouTube. Del DevForum se avisan todos los anuncios.
const YOUTUBE_KEYWORDS = [
  "sale", "black friday", "cyber monday", "deal", "% off", "discount",
  "limited", "event", "holiday", "avatar", "marketplace", "ugc", "bundle",
];
const keywordPatterns = YOUTUBE_KEYWORDS.map((word) => word.replace(/[.*+?^${}()|[\]\\]/g, "\\$&"));
const YOUTUBE_KEYWORD_PATTERN = new RegExp(`(?<![a-z])(?:${keywordPatterns.join("|")})s?\\b`, "i");
const SALE_TITLE_PATTERN = /\b(?:sales?|black\s+friday)\b/i;

const SOURCES = [
  {
    key: "youtube",
    name: "Roblox en YouTube",
    url: "https://www.youtube.com/feeds/videos.xml?channel_id=UCjiPEaapiHbJMoAdi_L8fNA",
    root: "feed",
    entry: "entry",
  },
  {
    key: "devforum",
    name: "Roblox DevForum",
    url: "https://devforum.roblox.com/c/updates/announcements/36.rss",
    root: "rss",
    entry: "item",
  },
];

const XML_ENTITIES = { amp: "&", lt: "<", gt: ">", quot: '"', apos: "'" };

function xmlText(value = "") {
  return value.replace(/<!\[CDATA\[([\s\S]*?)\]\]>|&(#x[\da-f]+|#\d+|amp|lt|gt|quot|apos);/gi, (match, cdata, entity) => {
    if (cdata !== undefined) return cdata;
    if (entity[0] !== "#") return XML_ENTITIES[entity] ?? match;
    const hex = entity[1].toLowerCase() === "x";
    const point = Number.parseInt(entity.slice(hex ? 2 : 1), hex ? 16 : 10);
    return point <= 0x10ffff ? String.fromCodePoint(point) : match;
  }).trim();
}

function tagText(xml, tag) {
  const pattern = new RegExp(`<${tag}(?:\\s[^>]*)?>([\\s\\S]*?)</${tag}\\s*>`);
  return xmlText(xml.match(pattern)?.[1]);
}

function parseFeed(xml, source) {
  const { entry, root, key } = source;
  const atom = key === "youtube";
  const rootPattern = new RegExp(`<${root}(?:\\s[^>]*)?>[\\s\\S]*</${root}\\s*>\\s*$`);
  const feed = xml.match(rootPattern)?.[0];
  if (!feed || (!atom && !/<channel(?:\s[^>]*)?>[\s\S]*<\/channel\s*>/.test(feed))) {
    throw new Error("formato XML inesperado");
  }

  const entryPattern = new RegExp(`<${entry}(?:\\s[^>]*)?>([\\s\\S]*?)</${entry}\\s*>`, "g");
  const entries = [...feed.matchAll(entryPattern)];
  const markup = feed.replace(/<!\[CDATA\[[\s\S]*?\]\]>/g, "");
  const openings = markup.match(new RegExp(`<${entry}(?=[\\s>/])`, "g")) ?? [];
  if (openings.length !== entries.length) {
    throw new Error("entradas XML incompletas");
  }

  return entries.map(([, block]) => {
    const id = tagText(block, atom ? "id" : "guid");
    const title = tagText(block, "title");
    const atomLink = block.match(/<link\b[^>]*\s+href\s*=\s*(["'])(.*?)\1/i)?.[2];
    const url = atom ? xmlText(atomLink) : tagText(block, "link");
    const date = Date.parse(tagText(block, atom ? "published" : "pubDate"));
    if (!id || !title || !/^https?:\/\//i.test(url) || !URL.canParse(url) || !Number.isFinite(date)) {
      throw new Error("entrada XML sin ID, título, enlace o fecha válidos");
    }

    return {
      id: `${key}:${id}`,
      title,
      url,
      date,
      description: atom ? tagText(block, "media:description") || tagText(block, "description") : "",
      source,
    };
  });
}

async function fetchNews(source) {
  // La señal cubre tanto la conexión como la lectura del cuerpo.
  const signal = AbortSignal.timeout(REQUEST_TIMEOUT_MS);
  const response = await fetch(source.url, { signal });
  if (!response.ok) throw new Error(`HTTP ${response.status}`);
  return parseFeed(await response.text(), source);
}

function logError(...args) {
  console.error("[News]", ...args);
}

export async function checkNews(state, sendDiscordWebhook) {
  const now = Date.now();
  if (state.news?.lastCheckedAt != null && now - state.news.lastCheckedAt < CHECK_INTERVAL_MS) {
    return false;
  }

  const news = (state.news ??= { seen: [], initializedSources: [] });
  news.lastCheckedAt = now;
  const seen = new Set(news.seen);
  const initialized = new Set(news.initializedSources);
  const webhookUrl = process.env.DISCORD_NEWS_WEBHOOK_URL || process.env.DISCORD_WEBHOOK_URL;
  const role = process.env.DISCORD_ROLE_ID;

  // Si una fuente falla, la otra se procesa igual. Cada fuente arranca en
  // silencio en su primera lectura correcta, aunque la otra ya haya arrancado.
  const results = await Promise.allSettled(SOURCES.map(fetchNews));
  const items = [];
  for (const [index, result] of results.entries()) {
    const source = SOURCES[index];
    if (result.status === "rejected") {
      logError(`${source.name}:`, result.reason);
      continue;
    }
    const firstRead = !initialized.has(source.key);
    for (const item of result.value) items.push({ ...item, firstRead });
    initialized.add(source.key);
  }

  // Procesa de más viejo a más nuevo para conservar los IDs más recientes.
  items.sort((a, b) => a.date - b.date);
  for (const item of items) {
    if (seen.has(item.id)) continue;

    const text = `${item.title}\n${item.description}`.replace(/[^\S\n]+/g, " ");
    const relevant = item.source.key !== "youtube" || YOUTUBE_KEYWORD_PATTERN.test(text);
    if (!item.firstRead && relevant) {
      const mention = role && SALE_TITLE_PATTERN.test(item.title);
      try {
        const delivered = await sendDiscordWebhook({
          content: mention ? `<@&${role}>` : undefined,
          allowed_mentions: mention ? { roles: [role] } : { parse: [] },
          embeds: [{
            title: item.title.slice(0, 256),
            url: item.url,
            footer: { text: item.source.name },
            timestamp: new Date(item.date).toISOString(),
          }],
        }, { webhookUrl, label: "aviso de noticias", logError, timeoutMs: REQUEST_TIMEOUT_MS });

        // Un aviso fallido puede reintentarse en el próximo chequeo.
        if (!delivered) continue;
      } catch (err) {
        logError(`Error enviando aviso de ${item.source.name}:`, err);
        continue;
      }
    }
    seen.add(item.id);
  }

  news.seen = [...seen].slice(-MAX_SEEN);
  news.initializedSources = [...initialized];
  return true;
}
