# FU-STATE-001 — State management (library-neutral)

## Scope

Applies whether a project uses Provider, Riverpod, Bloc/Cubit, GetX, MVVM, ChangeNotifier/ValueNotifier, or another approach. This standard defines contracts any of them can meet. It never instructs agents to migrate a project's existing library.

## Requirements

1. State ownership MUST be explicit: each piece of app state has one owner; widgets read state through the project's chosen mechanism. Temporary UI state (focus nodes, form controllers, tabs) MAY stay local.
2. Business decisions MUST NOT live inside widget `build` methods; they belong in state containers, domain logic, or use-cases.
3. State mutation MUST be testable without widgets: a state container's logic SHOULD be unit-testable by calling its API directly (async as needed, no `flutter_test` required unless UI state is intrinsic).
4. Async flows MUST model, at minimum, the states actually possible: in-flight, success with data, success-but-empty, failure (with recoverable error information), and stale-while-refreshing where the product needs it. Silently swallowed exceptions are findings.
5. Dispose discipline: anything with lifecycle (streams, timers, controllers, listeners) SHOULD be closed/disposed by the owner. The analyzer catches some discards (`unawaited_futures`, `close_sinks`) when the relevant lints are enabled; skills MUST check the remaining cases manually.
6. Selective rebuild: avoid whole-page rebuilds per keystore; use the project library's selective-read mechanism (`Selector`, `select` on BlocBuilder, etc.) where the code already does so; do not introduce new idioms a project hasn't chosen.

# FU-STATE-002 — Navigation and routing

## Scope

Navigator-1, Navigator-2/non-declarative, and go_router-based navigation. Deep links, auth-guarded routes, nested stacks.

## Requirements

1. Routing schema MUST declare whether the app uses paths as truth (deep-linkable) or imperative stacks; hybrid behavior MUST be documented per route.
2. Route guards (auth, onboarding) MUST validate the state snapshot at resolution time, not only at action time; a token revocation SHOULD redirect predictably.
3. Deep-link parsing MUST use an explicit, tested mapping (path → route data). Unhandled links SHOULD fail loudly in debug and be logged (never crash) in release.
4. Restored state: the app SHOULD survive process death on platforms that support restoration (`restorationScopeId`) for primary flows, or state that restoration is deliberately unsupported.
5. Predictive back (Android 13+): when enabled, custom route transitions MUST be tested against `BackPressed` AND the app SHOULD declare its predictive-back posture per platform.
6. Dialogs/bottom sheets invoked imperatively MUST be reachable through the route tree in tests: a navigation audit MUST NOT rely on `BuildContext`-from-nowhere patterns that break widget tests.
7. Navigation lifecycle: listeners performing navigation on async events MUST check mounted/valid context before popping/pushing (disposal race in async flows).

## Verification

- Nav flows verified in widget tests with `tester.takeException()` on.
- Deep links verified by pumping route URIs into the router in widget tests where the framework supports it, otherwise with a documented manual check.
- Auth guard behavior verified by state-snapshot manipulation, not by trusting initial route snapshots.
