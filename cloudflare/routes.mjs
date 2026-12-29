// firebase.json's hosting rules, read for Cloudflare, so that both hosts
// serve the site alike from one list.
import firebase from '../firebase.json' with {type: 'json'};

/** A Hosting glob as a RegExp: ** is anything, * anything within a segment. */
export function globToRegExp(glob) {
  const escaped = glob
    .split(/(\/\*\*\/|\*\*|\*)/)
    .map((part) => {
      if (part === '/**/') return '/(?:.*/)?';
      if (part === '**') return '.*';
      if (part === '*') return '[^/]*';
      return part.replace(/[.+?^${}()|[\]\\]/g, '\\$&');
    })
    .join('');
  return new RegExp(`^${escaped}$`);
}

const {rewrites, headers} = firebase.hosting;

const appRoutes = rewrites.map((rule) =>
  rule.regex ? new RegExp(rule.regex) : globToRegExp(rule.source));

const headerRules = headers.map((rule) => ({
  pattern: globToRegExp(rule.source),
  headers: rule.headers,
}));

/** Whether the app itself, index.html, answers [pathname]. */
export const isAppRoute = (pathname) =>
  appRoutes.some((pattern) => pattern.test(pathname));

/** The headers firebase.json sets on [pathname], as [name, value] pairs. */
export const headersFor = (pathname) =>
  headerRules
    .filter((rule) => rule.pattern.test(pathname))
    .flatMap((rule) => rule.headers.map(({key, value}) => [key, value]));
