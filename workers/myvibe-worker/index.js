export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const key = url.searchParams.get('key');

    // Handle CORS
    if (request.method === 'OPTIONS') {
      return new Response(null, {
        headers: {
          'Access-Control-Allow-Origin': '*',
          'Access-Control-Allow-Methods': 'GET, POST, DELETE, OPTIONS',
          'Access-Control-Allow-Headers': 'Content-Type',
        },
      });
    }

    // 1. GET /stream?key=... (Returns signed URL or direct stream)
    if (url.pathname === '/stream' && request.method === 'GET') {
      if (!key) return new Response('Missing key', { status: 400 });
      
      // For personal use, we can either return a public URL or stream the bytes
      // Streaming bytes through worker is safer if the bucket is private
      const object = await env.MYVIBE_BUCKET.get(key);
      if (object === null) return new Response('Not Found', { status: 404 });

      const headers = new Headers();
      object.writeHttpMetadata(headers);
      headers.set('etag', object.httpEtag);
      headers.set('Access-Control-Allow-Origin', '*');

      return new Response(object.body, { headers });
    }

    // 2. POST /upload (Handles MP3 upload)
    if (url.pathname === '/upload' && request.method === 'POST') {
      try {
        const formData = await request.formData();
        const file = formData.get('file');
        
        if (!file) return new Response('No file uploaded', { status: 400 });

        const fileName = file.name;
        const uploadKey = `songs/${Date.now()}-${fileName}`;

        // Upload to R2
        await env.MYVIBE_BUCKET.put(uploadKey, file.stream(), {
          httpMetadata: { contentType: 'audio/mpeg' },
        });

        // Return metadata (In a real app, you'd extract MP3 tags here or on client)
        return new Response(JSON.stringify({
          key: uploadKey,
          title: fileName.replace('.mp3', ''),
          status: 'success'
        }), {
          headers: { 'Content-Type': 'application/json', 'Access-Control-Allow-Origin': '*' },
        });
      } catch (err) {
        return new Response(err.message, { status: 500 });
      }
    }

    // 3. DELETE /delete?key=...
    if (url.pathname === '/delete' && request.method === 'DELETE') {
      if (!key) return new Response('Missing key', { status: 400 });
      await env.MYVIBE_BUCKET.delete(key);
      return new Response('Deleted', { 
        status: 200,
        headers: { 'Access-Control-Allow-Origin': '*' }
      });
    }

    return new Response('MYVIBE Worker Active', { status: 200 });
  },
};
