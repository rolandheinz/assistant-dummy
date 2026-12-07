# Changelog

## 2.1 · 7 Dec 2026 — softer dark mode
Dark mode was too dark and harsh (near-black #121212, text 16.7:1). It now follows common dark-theme guidance: dark grey instead of near-black, softer text, lighter surfaces for depth, and a less saturated red. Light mode is unchanged.

| Token (dark) | 2.0 | 2.1 |
|---|---|---|
| bgPage | #121212 | #1E1E20 |
| bgRaised | #1C1C1C | #27272A |
| bgSunken | #262626 | #313134 |
| borderSubtle | #2E2E2E | #3A3A3E |
| borderControl | #6B6B6B | #77777E |
| textPrimary | #F2F2F2 | #E4E4E7 (13.1:1) |
| textMuted | #A3A3A3 | #A1A1A8 (≥ 5.1:1) |
| textDisabled | #5F5F5F | #6E6E74 |
| primary / focus | #F2F2F2 | #E4E4E7 |
| onPrimary | #171717 | #1E1E20 |
| error | #FF8A80 | #F2948C (6.7:1) |
| scrim / shadows | 60% / 40–55% black | 55% / 30–45% black |

Updated in `da_tokens.dart`, `da_theme.dart` (onError), `design-tokens.json`, both reference HTML files and the dark-mode screenshots.

## 2.0 · 7 Dec 2026
**Brand**
- Name and wordmark are now **"Digital Assistant"** (Inter Bold, 20 px in the sidebar). All Kurt / bee elements are removed.
- Flutter classes are renamed from `Kurt*` to `Da*` (`DaColors`, `DaTheme`, …).

**Tokens**
- New **accent slot**: `primary`, `onPrimary` and `focus` carry all interactive colour and are neutral for now. Added `DaColors.withAccent()` and `DaTheme.light(colors)`.
- `borderControl` is darker (`#8C8C8C` light / `#6B6B6B` dark) so control outlines meet 3:1 contrast.
- New styles and sizes: wordmark 20/26, clock 40/44, sidebar collapsed width 72, side panel 340, chat max width 880, panel breakpoint 1180, touch sizes 44/40.

**Navigation**
- Four destinations: **Chat with K** (start screen), **Meetings**, **Customization**, **Data Insights**.
- The sidebar is **collapsible** (remembered). Settings, Help, Golden meeting rules, Appearance and Sign out moved into the **profile menu**.
- The light/dark toggle is replaced by an **Appearance picker: System (default) / Light / Dark** (remembered).

**New components:** meeting status chips (6 states), K avatar, chat messages + typing + action line + composer, calendar panel (clock, day label, meeting tile, now line, live capture), past-meeting list, recap parts (decisions, transcript), capture dialog, golden rules dialog, help dialog, locked switch row, empty state, notice, progress.

**New screens:** Chat with K, Meetings, Customization, Data Insights, Settings (tabs), Sign in.

**UX:** 44 px touch targets, reduced motion support, focus rings in the accent slot, and destructive actions always confirmed.

## 1.0
- First neutral handover: tokens, theme, a few components, one Overview dummy page.
