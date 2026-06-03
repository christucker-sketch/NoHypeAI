const PRODUCTS = {
  'starter-pack-a8f31c9d42.pdf': {
    key: 'products/nohypeai-starter-pack-2026-v1.pdf',
    filename: 'NoHypeAI-Starter-Pack-2026-v1.pdf',
    contentType: 'application/pdf'
  },
  'deep-dive-library-f92bd7c1aa.zip': {
    key: 'products/nohypeai-deep-dive-library-2026-v1.zip',
    filename: 'NoHypeAI-Deep-Dive-Library-2026-v1.zip',
    contentType: 'application/zip'
  },
  'complete-bundle-c5e8b30f77.zip': {
    key: 'products/nohypeai-complete-bundle-2026-v1.zip',
    filename: 'NoHypeAI-Complete-Bundle-2026-v1.zip',
    contentType: 'application/zip'
  }
};

function securityHeaders(extra = {}) {
  return {
    'X-Content-Type-Options': 'nosniff',
    'Referrer-Policy': 'no-referrer',
    'Cache-Control': 'private, no-store',
    ...extra
  };
}

function notFound() {
  return new Response('Not found', { status: 404, headers: securityHeaders({ 'Content-Type': 'text/plain; charset=utf-8' }) });
}

async function serveDownload(request, env, slug) {
  const product = PRODUCTS[slug];
  if (!product) return notFound();
  if (!env.DOWNLOADS) {
    return new Response('Downloads storage is not configured.', {
      status: 503,
      headers: securityHeaders({ 'Content-Type': 'text/plain; charset=utf-8' })
    });
  }

  const object = await env.DOWNLOADS.get(product.key);
  if (!object) {
    return new Response('Download file is not available yet.', {
      status: 404,
      headers: securityHeaders({ 'Content-Type': 'text/plain; charset=utf-8' })
    });
  }

  const headers = new Headers(securityHeaders({
    'Content-Type': object.httpMetadata?.contentType || product.contentType,
    'Content-Length': String(object.size),
    'Content-Disposition': `attachment; filename="${product.filename}"`,
    'ETag': object.httpEtag
  }));

  return new Response(object.body, { headers });
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    if (url.pathname.startsWith('/downloads/')) {
      const slug = decodeURIComponent(url.pathname.replace('/downloads/', '').replace(/^\/+/, ''));
      return serveDownload(request, env, slug);
    }

    return env.ASSETS.fetch(request);
  }
};
