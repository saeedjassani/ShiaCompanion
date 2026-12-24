// Uploads directory.json to Firestore, as islamic_centers/directory: the doc
// every install reads (docs/ISLAMIC_CENTERS.md). Review REPORT.md first.
//
//   node scripts/islamic_centers/upload.js            say what would change
//   node scripts/islamic_centers/upload.js --write    change it
//
// What an admin did in the app since the last upload stands: centers they
// added or edited are kept as they are, ones they deleted stay deleted. What
// was last uploaded is remembered in islamic_centers/last_upload.
//
// Needs scripts/serviceAccountKey.json, or its path in
// GOOGLE_APPLICATION_CREDENTIALS.
const fs = require("fs");
const path = require("path");

const MAX_BYTES = 900000; // Firestore's limit for a document is 1 MiB.

const byId = (centers) => new Map(centers.map((c) => [c.id, c]));

const FIELDS = [
  "id", "name", "calendar", "city", "lat", "lng", "address", "website",
];
const same = (a, b) =>
  FIELDS.every((field) => (a[field] ?? "") === (b[field] ?? ""));

function host(url) {
  try {
    return new URL(url).host.replace(/^www\./, "");
  } catch (_) {
    return "";
  }
}

function km(a, b) {
  if (a.lat == null || b.lat == null) return Infinity;
  const rad = Math.PI / 180;
  const h =
    Math.sin(((b.lat - a.lat) * rad) / 2) ** 2 +
    Math.cos(a.lat * rad) *
      Math.cos(b.lat * rad) *
      Math.sin(((b.lng - a.lng) * rad) / 2) ** 2;
  return 12742 * Math.asin(Math.sqrt(h));
}

// The same center, added by hand and found by the script.
const twins = (a, b) =>
  (a.calendar && a.calendar === b.calendar && km(a, b) < 5) ||
  (host(a.website) && host(a.website) === host(b.website) && km(a, b) < 5) ||
  (a.name.toLowerCase() === b.name.toLowerCase() && km(a, b) < 0.5);

/**
 * The directory to write: [built] by the script, over [live] in Firestore,
 * given what was [last] uploaded.
 */
function mergeDirectory(built, live, last) {
  const liveById = byId(live);
  const lastById = byId(last);
  const builtById = byId(built);
  const result = [];
  const kept = [];
  const skipped = [];
  for (const center of live) {
    const before = lastById.get(center.id);
    if (!before || !same(center, before)) {
      result.push(center); // added or edited in the app
      kept.push(center);
    }
  }
  const keptIds = byId(kept);
  for (const center of built) {
    if (keptIds.has(center.id)) continue;
    const deleted = lastById.has(center.id) && !liveById.has(center.id);
    if (deleted || kept.some((k) => twins(k, center))) {
      skipped.push(center);
      continue;
    }
    result.push(center);
  }
  const resultIds = byId(result);
  return {
    centers: result.sort((a, b) =>
      a.name.toLowerCase() < b.name.toLowerCase() ? -1 : 1
    ),
    kept,
    skipped,
    added: result.filter((c) => !liveById.has(c.id)),
    changed: result.filter(
      (c) => liveById.has(c.id) && !same(c, liveById.get(c.id))
    ),
    removed: live.filter((c) => !resultIds.has(c.id) && !builtById.has(c.id)),
  };
}

async function main() {
  const write = process.argv.includes("--write");
  const admin = require("firebase-admin");
  const key =
    process.env.GOOGLE_APPLICATION_CREDENTIALS ||
    path.join(__dirname, "..", "serviceAccountKey.json");
  admin.initializeApp({ credential: admin.credential.cert(require(key)) });
  const db = admin.firestore();
  const directory = db.doc("islamic_centers/directory");
  const lastUpload = db.doc("islamic_centers/last_upload");
  const built = JSON.parse(
    fs.readFileSync(path.join(__dirname, "directory.json"), "utf8")
  );

  const result = await db.runTransaction(async (transaction) => {
    const [live, last] = await transaction.getAll(directory, lastUpload);
    const merged = mergeDirectory(
      built,
      (live.data() || {}).centers || [],
      (last.data() || {}).centers || []
    );
    const bytes = Buffer.byteLength(JSON.stringify(merged.centers));
    if (bytes > MAX_BYTES) {
      throw new Error(`${bytes} bytes is too much for one document`);
    }
    if (write) {
      const updatedAt = admin.firestore.FieldValue.serverTimestamp();
      transaction.set(directory, {
        centers: merged.centers,
        updatedAt,
        source: "OpenStreetMap",
      });
      transaction.set(lastUpload, { centers: built, updatedAt });
    }
    return { ...merged, bytes };
  });

  const names = (list) =>
    list.slice(0, 15).map((c) => `    ${c.name} (${c.city || "?"})`)
      .concat(list.length > 15 ? [`    ... ${list.length - 15} more`] : [])
      .join("\n");
  for (const part of ["added", "changed", "removed", "kept", "skipped"]) {
    console.log(`${part}: ${result[part].length}`);
    if (result[part].length) console.log(names(result[part]));
  }
  console.log(
    `${result.centers.length} centers, ${Math.round(result.bytes / 1024)} KB. ` +
      (write ? "Written." : "Nothing written: run again with --write.")
  );
}

module.exports = { mergeDirectory };

if (require.main === module) {
  main().then(
    () => process.exit(0),
    (error) => {
      console.error(error);
      process.exit(1);
    }
  );
}
