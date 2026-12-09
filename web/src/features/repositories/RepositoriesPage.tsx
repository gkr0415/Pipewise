import { PagePlaceholder } from '../../components/PagePlaceholder';

export function RepositoriesPage() {
  return (
    <PagePlaceholder
      title="Repositories"
      description="Tracked repositories with success rate, median duration, flaky test count and sync status."
      plannedIn="M1 (issue M1-26)"
    />
  );
}
