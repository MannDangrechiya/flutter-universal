---
name: flutter-networking-api
description: Audit and improve Flutter networking layers per FU-NET-001 — client choke points, error normalization, token refresh, cancellation, retries, pagination, offline behavior. Use when API errors leak into UI, auth refresh misbehaves, or network code needs a testable contract.
---

# Flutter Networking and API

## Mission

Bring the network layer under an explicit, testable contract: single client boundary, normalized domain failures, bounded and idempotency-aware retries, explicit offline posture. Security-sensitive operations (auth, secrets) stay explicit and reviewable.

## Before editing

Identify the HTTP stack from actual dependencies (http, dio, graphql, sockets). Locate every request origin; count choke-point violations. Read auth/refresh logic; map pagination implementations. Baseline analyzer/tests recorded with exact results.

## Triggers

- Raw exceptions reaching widgets; inconsistent empty/error handling; auth loops; duplicated request plumbing; unbounded or dumb retries; offline behavior that silently loses writes.

Excluded when: the task is pure UI styling without behavior change, or server-side work (out of scope — client-side validation is never authorization).

## Workflow

1. Inventory request sites and classify error handling: none / ad-hoc try-catch / normalized (FU-NET-001.2).
2. Verify the failure model: what type carries errors to the domain, and does it preserve recoverability info (status, code, retryable flag)?
3. Audit auth: refresh single-flight? cancel-safe? deterministic logout on refresh failure? Token logging anywhere (FU-SEC-001)?
4. Audit retries and pagination for boundedness, idempotency, ordering.
5. Test-first fixes: recreate each defect with a fake transport before changing code.
6. With approval: introduce or heal the choke point, normalize errors at the repository boundary, wire tests. No behavior change beyond the approved scope.

## Approval gates

Edits need approval per batch. Separately approved: adding a new HTTP/package dependency, changing token storage, switching to offline-queuing writes, changing environment/API-base configuration, touching manifests for network security config.

## Deliverable

Request-site inventory; error-handling classification; auth/refresh flow map; defects with file:line evidence; fake-transport tests added; applied changes; exact test output; the project's declared offline posture.

## Verification and acceptance criteria

- Tests cover: expiry → refresh → retry; refresh failure → logout; timeout vs connect-error; a paginated around out-of-order completion.
- No test asserts "no exception thrown" as the sole claim; failure types are asserted by case.
- No token, secret, or personal payload appears in new log statements (FU-SEC-001.9).

## Known limitations

- Real-device TLS/pinning behavior is not verifiable in unit tests; record manual steps.
- WebSocket reconnection semantics depend on the chosen library; verify against its current docs.
