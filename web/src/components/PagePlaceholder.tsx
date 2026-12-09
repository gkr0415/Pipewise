import Paper from '@mui/material/Paper';
import Stack from '@mui/material/Stack';
import Typography from '@mui/material/Typography';

interface PagePlaceholderProps {
  title: string;
  description: string;
  plannedIn: string;
}

/** Temporary page body until the feature behind a route is implemented. */
export function PagePlaceholder({ title, description, plannedIn }: PagePlaceholderProps) {
  return (
    <Stack spacing={2}>
      <Typography variant="h4" component="h1">
        {title}
      </Typography>
      <Paper variant="outlined" sx={{ p: 3 }}>
        <Typography>{description}</Typography>
        <Typography variant="body2" color="text.secondary" sx={{ mt: 1 }}>
          Planned in {plannedIn}.
        </Typography>
      </Paper>
    </Stack>
  );
}
