# Provider sidebar

Date: 2026-12-14  
Status: approved direction, implemented in the working tree

The owner selected a provider sidebar with rounded surfaces, solid fills, and
colors that follow the active Omarchy theme. This amends the usage layout in
`UX-020`, `UX-083`, `UX-090`, `UX-091`, and the focus behavior in `A11Y-007`
and `A11Y-027`.

- A provider chip opens that provider's detail. The left sidebar shows only
  enabled providers, in bar order. A narrow sidebar uses icons with accessible
  provider names. If a selection is unavailable, the first enabled provider
  opens. An empty bar offers Settings so providers can be enabled again.
- The detail shows that provider's quota windows, reset times, connection
  state, and available actions. The footer gives the displayed view's freshness. Refresh still requests
  every visible provider.
- Quota severity is named in text. On narrow surfaces, reset times can move
  below the percentage row. The shell's screen fitting caps both dimensions.
- A settings entry remains in the bar when no providers are enabled. Returning
  from Settings retains the provider view used to open it.
- Confirmation dialogs cover the popup. Tab stays inside the active dialog.
  Escape cancels the dialog and restores focus to its trigger when available.
- Settings uses the same left navigation and inset detail surface. Providers,
  General and About replace the provider entries while Settings is open.
  Up and Down select sections. A dot and an accessible description identify
  sections with unsaved edits. Both views start directly with the panes, with
  equal outer and inner gaps. Back stays in the pinned Settings footer during
  loading and errors. It preserves the draft and selected provider.
