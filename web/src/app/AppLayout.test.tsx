import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { createMemoryRouter, RouterProvider } from 'react-router';
import { AppProviders } from './AppProviders';
import { createQueryClient } from './queryClient';
import { routes } from './routes';

function renderApp(initialPath = '/') {
  const router = createMemoryRouter(routes, { initialEntries: [initialPath] });
  render(
    <AppProviders queryClient={createQueryClient()}>
      <RouterProvider router={router} />
    </AppProviders>,
  );
  return router;
}

describe('AppLayout', () => {
  beforeEach(() => {
    vi.stubGlobal(
      'fetch',
      vi.fn(() => Promise.resolve(new Response(JSON.stringify({ status: 'ok' }), { status: 200 }))),
    );
  });

  afterEach(() => {
    vi.unstubAllGlobals();
  });

  it('redirects to Repositories and shows the sidebar navigation', async () => {
    const router = renderApp('/');

    expect(await screen.findByRole('heading', { name: 'Repositories' })).toBeInTheDocument();
    expect(router.state.location.pathname).toBe('/repositories');

    const nav = screen.getAllByRole('navigation', { name: 'Main navigation' })[0]!;
    for (const label of ['Repositories', 'Connections', 'Evaluation']) {
      expect(nav).toHaveTextContent(label);
    }
  });

  it('navigates to Connections from the sidebar', async () => {
    const router = renderApp('/repositories');

    await userEvent.click(screen.getAllByRole('link', { name: 'Connections' })[0]!);

    expect(await screen.findByRole('heading', { name: 'Connections' })).toBeInTheDocument();
    expect(router.state.location.pathname).toBe('/connections');
  });

  it('shows the API status from the health endpoint', async () => {
    renderApp('/');

    expect(await screen.findByText('API: online')).toBeInTheDocument();
  });
});
