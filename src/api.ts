import { APP_VERSION_CODE, REMOTE_BASE_URL, store } from './store';
import { ApiResult, DlResult, ServerState } from './types';

export function parseState(j: Record<string, any> | null | undefined): ServerState {
  if (!j) {
    return {
      serverOn: true,
      title: '',
      message: '',
      untilTs: null,
      nowTs: 0,
      countdown: true,
      minCode: 0,
      latestCode: 0,
      updateUrl: '',
      updateMsg: '',
      fetchedAtMs: Date.now(),
    };
  }
  return {
    serverOn: j.server_on !== undefined ? Boolean(j.server_on) : true,
    title: String(j.title ?? ''),
    message: String(j.message ?? ''),
    untilTs: j.until_ts === null || j.until_ts === undefined ? null : Number(j.until_ts),
    nowTs: Number(j.now_ts ?? 0),
    countdown: j.countdown !== undefined ? Boolean(j.countdown) : true,
    minCode: Number(j.min_code ?? 0),
    latestCode: Number(j.latest_code ?? 0),
    updateUrl: String(j.update_url ?? ''),
    updateMsg: String(j.update_msg ?? ''),
    fetchedAtMs: Date.now(),
  };
}

export function remainingSec(s: ServerState): number | null {
  if (s.untilTs == null) return null;
  const elapsed = Math.floor((Date.now() - s.fetchedAtMs) / 1000);
  return Math.max(0, s.untilTs - s.nowTs - elapsed);
}

function buildHeaders(auth: boolean, extra?: Record<string, string>): Record<string, string> {
  const h: Record<string, string> = {
    Accept: 'application/json',
    'X-App-Version': String(APP_VERSION_CODE),
    ...extra,
  };
  if (auth && store.token) {
    h['X-Auth-Token'] = store.token;
  }
  return h;
}

async function parseJsonResult(res: Response): Promise<ApiResult> {
  const txt = await res.text();
  let j: Record<string, any>;
  try {
    j = JSON.parse(txt);
  } catch {
    return { kind: 'error', code: 'bad_response', message: `Respons server tidak valid (HTTP ${res.status}).` };
  }

  const err = String(j.error ?? '');
  if (res.status === 503 && err === 'maintenance') {
    return { kind: 'maintenance', state: parseState(j.state) };
  }
  if (res.status === 426) {
    return { kind: 'update_required', state: parseState(j.state) };
  }
  if (res.status === 401 && err === 'unauthorized') {
    return { kind: 'unauthorized' };
  }
  if (j.ok) {
    return { kind: 'ok', json: j };
  }
  const rawMsg = String(j.message ?? '').trim();
  const msg = rawMsg || (err.includes(' ') ? err : 'Terjadi kesalahan.');
  return { kind: 'error', code: err, message: msg };
}

export const api = {
  async call(path: string, body?: Record<string, any> | null, auth = true): Promise<ApiResult> {
    try {
      const headers = buildHeaders(auth, body != null ? { 'Content-Type': 'application/json; charset=utf-8' } : undefined);
      const res = await fetch('/api/gm/' + path, {
        method: body != null ? 'POST' : 'GET',
        headers,
        body: body != null ? JSON.stringify(body) : undefined,
      });
      return await parseJsonResult(res);
    } catch {
      return { kind: 'error', code: 'network', message: 'Tidak ada koneksi ke server.' };
    }
  },

  async form(path: string, fields: Record<string, string>): Promise<ApiResult> {
    try {
      const params = new URLSearchParams();
      for (const [k, v] of Object.entries(fields)) {
        params.append(k, v);
      }
      const res = await fetch('/api/gm/' + path, {
        method: 'POST',
        headers: buildHeaders(true, { 'Content-Type': 'application/x-www-form-urlencoded; charset=utf-8' }),
        body: params.toString(),
      });
      return await parseJsonResult(res);
    } catch {
      return { kind: 'error', code: 'network', message: 'Tidak ada koneksi ke server.' };
    }
  },

  async multipart(
    path: string,
    fields: Record<string, string>,
    fileField: string,
    fileName: string,
    blob: Blob,
  ): Promise<ApiResult> {
    try {
      const fd = new FormData();
      for (const [k, v] of Object.entries(fields)) {
        fd.append(k, v);
      }
      fd.append(fileField, blob, fileName);
      const res = await fetch('/api/gm/' + path, {
        method: 'POST',
        headers: buildHeaders(true),
        body: fd,
      });
      return await parseJsonResult(res);
    } catch {
      return { kind: 'error', code: 'network', message: 'Tidak ada koneksi ke server.' };
    }
  },

  async download(
    path: string,
    upload?: { field: string; name: string; file: File | Blob },
    fields: Record<string, string> = {},
  ): Promise<DlResult> {
    try {
      let res: Response;
      if (upload) {
        const fd = new FormData();
        for (const [k, v] of Object.entries(fields)) {
          fd.append(k, v);
        }
        fd.append(upload.field, upload.file, upload.name);
        res = await fetch('/api/gm/' + path, {
          method: 'POST',
          headers: buildHeaders(true),
          body: fd,
        });
      } else {
        res = await fetch('/api/gm/' + path, {
          method: 'GET',
          headers: buildHeaders(true),
        });
      }

      const type = res.headers.get('content-type') ?? '';
      if (res.ok && !type.startsWith('application/json')) {
        const cd = res.headers.get('content-disposition') ?? '';
        const match = /filename="?([^";]+)"?/i.exec(cd);
        const name = match?.[1] || 'unduhan.bin';
        const blob = await res.blob();
        return { kind: 'file', blob, name, mime: type.split(';')[0] || 'application/octet-stream' };
      }

      const parsed = await parseJsonResult(res);
      if (parsed.kind === 'ok') {
        return { kind: 'fail', result: { kind: 'error', code: 'bad_response', message: 'Unduhan gagal.' } };
      }
      return { kind: 'fail', result: parsed };
    } catch {
      return { kind: 'fail', result: { kind: 'error', code: 'network', message: 'Tidak ada koneksi ke server.' } };
    }
  },
};

export function siteUrl(rel: string | null | undefined): string | null {
  if (!rel || !rel.trim()) return null;
  const trimmed = rel.trim();
  if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
    return trimmed;
  }
  return REMOTE_BASE_URL + trimmed.replace(/^\/+/, '');
}

export async function fetchAuthAssetBlobUrl(rawUrl: string): Promise<string> {
  const res = await fetch('/api/gm-asset?url=' + encodeURIComponent(rawUrl), {
    headers: buildHeaders(true),
  });
  if (!res.ok) throw new Error('Asset load failed');
  const blob = await res.blob();
  return URL.createObjectURL(blob);
}

export async function resizeImageJpeg(file: File, maxDim: number): Promise<Blob | null> {
  return new Promise((resolve) => {
    const img = new Image();
    const objectUrl = URL.createObjectURL(file);
    img.onload = () => {
      try {
        const scale = Math.min(1, maxDim / Math.max(img.width, img.height));
        const w = Math.max(1, Math.round(img.width * scale));
        const h = Math.max(1, Math.round(img.height * scale));
        const canvas = document.createElement('canvas');
        canvas.width = w;
        canvas.height = h;
        const ctx = canvas.getContext('2d');
        if (!ctx) {
          URL.revokeObjectURL(objectUrl);
          resolve(null);
          return;
        }
        ctx.drawImage(img, 0, 0, w, h);
        canvas.toBlob(
          (blob) => {
            URL.revokeObjectURL(objectUrl);
            resolve(blob);
          },
          'image/jpeg',
          0.85,
        );
      } catch {
        URL.revokeObjectURL(objectUrl);
        resolve(null);
      }
    };
    img.onerror = () => {
      URL.revokeObjectURL(objectUrl);
      resolve(null);
    };
    img.src = objectUrl;
  });
}
