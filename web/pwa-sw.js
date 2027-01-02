'use strict';

const CACHE_PREFIX = 'tennis-scoring-pwa-';
const FALLBACK_CACHE_NAME = `${CACHE_PREFIX}v1`;

const CORE_SHELL_URLS = [
  './',
  'index.html',
  'manifest.json',
  'flutter_bootstrap.js',
  'favicon.webp',
  'icons/splash-logo.webp',
  'icons/apple-touch-icon-180.png',
  'icons/icon-192.webp',
  'icons/Icon-192.png',
];

const NETWORK_FIRST_FILES = new Set([
  '',
  'index.html',
  'flutter_bootstrap.js',
  'manifest.json',
  'version.json',
  'precache_manifest.json',
]);

function shouldPrecacheAsset(rawUrl) {
  const url = String(rawUrl || '').replace(/^\.?\//, '');
  if (!url) return false;
  if (url === 'pwa-sw.js' || url === 'flutter_service_worker.js') return false;
  if (url.endsWith('.map') || url.endsWith('.symbols')) return false;
  if (url.startsWith('assets/NOTICES')) return false;
  // Skip unused WASM/Skwasm/Wimp/WebParagraph/Chromium bundles during install to keep iOS offline cache lean (~10.5 MB).
  // (Chromium CanvasKit is still cached automatically on first fetch when opened in Chrome.)
  if (
    url.startsWith('canvaskit/skwasm') ||
    url.startsWith('canvaskit/wimp') ||
    url.startsWith('canvaskit/webparagraph/') ||
    url.startsWith('canvaskit/chromium/')
  ) {
    return false;
  }
  return true;
}

async function resolvePrecachePlan() {
  try {
    const response = await fetch('precache_manifest.json', { cache: 'no-store' });
    if (response.ok) {
      const manifest = await response.json();
      const entries = Array.isArray(manifest)
        ? manifest
        : Array.isArray(manifest.entries)
          ? manifest.entries
          : Array.isArray(manifest.assets)
            ? manifest.assets
            : Array.isArray(manifest.files)
              ? manifest.files
              : [];

      const urls = new Set(CORE_SHELL_URLS);
      let mainHash = '';
      let indexHash = '';
      for (const entry of entries) {
        const assetUrl = typeof entry === 'string' ? entry : entry.url;
        const assetHash = typeof entry === 'object' && entry ? entry.hash || '' : '';
        if (shouldPrecacheAsset(assetUrl)) {
          urls.add(assetUrl);
        }
        if (assetUrl && assetUrl.includes('main.dart')) {
          mainHash = assetHash || assetUrl;
        }
        if (assetUrl === 'index.html') {
          indexHash = assetHash;
        }
      }
      // Always include standard CanvasKit files needed by Safari/iOS WebKit.
      urls.add('canvaskit/canvaskit.js');
      urls.add('canvaskit/canvaskit.wasm');

      const tag = (`${mainHash}_${indexHash}` || String(manifest.version || 'v1'))
        .replace(/[^a-zA-Z0-9._-]/g, '_');
      return {
        cacheName: `${CACHE_PREFIX}${tag}`,
        urls: Array.from(urls),
      };
    }
  } catch (_) {
    // Fall back to default shell list when built without --web-content-hash.
  }

  return {
    cacheName: FALLBACK_CACHE_NAME,
    urls: [
      ...CORE_SHELL_URLS,
      'main.dart.js',
      'canvaskit/canvaskit.js',
      'canvaskit/canvaskit.wasm',
    ],
  };
}

let activeCacheNamePromise = null;
function getActiveCacheName() {
  if (!activeCacheNamePromise) {
    activeCacheNamePromise = caches.keys().then((keys) => {
      const owned = keys.filter((k) => k.startsWith(CACHE_PREFIX));
      return owned.length > 0 ? owned[owned.length - 1] : FALLBACK_CACHE_NAME;
    });
  }
  return activeCacheNamePromise;
}

self.addEventListener('install', (event) => {
  event.waitUntil(
    (async () => {
      const plan = await resolvePrecachePlan();
      activeCacheNamePromise = Promise.resolve(plan.cacheName);
      const cache = await caches.open(plan.cacheName);
      await Promise.allSettled(
        plan.urls.map(async (url) => {
          try {
            const req = new Request(url, { cache: 'reload' });
            const res = await fetch(req);
            if (res && res.ok) {
              await cache.put(req, res);
            }
          } catch (_) {
            // Skip individual optional asset failures without blocking install.
          }
        })
      );
      await self.skipWaiting();
    })()
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      const currentCache = await getActiveCacheName();
      const keys = await caches.keys();
      await Promise.all(
        keys
          .filter((k) => k.startsWith(CACHE_PREFIX) && k !== currentCache)
          .map((k) => caches.delete(k))
      );
      await self.clients.claim();
    })()
  );
});

self.addEventListener('message', (event) => {
  if (event.data && event.data.type === 'SKIP_WAITING') {
    self.skipWaiting();
  }
});

self.addEventListener('fetch', (event) => {
  const { request } = event;
  if (request.method !== 'GET') return;

  const url = new URL(request.url);
  if (url.origin !== self.location.origin) return;

  const scopePath = new URL(self.registration.scope).pathname;
  if (!url.pathname.startsWith(scopePath)) return;

  const relativePath = url.pathname.slice(scopePath.length);
  const isNavigation = request.mode === 'navigate';
  const isNetworkFirst = isNavigation || NETWORK_FIRST_FILES.has(relativePath);

  if (isNetworkFirst) {
    event.respondWith(
      (async () => {
        const cacheName = await getActiveCacheName();
        const cache = await caches.open(cacheName);
        try {
          const networkResponse = await fetch(request);
          if (networkResponse && networkResponse.ok) {
            cache.put(request, networkResponse.clone());
          }
          return networkResponse;
        } catch (_) {
          const cached =
            (await cache.match(request)) ||
            (isNavigation ? (await cache.match('index.html')) || (await cache.match('./')) : null);
          if (cached) return cached;
          return new Response('Offline — please reconnect once to load Tennis Scoring.', {
            status: 503,
            headers: { 'Content-Type': 'text/plain; charset=utf-8' },
          });
        }
      })()
    );
    return;
  }

  event.respondWith(
    (async () => {
      const cacheName = await getActiveCacheName();
      const cache = await caches.open(cacheName);
      const cached = await cache.match(request);
      if (cached) return cached;

      try {
        const networkResponse = await fetch(request);
        if (networkResponse && networkResponse.ok) {
          cache.put(request, networkResponse.clone());
        }
        return networkResponse;
      } catch (_) {
        return new Response('', { status: 504 });
      }
    })()
  );
});
