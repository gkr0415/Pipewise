import type { ReactElement } from 'react';
import CableIcon from '@mui/icons-material/Cable';
import FolderCopyIcon from '@mui/icons-material/FolderCopy';
import InsightsIcon from '@mui/icons-material/Insights';

export interface NavItem {
  label: string;
  path: string;
  icon: ReactElement;
}

/** Main sidebar entries. Repository detail pages are reached from the Repositories list. */
export const navItems: NavItem[] = [
  { label: 'Repositories', path: '/repositories', icon: <FolderCopyIcon /> },
  { label: 'Connections', path: '/connections', icon: <CableIcon /> },
  { label: 'Evaluation', path: '/evaluation', icon: <InsightsIcon /> },
];
