# New Provider Guide

Adding a provider is a cross-contract change. It requires Rust metadata and
normalization, deterministic fixtures, an approved icon, official installation
and login behavior, QML rendering compatibility, settings migration, and
documentation.

## Adapter

Implement the two required methods; `discover` and `login_command` have
catalog-driven default bodies that none of the four shipped adapters
override:

```rust
pub trait ProviderAdapter: Send + Sync {
    fn descriptor(&self) -> &'static ProviderDescriptor;

    // Defaulted: catalog-driven discovery.
    fn discover(
        &self,
        env: &ExecutionEnvironment,
    ) -> Result<Discovery, CatalogError> { /* default body */ }

    // Defaulted: login argv from the catalog descriptor.
    fn login_command(
        &self,
        discovery: &Discovery,
    ) -> Result<ProcessSpec, LoginError> { /* default body */ }

    fn collect<'a>(
        &'a self,
        context: &'a CollectionContext<'a>,
        discovery: &'a Discovery,
    ) -> BoxFuture<'a, ProviderResult>;
}
```

(The `/* default body */` comments are intentional documentation elision —
the real bodies live in `src/providers/adapter.rs` and stay out of the
doc.)

`CollectionContext` provides narrow environment, process, HTTP, filesystem,
and clock capabilities. Do not force HTTP/filesystem/composite providers into a
fake command abstraction.

## Catalog entry

Add exactly one descriptor containing:

- stable lowercase ID;
- English display name;
- approved icon key;
- official HTTPS documentation page for installation;
- executable and login discovery metadata;
- login argv;
- TTL and timeout;
- output cap and retry policy.

Use the typed `ProviderDescriptor` and path-template shape in
`docs/specs/v10/02-target-architecture.md`. The catalog is the only provider
order and metadata source. Never store an installer script URL as the
`view_installation` target, and never concatenate login argv into a shell
string.

The adapter, not the descriptor, owns collection source precedence, stable
window IDs/labels, bounded filesystem traversal, parser fixtures, and raw-error
classification. Add those values to the locked collection-policy table before
implementing a new provider.

## Discovery

Collection availability and login availability are separate. A provider may
collect from existing HTTP credentials or local data without an installed
interactive login CLI.

CLI discovery verifies executable permission, not only file existence.

Consulting the collection executable is itself optional: Claude collects
purely from credential files plus HTTP and never reads the
collection-discovery result. Grok does the same while its token is valid and
only resolves the discovered executable to run `grok models` when the token
expired; Codex and Antigravity always resolve it.

## Process invocation notes

- Antigravity forces `NO_COLOR=1`/`TERM=dumb` into the environment to
  guarantee plain non-interactive output, plus an
  `agy --version` guard call before `agy --print /usage --output-format json`
  (windows are read by their stable bucket ids); a CLI older than
  1.1.11 is refused without ever running the usage command, because older
  builds forward `/usage` to the model as an ordinary prompt. Both calls sit
  behind a reachability probe (`GET https://oauth2.googleapis.com/` through
  the shared `HttpClient` seam, no headers, body cap zero): a transport
  failure returns `NetworkError` without spawning `agy`, because the CLI
  answers a failed token refresh in its refresh-ahead window with an
  interactive browser sign-in it offers no flag to disable. Any HTTP answer,
  including 404 or a refused redirect, counts as reachable.
- Codex retries the app-server RPC through the same shared retry helper HTTP
  providers use (`providers::retry::retry_once_if_transient`), one extra
  attempt after the catalog's retry delay when the first attempt times out.
  There is no other collection path: an app-server failure or a CLI that
  does not support `app-server` is a typed provider error, never a
  filesystem read.

## Normalization

Return typed percentage windows:

- stable ID and English label;
- finite used/remaining values in `0..=100`;
- sum within 0.01 of 100;
- UTC reset or `null`;
- typed provider state and safe error/action.

Do not return:

- raw provider output;
- HTML/ANSI;
- credentials or account identifiers;
- `-1` or textual sentinels;
- spend, balance, credits, currency, cost, or arbitrary extras.

A connected provider with no percentage quota returns an empty windows array.
The UI renders `—`. A later empty array does not replace a cached row that
still has windows. That row stays stale and keeps the last percentage.

## Error mapping

Map raw failures to:

```text
cli_missing
unauthenticated
rate_limited
network_error
provider_error
```

Temporary failure with last good data becomes `stale` at the coordinator.
Failure rows are cached only for stale retention; they are never served fresh,
except a `rate_limited` row until its `Retry-After` instant, so the next
automatic collection retries live.

Messages are safe English copy. Control flow never uses regex over a
human message. The one allowed exception is an explicit, allowlisted
substring inside the Rust adapter, when the provider exposes no typed signal:
each marker is a literal (a named constant for new markers) and has a unit test
for a look-alike that must NOT match. New markers must also carry a comment
naming the upstream source file they were read from; Codex is the reference,
Antigravity predates this rule. Examples: Antigravity's `not signed in`,
Codex's `CODEX_AUTH_REQUIRED_MARKER` (`authentication required`, from
`codex-rs/app-server/src/request_processors/account_processor.rs`). Re-verify
the upstream text when bumping a provider CLI. Any `account/rateLimits/read`
error whose message happens to embed `authentication required` for a
non-account reason (a proxy `407 Proxy Authentication Required` surfaced in
the message is the plausible case) would classify as unauthenticated; the
marker was chosen because upstream exposes no typed signal, and live QA with
a signed-out Codex is the check.

Prove unauthenticated explicitly: a signed-out account must never fall through
to obsolete local data (`JSON-007`). For a provider with a local fallback
(Grok's `auth.json`), add a test that pairs the signed-out signal with a
stale local fixture and asserts `unauthenticated`. Codex has no local
fallback, so its signed-out test only needs to assert the app-server
outcome maps to `unauthenticated`.

## Required fixtures

For the new provider add:

- ready percentage data;
- connected with no percentage window;
- missing collection source;
- login unavailable;
- unauthenticated;
- rate-limited;
- network failure;
- malformed output;
- timeout/termination;
- sanitization probe;
- single-provider/all-provider equality.

Tests use fake process/HTTP/filesystem data only.

## UI and assets

- Add the approved provider icon. Monochrome marks must be a
  white-on-transparency mask (mark-grade artwork, not a filled app icon);
  the runtime tints them to the theme foreground at render time.
- Verify the chip, the sidebar entry (with a name and icon-only), the
  provider detail (notes, actions, every window), every state, keyboard
  order, and accessibility label.
- Add light/dark deterministic screenshots.
- Do not add provider-specific parsing or arbitrary fields to QML.

## Completion checklist

1. Descriptor and adapter.
2. Fixtures and contract tests.
3. Settings schema/default/migration update.
4. Bundle receipt and icon.
5. QML state/accessibility tests.
6. Active documentation.
7. Full Rust, QML, manifest, bundle, and legacy gates.
