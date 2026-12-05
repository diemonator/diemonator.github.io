// Cross-origin isolation for static hosts that can't set response headers
// (GitHub Pages).
//
// Flutter's skwasm renderer only runs multi-threaded when the page is
// cross-origin isolated, which needs COOP/COEP headers on the document. On
// GitHub Pages it otherwise falls back to single-threaded mode, where image
// decoding and rasterization block the main thread: 80-240 ms frames on page
// changes in profiling. This worker re-serves every response with those
// headers. Every cross-origin resource the app loads (Flutter engine, Google
// Fonts, Firebase JS SDK) already sends CORP: cross-origin, so require-corp
// blocks nothing.
//
// No caching: responses pass straight through from the network.

self.addEventListener('install', () => self.skipWaiting());

self.addEventListener('activate', (event) => {
  event.waitUntil(self.clients.claim());
});

self.addEventListener('fetch', (event) => {
  const request = event.request;

  // Chrome throws on these when the request isn't same-origin.
  if (request.cache === 'only-if-cached' && request.mode !== 'same-origin') {
    return;
  }

  event.respondWith(
    fetch(request).then((response) => {
      // Opaque responses can't be rewritten, and don't need to be: they are
      // subresources, and the headers only matter on the document.
      if (response.status === 0) {
        return response;
      }

      const headers = new Headers(response.headers);
      headers.set('Cross-Origin-Opener-Policy', 'same-origin');
      headers.set('Cross-Origin-Embedder-Policy', 'require-corp');
      headers.set('Cross-Origin-Resource-Policy', 'cross-origin');

      return new Response(response.body, {
        status: response.status,
        statusText: response.statusText,
        headers,
      });
    }),
  );
});
