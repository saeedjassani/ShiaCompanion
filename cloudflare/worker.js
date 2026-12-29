// Runs only for what is not a file in build/web, and for *.html: every other
// request is a static file, which costs nothing and never reaches this.
import {headersFor, isAppRoute} from './routes.mjs';

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const file = (pathname) =>
      env.ASSETS.fetch(new Request(new URL(pathname, url), request));

    let response;
    let status = 200;
    if (url.pathname.endsWith('.html')) {
      // Asked for without its extension, or it answers with a redirect.
      response = await file(
        url.pathname.replace(/(^|\/)index\.html$/, '$1').replace(/\.html$/, ''),
      );
    }
    if (!response || response.status === 404) {
      const isApp = isAppRoute(decodePath(url.pathname));
      response = await file(isApp ? '/' : '/404');
      if (!isApp) status = 404;
    }
    // A 304 keeps its own status: its body is the browser's copy.
    if (response.status !== 200) return response;

    const headers = new Headers(response.headers);
    for (const [name, value] of headersFor(url.pathname)) {
      headers.set(name, value);
    }
    return new Response(response.body, {status, headers});
  },
};

function decodePath(pathname) {
  try {
    return decodeURIComponent(pathname);
  } catch {
    return pathname;
  }
}
