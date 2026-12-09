import { QueryClient } from '@tanstack/react-query';

/** Server-state cache shared by the whole app. */
export function createQueryClient() {
  return new QueryClient({
    defaultOptions: {
      queries: { staleTime: 30_000, refetchOnWindowFocus: false },
    },
  });
}
