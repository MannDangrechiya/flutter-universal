# FU-NET-001 — Backend and networking

## Scope

HTTP and real-time client engineering in Flutter apps: client architecture, auth, error contracts, pagination, observability. Applies regardless of whether raw `http`, `dio`, `graphql`, or WebSockets are used.

## Requirements

1. One choke point: all requests SHOULD pass through a single, injectable client boundary so auth, retry, logging, and cancellation can be audited in one place. Ad-hoc `http.get` scattered across features is a finding.
2. Error normalization: transport/parse/domain errors MUST be converted into the project's own failure type at the repository boundary. Widget code MUST NOT branch on raw HTTP status codes or exception types.
3. Token refresh MUST be explicit: renewal-on-expiry SHOULD be single-flight (no thundering herd), failure MUST route to logout/refresh-flow deterministically, and the refresh path must itself be cancel-safe.
4. Cancellation: any request tied to a disposed screen or superseded query SHOULD be cancelled. "Fire and forget forever" needs justification.
5. Retries MUST be bounded, backoff-based, and idempotency-aware. Never auto-retry non-idempotent mutations unless delivery-exactly-once semantics are deliberately delegated to the server.
6. Pagination state MUST be explicit (page tokens/cursors kept outside of UI state) and MUST handle out-of-order completions for concurrent page fetches.
7. Serialization MUST be explicit — generated (`json_serializable`/`freezed`) or hand-written — never dynamic map-walking inside widgets. Failures at parse boundaries become domain failures, not crashes.
8. Offline behavior is a declared product decision, not an accident: reads MAY serve stale data if staleness is surfaced; writes MUST be queued explicitly with a conflict rule.
9. Observability: logs MUST carry correlation ids but MUST NOT log secrets, tokens, or personal payloads (see FU-SEC-001). Duration/error metrics SHOULD exist before performance tuning work begins.
10. Versioning: API base config MUST be switchable (staging/prod/v-pinned) via environment config, not recompilation-only constants.

## Honesty requirements

- Client-side "validation" is UX; it is never authorization (server remains the boundary).
- Documentation of retries/caching MUST match the code; TTL/retry defaults that are documented but not implemented are findings.

## Verification

- Error-normalization and retry tests MUST be executable against fake transports (recorded in test evidence).
- Auth flows MUST have tests covering expiry → refresh → retry and refresh-failure → logout.
- Unreachable networks: harness MUST simulate connect-timeout separately from response-timeout where the stack allows.
