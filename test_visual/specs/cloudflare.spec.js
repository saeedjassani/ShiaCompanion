'use strict';

// The site's rules as Cloudflare reads them (docs/CLOUDFLARE_HOSTING.md).
const fs = require('fs');
const path = require('path');
const {execFileSync} = require('child_process');
const {test, expect} = require('@playwright/test');
const {BUILD_DIR} = require('./helpers');

const ROUTES = path.resolve(__dirname, '../../cloudflare/routes.mjs');

test.beforeEach(({}, testInfo) => {
  test.skip(testInfo.project.name !== 'desktop', 'Same bytes in every project');
});

/** What routes.mjs says of each path; run by Node itself, as it is a module. */
function rulesFor(paths) {
  const code = `import {headersFor, isAppRoute} from ${JSON.stringify(ROUTES)};
    console.log(JSON.stringify(${JSON.stringify(paths)}.map(
      (p) => [isAppRoute(p), Object.fromEntries(headersFor(p))])));`;
  return JSON.parse(
    execFileSync(process.execPath, ['--input-type=module', '-e', code]),
  );
}

test('the app answers its own routes, and no others', () => {
  const routes = ['/settings', '/khatm/abc', '/circle/abc', '/no-such-page/at/all'];
  expect(rulesFor(routes).map(([isApp]) => isApp)).toEqual([true, true, true, false]);
});

test('the headers in firebase.json are carried over', () => {
  const [[, links], [, page]] = rulesFor([
    '/.well-known/apple-app-site-association',
    '/zikr.md',
  ]);
  expect(links['Content-Type']).toBe('application/json');
  expect(page['X-Robots-Tag']).toBe('noindex');
});

test("the site fits Cloudflare's free plan", () => {
  const files = fs
    .readdirSync(BUILD_DIR, {recursive: true, withFileTypes: true})
    .filter((entry) => entry.isFile());
  expect(files.length).toBeLessThan(19500);
});
