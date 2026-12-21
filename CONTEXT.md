# Agent Bar Domain

Canonical product vocabulary. Do not import removed v9 Waybar or TUI terms into
new code.

## Surfaces

**Bar chip**
A compact provider icon and percentage rendered by `BarWidget.qml`.

**Consolidated popup**
The single logical Agent Bar popup. It opens on one monitor and shows either
the usage view or Settings, both as a sidebar beside a detail pane.

**Sidebar**
The left column of the popup. It lists the enabled providers in bar order
in the usage view, and the sections (Providers, General, About) in Settings.
It shows icons only when the popup is narrow.

**Provider detail**
The selected provider, on the pane beside the sidebar. A header line holds
the icon, name, plan, note, and action buttons; under it every percentage
window takes one line (label, bar, percentage, reset). A chip opens the
popup on its provider's detail.

**Provider actions**
The one model list of a provider's actions (`actionsFor`), drawn as tonal
buttons on the detail header.

**Settings**
The popup view that edits the canonical Agent Bar settings draft. A dot in
the sidebar marks a section with unsaved changes.

**Maintenance**
The update and uninstall controls in the About section of Settings.

## Runtime

**Shared service**
The one `Service.qml` instance loaded by Quattro. It owns polling, helper
process scheduling, state snapshots, popup ownership, settings generations, and
notification-evaluation requests.

**Bar widget instance**
A lightweight monitor-local view. It does not own polling or provider state.

**Private helper**
The bundled Rust executable at `bin/agent-bar`. It is an implementation detail,
not a standalone product.

**Plugin bundle**
The complete version-matched `othavi0.agent-bar` directory: manifest, QML, icons,
scripts, receipt, and private helper.

## Provider model

**Provider descriptor**
The canonical Rust catalog entry containing provider ID, name, icon key,
official installation URL, discovery metadata, TTL, and timeout.

**Collection availability**
Whether Agent Bar can obtain provider quota. It is separate from login CLI
availability.

**Login availability**
Whether Agent Bar can delegate to the provider's official interactive login
command.

**Usage window**
A percentage quota with stable ID, English label, used/remaining values, and
optional UTC reset timestamp.

**Unauthenticated**
A provider whose credentials are absent, expired, or rejected. It is a typed
state distinct from collection unavailability and from an operational provider
error; its only action is login delegation (or the install guide when login is
unavailable).

**Initial collection**
The first provider collection after the shared service starts. It follows the
normal `cache use` rule like any other poll.

**Last good data**
The most recent valid normalized provider snapshot.

**Stale**
Last good data retained after a temporary refresh failure.

## Configuration and state

**Settings document**
The strict complete document in
`$XDG_CONFIG_HOME/agent-bar/settings.json`.

**Persisted snapshot**
The canonical settings returned by a successful `config show` or apply.

**Draft**
The mutable Settings UI copy. It is never persisted implicitly.

**Collection generation**
A completed live provider collection used for cross-process singleflight and
forced-refresh coalescing.

**Maintenance gate**
The cross-process lock in `$XDG_STATE_HOME/agent-bar/maintenance.lock`.
Status and settings writes hold it shared; update and uninstall hold it
exclusively.

**Update unit**
The transient systemd user unit that runs the Omarchy plugin manager after the
user confirms an update, and leaves its result in a state file.

## Terms to avoid

- `module` for a bar chip.
- `menu` or `TUI` for the popup.
- `Waybar settings`.
- `extra usage` for arbitrary provider data.
- `standalone install`.
- `available` as a substitute for typed provider state.
- human error-message regex as control flow.
