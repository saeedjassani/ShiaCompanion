#!/usr/bin/env node
// Writes build/web/_headers, which Cloudflare reads for static files, from
// firebase.json, and stops a build too big for Cloudflare's free plan.
//
// Usage: node scripts/cloudflare_headers.mjs [build/web]
import fs from 'node:fs';
import path from 'node:path';
import {headersFor} from '../cloudflare/routes.mjs';

const MAX_FILES = 20000;
const MAX_BYTES = 25 * 1024 * 1024;
const root = path.resolve(process.argv[2] ?? 'build/web');

const files = fs
  .readdirSync(root, {recursive: true, withFileTypes: true})
  .filter((entry) => entry.isFile())
  .map((entry) => path.join(entry.parentPath, entry.name));

const rules = [];
for (const file of files) {
  const pathname = `/${path.relative(root, file).split(path.sep).join('/')}`;
  const headers = headersFor(pathname);
  // The .md files share one rule below: _headers holds 100 at most.
  if (headers.length === 0 || pathname.endsWith('.md')) continue;
  rules.push([pathname, headers]);
}
rules.push(['/*.md', headersFor('/zikr.md')]);
// Named without an extension, so Cloudflare would not know to compress them.
rules.push(['/assets/assets/zikr/*', [['Content-Type', 'application/json']]]);
// The site's copy at Cloudflare's own address stays out of search results.
rules.push([
  'https://:worker.:account.workers.dev/*',
  [['X-Robots-Tag', 'noindex']],
]);

// `!` first takes off Cloudflare's own value, which it would add ours to.
const text = rules
  .map(([pathname, headers]) =>
    [pathname, ...headers.flatMap(([k, v]) => [`  ! ${k}`, `  ${k}: ${v}`])]
      .join('\n'))
  .join('\n\n');
fs.writeFileSync(path.join(root, '_headers'), `${text}\n`);

const tooBig = files.filter((file) => fs.statSync(file).size > MAX_BYTES);
if (tooBig.length > 0) {
  console.error(`Over Cloudflare's 25 MiB a file:\n${tooBig.join('\n')}`);
  process.exit(1);
}
console.log(`${rules.length} header rules; ${files.length} of ${MAX_FILES} files`);
if (files.length > MAX_FILES) {
  console.error("Over the files Cloudflare's free plan allows.");
  process.exit(1);
}
