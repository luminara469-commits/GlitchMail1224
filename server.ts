import express from 'express';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const UPSTREAM_BASE = 'https://glitchmods.com/Setoremail/';
const PORT = 3000;

async function startServer() {
  const app = express();

  app.use('/api/gm', express.raw({ type: '*/*', limit: '25mb' }));

  app.all(/^\/api\/gm\/(.+)$/, async (req, res) => {
    try {
      const targetPath = req.originalUrl.replace(/^\/api\/gm\//, '');
      const targetUrl = UPSTREAM_BASE + 'api/' + targetPath;

      const headers: Record<string, string> = {};
      const forwardHeaders = ['accept', 'content-type', 'x-auth-token', 'x-app-version'];
      for (const h of forwardHeaders) {
        const val = req.headers[h];
        if (typeof val === 'string' && val.length > 0) {
          headers[h] = val;
        }
      }
      if (!headers['accept']) {
        headers['accept'] = 'application/json';
      }

      const method = req.method.toUpperCase();
      const hasBody = method !== 'GET' && method !== 'HEAD';
      const body = hasBody && Buffer.isBuffer(req.body) && req.body.length > 0 ? req.body : undefined;

      const upstream = await fetch(targetUrl, {
        method,
        headers,
        body: body ? new Uint8Array(body) : undefined,
      });

      const contentType = upstream.headers.get('content-type');
      const contentDisp = upstream.headers.get('content-disposition');
      if (contentType) res.setHeader('Content-Type', contentType);
      if (contentDisp) res.setHeader('Content-Disposition', contentDisp);

      const buf = Buffer.from(await upstream.arrayBuffer());
      res.status(upstream.status).send(buf);
    } catch (err) {
      res.status(502).json({
        ok: false,
        error: 'network',
        message: 'Tidak ada koneksi ke server.',
      });
    }
  });

  app.get('/api/gm-asset', async (req, res) => {
    try {
      const rawUrl = typeof req.query.url === 'string' ? req.query.url.trim() : '';
      if (!rawUrl) {
        res.status(400).send('Missing url');
        return;
      }

      const resolved = rawUrl.startsWith('http://') || rawUrl.startsWith('https://')
        ? rawUrl
        : UPSTREAM_BASE + rawUrl.replace(/^\/+/, '');

      if (!resolved.startsWith(UPSTREAM_BASE)) {
        res.status(403).send('Forbidden asset origin');
        return;
      }

      const headers: Record<string, string> = {};
      if (typeof req.headers['x-auth-token'] === 'string') {
        headers['x-auth-token'] = req.headers['x-auth-token'];
      }
      if (typeof req.headers['x-app-version'] === 'string') {
        headers['x-app-version'] = req.headers['x-app-version'];
      }

      const upstream = await fetch(resolved, { headers });
      const contentType = upstream.headers.get('content-type');
      if (contentType) res.setHeader('Content-Type', contentType);
      const buf = Buffer.from(await upstream.arrayBuffer());
      res.status(upstream.status).send(buf);
    } catch {
      res.status(502).send('Asset fetch failed');
    }
  });

  if (process.env.NODE_ENV !== 'production') {
    const { createServer: createViteServer } = await import('vite');
    const vite = await createViteServer({
      server: { middlewareMode: true },
      appType: 'spa',
    });
    app.use(vite.middlewares);
  } else {
    const distDir = path.join(__dirname, 'dist');
    app.use(express.static(distDir));
    app.get('*', (_req, res) => {
      res.sendFile(path.join(distDir, 'index.html'));
    });
  }

  app.listen(PORT, '0.0.0.0', () => {
    console.log(`Glitch Mail server running at http://0.0.0.0:${PORT}`);
  });
}

startServer();
