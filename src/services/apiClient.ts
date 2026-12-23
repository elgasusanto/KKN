/** Alamat dasar API Laravel tanpa garis miring di akhir. Kosong = mode demo. */
const API_URL = (import.meta.env.VITE_API_URL ?? '').trim().replace(/\/+$/, '');

/** true bila web tersambung ke backend Laravel; false = mode demo di browser. */
export const API_ENABLED = API_URL !== '';

const REQUEST_TIMEOUT_MS = 15_000;

/** Kegagalan permintaan API. `status` 0 berarti server tidak bisa dihubungi. */
export class ApiError extends Error {
  readonly status: number;
  /** Pesan validasi Laravel (422) per field. */
  readonly fields: Record<string, string>;

  constructor(status: number, message: string, fields: Record<string, string> = {}) {
    super(message);
    this.name = 'ApiError';
    this.status = status;
    this.fields = fields;
  }
}

export function getErrorMessage(err: unknown): string {
  return err instanceof ApiError ? err.message : 'Terjadi kesalahan tak terduga. Coba lagi.';
}

interface ApiRequestOptions {
  method?: 'GET' | 'POST';
  body?: unknown;
  token?: string | null;
}

interface ErrorBody {
  message?: unknown;
  errors?: Record<string, unknown>;
}

function toApiError(status: number, body: ErrorBody | null): ApiError {
  const fields: Record<string, string> = {};
  for (const [name, messages] of Object.entries(body?.errors ?? {})) {
    const first = Array.isArray(messages) ? messages[0] : messages;
    if (typeof first === 'string') fields[name] = first;
  }

  if (status >= 500) {
    return new ApiError(status, 'Server sedang bermasalah. Coba lagi beberapa saat lagi.');
  }
  const message =
    Object.values(fields)[0] ??
    (typeof body?.message === 'string' && body.message !== ''
      ? body.message
      : `Permintaan ditolak server (HTTP ${status}).`);
  return new ApiError(status, message, fields);
}

export async function apiRequest<T>(path: string, options: ApiRequestOptions = {}): Promise<T> {
  const { method = 'GET', body, token } = options;
  const headers: Record<string, string> = { Accept: 'application/json' };
  if (body !== undefined) headers['Content-Type'] = 'application/json';
  if (token) headers.Authorization = `Bearer ${token}`;

  const controller = new AbortController();
  const timer = window.setTimeout(() => controller.abort(), REQUEST_TIMEOUT_MS);

  try {
    const response = await fetch(`${API_URL}${path}`, {
      method,
      headers,
      body: body === undefined ? undefined : JSON.stringify(body),
      signal: controller.signal
    });
    const text = await response.text();
    let data: unknown = null;
    try {
      data = text === '' ? null : JSON.parse(text);
    } catch {
      // Bukan JSON (mis. halaman error dari hosting): ditangani di bawah.
    }

    if (!response.ok) throw toApiError(response.status, data as ErrorBody | null);
    if (data === null) {
      throw new ApiError(response.status, 'Balasan server tidak dikenali. Periksa alamat API.');
    }
    return data as T;
  } catch (err) {
    if (err instanceof ApiError) throw err;
    throw new ApiError(0, 'Tidak bisa terhubung ke server. Periksa koneksi internet lalu coba lagi.');
  } finally {
    window.clearTimeout(timer);
  }
}
