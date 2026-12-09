/** Normalizes a base URL: trims whitespace and trailing slashes. */
export function normalizeBaseUrl(value: string | undefined): string {
  return (value ?? '').trim().replace(/\/+$/, '');
}

/** Runtime configuration read from Vite environment variables (see `.env.example`). */
export const config = {
  apiBaseUrl: normalizeBaseUrl(import.meta.env.VITE_API_BASE_URL),
} as const;

/** Builds an absolute or relative API URL, e.g. `apiUrl('/api/health')`. */
export function apiUrl(path: string, baseUrl: string = config.apiBaseUrl): string {
  const normalizedPath = path.startsWith('/') ? path : `/${path}`;
  return `${baseUrl}${normalizedPath}`;
}
