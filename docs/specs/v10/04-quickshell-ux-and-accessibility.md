# Quickshell UX and Accessibility

## Visual direction

Agent Bar follows the active Omarchy Quattro theme. It does not introduce a
separate brand shell, hardcoded Saga palette, or custom control system.
Provider identity comes from the official provider icons; generic actions use
verified Quattro-native glyphs or explicit English text labels.

## Bar chips

- `UX-001`: Render one compact chip per enabled provider in settings order.
- `UX-002`: A chip contains the provider icon and the configured used or
  remaining percentage of the elected lead window (per `UX-020D`), so the
  chip and the popup always name the same number.
- `UX-003`: Do not render `AB`, `Agent Bar`, or a generic leading product icon.
- `UX-004` (superseded 2026-10-21 by `UX-078`, amended 2026-10-31): Left
  click opens the popup on the clicked provider's detail (amended
  2026-12-14).
- `UX-005`: Left-clicking the same provider while open closes the popup.
- `UX-006` (superseded 2026-10-21 by `UX-078`, amended 2026-10-31):
  Left-clicking another provider shows that provider's detail without
  closing (amended 2026-12-14).
- `UX-007`: Middle click requests one all-provider cache-bypass refresh.
- `UX-008`: Right click opens Settings.
- `UX-008A` (added 2026-12-14): With no provider enabled, the widget renders
  one settings button (accessible name `Agent Bar settings`) in place of the
  chips; left or right click opens Settings.
- `UX-009`: Mouse wheel over a bar chip has no effect.
- `UX-010`: Each chip registers and unregisters a Quattro bar click target and
  implements the host trigger protocol.
- `UX-011` (superseded 2026-08-06): The chip renders no hover tooltip. Its
  former first line — the provider name, the displayed percentage when one
  exists, and a plain-language state qualifier when the provider is not
  ready — survives as the chip's accessible name. Raw state identifiers
  never render. Reset detail lives only in the popup. See
  `docs/specs/v10/amendments/2026-08-06-remove-chip-tooltip-design.md`.
- `UX-012` (amended 2026-08-10): Error states use an icon/text cue in addition
  to color. Stale is excluded — it presents a real reading and is rendered
  like ready (`UX-028`), so it carries no cue and adds no qualifier to the
  chip's accessible name.

## Popup layout

The popup is a sidebar and one detail pane over a pinned footer. The sidebar
lists the enabled providers in bar order; the pane shows the selected
provider with every usage window. Settings uses the same two surfaces, with
its sections in the sidebar. See the
[provider sidebar amendment](amendments/2026-12-14-provider-sidebar-design.md),
which is the current layout. The dated entries after it record the layouts
it replaced and the parts that still hold.

```text
+----------------------------------------------------------------+
| +-------------+ +--------------------------------------------+ |
| |[C] Claude   | | [C] Claude Max   1 Fable · 1 full [Use r.] | |
| | O  Codex    | | Window                           Renews in | |
| | G  Grok     | | 5-hour   [===========   ]  76%      1h 32m | |
| | A  Antigr.  | | Weekly   [=====         ]  37%      2d 20h | |
| +-------------+ +--------------------------------------------+ |
+----------------------------------------------------------------+
| Updated 1m ago                     [R] Refresh   [S] Settings  |
+----------------------------------------------------------------+
```

`C`, `O`, `G`, and `A` represent provider icons, and the brackets around
`C` the selected entry. `R` and `S` represent the native refresh and
settings glyphs; these letters are not literal UI.

- Provider sidebar (2026-12-14; amends `UX-020`, `UX-083`, `UX-090`,
  `UX-091`, `A11Y-007`, and `A11Y-027`):
  - One provider is selected at a time. An unavailable selection falls back
    to the first enabled provider. With none enabled there is no sidebar,
    and the popup says `Show providers from Settings to see their usage
    here.`
  - The sidebar shows an icon and a name. When the popup is narrow it shows
    the icon only, with the name as tooltip and accessible name.
  - The pane keeps the `UX-090` anatomy for its one provider: a header line
    (icon, name, plan, note, actions) over one line per window, under the
    `Window` and `Renews in` headings. When the reset column does not fit,
    the reset text moves under the line.
  - The footer reports the freshness of the provider on screen (`Updated
    <age>`, `Refreshing…`, or `No live readings`), then `Refresh` and
    `Settings`. It does not repeat the unit. `Refresh` requests every
    enabled provider.
  - Returning from Settings shows the provider that was selected before.

- `UX-090` and `UX-091` (added 2026-11-01): the provider group is a header
  line (icon, name, plan, note, actions) over one line per window, whose
  label, bar, percentage, and reset columns are shared by every group. They
  supersede the side column of `UX-087` and amend `UX-083`, `UX-088`,
  `UX-089`, and `UX-020B`. See
  `docs/specs/v10/amendments/2026-11-01-popup-compact-cleanup-design.md`.

- `UX-087` to `UX-089` and `A11Y-027` (added 2026-10-31; `UX-087`
  superseded and the rest amended 2026-11-01 by `UX-090`): the provider
  group with a fixed left column and stacked windows, its notes, and its
  actions from one model list. They supersede the accordion (`UX-078`),
  the row anatomy and drawer (`UX-077`, `UX-079`), the pace tick
  (`UX-080`), and the status row (`UX-082`). See
  `docs/specs/v10/amendments/2026-10-31-popup-grid-layout-design.md`.

- `UX-075` to `UX-086` (added 2026-10-21; `UX-077` to `UX-080` and
  `UX-082` superseded 2026-10-31): usage view layout, row anatomy,
  accordion, row detail, pace tick, status rows, footer,
  Settings band and edges, chip alert glyph, and tokens. See
  `docs/specs/v10/amendments/2026-10-21-popup-overview-redesign-design.md`.
- `UX-076` (superseded 2026-10-21): the headline band that named the
  tightest window is removed, with the `Tightest` tag in `UX-077` and
  `UX-079`, the tightest exception in `UX-081`, and the `tightest` word in
  `A11Y-024`. No row names another provider's window. See
  `docs/specs/v10/amendments/2026-10-21-remove-overview-headline-design.md`.
- `UX-077`, `UX-079`, `UX-082`, `UX-083`, and `UX-086` (amended 2026-10-21,
  "Gaveta"; the chevron, drawer, frame, and twin buttons are superseded
  2026-10-31 by `UX-087` to `UX-089`; the band stays): rows are slabs
  separated by a band of popup floor, the head
  ends with a chevron that points down on the open row, and the open row's
  detail is a recessed drawer whose sections share one left column, one
  right edge, equal padding, and control-height rows. `Use reset` and
  `Refresh` are borderless tonal twins of one width. See
  `docs/specs/v10/amendments/2026-10-21-popup-drawer-design.md`.

- `UX-013` (superseded 2026-10-21 by `UX-075`): The left rail is visually
  separate and uses provider icons only. The 2026-12-14 sidebar is a new
  surface with icons and names.
- `UX-014` (amended 2026-09-10, superseded 2026-10-21 by `A11Y-024`): Provider names are available through
  tooltips and accessibility. Each provider slot's tooltip and accessible name
  read like the chip's accessible label, with `critical` appended when a
  critical window drives severity, and the slot shows the chip's `!` cue in
  its corner under the same rule as the bar chip (`UX-020C`). A hairline
  separates the rail from the content. See
  `docs/specs/v10/amendments/2026-09-10-settings-tabs-and-rail-state-design.md`.
- `UX-015` (superseded 2026-10-21 by `UX-083`): Settings is the last control in the rail stack (the stack shares
  the popup content inset top and bottom; not overlaid with
  `anchors.bottom` on short cards).
- `UX-016` (amended 2026-10-21): The provider header is removed; see
  `UX-076`, `UX-077`, and `UX-079`. The former text: the provider header
  does not repeat the provider icon.
- `UX-017` (amended 2026-10-21): The header is removed; the row carries the
  name, the plan, and the severity glyph (`UX-077`), and the open row's
  action line carries the update age and refresh (`UX-079`).
  The former text: the header shows the provider name, the plan tag, severity when
  present, and the provider refresh control. Connection state is implied
  structurally (windows render only when a reading exists) and update age
  lives in the pane's neutral age caption (`UX-028`).
- `UX-018` (superseded 2026-10-21 by `UX-075` and `UX-078`, then
  2026-12-14 by the provider sidebar): Every enabled provider is a sidebar
  entry; the detail pane shows one.
- `UX-019` (amended 2026-09-10, 2026-10-21, 2026-12-14): The footers and
  their rules run edge to edge to the popup border. The sidebar and the
  detail pane are rounded surfaces with equal outer and inner gaps, and the
  rules inside the Settings pane run edge to edge to that pane. Text carries
  its own indent. See
  `docs/specs/v10/amendments/2026-12-14-provider-sidebar-design.md`.
- `UX-020`: Popup dimensions use Quattro fitting helpers and the current screen
  geometry; fixed sizes are maximum intentions, not unconditional dimensions.
  Content-fit height has a small compact floor only; no large empty minimum.
- `UX-020A` (amended 2026-10-21, 2026-10-31): Every percentage window shows
  a horizontal usage track filled by the displayed metric (used or
  remaining), in the accent colour or the urgent colour when critical.
  Every bar in the popup has one width and one height. There is no pace
  tick.
- `UX-020C` (amended 2026-09-04, 2026-10-21 twice): Severity is computed from
  `usedPercent`, independent of the displayed metric, using the notification
  thresholds: at or above 95 the window is Critical, at or above 90 it is
  Low. The popup names both in words under the window's line, `Critical` or
  `Low quota` (amended 2026-12-14), and each window's accessible name
  carries `critical` or `low` (`A11Y-027`). A critical window renders its
  numeral and track in the urgent theme colour, and a ready provider with a
  critical window shows the alert glyph (`UX-085`) on its bar chip; the
  cue's accessible name carries the word `critical` even when the chip
  numeral belongs to a non-critical session window. Every level carries a
  word; no level is colour-only.
- `UX-020D` (amended 2026-09-04, 2026-09-10, 2026-10-21, 2026-10-31): The
  detail pane shows every window of its provider in delivered order
  (`UX-087`); the lead election
  below feeds the bar chip numeral. The lead window is elected deterministically: a session window (window id
  `session`, `gemini-5h`, or `3p-5h`) leads whenever present, and among
  several the one with the lowest remaining percentage, ties keeping the
  delivered order; otherwise a critical window wins, and among criticals the one
  with the lowest remaining percentage; otherwise a plan window (window id
  starting `plan-`) wins, and among plan windows the one with the lowest
  remaining percentage; otherwise the window whose reset comes soonest; ties
  keep the delivered order; when no window has a future reset the first
  delivered window leads. Every other window renders as a compact row in
  delivered order. Reset times render as a countdown, in hours below 24
  hours. A critical non-lead window still drives severity (`UX-020C`); it
  never takes the number. See
  `docs/specs/v10/amendments/2026-09-04-session-window-leads-design.md`.
- `UX-020B` (amended 2026-09-10, 2026-10-21, 2026-10-31, 2026-11-01,
  2026-12-14): The selected sidebar entry carries a solid fill in the theme
  accent and stays distinct from keyboard focus. The detail pane itself is
  not selectable and draws no focus ring.
- `UX-021`: The popup opens on the monitor that received the interaction.
- `UX-022`: Only one agent-bar popup is visible across all monitors.
- `UX-023` (amended 2026-11-01): Moving the popup to another monitor
  preserves the service state.
- `UX-024` (superseded 2026-10-21 by `UX-078`, amended 2026-12-14): The
  selected provider persists while the popup remains open, Settings
  included. Changing provider or section scrolls the pane to the top.
- `UX-025` (superseded 2026-10-21 by `UX-078`, amended 2026-12-14): A new
  open scrolls the pane to the top on the clicked provider.

## Provider states

- `UX-026`: Initial collection with no prior data uses skeleton placeholders.
- `UX-027` (amended 2026-10-31): Refresh with prior data keeps content and
  the footer's `Updated` line reads `Refreshing…` (`UX-083`).
- `UX-028` (amended 2026-08-10, 2026-10-21): Stale is retained data, not a
  fault, and renders as such. Bar and popup treat a stale provider exactly
  like a ready one — same opacity, same severity colour, no cue, no urgent
  tint, no error text, and no recovery action. The popup's only
  acknowledgement is the neutral note `Updated <age>` in the detail
  header (`UX-088`); the footer `Refresh` remains the way to force a
  collection. The typed error and
  the `retry` action stay in the status JSON for `agent-bar status`; the UI
  does not surface them.

  Rationale: the previous banner fired on the first failed refresh with no
  grace period, so a machine woken from suspend showed dimmed icons and an
  urgent banner for one poll interval — reporting a fault where the only fact
  was an expired Claude OAuth token that self-heals. The reading it described
  was still the correct last reading.
- `UX-029`: Missing CLI keeps the enabled provider icon dimmed and shows
  `Install guide` and `Check again`.
- `UX-030`: Unauthenticated shows `Sign in` when login discovery succeeds;
  otherwise it shows `Install guide`.
- `UX-031`: Network and rate-limit screens distinguish retryable state and do
  not imply authentication failure.
- `UX-032`: Provider errors never render raw stderr or rich text.
- `UX-032A`: A ready provider with no normalized percentage window shows `—`
  in its chip and `This plan does not publish a usage percentage.` in the
  popup. The copy never implies pay-as-you-go billing.

## Settings

Settings (amended 2026-09-10 and 2026-12-14) has three sections, listed in
the sidebar where the providers were. Each block in the detail pane opens
with its title and a rule to the pane edge:

- `Providers`: the providers on the bar under `On the bar`, the rest under
  `Hidden`, each with its enable switch and, on the bar section, order
  controls;
- `General`: the used/remaining selector with a preview of the chip number,
  a native numeric refresh interval control, and the notification toggle;
- `About`: the installed version with the update controls, and `Uninstall`.
  There is no automatic-updates toggle.

A section whose fields differ from the saved settings shows a dot on its
sidebar entry and `Unsaved changes` as its accessible description. `Back`,
`Restore defaults`, the unsaved-change count, `Cancel`, and `Save changes`
sit in a footer pinned under the scroll surface on every section. `Back`
stays there while Settings loads or fails to load, and keeps the draft and
the selected provider. Settings has no header. See
`docs/specs/v10/amendments/2026-12-14-provider-sidebar-design.md` and
`docs/specs/v10/amendments/2026-09-10-settings-tabs-and-rail-state-design.md`.

Requirements:

- `UX-033` (amended 2026-09-10 and 2026-12-14): Provider rows use official
  icons, English names, a themed on/off switch, and the provider's state in
  words when it has no reading or no percentage.
- `UX-034` (amended 2026-09-10): Ordering uses verified native up/down
  chevrons on the `On the bar` section only; a move swaps with the nearest
  provider in the same section.
- `UX-035`: The interval uses a native numeric control, not custom plus/minus
  glyph buttons.
- `UX-036`: `Restore defaults` changes only the draft.
- `UX-037`: `Save changes` is unavailable while invalid or saving.
- `UX-038`: `Cancel` restores the persisted snapshot.
- `UX-039`: Settings has no credentials, theme editor, cache editor, local
  history, currency, or hidden advanced panel.

## Maintenance

- `UX-040`: Show the installed version.
- `UX-041`: `Check for updates` performs an explicit network request.
- `UX-041A`: **Retired**, removed by the 2026-09-14 amendment
  (`docs/specs/v10/amendments/2026-09-14-remove-update-execution-design.md`).
  The scheduled check it described is deleted, not merely gated: it fired
  an unconditional network request every six hours with no off switch, and
  its result was invisible until the popup happened to open. `UX-041` is
  the only way a check runs. See also
  `docs/specs/v10/amendments/2026-09-10-automatic-updates-design.md`
  (superseded).
- `UX-042`: When available, show the installed version, `Update to
  <version>` as the primary button, `Release notes`, `Marketplace page`,
  and, on its own read-only line under them, the fallback command for a
  terminal: `omarchy plugin update othavi0.agent-bar --yes &&
  omarchy-restart-shell`. Amended by the 2026-09-22 update-apply design
  (`docs/specs/v10/amendments/2026-09-22-update-apply-in-popup-design.md`).
- `UX-043`: Reinstated by the 2026-09-22 update-apply design. `Update to
  <version>` opens a `ConfirmDialog` with one confirmation and no arming;
  confirm runs `update apply` on its own lane through the maintenance
  handoff (`UX-043A`), and the result renders per `UX-043B`: `restart_required`
  offers `Restart shell` and `Later` and keeps polling stopped until the
  restart, other results return to the tab with one plain-text line.
- `UX-044`: `Uninstall Agent Bar` is visually separated as a danger action.
- `UX-045`: Uninstall confirmation defaults to preserving settings.
- `UX-046`: `Also delete saved settings and backups` is unchecked by default.
- `UX-047`: A second explicit destructive click is required.
- `UX-048`: QML passes typed argv and structured stdin; it never constructs a
  shell command.

## Icons and theme tokens

- `UX-049`: Provider icons are the official approved assets. The Codex icon
  is the approved monochrome mark derived from the official Codex app icon
  (knockout extraction, adopted 2026-07-30, sha256
  `880a6d7e2fdb3ed4cb7c9f2f9c8c295050294756dd30eb951462a3b2d08c5397`);
  OpenAI publishes no standalone monochrome mark. Monochrome marks (Codex,
  Grok) are stored as white-on-transparency masks: the runtime always
  renders them through `MultiEffect` colorization, which multiplies mask
  luminance by the theme foreground, so the stored white never reaches the
  screen raw. Claude and Antigravity keep their official brand colors
  and are never tinted. The Antigravity icon is the official Google
  Antigravity mark (adopted 2026-08-22, sha256
  `5d7bd3d86c72d5086e36beb40c259e45c58c952983abbe3059c42414593ae2e1`), a
  polychrome 48x48 truecolor+alpha PNG, pinned the same way as the Codex
  mark so a re-export at the wrong size or encoding fails the icon-asset
  test.
- `UX-050`: Generic controls use Quattro controls and its active font stack.
- `UX-051`: Refresh uses `󰑐`.
- `UX-052`: Settings uses `󰒓`.
- `UX-053`: Navigation uses Quattro's verified native chevrons.
- `UX-054`: `Sign in`, `Save changes`, and `Restore defaults` use text labels.
- `UX-055`: Delete the v9 custom `IconButton` and its mixed Unicode/Font
  Awesome codepoint table.
- `UX-056`: Color, typography, spacing, radius, and focus use the values and
  native controls actually exported by Quattro `Color` and `Style`. Agent Bar
  creates no custom elevation or motion system.
- `UX-057`: No theme-specific color is hardcoded.
- `UX-058`: No spend, currency, credit balance, or other monetary value is
  rendered. Ratio-derived percentages (PROD-019A) render like any other
  window.

## Keyboard and focus

- `A11Y-001`: Use `KeyboardPanel` as the popup keyboard surface.
- `A11Y-002` (superseded 2026-11-01, amended 2026-12-14): Up and Down move
  through the sidebar, wrap at its ends, and select the entry they reach,
  only while a sidebar entry has focus. `j` and `k` do nothing.
- `A11Y-003`: Tab and Shift+Tab traverse visible actions in visual order.
- `A11Y-004` (amended 2026-10-31, 2026-11-01): Enter and Space activate the
  focused control. The usage view opens with no control focused; Settings
  opens with focus on Back.
- `A11Y-005` and `A11Y-006` (superseded 2026-11-01): `r` and `s` do
  nothing. The footer `Refresh` and `Settings` buttons (`UX-083`) and the
  chip's middle and right clicks remain.
- `A11Y-007` (amended 2026-12-14): Escape closes the popup. With a
  confirmation dialog open it cancels that dialog and returns focus to the
  control that opened it. Tab and Shift+Tab stay inside an open dialog.
- `A11Y-008` (amended 2026-11-01): No letter shortcut remains. While a field
  editor owns input, Tab, Shift+Tab, and Escape still leave it.
- `A11Y-009`: Every interactive control has native visible focus,
  `Accessible.name`, role, and action.
- `A11Y-010`: Focus order excludes hidden and disabled controls.
- `A11Y-011`: Focus movement scrolls an off-screen target into view.
- `A11Y-012`: No provider state is color-only.
- `A11Y-013`: Agent Bar QML declares no `Behavior`, `Transition`, or animation
  of its own. Internal motion of imported Quattro controls is host-owned and is
  not represented as a plugin-controlled reduced-motion setting.
- `A11Y-024` to `A11Y-026` (added 2026-10-21; `A11Y-024` and `A11Y-025`
  superseded 2026-10-31 by `A11Y-027`, which 2026-11-01 amends so a group
  is a grouping read by assistive tech and only its buttons take focus):
  the expandable row head, the usage and Settings focus order, and
  severity cues that are never colour only. See
  `docs/specs/v10/amendments/2026-11-01-popup-compact-cleanup-design.md`,
  `docs/specs/v10/amendments/2026-10-21-popup-overview-redesign-design.md`
  and `docs/specs/v10/amendments/2026-10-31-popup-grid-layout-design.md`.

## Scrolling

- `A11Y-014`: Provider and Settings content uses a native vertical `Flickable`.
- `A11Y-015`: `contentWidth` equals the viewport width.
- `A11Y-016`: `flickableDirection` is vertical.
- `A11Y-017`: `boundsBehavior` is `Flickable.StopAtBounds`.
- `A11Y-018`: A vertical scrollbar appears when content overflows.
- `A11Y-018A`: When content does not overflow the viewport, the Flickable is
  not interactive and `contentY` stays at 0.
- `A11Y-019`: Mouse wheel and touchpad scrolling follow system direction.
- `A11Y-020`: No custom wheel inversion, debounce, or network request is tied
  to scrolling.
- `A11Y-021`: Keyboard scrolling clamps to valid content bounds.
- `A11Y-022`: Switching to shorter content clamps stale `contentY`.
- `A11Y-023`: PageUp/PageDown move by one viewport minus one content line;
  Home/End move to the first/last valid vertical position. These keys scroll
  only when no editor is active.

## Focus routing contract

`PanelKeyCatcher` uses `Keys.BeforeItem`, so native focus alone is insufficient.
`Popup.qml` owns one `FocusController` with an ordered list of every visible,
enabled action in visual order.

- `onTabRequested(direction)` moves cyclically through that list, calls
  `forceActiveFocus()` on the selected item, and scrolls it fully into view.
- `onActivateRequested()` invokes the selected item's typed activation
  callback; it never fabricates a mouse event or shell command.
- Every interactive Quattro button sets `focusable: true` and complete
  `Accessible` properties.
- `PanelKeyCatcher.blocked` is true while a text field, spin box, combo popup,
  confirmation editor, or other native editor owns focus.
- Up/Down are handled by the focused sidebar entry (`A11Y-002`).
- While a confirmation dialog is open, the list holds only its controls.
- PageUp/PageDown/Home/End are handled after the focused item declines them,
  then clamp `contentY` to `0..max(0, contentHeight - height)`.

The scroll surface is exactly:

```qml
Flickable {
    id: flick
    contentWidth: width
    contentHeight: contentColumn.implicitHeight
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    flickableDirection: Flickable.VerticalFlick
    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
}
```
