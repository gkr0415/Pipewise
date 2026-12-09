import { apiUrl, normalizeBaseUrl } from './config';

describe('config', () => {
  it('uses relative URLs when no base URL is configured', () => {
    expect(apiUrl('/api/health', '')).toBe('/api/health');
  });

  it('prefixes the configured base URL', () => {
    expect(apiUrl('api/health', normalizeBaseUrl('http://localhost:5084/ '))).toBe(
      'http://localhost:5084/api/health',
    );
  });
});
