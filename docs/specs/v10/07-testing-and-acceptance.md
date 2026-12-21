# Testing and Acceptance

## Universal gates

- `TEST-001`: `cargo fmt --check` passes.
- `TEST-002`: `cargo test` passes.
- `TEST-003`: `cargo clippy --all-targets -- -D warnings` passes.
- `TEST-004`: `git diff --check` passes.
- `TEST-005`: The worktree contains no unrelated changes.
- `TEST-006`: Tests use fake provider executables, isolated XDG roots, a fake
  clock, and no live credentials or provider network.

## Rust contract tests

- `TEST-007`: Table-test every valid CLI clause ordering.
- `TEST-008`: Reject every duplicate, missing value, unknown word, legacy
  command, and unsupported double-dash flag.
- `TEST-009`: Validate schema-v2 success, partial failure, all-failure, stale,
  malformed percentage, bad timestamp, unknown action, and serialization
  failure.
- `TEST-010`: Cover every provider state for every provider with fixtures.
- `TEST-011`: Verify single-provider and all-provider normalization are equal.
- `TEST-012`: Verify provider timeout, process termination, output limits, retry
  classification, and login exit status.
- `TEST-013`: Verify cache hit, expiry boundary, corruption, concurrent
  cache-use, concurrent cache-bypass, and exactly-one pending forced generation.
- `TEST-014`: Verify settings read purity, strict validation, lock behavior,
  atomic replacement, permissions, and failure preservation.
- `TEST-015`: Verify notification escalation, deduplication, persistence,
  recovery, reset, stale suppression, and disabled behavior.
- `TEST-016`: Verify bundle path traversal rejection, symlink rejection, and
  uninstall preservation/purge. (Ownership classification, migration
  idempotency, transaction recovery, and update rollback were retired with
  the code that implemented them.)

Mandatory known-defect regressions:

- Claude `token_expired` is never cached as success.
- Provider-reported spend and credit fields are not serialized or rendered.
- Cached token accounting is not retained through the removed cost subsystem.
- Single-provider requests use the same timeout and retry policy.
- Settings reads never rewrite unknown data.
- Forced refresh during a collection is not discarded.
- Provider order has one source.
- Serialization failure never writes blank stdout.
- Login cannot report success after nonzero provider exit.
- Update always activates the new QML through safe rescan.

## QML and plugin tests

- `TEST-017`: `qmllint` passes for every QML file with the installed Quattro
  import paths.
- `TEST-018`: Omarchy validates a fully assembled temporary plugin bundle.
- `TEST-019`: A fake helper drives deterministic ready, loading, stale,
  missing, unauthenticated, rate-limited, network, and provider-error states.
- `TEST-020`: Two widget instances share one service and one polling process.
- `TEST-021`: Left, middle, and right click contracts pass.
- `TEST-022`: Open/same-close/switch/monitor-transfer behavior passes.
- `TEST-023`: Delayed config load cannot overwrite a newer draft.
- `TEST-024`: Close/reopen and multiple-save races preserve the matching
  generation and immutable payload.
- `TEST-025`: Mouse wheel, touchpad-equivalent input, keyboard scroll, bounds,
  content clamping, PageUp/PageDown/Home/End, and scrollbar visibility pass.
- `TEST-026` (amended 2026-11-01): Tab order, Shift+Tab, Enter, Space,
  Escape, Up/Down in the sidebar (amended 2026-12-14), inert `j`/`k`, `r`,
  and `s`, Escape from a field editor and from a dialog, and visible focus
  pass.
- `TEST-027`: Every interactive control exposes an accessible name, role, and
  action.
- `TEST-028`: Untrusted strings render as plain text.
- `TEST-029`: Agent Bar declares no custom QML animations, and at least one
  light and one dark Quattro theme render correctly.

Required screenshot states (amended 2026-10-21, adding `ready-white.png`
and `critical-dark.png`; see
`docs/specs/v10/amendments/2026-10-21-popup-overview-redesign-design.md`):

```text
ready-light.png
ready-dark.png
ready-white.png
loading-dark.png
refreshing-with-data-dark.png
stale-dark.png
critical-dark.png
cli-missing-dark.png
unauthenticated-dark.png
rate-limited-dark.png
network-error-dark.png
provider-error-dark.png
settings-clean-dark.png
settings-dirty-dark.png
settings-invalid-dark.png
maintenance-update-dark.png
uninstall-confirmation-dark.png
```

Screenshots must use real rendered QML with deterministic fixture data. HTML
mockups are design references, not acceptance evidence.

Every UI change runs:

```bash
scripts/verify-v10-ui
```

The script recreates `target/v10-ui-evidence/`, invokes
`tst_Screenshots.qml` through `qmltestrunner` with `-import
tests/qml/modules` ahead of the host shell import, verifies the exact
inventory above with no extra PNG, and writes sorted
`target/v10-ui-evidence/SHA256SUMS`. The PR records that directory and
hash file.

- `TEST-043` (added 2026-10-21): Screenshots render the real `Popup.qml`
  with the real `Service.qml` against the stub host modules in
  `tests/qml/modules`, from deterministic fixtures. A missing output
  directory or a failed save fails the run.
- `TEST-044` (added 2026-10-21): The fixed scan lists in
  `tst_Accessibility.qml` and `tst_Tokens.qml` equal the QML files on disk,
  minus declared exemptions.

## Legacy and documentation gates

- `TEST-030`: Active source, tests, active docs, manifests, workflows, and
  scripts contain no TUI, Waybar, history, chart, BRL/currency, Redb, Postcard,
  legacy status/config schema, AUR, cargo-binstall, or standalone-product
  behavior.
- `TEST-031`: The token scan excludes changelog release sections 9.0.0 and
  older, ADR bodies 0001–0003, dated release notes under `docs/releases/`
  (not its README), and `docs/specs/v10/**`, which describes the removal
  contract. It scans Unreleased, the ADR index, and ADR 0004 and later.
- `TEST-032`: Every active command example is exercised by CLI parser tests.
- `TEST-033`: Every active JSON example validates against the checked-in
  schema.
- `TEST-034`: Every direct Cargo dependency has a documented production or
  test owner.

Legitimate v1 contracts are exact and individually allowlisted:

```text
manifest.json                            Quattro manifest schema 1
settings.json                            Agent Bar settings schema 1
bundle.json                              Agent Bar bundle receipt schema 1
update check                             Agent Bar update document schema 1
uninstall confirmation stdin             confirmation schema 1
```

Legacy scans target removed v9 quota/config bridge shapes and identifiers, not
the number `1` or `schemaVersion` in isolation.

The active legacy gate scans source, tests, active docs, QML/assets, manifests,
workflows, packaging, and scripts. Its forbidden behavioral set is closed:

```text
src/tui                 src/usage               src/waybar
custom/agent-bar        format waybar           format_for_waybar
render_pango            waybar_contract         waybar_integration
WAYBAR_                 SIGUSR2                 menu-font
action-right            --waybar-dir            agent-bar menu
usage.redb              UsageRecord             UsageSummary
ExtraUsage              fxRate                  creditsBalance
freeRemaining           AGENT_BAR_DATA          AGENT_BAR_ASSET_DIR
AGENT_BAR_FORCE_COMPILED InstallKind::System     InstallKind::DevGit
InstallKind::ManagedGit InstallKind::Standalone ManagedGit
/usr/bin/agent-bar      .local/bin/agent-bar    .local/share/agent-bar
agent-bar-bin           package.metadata.binstall
packaging/aur           x86_64-unknown-linux-musl cargo-zigbuild
cargo binstall agent-bar BIN_DIR="$HOME/.local/bin" wire Waybar
Waybar is Wayland-only
tar.zst                 releases/download/      agent-bar-maintenance-worker
RELEASES_API_URL
ratatui                 crossterm               tui-input
throbber-widgets-tui    tachyonfx               redb
postcard
AmpAdapter              AMP_ADAPTER             ampcode
icons/amp.svg           ProviderId::Amp
```

Path-aware checks also require every locked deletion path to be absent and no
direct Cargo dependency to lack a v10 owner. Active documentation may contain
these tokens only inside explicit negative-removal/history-policy statements;
production Rust/QML/workflows/scripts may not.

Since git-plugin-distribution (2026-08-05), `install.sh` is a locked
deletion path: the gate requires it absent rather than scanning its
content, and the four installer strings above are enforced only as
ordinary forbidden tokens across the active surface. Final `Cargo.toml`
must contain exactly
`description = "LLM quota monitor for Claude, Codex, Grok, and Antigravity."`, contain
no `package.metadata.binstall`, and declare no standalone/AUR metadata. These
checks avoid a useless global rejection of the word `Waybar` while closing
positive production surfaces.

Exact raw-input allowlists are normalized window ID `session` and
`tests/fixtures/status-v2/money-field.json`. This fixture proves rejection; tests
must assert its monetary fields never reach `ProviderResult`,
schema v2, QML, cache, or logs. The bare words `usage`, `history`, `cost`,
`credits`, `TUI`, and `Waybar` are not global regexes because negative
documentation and normalized provider concepts can contain them.

Amp was retired 2026-09-17 (`docs/specs/v10/amendments/
2026-09-17-remove-amp-provider-design.md`); the gate now forbids the specific
compound symbols `AmpAdapter`, `AMP_ADAPTER`, `ampcode`, `icons/amp.svg`, and
`ProviderId::Amp` instead of the bare word `amp`, and separately allowlists
`tests/fixtures/settings-v1/legacy-amp-entry-tolerated.json`, the fixture that
proves the settings reader still tolerates a pre-retirement document.

## Live Omarchy QA

Live QA is authorized only after the isolated gates pass.

- `TEST-035`: Back up the exact current plugin, settings, shell entry, and
  transaction state.
- `TEST-036`: Install the candidate transactionally without touching unrelated
  plugins or layout.
- `TEST-037`: In a real Quickshell/Wayland session, verify two monitors,
  exclusive map-time focus, outside-click routing, popup transfer and geometry,
  all pointer interactions, keyboard, focus, scrolling, themes, refresh,
  settings, provider states, and notifications.
- `TEST-038`: For the unpublished 10.0.0 candidate, exercise the live UI update
  check/no-update state and UI uninstall. Update apply/rollback remains a
  complete isolated end-to-end transaction gate. A real self-update smoke test
  requires a separately authorized post-release newer version.
- `TEST-039`: Capture sanitized logs and real screenshots.
- `TEST-040`: Execute and verify rollback.
- `TEST-041`: Restore the original environment after any failure.
- `TEST-042`: Do not modify general Hyprland, theme, terminal, system package,
  or other plugin configuration.

## Definition of done

v10 is done only when:

- every requirement maps to implementation and a passing acceptance check;
- every mandatory test and screenshot exists and passes;
- no blocker, undocumented deviation, skipped gate, or active legacy path
  remains;
- final review accepts the release candidate;
- live QA and rollback pass;
- the user explicitly approves the final result.
