/**
 * MYVIBE Cloudflare Worker
 * Handles R2 uploads and signed URL generation.
 */

export default {
  async fetch(request, env) {
    const corsHeaders = {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type',
    };

    // Handle CORS preflight requests
    if (request.method === 'OPTIONS') {
      return new Response(null, { headers: corsHeaders });
    }

    const url = new URL(request.url);
    const path = url.pathname;

    // 1. Upload Handler
    if (request.method === 'POST' && path === '/upload') {
      try {
        const formData = await request.formData();
        const file = formData.get('file');
        const key = formData.get('key') || `songs/${Date.now()}.mp3`;

        if (!file) return new Response('No file uploaded', { status: 400 });

        await env.MYVIBE_BUCKET.put(key, file.stream(), {
          httpMetadata: { contentType: 'audio/mpeg' }
        });

        return new Response(JSON.stringify({
          success: true,
          key,
          url: `${url.origin}/stream/${key}`
        }), {
          headers: { ...corsHeaders, 'Content-Type': 'application/json' }
        });
      } catch (e) {
        return new Response(JSON.stringify({ error: e.message }), {
          status: 500,
          headers: corsHeaders
        });
      }
    }

    // 2. Signed URL Generator (Streaming)
    if (request.method === 'GET' && path.startsWith('/stream/')) {
      const key = path.replace('/stream/', '');
      const object = await env.MYVIBE_BUCKET.get(key);

      if (!object) return new Response('Not Found', { status: 404 });

      // In a real app, you'd use R2 Presigned URLs or a token-based approach.
      // For this MVP, we can proxy or use a worker secret to validate.
      const headers = new Headers();
      object.writeHttpMetadata(headers);
      headers.set('etag', object.httpEtag);
      // Merge CORS headers
      Object.entries(corsHeaders).forEach(([k, v]) => headers.set(k, v));

      return new Response(object.body, { headers });
    }

    return new Response('MYVIBE API', { status: 200, headers: corsHeaders });
  }
};
