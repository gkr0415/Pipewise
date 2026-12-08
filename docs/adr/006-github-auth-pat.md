# ADR-006: GitHub authentication via fine-grained PAT

**Status:** Accepted

## Context
The app needs read access to repositories, Actions runs, logs, artifacts, and workflow files. It runs locally for a single user.

## Decision
Use a **fine-grained personal access token**, read-only, with permissions: **Actions**, **Contents**, **Metadata**, scoped to selected repositories. The user pastes it on the Connections page; it is encrypted at rest with ASP.NET Core Data Protection and never sent to the frontend.

## Alternatives considered
- **GitHub App** — installable, short-lived tokens, higher rate limits, webhooks; more setup (registration, private key, install flow). Deferred as a future extension behind the same connector interface.
- **OAuth App** — needed only for multi-user login.

## Consequences
- Minimal setup; ideal for a single local user.
- 5,000 requests/hour limit → sync must use ETags, backoff, and a resumable cursor.
- Migrating to a GitHub App later touches only the GitHub connector's credential provider.
