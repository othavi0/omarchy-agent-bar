# Use reset only for a provider with a claim program

Date: 2026-12-01
Status: approved

Amends `UX-089` as amended by `2026-11-10-reset-kinds-design.md`.

## Context

- `JSON-022F` makes Codex `codex-credits` display-only: `agent-bar reset`
  claims only Claude resets, so a Codex reset is never `claimable`.
- The Codex group still drew a `Use reset` button, disabled for good. It
  sat beside the Codex note and read as a Claude reset leaking into Codex.

## Decision

- The QML provider catalog in `CoreService.js` marks the providers whose
  resets the helper can claim with `claimsResets: true`. Today only Claude
  carries it.
- `UX-089` (amended): `actionsFor(provider)` lists `Use reset` only when
  the provider has a reset left and `claimsResets(provider.id)` is true.
  A Claude reset that is not claimable right now, such as one on cooldown,
  still shows the disabled button.
- The Codex reset note (`{n} reset(s) left`) is unchanged.

## Tests

- `tst_PopupReal.qml` renders a Codex group with a `codex-credits` reset
  and checks that the note shows and no `Use reset` button exists.
