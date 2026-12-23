/// <reference types="vite/client" />

interface ImportMetaEnv {
  /** Alamat dasar API Laravel, mis. http://127.0.0.1:8000/api. Kosong = mode demo. */
  readonly VITE_API_URL?: string;
}

interface ImportMeta {
  readonly env: ImportMetaEnv;
}
