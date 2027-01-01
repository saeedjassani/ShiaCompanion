# The website on Cloudflare

Firebase Hosting gives 360 MB of downloads a day free and charges for the rest.
It was the only thing Google billed for in 2026 ($0.13). Cloudflare serves
static files free and without a limit, and shiacompanion.app's DNS is already
there, so a Cloudflare Worker serves the site instead.

**Status: live since 2026-12-28.** The route `shiacompanion.app/*` sends the
domain to the Worker. `www` still redirects to it from Firebase.

## How it works

| File | What it does |
| --- | --- |
| `wrangler.jsonc` | The Worker `shia-companion-web`: `build/web` as static files |
| `cloudflare/worker.js` | Runs only when no file matches, and for `*.html`: the app's own routes get `index.html`, anything else the 404 page |
| `cloudflare/routes.mjs` | Reads the rewrites and headers from `firebase.json`, so both hosts follow one list |
| `scripts/cloudflare_headers.mjs` | Writes `build/web/_headers`; fails if the site is over Cloudflare's limits |

`web-release.yml` deploys to Firebase first and then to Cloudflare, so either
can serve the domain. Pull request previews and `staging` stay on Firebase.

**Limits (free plan):** 20,000 files (the site has about 15,200), 25 MiB a
file, 100 rules in `_headers` (the script leaves out the cache header that
Cloudflare sends anyway), and 100,000 Worker runs a day. Only addresses with no file of their own
count towards the last one.

**Differences from Firebase**, from comparing 2,156 addresses on 2026-12-28:
every address in the sitemap answered the same. `/x/` and `/x/index.html`
redirect to `/x` with a 307 (Firebase: 301, and 200), and `/privacy` shows the
privacy page rather than opening the app.

## How it was switched on

1. In Cloudflare, create an API token with **Workers Scripts: Edit** on this
   account and nothing else. In GitHub, save it as the secret
   `CLOUDFLARE_API_TOKEN`, and the account id as the variable
   `CLOUDFLARE_ACCOUNT_ID`. The variable is what turns the deploy step on.
2. Run `web-release.yml` for the current release tag, or release a version.
   A tag from before this change has no Cloudflare step.
3. Try the site at its `workers.dev` address. It is kept out of search results
   and its visits are not counted.
4. In Cloudflare, under the domain's Workers Routes, add the route
   `shiacompanion.app/*` to the Worker, with the failure mode "Fail open": past
   the daily Worker limit, requests go to Firebase instead of being blocked.
   The DNS record stays as it is, pointing at Firebase.
5. Check `/`, a zikr page, a wrong address (404), `/sitemap.xml`, `/llms.txt`
   and both files in `/.well-known/`, which app links depend on.

**To go back:** delete the route. Firebase serves the domain again within a
minute.

Sign-in on the web is not affected: it uses `shia-comapnion.firebaseapp.com`.
Firebase's special `/__/` addresses do not exist on Cloudflare, so do not make
`shiacompanion.app` the `authDomain`.

`shia-companion.web.app` is Firebase's own address and always stays there. Old
shared links use it, so keep deploying to Firebase.
