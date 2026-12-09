/// <reference types="vite/client" />

interface ImportMetaEnv {
  /** Base URL for API calls. Empty means relative `/api/...` URLs. */
  readonly VITE_API_BASE_URL?: string;
}

interface ImportMeta {
  readonly env: ImportMetaEnv;
}
