// Downloads the official Roblox skies: node cielos.mjs. Already done: recursos/cielos holds them as .jpg.
// To add one, run this and convert the new .png files.
import { mkdir, writeFile } from "node:fs/promises";
import { asset } from "./rbx.mjs";
import { json } from "./red.mjs";

// ft, bk, lf, rt, up, dn of each Sky published by Roblox or its staff.
const SKIES = {
  broken: [1010386, 1010388, 1010387, 1010385, 1010390, 1010389],
  oblivion: [1013842, 1013844, 1013843, 1013841, 1013848, 1013845],
  starry: [1014340, 1014342, 1014341, 1014339, 1014344, 1014343],
  east: [1014348, 1014350, 1014349, 1014347, 1014352, 1014351],
  autumn: [1013850, 1013852, 1013851, 1013849, 1013854, 1013853],
  alien: [1012887, 1012890, 1012889, 1012888, 1014449, 1012891],
  west: [1327338, 1327340, 1327339, 1327337, 1327342, 1327341],
  winter: [1327355, 1327358, 1327357, 1327356, 1327360, 1327359],
  shiver: [1327362, 1327366, 1327363, 1327361, 1327368, 1327367],
  night2009: [12064121, 12064107, 12063984, 12064115, 12064131, 12064152],
  // The default sky of the game itself, 2006 to 2009 and 2009 to 2013, uploaded again by players.
  plain2006: [17507973555, 17507971139, 17507974218, 17507974710, 17507975231, 17507972181],
  plain2009: [104463791527055, 97037004350338, 124805689961524, 114758216126878, 129417030061574, 124695492776576],
  nebula: [159454293, 159454299, 159454286, 159454300, 159454288, 159454296],
};
// Some of these pictures are not downloadable without signing in; Roblox's public preview is the same picture.
async function picture(id) {
  try {
    return await asset(id);
  } catch {
    const { data } = await json(`https://thumbnails.roblox.com/v1/assets?assetIds=${id}&size=700x700&format=Png`);
    if (data?.[0]?.state !== "Completed") throw new Error(`no preview for ${id}`);
    return Buffer.from(await fetch(data[0].imageUrl).then((r) => r.arrayBuffer()));
  }
}
await Promise.all(Object.entries(SKIES).map(async ([name, ids]) => {
  await mkdir(`recursos/cielos/${name}`, { recursive: true });
  await Promise.all(["ft", "bk", "lf", "rt", "up", "dn"].map(async (face, i) => writeFile(`recursos/cielos/${name}/${face}.png`, await picture(ids[i]))));
}));
