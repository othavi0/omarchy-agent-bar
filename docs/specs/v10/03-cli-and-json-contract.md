# Private CLI and JSON Contract

Amended by the plugin-ID rename (2026-08-06):
`docs/specs/v10/amendments/2026-08-06-plugin-id-rename-design.md`. The plugin ID
is `othavi0.agent-bar`; it read `agent-bar.usage` when this document was
approved.

Amended by the banked usage resets design (2026-09-22):
`docs/specs/v10/amendments/2026-09-22-usage-resets-design.md`. `resets`
replaces `rateLimitResetsAvailable` on every provider row, and the `reset`
command claims a banked Claude usage reset.

The bundled helper is not the normal user interface. Its command contract is
still strict because QML, tests, recovery procedures, and migration depend on
it.

## Grammar

```text
agent-bar
agent-bar status
agent-bar status format human|json
agent-bar status provider <id>
agent-bar status cache use|bypass
agent-bar status notifications evaluate|skip

agent-bar login <provider>

agent-bar config show
agent-bar config apply stdin
agent-bar config apply file <path>
agent-bar config apply json <value>

agent-bar update
agent-bar update check
agent-bar update apply
agent-bar update status
agent-bar update run <txid>
agent-bar uninstall
agent-bar uninstall purge

agent-bar reset claude <reset-id>

agent-bar help
agent-bar help <command>
agent-bar version
```

- `CLI-001`: Bare `agent-bar` equals `status format human`.
- `CLI-002`: `status` clauses may appear in any order.
- `CLI-003`: A clause may appear at most once.
- `CLI-004`: Duplicate clauses, missing values, unknown words, unsupported
  providers, and unknown values are hard errors.
- `CLI-005`: `cache use` is the default.
- `CLI-005A`: `notifications skip` is the default. Only the shared Quickshell
  service uses `notifications evaluate`.
- `CLI-006`: `--help` and `--version` are the only accepted double-dash aliases.
- `CLI-007`: Every other legacy command, alias, and flag is rejected.
- `CLI-008`: `RUST_LOG` controls diagnostics; there is no verbose argument.
- `CLI-009`: **Retired**, removed by the 2026-09-15 amendment. `setup` no
  longer exists; it is a grammar error like any other unknown verb.
- `CLI-010`: Public help describes the plugin-first product and labels the
  helper CLI as diagnostics/recovery.

## Output and exit behavior

- `CLI-011`: `status format json` writes exactly one status schema-v2 JSON
  object followed by a newline to stdout.
- `CLI-012`: Human mode writes terminal-safe English text.
- `CLI-013`: Diagnostics and logs go to stderr.
- `CLI-014`: Provider failures are data. A valid envelope exits `0` even when
  one or all providers are in typed failure states.
- `CLI-015`: Syntax, settings, contract, serialization, and transaction
  failures exit nonzero.
- `CLI-016`: Serialization failure never becomes blank stdout.
- `CLI-017`: Login returns the official provider process status when it can be
  represented safely; signal termination or invalid platform status maps to
  `1`.
- `CLI-017A`: `version` writes exactly the package semantic version plus
  newline to stdout, writes no success text to stderr, performs no discovery or
  I/O beyond output, and exits `0`.

Reserved helper exit codes:

| Code | Meaning |
| --- | --- |
| `0` | Request processed and output contract satisfied |
| `1` | Delegated login or generic operation failure |
| `2` | CLI grammar or unsupported value |
| `3` | Settings/input validation |
| `4` | Status/schema/serialization invariant |
| `5` | Plugin integration or transaction failure |
| `70` | Unexpected internal failure |

Provider operational states never use these codes in JSON status mode.

## Status schema v2

Representative response:

```json
{
  "schemaVersion": 2,
  "helperVersion": "10.0.0",
  "generatedAt": "2026-07-26T18:42:00Z",
  "request": {
    "provider": null,
    "cache": "use"
  },
  "providers": [
    {
      "id": "claude",
      "name": "Claude",
      "state": "ready",
      "source": "live",
      "plan": {
        "id": "max",
        "label": "Max"
      },
      "windows": [
        {
          "id": "session",
          "label": "5-hour",
          "usedPercent": 42.0,
          "remainingPercent": 58.0,
          "resetsAt": "2026-07-26T22:00:00Z",
          "windowMinutes": 300
        }
      ],
      "resets": [],
      "lastSuccessAt": "2026-07-26T18:42:00Z",
      "error": null,
      "action": null
    }
  ]
}
```

### Provider states

```text
loading
ready
stale
cli_missing
unauthenticated
rate_limited
network_error
provider_error
```

- `JSON-001`: `ready` means fresh usable data.
- `JSON-002`: `stale` retains last good data after a temporary refresh failure.
- `JSON-003`: `cli_missing` means an executable required by the selected
  collection source was not found in its documented search locations.
- `JSON-004`: `unauthenticated` means credentials or provider session are
  absent or rejected, independent of login-executable availability.
- `JSON-005`: `rate_limited`, `network_error`, and `provider_error` apply when
  no usable cached result exists.
- `JSON-006` (amended 2026-09-15): If usable cached data exists after a
  temporary failure, state is `stale`. `error.message` and `error.retryable`
  carry the failure; `error.code` is retired.
- `JSON-007`: Missing CLI and authentication failures do not present obsolete
  usage as connected.
- `JSON-008`: `loading` belongs to the shared service model before a final
  helper response. A completed `status` envelope must not serialize `loading`.

### Field invariants

- `JSON-009`: `schemaVersion` is integer `2`.
- `JSON-009A`: `helperVersion` is the helper's strict semantic version and
  equals the plugin manifest version in a healthy bundle.
- `JSON-010`: Provider IDs are `claude`, `codex`, `grok`, or `antigravity`.
- `JSON-011`: `source` is `live`, `cache`, or `null`.
- `JSON-012`: Percentages are finite numbers in `0..=100`.
- `JSON-013`: Used plus remaining equals `100` within `0.01`.
- `JSON-014`: Reset timestamps are UTC RFC 3339 strings or `null`.
- `JSON-015`: No value uses `-1`, NaN, infinity, or a string sentinel.
- `JSON-016`: Status without `provider` returns enabled providers in settings
  order.
- `JSON-017`: Explicit `provider <id>` returns one supported provider even if
  disabled in normal settings.
- `JSON-018` (amended 2026-09-15): Plan is a structured object or `null`.
- `JSON-019`: **Retired**, removed by the 2026-09-15 amendment. `account` no
  longer exists in the schema.
- `JSON-020`: Provider windows have stable IDs and English labels.
- `JSON-020A` (added 2026-10-21): Every window carries `windowMinutes`, the
  nominal window length as a positive integer of whole minutes, or `null`
  when the provider defines none. The key is always present. Codex reads
  `windowDurationMins`; Claude reports 300 for the session and 10080 for
  weekly windows; Antigravity reports 300 for `-5h` and 10080 for
  `-weekly`; Grok reports 10080 only for an explicit weekly period. Since
  the pace tick left the popup (2026-10-31), QML does not read it; it
  stays in the status and cache contract, and no consumer derives a
  duration from `id` or `label`. See
  `docs/specs/v10/amendments/2026-10-21-popup-overview-redesign-design.md`
  and `docs/specs/v10/amendments/2026-10-31-popup-grid-layout-design.md`.
- `JSON-021`: `lastSuccessAt` records the data generation, not the current
  display time.
- `JSON-022`: A provider error does not invalidate successful siblings.
- `JSON-022A`: A connected provider may return an empty `windows` array when
  its account exposes no percentage quota.
- `JSON-022B`: The schema has no spend, balance, credits, currency, cost,
  arbitrary extras, or generic monetary facts. A window whose percentage was
  derived from a limit ratio carries only `usedPercent`/`remainingPercent`
  (PROD-019A).
- `JSON-022C`: **Withdrawn**, replaced by `JSON-022D` in the 2026-09-22
  amendment. `rateLimitResetsAvailable` no longer exists in the schema.
- `JSON-022D`: `resets` is a required array on every provider row. A row
  without resets carries `[]`. Each entry is a `UsageReset`:

  ```json
  {
    "id": "cedar-ember:opus55-launch-promax-20260921",
    "kind": "full",
    "label": "Claude Opus 5.5 launch",
    "available": 1,
    "total": 1,
    "clears": ["session", "weekly"],
    "expiresAt": "2026-10-22T16:00:00Z",
    "refillsAt": null,
    "cooldownUntil": null,
    "claimable": true
  }
  ```

  `available` and `total` count resets, not money; `JSON-022B` still bans
  monetary fields.
- `JSON-022E`: `label` passes the same sanitization as a dynamic model
  label (plain text, control characters stripped, length capped at 64). The
  grant id in `id` is lowercased and limited to `[a-z0-9-]`, at most 48
  characters, behind one of the fixed prefixes/literals
  `cedar-ember:<grant id>`, `juniper-tide`, or `codex-credits`.
- `JSON-022F`: `claimable` is true only when the helper can claim that reset
  through the `reset` command right now. Codex resets are never claimable
  here; Codex owns that action.
- `JSON-022G`: `kind` is one of `session`, `weekly`, `fable`, `full`, or
  `null`, and is always serialized. `fable` returns what Fable used to the
  weekly limit; it does not clear the weekly window. Claude resets always
  carry a kind; `codex-credits` carries `null`. A cache row written before
  the field existed loads with `kind` `null`. Any other value is invalid.
  On a `fable` reset, `clears` names the scoped weekly window whose use
  goes back to the weekly limit. See the 2026-11-10 reset kinds amendment.

### Structural and semantic validation

The checked-in JSON Schema validates structure, closed enums, required fields,
unknown fields, primitive ranges, formats, and state-specific shapes. Rust
also runs a semantic validator before serialization. The semantic validator
owns invariants that JSON Schema cannot express safely:

- used plus remaining equals `100` within `0.01`;
- provider IDs are unique and follow request/settings order;
- window IDs are unique within a provider;
- an explicit-provider response contains exactly that provider;
- timestamps and source/state relationships are coherent;
- `helperVersion` equals the running package version;
- no completed envelope contains `loading`.

Both validators are mandatory. Passing the structural schema alone does not
make an envelope valid.

Completed provider state truth table:

| State | `source` | `windows` | `lastSuccessAt` | `error` | `action` |
| --- | --- | --- | --- | --- | --- |
| `ready` | `live` or `cache` | zero or more | required | `null` | `null` |
| `stale` | `cache` | zero or more retained | required | non-null | `retry` |
| `cli_missing` | `null` | empty | `null` | non-null, not retryable | `view_installation` |
| `unauthenticated` | `null` | empty | `null` | non-null | `login` or `view_installation` |
| `rate_limited` | `null` | empty | `null` | non-null, retryable | `retry` |
| `network_error` | `null` | empty | `null` | non-null, retryable | `retry` |
| `provider_error` | `null` | empty | `null` | non-null | `retry` |

`stale` exists for a retryable refresh failure with a retained prior ready
result. A previously ready provider with no percentage window retains its
plan/last-success state, remains `stale`, and renders `—`; it never
fabricates a window.

### Discovery-to-state mapping

Collection availability and login availability are evaluated independently:

| Collection result | Login executable | Provider state/action |
| --- | --- | --- |
| Available | either | collect; login availability does not change state |
| Required collection executable missing | either | `cli_missing` / `view_installation` |
| Credentials/session absent or rejected | available | `unauthenticated` / `login` |
| Credentials/session absent or rejected | missing | `unauthenticated` / `view_installation` |
| Collection attempted and rate-limited | either | `rate_limited` / `retry` |
| Collection attempted and network failed | either | `network_error` / `retry` |
| Collection attempted and payload invalid | either | `provider_error` / `retry` |

Absence of a login-only executable never converts otherwise collectable data
to `cli_missing`. Only Claude reports `rate_limited` today; a 429 from another
provider is a `provider_error`.

### Error and action

```json
{
  "state": "cli_missing",
  "source": null,
  "plan": null,
  "windows": [],
  "resets": [],
  "lastSuccessAt": null,
  "error": {
    "message": "Codex collection executable was not found.",
    "retryable": false
  },
  "action": {
    "kind": "view_installation",
    "label": "Install guide",
    "target": "https://github.com/openai/codex"
  }
}
```

Allowed action kinds:

```text
retry
login
view_installation
```

- `JSON-023`: The real installation target must be an allowlisted official
  HTTPS URL from the Rust provider catalog.
- `JSON-024`: Login actions contain no shell command string.
- `JSON-025`: QML maps the closed action kind to a typed service method.
- `JSON-026`: Raw provider errors never become `message`.
- `JSON-027`: Messages are safe English plain text.
- `JSON-028`: HTML, ANSI, control characters, tokens, and provider payloads are
  rejected or sanitized at the Rust boundary.

## Settings command contract

- `CLI-018`: `config show` is read-only and returns canonical settings JSON.
- `CLI-019`: A missing settings file returns defaults without creating it.
- `CLI-020`: `config apply` accepts exactly one complete document.
- `CLI-021`: Validation completes before the write lock is taken or the
  settings file is touched. Opening the store may first create the empty
  `maintenance.lock`.
- `CLI-022`: Success returns the canonical stored document on stdout.
- `CLI-023`: Failure leaves the previous file byte-for-byte intact.
- `CLI-023A`: Successful `config show` and `config apply` write exactly one
  settings schema-v1 object plus newline to stdout. Diagnostics use stderr.

## Maintenance command contract

Amended by git-plugin-distribution (2026-08-05):
`docs/specs/v10/amendments/2026-08-05-git-plugin-distribution-design.md`.
`uninstall` no longer stages, exchanges, or rolls back the plugin directory
in-process; it resolves `omarchy` and `systemd-run` to absolute paths, then
detaches unconditionally to the Omarchy CLI as a transient
`systemd-run --user` unit and returns once the handoff is accepted.

Amended by the 2026-09-14 update-execution removal:
`docs/specs/v10/amendments/2026-09-14-remove-update-execution-design.md`.
`update apply` and `update run` are gone; the helper keeps only the
read-only `update check`. When a check finds a newer release, Settings
shows the target version, a release-notes link, a marketplace-page link,
and the command the user runs themself:
`omarchy plugin update othavi0.agent-bar && omarchy-restart-shell`. The
plugin never fetches, installs, or restarts the shell on its own.

Amended by the 2026-09-22 in-popup update apply:
`docs/specs/v10/amendments/2026-09-22-update-apply-in-popup-design.md`.
`update apply` returns as a foreground command that runs only after the
user confirms in the popup or at a TTY. It runs the Omarchy plugin
manager once and reports a typed result. `update run`, the transient
unit, and the automatic shell restart stay removed. The terminal fallback
command is now
`omarchy plugin update othavi0.agent-bar --yes && omarchy-restart-shell`.

Amended by the 2026-09-22 detached update run:
`docs/specs/v10/amendments/2026-09-22-update-apply-detached-design.md`.
It supersedes the foreground mechanism above. A successful fast-forward
makes the shell reload the plugin service, which stops any helper the old
service started, so `update apply` now only starts a transient user unit.
The unit runs `update run`, and `update status` reports what it did
through two state files. `CLI-029` keeps the confirmation contract;
`CLI-029A`, `CLI-029B`, and `CLI-029C` below replace the earlier
`CLI-029A` and `CLI-029B`.

- `CLI-024`: **Retired**, removed by the 2026-09-15 amendment. `doctor scan`
  no longer exists.
- `CLI-025`: **Retired**, removed by the 2026-09-15 amendment. `doctor clean`
  no longer exists.
- `CLI-026`: `uninstall` preserves settings and migration backups.
- `CLI-027`: `uninstall purge` additionally deletes settings and owned backups
  only after an explicit UI or interactive confirmation, and only before the
  detached `omarchy plugin remove` handoff.
- `CLI-028`: QML passes structured intentions; it never concatenates command
  strings.
- `CLI-029`: `update apply` takes no argument. In a non-TTY it reads
  exactly one JSON document from stdin, with optional surrounding
  whitespace and nothing after it:
  `{"schemaVersion":1,"operation":"update","confirmed":true,"targetVersion":"<version>"}`.
  `targetVersion` is a non-empty `major.minor.patch` string. Unknown
  fields and any other input exit `3` before any lock, file, or process.
  In a TTY it asks for the exact phrase `update agent-bar`.
- `CLI-029A`: After confirmation, `update apply` logs
  `confirmed <targetVersion>` on stderr (`confirmed` alone after the TTY
  phrase), resolves `omarchy` and `systemd-run` to absolute paths (exit
  `5` when either is missing), and resolves its own executable path. It
  creates the marker `$XDG_STATE_HOME/agent-bar/update-running.json`
  atomically, by hard link from a temporary file, so two racing launchers
  never both start a unit:
  `{"schemaVersion":1,"operation":"update","txid":"<txid>","startedAt":"<RFC 3339>","targetVersion":"<version>","fromVersion":"<tree version>"}`
  (`targetVersion` is `null` after the TTY phrase, and `fromVersion` is the
  plugin root's `bundle.json` version, `null` when unreadable). When a
  marker younger than 240 seconds already exists and no
  `update-result.json` carries its `txid`, it prints
  `{"schemaVersion":1,"operation":"update","result":"already_running"}`
  and starts nothing. Any other existing marker is stale: it is taken over
  only while it still holds the bytes that were read, so a marker another
  launcher wrote meanwhile is never removed. Once its marker is in place it
  deletes any unread `update-result.json` and runs
  `systemd-run --user --collect --no-block --unit=agent-bar-update-<txid>
  --property=RuntimeMaxSec=240 --setenv=HOME=<home>
  --setenv=XDG_STATE_HOME=<state home> --setenv=PATH=<path> --
  <helper> update run <txid>`. The 240 second limit leaves a minute past
  the 60 second lock wait plus the 120 second plugin-manager timeout. The
  `--setenv` values are the caller's, with
  `XDG_STATE_HOME` defaulting to `$HOME/.local/state`, so the unit reads
  and writes the same files and finds the same tools as the caller. On
  success it prints
  `{"schemaVersion":1,"operation":"update","result":"started","unit":"agent-bar-update-<txid>"}`
  and exits `0`. When `systemd-run` fails, it deletes its own marker and
  exits `5`. It returns before anything writes the plugin tree, and it never
  takes the maintenance lock.
- `CLI-029B`: `update status` takes no argument and prints exactly one JSON
  object plus newline. With neither state file it prints
  `{"schemaVersion":1,"operation":"update","status":"none"}`. While the
  marker is younger than 240 seconds it prints
  `{"schemaVersion":1,"operation":"update","status":"running","startedAt":"<RFC 3339>","targetVersion":<version or null>}`.
  When `update-result.json` exists it prints `"status":"finished"` followed
  by the result document's fields, whatever its `txid`, and deletes the
  file, so each result is reported once. It deletes the marker with it only
  when the marker carries the same `txid`. A marker older than 240
  seconds, or an unreadable one, with no result is reported once as
  `"status":"finished"` with the marker's `txid` (`null` when unreadable),
  its `fromVersion`, and the tree version on disk as `installedVersion`,
  and is deleted; only the marker this read judged is deleted. When both
  versions are known and differ, the result is `updated` with
  `"restartRequired":true`; otherwise it is `failed` with
  `"restartRequired":false`. It never takes the maintenance lock. It exits
  `0`, or `5` when a state file cannot be read or renamed.
- `CLI-029C`: `update run <txid>` is the unit body. It takes exactly one
  argument, the 32 lowercase hex digits of the run's `txid`; any other
  form exits `2`. It retries the exclusive maintenance lock every 500 ms
  for up to 60 seconds and reports `locked` when the lock stays held. It
  holds the lock for the whole plugin-manager run, so a status collection
  or settings apply that starts meanwhile waits on the shared lock, up to
  the run's 120 second budget, rather than failing. It reads the tree version
  from the plugin root's `bundle.json`, runs
  `omarchy plugin update othavi0.agent-bar --yes` in its own process group
  with `GIT_TERMINAL_PROMPT=0`, stdin closed, and a 120 second timeout
  that kills the whole group, then reads the tree version again. A tree
  version that changed is `updated` whatever the exit status or timeout.
  Otherwise exit `0` is `up_to_date`, a timeout is `timed_out`, and a
  non-zero exit maps by the plugin manager's stderr: `cannot fast-forward`
  to `local_changes`, `fetch failed` to `fetch_failed`,
  `failed validation` to `validation_failed`, and anything else to
  `failed`. A missing `omarchy` or an unreadable tree version is `failed`
  without running the plugin manager. It writes
  `$XDG_STATE_HOME/agent-bar/update-result.json` atomically (temporary
  file plus rename, mode `0600`):
  `{"schemaVersion":1,"operation":"update","txid":"<txid>","result":"<result>","fromVersion":"<before>","installedVersion":"<after>","restartRequired":<bool>,"finishedAt":"<RFC 3339>"}`.
  A version is `null` only when `bundle.json` was unreadable at that
  point, and `restartRequired` is true only for `updated`. It then deletes
  the running marker only when it carries the same `txid`; a run whose
  marker is missing still runs and writes its result. It writes one stderr
  line
  `agent-bar: update run: <result>`, prints nothing on stdout, and exits
  `0`. Only a failure to write the result file exits `5`. Plugin-manager
  output never enters the file, stdout, or stderr. It never restarts the
  shell, touches settings or cache, or retries the plugin manager.
- `CLI-030`: Uninstall never touches unrelated Omarchy plugins or layout
  entries.
- `CLI-031`: Notification dispatch failure is reported on stderr, does not
  invalidate an otherwise valid status envelope, and does not persist a false
  deduplication success.

## Reset command contract

Amended by the banked usage resets design (2026-09-22):
`docs/specs/v10/amendments/2026-09-22-usage-resets-design.md`. Numbered from
`CLI-032` because `CLI-030`/`CLI-031` above were already assigned when this
amendment landed.

`agent-bar reset claude <reset-id>` claims one banked Claude usage reset.

- `CLI-032`: The grammar accepts only `reset claude <reset-id>`. Any other
  provider is a grammar error (`CLI-007`). A reset id that fails
  `JSON-022E`, or that names no claim program (`codex-credits`), exits with
  `VALIDATION` before any filesystem or network access.
- `CLI-033`: The command reads the same credentials file as collection and
  applies the same expiry precheck. It reads the organization uuid from
  `$HOME/.claude.json` at `oauthAccount.organizationUuid` and accepts only
  36 hex digits and hyphens. A missing file, a missing key, or any other
  value returns `unavailable` before any request, because signing in again
  does not create the key. The uuid, the token, and the request body never
  reach logs, cache, or stdout.
- `CLI-034`: The command fetches usage first, with the collection headers
  and the collection retry policy, and claims only a reset that the fresh
  response lists as `claimable`. An id that the fresh response does not
  list, or lists as not claimable, returns `unavailable` without a POST.
- `CLI-035`: The claim is one `POST` to
  `https://api.anthropic.com/api/organizations/<uuid>/reset_rate_limits`
  with `Content-Type: application/json`, the collection headers, and a body
  of `program` (`cedar_ember` or `juniper_tide`), `grant_id` for
  `cedar_ember`, and a fresh `request_id` in UUID v4 form. `grant_id` is
  the raw grant id from the fresh usage response whose sanitized form
  matches the reset id; when more than one grant matches, the command
  returns `unavailable` without a POST. The POST follows
  the GET discipline: HTTPS only, no redirects, body size cap, provider
  timeout. The POST is never retried.
- `CLI-036`: stdout is exactly one JSON object plus newline:

  ```json
  {
    "schemaVersion": 1,
    "operation": "reset",
    "provider": "claude",
    "resetId": "cedar-ember:opus55-launch-promax-20260921",
    "result": "reset",
    "resetsLeft": 0,
    "cooldownUntil": null,
    "clears": ["session", "weekly"]
  }
  ```

  `result` is one of `reset`, `already_used`, `not_limited`, `cooldown`,
  `ineligible`, `unavailable`, `unauthenticated`, `network_error`,
  `provider_error`, or `unconfirmed`. Every one of them exits `0`; they are
  typed data. `unconfirmed` means the POST left the machine and the helper
  could not read a known result back, so the reset may have been consumed;
  only a fresh usage read tells.
  `resetsLeft` and `cooldownUntil` are null when the response does not
  carry them. `clears` lists the window ids the response reports as
  cleared, mapped as in collection against the fresh usage response and
  the claimed grant (`JSON-022G`).
- `CLI-037`: The command does not touch the cache. The popup forces a
  refresh of the provider after any result.

Accepted help topics are exactly:

```text
status
login
config
update
uninstall
reset
help
version
```

`help <anything-else>` is a grammar error with exit `2`.

Both uninstall forms require confirmation:

- On a TTY, print `Type uninstall agent-bar to continue:` to stderr and accept
  only the exact line `uninstall agent-bar`.
- On non-TTY stdin, read exactly one JSON object followed by optional
  whitespace and EOF:

```json
{
  "schemaVersion": 1,
  "operation": "uninstall",
  "confirmed": true,
  "purgeSettingsAndBackups": false
}
```

Unknown fields, trailing non-whitespace, `confirmed: false`, wrong operation,
or a purge boolean that does not match the parsed command fails with exit `3`
before mutation. `uninstall` requires `false`; `uninstall purge` requires
`true`. QML always uses the structured non-TTY document. Standard uninstall
does not consume stdin until after its complete preflight has succeeded.

Bare `update` has no execution path to confirm: it prints usage to stderr
naming `update check`, `update apply`, and the terminal fallback
`omarchy plugin update othavi0.agent-bar --yes && omarchy-restart-shell`,
and exits `3` without touching the network or the filesystem, on both TTY
and non-TTY stdin. The typed UI never invokes bare `update`.
