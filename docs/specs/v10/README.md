# Agent Bar v10 Specification

Status: **implemented, published as `v10.0.0`, live-accepted (2026-07-27),
and amended by the git-native plugin distribution conversion (2026-08-05)**

Approved on: 2026-07-26 · Merged: [PR #25](https://github.com/othavi0/agent-bar/pull/25) ·
Release: [v10.0.0](https://github.com/othavi0/agent-bar/releases/tag/v10.0.0)

This directory is the canonical product and engineering contract for Agent Bar
v10.

The plugin update/uninstall, distribution, and installation model is
superseded by the git-native plugin distribution design, approved
2026-08-05:
[docs/specs/v10/amendments/2026-08-05-git-plugin-distribution-design.md](amendments/2026-08-05-git-plugin-distribution-design.md).
That design is this specification's change-control record for
`01-product-contract.md` (PROD-007, PROD-010, the Maintain journey),
`03-cli-and-json-contract.md` (the maintenance grammar and CLI-024..031),
`06-migration-and-legacy-removal.md` (MIG-019A, MIG-020..026), and
`08-plugin-bundle-and-release.md` (the distribution-repository model). Every
other file in this directory, and every other requirement, still describes
the current, unamended contract.

The login-state visibility design, approved 2026-08-25, refines `JSON-004`,
`UX-030`, `CACHE-004`, `CACHE-006`, and `ARCH-021`:
[docs/specs/v10/amendments/2026-08-25-login-state-visibility-design.md](amendments/2026-08-25-login-state-visibility-design.md).

The session-window-leads design, approved 2026-09-04, amends `UX-020C` and
`UX-020D`:
[docs/specs/v10/amendments/2026-09-04-session-window-leads-design.md](amendments/2026-09-04-session-window-leads-design.md).

The plugin-root design, approved 2026-09-10, amends the Quattro injection
contract in `02-target-architecture.md` and Omarchy contract `1` in
`08-plugin-bundle-and-release.md`:
[docs/specs/v10/amendments/2026-09-10-plugin-root-from-service-url-design.md](amendments/2026-09-10-plugin-root-from-service-url-design.md).

The automatic-updates design, approved 2026-09-10, added `UX-041A`,
`SET-028`, and `CLI-029A` and amended `CLI-029` and `MIG-020`. It is
superseded by the 2026-09-14 update-execution removal below:
[docs/specs/v10/amendments/2026-09-10-automatic-updates-design.md](amendments/2026-09-10-automatic-updates-design.md).

The update-execution removal, approved 2026-09-14, supersedes the
2026-09-10 automatic-updates design above. The marketplace maintainer
blocked verification because the plugin ran `omarchy plugin update ...
--yes` on its own, replacing reviewed code with mutable remote `HEAD`. The
plugin now only checks for updates; it never fetches, installs, or
restarts the shell. `update apply`, `update run`, `UX-041A`'s apply
behavior, and `updates.automatic` are removed; `UX-042`, `SET-028`,
`CLI-029`, `CLI-029A`, `MIG-020`, `MIG-025`, `BUNDLE-020`, `BUNDLE-022`,
`BUNDLE-025`, and `BUNDLE-026` are amended or retired, and `UX-043` is
removed outright:
[docs/specs/v10/amendments/2026-09-14-remove-update-execution-design.md](amendments/2026-09-14-remove-update-execution-design.md).

The v9 migration, setup, and doctor removal, approved 2026-09-15, retires
the helper commands and code that existed only to move a v9 install onto
v10. `setup`, `doctor scan`, and `doctor clean` are now grammar errors like
any other unknown verb. `CLI-009`, `CLI-024`, and `CLI-025` are retired,
and `CLI-030` narrows to cover `uninstall` only; `MIG-007` through
`MIG-017` are retired; `SET-024` loses its `setup` clause, since a read
still fills a missing provider in memory and the next Settings save writes
the full document; and `BUNDLE-*` entries that named `setup` or `doctor`
drop them:
[docs/specs/v10/amendments/2026-09-15-remove-v9-migration-design.md](amendments/2026-09-15-remove-v9-migration-design.md).

The live-Quickshell-probe design, approved 2026-09-15, amends `MIG-021` and
`BUNDLE-021`: `current.quickshellVersion` in `update check` is now probed
from the installed `qs --version` instead of assumed to equal the build's
own minimum, so the compatibility gate can actually fire against an
outdated Quickshell:
[docs/specs/v10/amendments/2026-09-15-live-quickshell-probe-design.md](amendments/2026-09-15-live-quickshell-probe-design.md).

The Codex app-server-only design, approved 2026-09-15, drops the
session-log fallback the Codex adapter tried after `codex app-server`
failed or timed out. Codex collection now has one path. `ARCH-022`'s
`codex` row loses the session-log source and the "before filesystem
fallback" retry note; the `07-testing-and-acceptance.md` raw-input
allowlist no longer names Codex `session_log`:
[docs/specs/v10/amendments/2026-09-15-codex-app-server-only-design.md](amendments/2026-09-15-codex-app-server-only-design.md).

The `account`/`error.code` removal, approved 2026-09-15, drops the two
status-v2 fields no QML consumer reads. `account` and the `Account` type
leave `ProviderStatus`, `ProviderResult::Ready`, the cache entry, the JSON
schema, and the fixtures; the adapters stop extracting account labels.
`error.code` and the `ErrorCode` enum are retired; `error` keeps `message`
and `retryable`. `JSON-006` drops the `error.code` clause, `JSON-018`
narrows to plan only, and `JSON-019` is retired:
[docs/specs/v10/amendments/2026-09-15-drop-unread-status-fields-design.md](amendments/2026-09-15-drop-unread-status-fields-design.md).

The Amp provider removal, approved 2026-09-17, drops Amp from the catalog.
The four remaining providers are Claude, Codex, Grok, and Antigravity.
`ORIGINAL_V10_PROVIDERS` narrows to Claude, Codex, Grok; a legacy settings
`amp` entry and a legacy cache/notification `amp` row are tolerated and
discarded on read, never on write. `ARCH-015`'s catalog order, `JSON-010`'s
provider id enum, `SET-027`'s default-enablement list, and every provider
table across this directory drop `amp`:
[docs/specs/v10/amendments/2026-09-17-remove-amp-provider-design.md](amendments/2026-09-17-remove-amp-provider-design.md).

An empty Grok reading, approved 2026-09-21, no longer replaces a percentage
the bar already showed. `productUsage[].usagePercent` fills the credits
window when `creditUsagePercent` is absent. A later ready row with no
windows keeps the prior row as stale. A plan that has never published a
percentage still shows the dash (`PROD-031`):
[docs/specs/v10/amendments/2026-09-21-grok-empty-reading-design.md](amendments/2026-09-21-grok-empty-reading-design.md).

The popup overview redesign, approved 2026-10-21, replaces the provider
rail and the single-provider pane with one row per enabled provider with
an accordion detail,
and a footer with the Settings button and key hints. Each window gains
`windowMinutes` (`JSON-020A`, `CACHE-001B`) so the open row can show a
pace tick. Stale rows keep `UX-028`. The design adds
`UX-075` to `UX-086`, `A11Y-024` to `A11Y-026`, `TEST-043`, and
`TEST-044`; amends `UX-016`, `UX-017`, `UX-019`, `UX-020A` to `UX-020D`,
`UX-028`, `A11Y-002`, `A11Y-006`, `PROD-020`, `PROD-023`, and the
screenshot inventory; and supersedes `UX-004`, `UX-006`, `UX-013` to
`UX-015`, `UX-018`, `UX-024`, `UX-025`, and the placement in `UX-070` to
`UX-073`:
[docs/specs/v10/amendments/2026-10-21-popup-overview-redesign-design.md](amendments/2026-10-21-popup-overview-redesign-design.md).

The overview headline removal, approved 2026-10-21, deletes the headline
band and the `Tightest` tag, so the popup starts with the rows and each row
describes only its own provider. It supersedes `UX-076` and the tightest
parts of `UX-075`, `UX-077`, `UX-079`, `UX-081`, and `A11Y-024`, and
amends `UX-020C`, which no longer shows a severity tag:
[docs/specs/v10/amendments/2026-10-21-remove-overview-headline-design.md](amendments/2026-10-21-remove-overview-headline-design.md).

The popup drawer design ("Gaveta"), approved 2026-10-21, separates the
provider rows with a band of popup floor, marks the open row with an accent
tint, lip, rail, and a chevron, and lays the open row's detail out as a
recessed drawer whose sections share one left column and one right edge,
with borderless tonal `Use reset` and `Refresh` buttons of one width. It
amends `UX-020B`, `UX-077`, `UX-079`, `UX-082`, `UX-083`, and `UX-086`:
[docs/specs/v10/amendments/2026-10-21-popup-drawer-design.md](amendments/2026-10-21-popup-drawer-design.md).

The popup grid layout, approved 2026-10-31, drops the accordion, the
drawer, the chevron, and the pace tick. Every provider is a group with a
fixed left column (name, plan, notes, stacked actions) and every window on
the right, each a label line over a bar with its percentage in a fixed
column. Actions come from one model list; the first is a tonal primary
that Enter fires. The footer shows one `Updated` line and the unit once.
It adds `UX-087` to `UX-089` and `A11Y-027`, supersedes `UX-077` to
`UX-080`, `UX-082`, `A11Y-024`, and `A11Y-025`, and amends `UX-020A` to
`UX-020D`, `UX-027`, `UX-028`, `UX-083`, `A11Y-002`, and `A11Y-004`:
[docs/specs/v10/amendments/2026-10-31-popup-grid-layout-design.md](amendments/2026-10-31-popup-grid-layout-design.md).

The popup compact cleanup, approved 2026-11-01, replaces the side column
with a header line (icon, name, plan, note, actions) over one line per
window, in label, bar, percentage, and reset columns shared by every group.
It removes the group selection, the focus ring on groups, the arrow, Enter,
`r`, and `s` shortcuts, and the footer key hints; the footer gains
`Refresh` and `Settings` buttons, and every group action is tonal. Window
labels drop the `(7d)` suffix. It adds `UX-090` and `UX-091`, supersedes
`UX-087`, `A11Y-002`, `A11Y-005`, and `A11Y-006`, and amends `UX-020B`,
`UX-023`, `UX-083`, `UX-088`, `UX-089`, `A11Y-004`, `A11Y-008`, `A11Y-027`,
and `TEST-026`:
[docs/specs/v10/amendments/2026-11-01-popup-compact-cleanup-design.md](amendments/2026-11-01-popup-compact-cleanup-design.md).

The reset kinds amendment, approved 2026-11-10, gives every usage reset a
closed `kind` (`session`, `weekly`, `fable`, `full`, or `null`). A Fable
reset's `clears` names the scoped weekly window, and `juniper-tide` becomes
the `5-hour reset`. The Claude note counts resets per kind without a date;
`Use reset` opens a choice when several resets are claimable, and each
option and the confirmation show the reset's effect and validity. It adds
`JSON-022G` and amends `JSON-022D`, `CLI-036`, `UX-071`, `UX-072`,
`UX-088`, and `UX-089`:
[docs/specs/v10/amendments/2026-11-10-reset-kinds-design.md](amendments/2026-11-10-reset-kinds-design.md).

The provider sidebar, dated 2026-12-14, replaces the list of provider
groups with a sidebar and the detail of one provider. Settings puts its
sections in the same sidebar. The empty bar keeps a settings button,
severity is named in words, and confirmation dialogs hold the focus. It
amends `UX-020`, `UX-083`, `UX-090`, `UX-091`, `A11Y-007`, and `A11Y-027`,
and is the current layout:
[docs/specs/v10/amendments/2026-12-14-provider-sidebar-design.md](amendments/2026-12-14-provider-sidebar-design.md).

## Product statement

Agent Bar v10 is an Omarchy Quattro Quickshell plugin. Its only graphical
surface is the Quickshell bar widget and consolidated popup. A Rust executable
is bundled inside the plugin as a private helper for provider collection,
normalization, settings, cache, migration, update, and uninstall.

Agent Bar v10 is not a terminal UI, a Waybar module, a standalone desktop
application, an AUR product, or a cargo-binstall product.

## Canonical reading order

1. [01-product-contract.md](01-product-contract.md)
2. [02-target-architecture.md](02-target-architecture.md)
3. [03-cli-and-json-contract.md](03-cli-and-json-contract.md)
4. [04-quickshell-ux-and-accessibility.md](04-quickshell-ux-and-accessibility.md)
5. [05-settings-cache-and-notifications.md](05-settings-cache-and-notifications.md)
6. [06-migration-and-legacy-removal.md](06-migration-and-legacy-removal.md)
7. [07-testing-and-acceptance.md](07-testing-and-acceptance.md)
8. [08-plugin-bundle-and-release.md](08-plugin-bundle-and-release.md)
9. [amendments/](amendments/) — approved design changes, in date order,
   frozen as written on their approval date (the numbered files above carry
   the current contract where they differ):
   [2026-08-05 git plugin distribution](amendments/2026-08-05-git-plugin-distribution-design.md),
   [2026-08-06 plugin ID rename](amendments/2026-08-06-plugin-id-rename-design.md),
   [2026-08-06 remove chip tooltip](amendments/2026-08-06-remove-chip-tooltip-design.md),
   [2026-08-11 monorepo migration](amendments/2026-08-11-monorepo-migration-design.md),
   [2026-08-25 login-state visibility](amendments/2026-08-25-login-state-visibility-design.md),
   [2026-09-04 session window leads](amendments/2026-09-04-session-window-leads-design.md),
   [2026-09-10 plugin root from Service URL](amendments/2026-09-10-plugin-root-from-service-url-design.md),
   [2026-09-10 automatic updates](amendments/2026-09-10-automatic-updates-design.md)
   (superseded),
   [2026-09-10 Antigravity third-party windows](amendments/2026-09-10-antigravity-third-party-windows-design.md),
   [2026-09-10 Settings tabs and rail state](amendments/2026-09-10-settings-tabs-and-rail-state-design.md),
   [2026-09-14 update execution removed](amendments/2026-09-14-remove-update-execution-design.md),
   [2026-09-15 v9 migration removed](amendments/2026-09-15-remove-v9-migration-design.md),
   [2026-09-15 live Quickshell probe](amendments/2026-09-15-live-quickshell-probe-design.md),
   [2026-09-15 Codex app-server only](amendments/2026-09-15-codex-app-server-only-design.md),
   [2026-09-15 drop account and error.code](amendments/2026-09-15-drop-unread-status-fields-design.md),
   [2026-09-17 Amp removed](amendments/2026-09-17-remove-amp-provider-design.md),
   [2026-09-21 Grok empty reading](amendments/2026-09-21-grok-empty-reading-design.md),
   [2026-09-22 banked usage resets](amendments/2026-09-22-usage-resets-design.md),
   [2026-09-22 update apply in the popup](amendments/2026-09-22-update-apply-in-popup-design.md),
   [2026-09-22 update apply detached](amendments/2026-09-22-update-apply-detached-design.md),
   [2026-10-21 popup overview redesign](amendments/2026-10-21-popup-overview-redesign-design.md),
   [2026-10-21 overview headline removed](amendments/2026-10-21-remove-overview-headline-design.md),
   [2026-10-21 popup drawer](amendments/2026-10-21-popup-drawer-design.md),
   [2026-10-31 popup grid layout](amendments/2026-10-31-popup-grid-layout-design.md),
   [2026-10-31 Ultra plans and quiet notices](amendments/2026-10-31-ultra-plans-quiet-notices-design.md),
   [2026-11-01 popup compact cleanup](amendments/2026-11-01-popup-compact-cleanup-design.md),
   [2026-11-10 reset kinds](amendments/2026-11-10-reset-kinds-design.md),
   [2026-11-18 Antigravity Argon window](amendments/2026-11-18-antigravity-argon-window-design.md),
   [2026-12-01 Use reset only with a claim program](amendments/2026-12-01-use-reset-only-with-a-claim-program-design.md),
   [2026-12-14 provider sidebar](amendments/2026-12-14-provider-sidebar-design.md).

When two statements conflict, the earlier contract in this reading order wins
unless a later file explicitly identifies the requirement ID it refines.

## Requirement IDs

| Prefix | Area |
| --- | --- |
| `PROD` | Product scope and user-facing behavior |
| `ARCH` | Architecture and ownership |
| `CLI` | Private helper command grammar |
| `JSON` | Status schema and provider states |
| `UX` | Quickshell interaction and visual behavior |
| `A11Y` | Keyboard, focus, motion, and accessibility |
| `SET` | Settings |
| `CACHE` | Cache and refresh coordination |
| `NOTIFY` | Usage notifications |
| `MIG` | v9-to-v10 migration |
| `CLEAN` | Legacy removal and ownership |
| `BUNDLE` | Plugin assembly, installation, update, and uninstall |
| `TEST` | Verification and acceptance |
| `DOC` | Documentation |

Requirement IDs are stable. An implementation may not silently weaken,
rename, or delete a requirement. A necessary deviation must be documented in
the PR and approved before work continues.

## Language policy

- All v10 UI copy, tooltips, notifications, accessibility labels, CLI help,
  terminal output, active documentation, specifications, tests, and release
  material are English.
- Commands, code identifiers, JSON keys, provider IDs, and technical names are
  English.
- Provider trademarks and official command names retain their original form.
- v10 does not add an internationalization layer.
- Changelog release sections beginning at `## [9.0.0]` and ADR bodies
  `0001`–`0003` remain untouched historical evidence and are excluded from
  the active legacy gate; the language gate scans every tracked file except
  those with a binary or lockfile extension (`png`, `jpg`, `jpeg`, `svg`,
  `ico`, `lock`) and the one allowlisted fixture named in
  `tests/active_language.rs`. `CHANGELOG.md` Unreleased,
  the ADR index, and ADR 0004 remain active and must pass.

Documentation requirements:

- `DOC-001`: All active v10 product and engineering documentation is English.
- `DOC-002`: Active commands and JSON examples are executable contract tests.
- `DOC-003`: Changelog releases 9.0.0 and older, ADR bodies 0001–0003,
  dated release notes under `docs/releases/`, and `docs/specs/v10/**` are
  preserved and excluded from the legacy token scan; Unreleased, the ADR
  index, and ADR 0004 are active. The language gate excludes only files
  with a binary or lockfile extension and the allowlisted fixture named in
  `tests/active_language.rs`.
- `DOC-004`: Active docs describe only the plugin-first v10 target after
  implementation completes.
- `DOC-005`: Before implementation completes, active docs clearly label target
  behavior and do not claim that v10 is already installed.

## Change control

- This specification changes only after explicit user approval, recorded as
  a dated file under `amendments/`.
- Implementation does not redefine the specification.
- No merge, tag, GitHub Release, or live installation is authorized by this
  specification alone.
