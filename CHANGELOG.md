# Changelog

## 2.3 · 14 Dec 2026: Acronyms page, Capture meeting in the sidebar
- **Capture meeting in the sidebar** on every screen (icon with tooltip when collapsed, also in the phone drawer). Neutral outlined button with a divider below, so it reads as an action, not a navigation item. Starting a capture from any screen goes to Chat, where the Now tile shows. Flutter: one shared `captureMeeting()` for sidebar, Chat and Meetings.
- **Acronyms is its own page** in the sidebar (between Meetings and Customization) instead of a tab in Settings. Same features: add many at once, grouped / table view, search, language filter, edit, delete with Undo.
- Fixed: on touch devices (e.g. iPad) the collapse button overflowed the collapsed sidebar by 1 px. Sidebar icon buttons are now 44 px.
- Fixed: the language filter on the Acronyms page showed only "All" in a larger font.
- Tests: Acronyms page, no Acronyms tab in Settings, sidebar capture on desktop, collapsed and in the phone drawer.

## 2.2 · 7 Dec 2026: runnable Flutter app, acronyms, capture types
**Runs out of the box.** Clone, `flutter pub get`, `flutter run -d chrome`. See *Quick start* in the README.
- Real Flutter project (web + macOS), Flutter 3.50+. Imports use `package:material_ui` (Material moved out of the SDK in 3.47).
- Inter fonts bundled in `assets/fonts/`. `pubspec_snippet.yaml` removed (merged into `pubspec.yaml`).
- Tests (`flutter test`): every screen at desktop, tablet and phone size without layout errors, dialogs on a phone, acronym parsing and storage. GitHub Actions runs them on every push.
- VS Code launch config and recommended extensions.

**New: Settings → Acronyms.** Add many acronyms at once (one per line or comma-separated, optional `= meaning`), with a language and context for each batch. Browse them grouped by acronym (one group = one cluster) or as a table. Search, filter by language, edit, delete with undo. Ships with 12 example entries.

**Changed**
- Capture meeting: types are now *Google Meet* (title + link), *General* (title + link) and *Secret* (title + link + password). Online / In person / Upload were removed.
- Profile menu: Appearance shows only Light / Dark. Settings → Appearance still has System.

**Click dummy** (`reference/digital-assistant-clickdummy.html`) updated to match: Acronyms tab, Light / Dark in the profile menu, new capture types, and a toast with Undo. SPEC and ACCEPTANCE describe the new behaviour.

**Fixed (layout on small screens)**
- Chat header overflowed on phones and tablets: the subtitle now wraps.
- Setting rows (Customization) overflowed on phones: the control now goes below the text.
- Data Insights: the weekly chart and the status bars overflowed with larger text or narrow cards.
- Dropdowns cut long text with "…" instead of overflowing.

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
