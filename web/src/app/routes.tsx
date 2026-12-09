import { Navigate, type RouteObject } from 'react-router';
import { ConnectionsPage } from '../features/connections/ConnectionsPage';
import { EvaluationPage } from '../features/evaluation/EvaluationPage';
import { RepositoriesPage } from '../features/repositories/RepositoriesPage';
import { AppLayout } from './AppLayout';
import { NotFoundPage } from './NotFoundPage';

/** Route table, shared by the browser router and tests (memory router). */
export const routes: RouteObject[] = [
  {
    path: '/',
    element: <AppLayout />,
    children: [
      { index: true, element: <Navigate to="/repositories" replace /> },
      { path: 'repositories', element: <RepositoriesPage /> },
      { path: 'connections', element: <ConnectionsPage /> },
      { path: 'evaluation', element: <EvaluationPage /> },
      { path: '*', element: <NotFoundPage /> },
    ],
  },
];
