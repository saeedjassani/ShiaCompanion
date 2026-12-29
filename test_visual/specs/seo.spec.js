'use strict';

const fs = require('fs');
const path = require('path');
const {test, expect} = require('@playwright/test');
const {
  BUILD_DIR,
  sampleGeneratedZikrPages,
  sampleGeneratedUidRedirectPages,
} = require('./helpers');

// The origin baked into the generated sitemap. Matches the default in
// scripts/generate_zikr_seo_pages.js and the site-origin input on the
// build-web action.
const SITE_ORIGIN = (process.env.SITE_ORIGIN || 'https://shiacompanion.app')
  .replace(/\/+$/, '');

// These checks run against the built bundle, not the rendered app, so one
// project is enough — the other would assert identical bytes.
test.beforeEach(({}, testInfo) => {
  test.skip(testInfo.project.name !== 'desktop');
});

// Two different ziyarats of Lady Fatimah (AP4, from the Rawdah; G52, for
// her days in Jumada al-Awwal) share a title in assets/zikr.json. Renaming
// one is a content call; any other clash fails.
const KNOWN_TITLE_CLASHES = [
  `title of ${SITE_ORIGIN}/zikr/ziyarah-of-lady-fatimah-al-zahra repeats ${SITE_ORIGIN}/zikr/ziyaarat-e-janab-e-faatemah-zahra-s-a's`,
];

function locsFrom(xml) {
  return [...xml.matchAll(/<loc>([^<]+)<\/loc>/g)].map((match) => match[1]);
}

/**
 * Resolves a sitemap path the way Firebase Hosting does when it looks for a
 * real file: exact match first, then <path>/index.html. Returns null when only
 * the "**" rewrite could serve it.
 */
function resolveBundleFile(urlPath) {
  const relative = urlPath.replace(/^\/+/, '');
  const candidates = relative === ''
    ? ['index.html']
    : [relative, path.join(relative, 'index.html')];

  for (const candidate of candidates) {
    const filePath = path.join(BUILD_DIR, candidate);
    if (fs.existsSync(filePath) && fs.statSync(filePath).isFile()) {
      return filePath;
    }
  }
  return null;
}

test.describe('sitemap.xml', () => {
  test('is served as parseable XML rather than the app shell', async ({request}) => {
    const response = await request.get('/sitemap.xml');
    expect(response.status()).toBe(200);

    const contentType = response.headers()['content-type'] ?? '';
    expect(contentType, 'firebase.json pins this to application/xml').toContain('xml');

    const body = await response.text();
    // The failure this guards: sitemap.xml missing from build/web, so the
    // rewrite returns index.html under an XML content type. Search Console
    // reports that as "Couldn't fetch", which reads like a network problem and
    // is not one.
    expect(
      body.toLowerCase(),
      'sitemap.xml is serving the Flutter app shell — it is missing from the bundle',
    ).not.toContain('<!doctype html');
    expect(body.trimStart()).toMatch(/^<\?xml version="1\.0" encoding="UTF-8"\?>/);
    expect(body).toContain('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">');
    expect(body.trimEnd().endsWith('</urlset>')).toBe(true);
  });

  test('lists every generated zikr page exactly once', async ({request}) => {
    const locs = locsFrom(await (await request.get('/sitemap.xml')).text());

    expect(new Set(locs).size, 'duplicate <loc> entries').toBe(locs.length);
    expect(locs.length).toBeLessThanOrEqual(50000);
    for (const loc of locs) {
      expect(loc, 'every <loc> must be absolute and on the production origin')
        .toMatch(new RegExp(`^${SITE_ORIGIN}/`));
    }

    const generated = sampleGeneratedZikrPages(Number.MAX_SAFE_INTEGER);
    expect(
      generated.length,
      'no pre-rendered zikr pages in the bundle — the generator did not target build/web',
    ).toBeGreaterThan(0);

    // Compare on canonical URL rather than directory name. Alias directories
    // are deliberately absent from the sitemap: each one self-canonicalises to
    // the slug it duplicates, so listing it would submit the same page twice.
    for (const slug of generated) {
      const html = fs.readFileSync(
        path.join(BUILD_DIR, 'zikr', slug, 'index.html'),
        'utf8',
      );
      const canonical = html.match(/<link rel="canonical" href="([^"]+)">/)?.[1];
      expect(canonical, `zikr/${slug} has no canonical link`).toBeTruthy();
      // List headers get a noindex app-shell page (they have no text of their
      // own), so they must stay out of the sitemap rather than be in it.
      if (/<meta name="robots" content="noindex/.test(html)) {
        expect(locs, `noindex zikr/${slug} is listed in the sitemap`)
          .not.toContain(canonical);
        continue;
      }
      expect(locs, `zikr/${slug} canonicalises to a URL missing from the sitemap`)
        .toContain(canonical);
    }

    expect(locs).toContain(`${SITE_ORIGIN}/`);
    expect(locs).toContain(`${SITE_ORIGIN}/privacy.html`);
    expect(locs).toContain(`${SITE_ORIGIN}/delete_account.html`);
  });

  test('points only at paths backed by a real file in the bundle', async ({request}) => {
    const locs = locsFrom(await (await request.get('/sitemap.xml')).text());

    const rewriteOnly = locs
      .map((loc) => loc.slice(SITE_ORIGIN.length) || '/')
      .filter((urlPath) => resolveBundleFile(urlPath) === null);

    // A path served only by the "**" rewrite returns the app shell: identical
    // bytes for every such URL, which Google folds into the home page instead
    // of indexing.
    expect(
      rewriteOnly,
      'these sitemap URLs have no file in the bundle and resolve to the app shell',
    ).toEqual([]);
  });

  test('serves every listed URL directly, with no redirect', async ({request}) => {
    const locs = locsFrom(await (await request.get('/sitemap.xml')).text());

    // Checking the filesystem is not enough: the file can exist and the URL
    // still 301 elsewhere. Hosting serves <dir>/index.html at /<dir> or at
    // /<dir>/ depending on trailingSlash, and the generated pages name the
    // slash-less form as their canonical. When the sitemap URL redirects,
    // Google indexes the target while the target's rel=canonical points back
    // at the URL it just came from.
    const redirected = [];
    for (const loc of locs.slice(0, 40)) {
      const urlPath = loc.slice(SITE_ORIGIN.length) || '/';
      const response = await request.get(urlPath, {maxRedirects: 0});
      if (response.status() !== 200) {
        redirected.push(
          `${urlPath} -> ${response.status()} ${response.headers()['location'] ?? ''}`.trim(),
        );
      }
    }

    expect(
      redirected,
      'sitemap URLs must be the final URL, not one that redirects',
    ).toEqual([]);
  });
});

test.describe('legacy uid redirects', () => {
  // The app itself falls back to this numeric `/0/<uid>` form (see
  // zikrDeepLinkType in lib/utils/deep_links.dart) whenever it shares a link
  // before it knows an item's slug, and old shares out in the wild use it
  // too. The app rewrites it client-side once Flutter boots, but a crawler or
  // a chat app's link-unfurler never runs that JS — these pages exist so
  // those get a real title, a canonical link, and an instant redirect
  // without it.
  test('serves a real, title-bearing redirect page rather than the app shell', async ({request}) => {
    const uids = sampleGeneratedUidRedirectPages(5);
    expect(uids.length, 'no generated /0/<uid> redirect pages in the bundle').toBeGreaterThan(0);

    for (const uid of uids) {
      const response = await request.get(`/0/${uid}`, {maxRedirects: 0});
      expect(response.status(), `/0/${uid}`).toBe(200);

      const body = await response.text();
      expect(body, `/0/${uid} is serving the Flutter app shell, not a redirect page`)
        .not.toContain('id="app-loading"');

      const canonical = body.match(/<link rel="canonical" href="([^"]+)">/)?.[1];
      expect(canonical, `/0/${uid} has no canonical link`).toBeTruthy();
      expect(canonical).toMatch(new RegExp(`^${SITE_ORIGIN}/zikr/`));

      const refreshTarget = body.match(
        /<meta http-equiv="refresh" content="0; url=([^"]+)">/,
      )?.[1];
      expect(refreshTarget, `/0/${uid} has no meta-refresh redirect`).toBeTruthy();
      expect(canonical.endsWith(refreshTarget)).toBe(true);
    }
  });

  test('is not what the sitemap points at', async ({request}) => {
    const locs = locsFrom(await (await request.get('/sitemap.xml')).text());

    // The sitemap must only ever list the canonical /zikr/<slug> page a
    // redirect page points at — never the /0/<uid> page itself, or Google
    // indexes the stub instead of consolidating it into the real page.
    const uidPaths = locs.filter((loc) => /^https?:\/\/[^/]+\/0\//.test(loc));
    expect(uidPaths).toEqual([]);
  });
});

test.describe('internal linking', () => {
  test('the home page links into the zikr pages', async ({request}) => {
    const html = await (await request.get('/')).text();
    const nav = html.match(
      /<nav class="seo-site-nav"[\s\S]*?<\/nav>/,
    )?.[0];

    // Without this the rendered DOM is one canvas and no link at all, leaving
    // the sitemap as the only route to 433 pages. Sitemap-only URLs with
    // nothing pointing at them are what Google reports as "Discovered -
    // currently not indexed".
    expect(nav, 'the home page has no crawlable nav').toBeTruthy();

    const hrefs = [...nav.matchAll(/href="([^"]+)"/g)].map((match) => match[1]);
    expect(hrefs).toContain('/zikr');

    const zikrLinks = hrefs.filter((href) => href.startsWith('/zikr/'));
    expect(
      zikrLinks.length,
      'the nav should reach individual zikr pages, not just the index',
    ).toBeGreaterThan(5);

    // Every internal one of these is hand-written, so a renamed or dropped
    // slug would otherwise become a 404 that only shows up in production.
    // External links (e.g. the Play Store / App Store buttons) aren't part
    // of the bundle and are exempt from this check.
    const internalHrefs = hrefs.filter((href) => !/^https?:\/\//.test(href));
    const broken = internalHrefs.filter((href) => resolveBundleFile(href) === null);
    expect(broken, 'nav links with no page in the bundle').toEqual([]);
  });

  test('the zikr index links to every generated page', async ({request}) => {
    const html = await (await request.get('/zikr')).text();
    const hrefs = new Set(
      [...html.matchAll(/href="(\/zikr\/[^"]+)"/g)].map((match) => match[1]),
    );

    const locs = locsFrom(await (await request.get('/sitemap.xml')).text())
      .map((loc) => loc.slice(SITE_ORIGIN.length))
      .filter((urlPath) => urlPath.startsWith('/zikr/'));

    // The index is the hub the home page points at: if a sitemap URL is
    // missing from it, that page has no inbound link anywhere on the site.
    const unlinked = locs.filter((urlPath) => !hrefs.has(urlPath));
    expect(unlinked, 'sitemap pages missing from the /zikr index').toEqual([]);
  });
});

test.describe('Quran pages', () => {
  // Surahs are zikr documents and are indexed at /zikr/<slug>; what the
  // generator adds is the Quran screen and the juz, which the app reads
  // across surahs.
  test('the sitemap lists /quran and all thirty juz, and /quran links to each', async ({request}) => {
    const locs = locsFrom(await (await request.get('/sitemap.xml')).text())
      .map((loc) => loc.slice(SITE_ORIGIN.length));
    const juzPaths = Array.from({length: 30}, (_, i) => `/quran/juz/${i + 1}`);

    expect(locs).toContain('/quran');
    for (const juzPath of juzPaths) expect(locs).toContain(juzPath);

    const html = await (await request.get('/quran')).text();
    const hrefs = new Set([...html.matchAll(/href="([^"]+)"/g)].map((match) => match[1]));
    const unlinked = juzPaths.filter((juzPath) => !hrefs.has(juzPath));
    expect(unlinked, 'juz pages missing from the /quran index').toEqual([]);
    const surahLinks = [...hrefs].filter((href) => /^\/zikr\/\d+-/.test(href));
    expect(surahLinks.length, 'the /quran index should link every surah').toBe(114);
  });

  test('a juz page carries its own text, not the app shell alone', async ({request}) => {
    const response = await request.get('/quran/juz/30', {maxRedirects: 0});
    expect(response.status()).toBe(200);

    const html = await response.text();
    expect(html).toContain(`<link rel="canonical" href="${SITE_ORIGIN}/quran/juz/30">`);
    expect(html).toContain('<h1>Juz 30 (Juz Amma)</h1>');
    expect(html).toMatch(/<p lang="ar" dir="rtl">/);
  });

  test('/quran/<n> redirects to the surah page rather than duplicating it', async ({request}) => {
    const response = await request.get('/quran/36', {maxRedirects: 0});
    expect(response.status()).toBe(200);

    const html = await response.text();
    const canonical = html.match(/<link rel="canonical" href="([^"]+)">/)?.[1];
    expect(canonical).toMatch(new RegExp(`^${SITE_ORIGIN}/zikr/36-`));
    expect(html).toMatch(/<meta http-equiv="refresh" content="0; url=\/zikr\/36-/);
  });
});

test.describe('Library pages', () => {
  // Only built when the build was handed LIBRARY_INDEX (the build-web action
  // always is); a local bundle made without it has no /library pages at all.
  const hasLibrary = fs.existsSync(path.join(BUILD_DIR, 'library', 'index.html'));

  test('the sitemap lists /library, the author pages and the indexed books only', async ({request}) => {
    test.skip(!hasLibrary, 'bundle built without LIBRARY_INDEX');
    const locs = locsFrom(await (await request.get('/sitemap.xml')).text())
      .map((loc) => loc.slice(SITE_ORIGIN.length));
    expect(locs).toContain('/library');

    const html = await (await request.get('/library')).text();
    expect(html).toContain('<meta name="robots" content="index, follow">');
    const linked = new Set([...html.matchAll(/href="(\/library\/[^"]+)"/g)].map((match) => match[1]));
    const books = [...linked].filter((urlPath) => !urlPath.startsWith('/library/author/'));
    const authors = [...linked].filter((urlPath) => urlPath.startsWith('/library/author/'));
    expect(books.length, '/library links every book').toBeGreaterThan(1000);
    expect(authors.length, '/library links the author pages').toBeGreaterThan(40);

    // Thin book pages were filed as duplicates when every book was listed:
    // each listed page must be indexable, and each unlisted one noindex.
    const listed = new Set(locs.filter((urlPath) => urlPath.startsWith('/library/')));
    for (const urlPath of authors) expect(listed, `${urlPath} missing from the sitemap`).toContain(urlPath);
    let indexedBooks = 0;
    for (const urlPath of books) {
      const page = fs.readFileSync(path.join(BUILD_DIR, urlPath, 'index.html'), 'utf8');
      const noindex = page.includes('<meta name="robots" content="noindex, follow">');
      expect(listed.has(urlPath), `${urlPath}: in the sitemap exactly when indexable`).toBe(!noindex);
      if (!noindex) indexedBooks += 1;
    }
    expect(indexedBooks).toBeGreaterThan(300);
    expect(indexedBooks).toBeLessThan(books.length);
  });

  test('an author page is indexed and lists their books', async ({request}) => {
    test.skip(!hasLibrary, 'bundle built without LIBRARY_INDEX');
    const response = await request.get('/library/author/murtadha-mutahhari', {maxRedirects: 0});
    expect(response.status()).toBe(200);
    const html = await response.text();
    expect(html).toContain(`<link rel="canonical" href="${SITE_ORIGIN}/library/author/murtadha-mutahhari">`);
    expect(html).toMatch(/<h1>Books by [^<]*Mutahhari<\/h1>/);
    expect(html).toContain('<meta name="robots" content="index, follow">');
    expect([...html.matchAll(/<h2><a href="\/library\/[^"]+">/g)].length).toBeGreaterThanOrEqual(3);
  });

  test('a book page lists its chapters without linking into app-only URLs', async ({request}) => {
    test.skip(!hasLibrary, 'bundle built without LIBRARY_INDEX');
    const response = await request.get('/library/tawassul', {maxRedirects: 0});
    expect(response.status()).toBe(200);

    const html = await response.text();
    expect(html).toContain(`<link rel="canonical" href="${SITE_ORIGIN}/library/tawassul">`);
    expect(html).toContain('<h1>Tawassul</h1>');
    expect(html).toContain('<h2>Chapters</h2>');
    expect(html).toMatch(/"@type": "Book"/);
    // Chapter URLs only resolve to the app shell, which a crawler files as a
    // copy of the home page.
    expect(html).not.toMatch(/href="\/library\/tawassul\/[^"]+"/);
  });
});

test('no two pages in the sitemap share a title or a description', async ({request}) => {
  const locs = locsFrom(await (await request.get('/sitemap.xml')).text());
  const seen = {title: new Map(), description: new Map()};
  const clashes = [];
  for (const loc of locs) {
    const urlPath = loc.slice(SITE_ORIGIN.length).replace(/^\//, '');
    const file = [path.join(BUILD_DIR, urlPath, 'index.html'), path.join(BUILD_DIR, urlPath)]
      .find((candidate) => fs.existsSync(candidate) && fs.statSync(candidate).isFile());
    const html = fs.readFileSync(file, 'utf8');
    const values = {
      title: html.match(/<title>([\s\S]*?)<\/title>/)?.[1],
      description: html.match(/<meta name="description"\s+content="([^"]*)"/)?.[1],
    };
    for (const [kind, value] of Object.entries(values)) {
      if (!value) continue;
      const other = seen[kind].get(value);
      if (other) clashes.push(`${kind} of ${loc} repeats ${other}'s`);
      else seen[kind].set(value, loc);
    }
  }
  expect(clashes).toEqual(KNOWN_TITLE_CLASHES);
});

test.describe('text for AI assistants', () => {
  test('llms.txt is served as text, and every link in it opens', async ({request}) => {
    const response = await request.get('/llms.txt');
    expect(response.status()).toBe(200);
    expect(response.headers()['content-type']).toContain('text/plain');

    const body = await response.text();
    expect(body.startsWith('# Shia Companion')).toBe(true);
    const links = [...body.matchAll(/\]\((https:\/\/shiacompanion\.app[^)]*)\)/g)]
      .map((match) => match[1].slice('https://shiacompanion.app'.length))
      // Only built when the build was handed LIBRARY_INDEX.
      .filter((urlPath) => urlPath !== '/library');
    expect(links.length).toBeGreaterThan(8);
    expect(links.filter((urlPath) => resolveBundleFile(urlPath) === null)).toEqual([]);
  });

  test('zikr.md lists a Markdown file for every indexed English zikr page', async ({request}) => {
    const locs = locsFrom(await (await request.get('/sitemap.xml')).text())
      .filter((loc) => loc.startsWith(`${SITE_ORIGIN}/zikr/`));
    const list = await (await request.get('/zikr.md')).text();
    const missing = locs.filter((loc) =>
      !list.includes(`(${loc}.md)`) ||
      resolveBundleFile(`${loc.slice(SITE_ORIGIN.length)}.md`) === null);
    expect(missing).toEqual([]);

    const kumayl = await (await request.get('/zikr/dua-kumayl.md')).text();
    expect(kumayl).toContain('# Dua Kumayl\n');
    expect(kumayl).toContain(`Source: ${SITE_ORIGIN}/zikr/dua-kumayl\n`);
    expect(kumayl).not.toContain('<');
    const page = await (await request.get('/zikr/dua-kumayl')).text();
    expect(page).toContain('<link rel="alternate" type="text/markdown" href="/zikr/dua-kumayl.md">');
  });

  test('every verse of the Quran has a file of its own', async ({request}) => {
    let verses = 0;
    for (let surah = 1; surah <= 114; surah++) {
      verses += fs.readdirSync(path.join(BUILD_DIR, 'quran', `${surah}`))
        .filter((name) => /^\d+\.md$/.test(name)).length;
    }
    expect(verses).toBe(6236);

    const kursi = await (await request.get('/quran/2/255.md')).text();
    expect(kursi).toContain('# Quran 2:255 (');
    expect(kursi).toContain('(255)');
    expect(kursi).not.toContain('(256)');
  });

  test('none of it is in the sitemap', async ({request}) => {
    const xml = await (await request.get('/sitemap.xml')).text();
    expect(xml).not.toContain('.md<');
    expect(xml).not.toContain('llms.txt');
  });

  test('a missing file is a 404, while app links still open the app', async ({request}) => {
    for (const urlPath of ['/openapi.json', '/nothing.md', '/quran/2/999.md', '/zikr/nothing.md']) {
      expect((await request.get(urlPath)).status(), urlPath).toBe(404);
    }
    for (const urlPath of [
      '/', '/calendar', '/delete-account', '/ziyarat-e-ashura', '/quran/2/255',
      '/quran/2:255', '/quran/2.255', '/quran/2-255', '/play/E31', '/playlist/abc',
      '/zikr/2-al-baqarah/255', '/zikr/2-al-baqarah:255',
    ]) {
      const response = await request.get(urlPath);
      expect(response.status(), urlPath).toBe(200);
      expect(await response.text(), urlPath).toContain('id="app-loading"');
    }
  });

  test('an automated browser finds the app\'s controls without help', async ({page}) => {
    await page.goto('/');
    await expect(page.getByRole('button', {name: 'Calendar'}).first())
      .toBeAttached({timeout: 60000});
  });
});

test('robots.txt allows crawling and advertises the sitemap', async ({request}) => {
  const response = await request.get('/robots.txt');
  expect(response.status()).toBe(200);

  const body = await response.text();
  expect(body).toMatch(/^\s*User-agent:\s*\*/m);
  expect(body, 'a bare "Disallow: /" hides the whole site')
    .not.toMatch(/^\s*Disallow:\s*\/\s*$/m);
  expect(body).toContain(`Sitemap: ${SITE_ORIGIN}/sitemap.xml`);
  // The /sitemap-all.xml workaround is retired: one sitemap, advertised once.
  expect(body.match(/^\s*Sitemap:/gm) ?? []).toHaveLength(1);
});

test('generated pages carry a substituted <base href>', () => {
  const slugs = sampleGeneratedZikrPages();
  expect(slugs.length).toBeGreaterThan(0);

  for (const slug of slugs) {
    const html = fs.readFileSync(
      path.join(BUILD_DIR, 'zikr', slug, 'index.html'),
      'utf8',
    );
    // An unsubstituted placeholder makes <base> an invalid URL, so every
    // relative asset on the page — flutter_bootstrap.js included — 404s.
    expect(html, `zikr/${slug} kept the literal $FLUTTER_BASE_HREF placeholder`)
      .not.toContain('$FLUTTER_BASE_HREF');
    // Alias directories canonicalise to the slug they duplicate, so match the
    // shape rather than the directory name.
    expect(html).toMatch(
      new RegExp(`<link rel="canonical" href="${SITE_ORIGIN}/zikr/[a-z0-9-]+">`),
    );
  }
});
