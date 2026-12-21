# Settings, Cache, and Notifications

## Canonical settings

```json
{
  "schemaVersion": 1,
  "providers": [
    { "id": "claude", "enabled": true },
    { "id": "codex", "enabled": true },
    { "id": "grok", "enabled": false },
    { "id": "antigravity", "enabled": false }
  ],
  "display": {
    "metric": "remaining"
  },
  "refreshIntervalSeconds": 60,
  "notifications": {
    "enabled": true
  }
}
```

There is no `notifications.reminderMinutes` key in the product schema. A
document written through 11.0.2 that still carries it reads (`NOTIFY-014`);
the key is ignored and never written back.

There is no `updates` block in the product schema. A document written by
10.3.24 through 10.5.1 that still carries `"updates": {"automatic": <bool>}`
still reads (`SET-028`); the block is ignored and never written back.

- `SET-001`: `settings.json` is the only product settings source.
- `SET-002`: Every supported provider, including `antigravity`, appears
  exactly once regardless of its `enabled` value.
- `SET-003`: Array order is provider display order.
- `SET-004`: `display.metric` is `used` or `remaining`.
- `SET-005`: `refreshIntervalSeconds` is an integer in `30..=3600`.
- `SET-006`: Unknown keys, duplicate providers, unknown providers, and invalid
  values are rejected. `apply` also rejects a document missing a provider from
  the catalog. A read (`config show`, `status`) tolerates a missing provider
  instead; see `SET-024`.
- `SET-007`: Reads never rewrite, migrate, normalize, or delete keys.
- `SET-008`: Missing settings return defaults without creating a file.
- `SET-009`: Explicit apply is the only writer.
- `SET-010`: Writes validate first, lock, preserve the previous file, write a
  same-filesystem temporary file, sync, rename, and sync the parent directory.
- `SET-011`: The final file is user-readable and user-writable only.
- `SET-012`: Success returns the canonical stored document.
- `SET-013`: `shell.json` contains no Agent Bar refresh or product settings.

## QML draft state machine

```text
closed
  -> loading
  -> clean
  -> dirty
  -> saving
  -> clean     on matching success
  -> dirty     on failure
```

- `SET-014`: Opening Settings captures an immutable persisted snapshot.
- `SET-015`: Controls remain unavailable until the matching load completes.
- `SET-016`: Every load and save receives a monotonically increasing generation
  ID.
- `SET-017`: A callback may mutate UI state only when its generation still
  matches the active request.
- `SET-018`: Save captures an immutable payload; later draft edits cannot alter
  the in-flight request.
- `SET-019`: Closing the popup never fabricates process completion.
- `SET-020`: Reopening during a save reflects actual busy state.
- `SET-021`: A successful save adopts only the canonical returned document.
- `SET-022`: Restore defaults mutates the draft only.
- `SET-023`: Service startup reads and applies the persisted settings once the
  helper is proven alive: provider visibility and order, display metric, and
  refresh interval govern the bar without the Settings popup ever opening. A
  failed or invalid startup read keeps in-memory defaults, and a load or save
  completed through the popup is newer than the startup read and wins. The
  startup read never touches the popup snapshot state above.
- `SET-024`: A read (`config show`, `status`) against a `settings.json`
  document missing a provider added after that document was written treats
  the missing provider as present with its catalog default `enabled` value,
  entirely in memory; it never writes. `apply` on the same document is still
  strict and rejects it under `SET-006`. The next Settings save from the UI
  writes the full document, which already carries every catalog provider, so
  the file on disk converges without a dedicated command; see the
  2026-09-15 amendment.
- `SET-025`: QML draft validation requires every provider the loaded QML
  knows to be present exactly once, and tolerates a well-formed row (string
  `id`, boolean `enabled`) whose id it does not know. Such a row stays in the
  draft opaque and round-trips to `config apply` untouched. This covers the
  skew every update produces until the shell restarts: the helper on disk is
  newer than the QML in memory and lists a provider the QML has not heard of.
- `SET-026`: A dialog load that fails (non-zero exit, unparseable or invalid
  document) moves the dialog to a terminal `load_failed` phase: controls stay
  locked, no snapshot is fabricated, and the view renders fixed copy naming
  the recovery step (restart the shell). It never stays in `loading`.
- `SET-027`: A first run enables Claude and Codex only. Grok and
  Antigravity are opt-in from Settings, so a provider whose CLI is absent
  never renders as a chip nobody asked for. The default table is an
  exhaustive match over the catalog: adding a provider fails to compile
  until its default is chosen. Existing documents are untouched, because a
  read never rewrites a row it already has (`SET-007`), and a migrated v9
  choice outranks this default (`MIG-009`, `PROD-024`).
- `SET-028` (amended 2026-09-14): `updates.automatic` is removed from the
  product. `updates` is no longer part of the canonical settings document
  and `config apply`/Settings never write it. A document written by
  10.3.24 through 10.5.1 that still carries
  `"updates": { "automatic": <bool> }` still reads (`SET-007`); the block is
  ignored and never written back. Any other key inside `updates`, a
  non-boolean `automatic`, or a non-object `updates` is rejected under
  `SET-006`. See
  `docs/specs/v10/amendments/2026-09-14-remove-update-execution-design.md`.

## Cache files

```text
$XDG_CACHE_HOME/agent-bar/status-v2.json
$XDG_CACHE_HOME/agent-bar/status.lock
$XDG_CACHE_HOME/agent-bar/notification-state-v2.json
$XDG_CACHE_HOME/agent-bar/notification.lock
$XDG_STATE_HOME/agent-bar/maintenance.lock
```

- `CACHE-001`: Cache contains normalized provider data only.
- `CACHE-001A` (added 2026-09-15): The cache entry mirrors the status row.
  It carries no `account` and no `error.code`; `error` is `{ message,
  retryable }`. A document written by an older helper that still carries
  either key still loads: the cache and status structs never
  `deny_unknown_fields` on a nested object, so an unrecognized key inside
  a provider row is ignored, never rejected. See
  `docs/specs/v10/amendments/2026-09-15-drop-unread-status-fields-design.md`.
- `CACHE-001B` (added 2026-10-21): A cache document written before
  `windowMinutes` (`JSON-020A`) still loads; the missing key reads as
  `null` until its next live collection. The
  cache schema version stays 2. A `windowMinutes` of 0 is corrupt and
  follows `CACHE-018`. See
  `docs/specs/v10/amendments/2026-10-21-popup-overview-redesign-design.md`.
- `CACHE-002`: Cache contains no token, credential, raw provider response, raw
  headers, or raw stderr.
- `CACHE-003`: Cache writes use the shared atomic-file primitive and restrictive
  permissions.
- `CACHE-004`: Provider TTL is internal Rust catalog policy.
- `CACHE-005`: Only `Service.qml` performs automatic polling.
- `CACHE-006`: Automatic status uses `cache use`.
- `CACHE-007`: Manual status uses `cache bypass`.
- `CACHE-008`: Single-provider and all-provider collection use identical
  timeout, retry, normalization, and cache paths.

## Collection generations

Each request records `requestedAt` before lock acquisition. Each live provider
generation records `startedAt`, `completedAt`, and an increasing revision.

```text
request
  -> inspect valid cache
  -> acquire generation lock
  -> recheck cache/generation
  -> collect only if still required
  -> atomically publish result and generation
```

- `CACHE-009`: A cache-use caller accepts a valid generation after rechecking
  under the lock.
- `CACHE-010`: A cache-bypass caller accepts a live provider generation only
  when that generation's `startedAt` is equal to or later than its own
  `requestedAt`. A generation already active when force was requested never
  satisfies that request merely because it completed later.
- `CACHE-011`: A force request during an active service collection is retained
  with its exact provider target.
- `CACHE-012`: `Service.qml` owns `pendingForcedTargets`, represented as a set
  of provider IDs or `all`. Requests that arrive during one active helper are
  unioned; `all` dominates. Completion starts exactly one follow-up helper that
  covers that union (one pending ID targets that provider; two or more
  refresh every enabled provider), then clears only the targets captured by
  that follow-up.
- `CACHE-013`: An identical cross-process bypass accepts a qualifying
  generation after lock recheck. Disjoint cross-process provider targets may
  serialize as separate collections; they are never incorrectly treated as
  equivalent or overwritten.
  Known gap (2026-12-21): the helper reads the cache once, before it
  collects, and takes `status.lock` only to merge its results. It does not
  recheck under the lock (`CACHE-009`, `CACHE-013`), so two concurrent helper
  processes may both collect one provider. Neither overwrites the other's
  siblings.
- `CACHE-014`: Provider collection is concurrent with a bounded worker count.
- `CACHE-015`: Child stdout and stderr have size limits.
- `CACHE-016`: Timeout terminates and reaps the process.
- `CACHE-017`: One bounded retry is allowed only for classified transient,
  idempotent failures.
- `CACHE-018`: Corrupt cache is moved aside and rebuilt.
- `CACHE-019`: Cache failure never replaces last good QML state with an empty
  model.
- `CACHE-019A`: Every successful live collection, including cache bypass,
  atomically updates the normalized cache.
- `CACHE-019B`: Status holds the shared maintenance gate across cache and
  notification mutation. It cannot recreate cache/runtime state while an
  exclusive maintenance transaction is active.

The normalized cache has one closed document:

```json
{
  "schemaVersion": 2,
  "revision": 42,
  "providers": {
    "claude": {
      "startedAt": "2026-07-26T18:42:00Z",
      "completedAt": "2026-07-26T18:42:01Z",
      "expiresAt": "2026-07-26T18:47:01Z",
      "status": {}
    }
  }
}
```

`status` is one validated provider schema-v2 object without request-envelope
fields. Provider keys are closed IDs. A single-provider write merges only that
provider under the exclusive lock, increments `revision`, and preserves all
siblings byte-for-byte at the semantic value level. Cache expiry is
`now >= expiresAt`. Unknown top-level fields, version mismatch, invalid
timestamps, invalid provider status, duplicate semantic IDs, or a partial
write quarantine the entire cache document. Unknown fields inside a provider
entry are ignored (`CACHE-001A`).

## Stale behavior

- `CACHE-020`: Initial collection without data uses local `loading`.
- `CACHE-021`: Later collections keep the last snapshot visible.
- `CACHE-022`: Temporary failure with any prior ready result produces `stale`,
  including a retained result with zero percentage windows.
- `CACHE-023`: Auth and missing-CLI transitions clear misleading connected
  state.
- `CACHE-024`: `lastSuccessAt` remains the timestamp of the retained data.
- `CACHE-025`: A provider refresh affects only that provider; an all-provider
  refresh preserves sibling results independently.
- `CACHE-026` (added 2026-10-31): When Claude answers 429 with
  `Retry-After` (delay seconds or an HTTP date), the row written for that
  collection stays fresh until that instant, capped at one hour past the
  collection. `cache use` serves it instead of calling the endpoint again: the
  retained `stale` reading when last good data exists, otherwise the
  `rate_limited` row. A 429 without `Retry-After` follows `CACHE-006` and is
  re-collected on the next poll. `cache bypass` still collects. The hold lives
  in the cache row's `expiresAt`; status JSON does not change.

## Notifications

Thresholds use the normalized used percentage regardless of display mode:

```text
normal:   used < 90
warning:  used >= 90
critical: used >= 95
```

- `NOTIFY-001`: Notification key is provider ID and window ID. The reset
  timestamp is recorded as an observation, never as identity: providers may
  derive it from their own clock and return a different value for the same
  window on every collection.
- `NOTIFY-002`: Notifications only escalate normal -> warning -> critical.
- `NOTIFY-003` (amended 2026-10-31): Each window alerts once when it crosses
  90% (warning) and once when it crosses 95% (critical). The same level never
  repeats inside one window, and dropping back to warning does not rearm
  critical. Only a new window (`NOTIFY-005`) or a higher level speaks again.
- `NOTIFY-004`: Runtime notification state persists across shell restarts.
- `NOTIFY-005`: Recovery below 90, a change between `null` and a timestamp, or
  a reset moving by more than the jitter tolerance silently rearms. A window a
  ready provider stops reporting is pruned. A window whose reset has elapsed
  is pruned only when that same cycle reached the provider live rather than
  replaying it from cache.
- `NOTIFY-006`: Stale data and provider failures do not trigger usage alerts.
- `NOTIFY-007`: Disabling notifications produces no message and deletes no
  provider/cache data.
- `NOTIFY-008`: The single settings toggle controls all Agent Bar usage alerts.
- `NOTIFY-009`: Notification copy is safe English. The title names the
  provider and the window; the body states the percentage in the metric
  selected in Settings and, when the reset is known, the humanised time until
  it. Trigger thresholds stay on `usedPercent` regardless of the displayed
  metric.
- `NOTIFY-010`: Notification state is persisted only after successful dispatch
  confirmed by process exit `0`.
- `NOTIFY-011`: `Service.qml` requests evaluation with
  `status notifications evaluate`; Rust performs the transition, dispatch, and
  persistence algorithm.
- `NOTIFY-012`: Delivery is at-least-once. A process or machine crash after the
  desktop notification is accepted but before state fsync may repeat that one
  notification on recovery; the product does not claim impossible exactly-once
  desktop delivery.
- `NOTIFY-013`: Two observed resets describe the same window when they differ
  by at most 60 seconds. Sub-second drift is expected: a provider may compute
  `resets_at` from its own clock per response.
- `NOTIFY-014` (amended 2026-10-31): `notifications.reminderMinutes` is
  removed with the repeat it configured. A document written through 11.0.2
  that still carries an integer in `15..=1440` reads (`SET-007`), on
  `config show`, `status`, and `config apply` alike; the key is ignored and
  never written back. Any
  other value is rejected under `SET-006`.

Notification evaluation acquires `notification.lock`, reloads state, evaluates,
dispatches, and persists before releasing the lock. Entries are processed in
provider settings order and then window order. Each successful dispatch is
persisted atomically before the next entry, so a later failure does not lose
earlier acknowledgements. Recovery/rearm transitions that require no message
are persisted under the same lock.

Known gap (2026-12-21): the implementation takes `notification.lock` for each
atomic save, not for the whole evaluation, so two concurrent evaluations could
send the same alert. `Service.qml` is the only caller that requests
evaluation and runs one status helper at a time (`ARCH-013`).

The state document is closed and sorted by provider/window:

```json
{
  "schemaVersion": 2,
  "entries": [
    {
      "providerId": "claude",
      "windowId": "session",
      "resetAt": "2026-07-26T22:00:00Z",
      "level": "warning",
      "notifiedAt": "2026-07-26T18:42:00Z"
    }
  ]
}
```

`resetAt` is either a UTC RFC 3339 string or `null`. `notifiedAt` is the UTC
RFC 3339 timestamp of the last successful dispatch for this key. Allowed persisted levels are `warning` and
`critical`; normal/rearmed keys are removed. Duplicate provider/window keys,
unknown providers, unknown fields, or invalid timestamps quarantine the state
and start a safe empty evaluation.

The backend is the resolved executable `notify-send`. Rust waits at most five
seconds for:

```text
notify-send
  --app-name=Agent Bar
  --urgency=normal|critical
  <title>
  <body>
```

Warning title is `<Provider> <Window> is running low`; critical title is
`<Provider> <Window> is almost out`. Body is `<value>% <unit>. Resets in
<countdown>.` when the reset is known and still ahead, `<value>% <unit>.
Resets now.` once it has passed, and `<value>% <unit>.` when the window
carries no reset timestamp. `<unit>` is `left` or `used`, following the
Settings display metric; `<countdown>` is the same humanised form the popup
renders, shared with QML through one pinned table. Values pass the normal
plain-text sanitizer. Spawn failure, timeout, signal, or nonzero exit is a
dispatch failure: report it on stderr, leave that key unadvanced, continue no
later notifications in that evaluation, and still return the valid status
envelope.
