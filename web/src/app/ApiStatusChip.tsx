import { useQuery } from '@tanstack/react-query';
import Chip from '@mui/material/Chip';
import { apiUrl } from '../config';

interface HealthResponse {
  status: string;
}

async function fetchHealth(): Promise<HealthResponse> {
  const response = await fetch(apiUrl('/api/health'));
  if (!response.ok) {
    throw new Error(`Health check failed with status ${response.status}`);
  }
  return (await response.json()) as HealthResponse;
}

/** Shows whether the backend API is reachable. */
export function ApiStatusChip() {
  const { isPending, isSuccess } = useQuery({
    queryKey: ['health'],
    queryFn: fetchHealth,
    refetchInterval: 30_000,
    retry: false,
  });

  if (isPending) {
    return <Chip size="small" label="API: checking" variant="outlined" sx={{ color: 'inherit' }} />;
  }

  return (
    <Chip
      size="small"
      color={isSuccess ? 'success' : 'warning'}
      label={isSuccess ? 'API: online' : 'API: offline'}
    />
  );
}
