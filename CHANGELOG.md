# Changelog

## 2.9 · 14 Dec 2026: Forui clean-up for the handover
- **Icons: Forui's Lucide set everywhere** (`FLucideIcons`, 77 icons), replacing Material `Icons.*`. Same icon family as the Forui widgets' own icons and as the HTML click dummy. The phone top bar has its own menu button ("Open menu") instead of Material's default.
- **Material is only the app frame:** `MaterialApp`, `Scaffold`, `AppBar`, `Drawer` and the acronym `DataTable`. The last Material divider (Search results) is an `FDivider`.
- Removed leftovers: the unused bottom-sheet theme in `da_theme.dart`; the unused control-height constants in `DaLayout` (Forui sets control sizes; `design-tokens.json` keeps the values for the HTML reference, with a note); the `cupertino_icons` dependency and the template comments in `pubspec.yaml`.
- **Screenshots** in `reference/screenshots/` are new, taken from the current Flutter app (the old ones showed the pre-Forui UI from 7 Dec). New: `18-search.png`, `19-acronyms.png`, `20-ask-k.png`.

## 2.8 · 14 Dec 2026: Advanced meeting search
- **Search in the sidebar** (after Meetings): a page to find past meetings. One field searches titles, recaps, decisions, open questions, transcripts, people and tags (every word has to match). Filters: When, Type, Status, Participant, Tag, Quality. Results show status, type badge, quality and tags, plus where the words were found with a highlighted snippet. A result opens the meeting on Meetings.
- Code: `lib/screens/search_screen.dart` (`SearchScreen`, `MeetingSearch`), `lib/data/meeting_search.dart` (`MeetingQuery`, `searchMeetings`, pure Dart). New `Destination.search`. `AppState.openMeeting(id)` / `meetingId`: Meetings opens on that meeting and keeps the last selected one.
- Clicking the **"Digital Assistant" wordmark** (sidebar, phone top bar, phone drawer) goes back to Chat, like a logo linking home. The click dummy already did this.
- Sample data: two more past meetings, "Client kickoff: Lindqvist" and "Team standup", both transcribed.
- Click dummy: same page (`#search`).
- Tests: search by words and filters, where it matched, the Search page opening a result, the empty state, sidebar order.

## 2.7 · 14 Dec 2026: Meeting quality, participants, tags and type badges
- **Meeting quality.** Transcribed meetings get a chip in the header ("Good · 5/6") and a **Quality** tab: six criteria with Yes/No and a reason: agenda shared, started on time, ended on time (5 min allowed), decisions made, clear next steps (owners and due dates), everyone took part. Rating: Good 5–6, Fair 3–4, Needs work 0–2. Derived from `MeetingFacts` (`Meeting.quality`, `qualityScore`, `qualityRating`).
- **Participants.** Every recap lists who was invited: initials, name, role, "External", and Declined / Didn't join / Invited (muted). New `Attendee` model; `Meeting.people` is now the attendee count.
- **Tags.** Users add tags to any meeting ("Add tag", Enter adds, Esc cancels, tags used on other meetings are suggested) and remove them with × (toast with Undo). Saved on the device (`AppState.tagsFor`, `addTag`, `removeTag`). Duplicates are ignored, whatever the case.
- **Meeting type badge.** Every meeting shows its type next to the status, in the calendar, the past-meetings list and the recap: **Secret** in red with a lock, **Google Meet** and **General** in amber. `CaptureType` moved to `sample_data.dart` (still exported by `app_state.dart`) and has a `label`.
- **New colour token `warning` (amber)**: light #8F5500, dark #F2C46D. New chip tones `danger` and `warning` (12% tint, 50% border). Error and warning are the only hues.
- **Add acronyms: one entry per line with all fields.** `Acronym / Meaning / Language / Context`, separated by " / ", "|" or tabs (paste from a spreadsheet). Only the acronym is needed; language and context fields in the dialog are the defaults for lines that leave them out, and the default context is only required when a line has none. Languages by name, code or native name ("German", "de", "Deutsch"); unknown ones are flagged. The preview lists each entry with meaning, context and language. The short form (`KW = Kalenderwoche, GTM`) still works. "Add another meaning" pre-fills `PM / `.
- Click dummy: same features.
- Tests: recap badges, quality, participants and tags; tags add/remove/persist; quality rating; per-line acronym parsing and saving.

## 2.6 · 14 Dec 2026: Ask K as a small chat window
- **Ask K is now a floating button in the bottom-right corner** of the meeting details (transcribed meetings only). It opens a **small chat window** right there, about that meeting only, instead of switching to the Chat page. Close with ×, the button (now "Close") or Esc; reopening keeps the conversation, another meeting starts a new one. On phones the window takes the screen width.
- Removed: the Ask K button in the recap header, and the "About …" bar and meeting mode on the Chat page (`AppState.chatMeetingId`, `askAboutMeeting`, `clearChatMeeting`).
- Code: the chat thread (messages, typing, suggestions, composer) is one shared widget, `DaConversation`, used by the Chat page and the Ask K window. New `lib/widgets/da_meeting_chat.dart` with `MeetingAskK` and `meetingReply`.
- Click dummy: same behaviour (`#askk`).
- Tests: Ask K opens the window in the bottom-right corner, stays on Meetings, answers from the meeting, keeps the conversation when closed and reopened.

## 2.5 · 14 Dec 2026: UI built on Forui
- **New UI framework: [Forui](https://forui.dev) 0.28** (shadcn-style Flutter widgets). Every control is now a Forui widget: buttons, text and password fields, selects, switches, checkboxes, radios, tabs and segmented controls, dialogs, toasts, tooltips, the profile popover, "…" menus, sidebar items, badges, avatars, notices and progress bars.
- **One set of tokens for both.** New `lib/theme/da_forui_theme.dart` maps `DaColors`, `DaType` (Inter) and `DaRadius` onto Forui's theme, light and dark, desktop and touch. Controls keep the 3:1 `borderControl` outline; cards and dividers use the subtle border. A brand accent set via `withAccent` reaches Forui automatically.
- **Same app vocabulary.** `DaCard`, `DaField`, `DaSwitchRow`, `DaNotice`, `DaProgress`, `showDaToast`, `DaDialog` keep their API and now wrap Forui. New small helpers: `DaIconButton` (icon button that always has a tooltip and label), `DaMoreMenu` ("…" menu), `DaSegmented` (segmented control), `showDaDialog`.
- **Material is reduced to the app frame** (Scaffold, AppBar, drawers) and the acronym table. `da_theme.dart` lost ~200 lines of button, input, tab, chip, menu and snackbar theming that Forui now covers.
- **Visible changes:** Forui look for tabs (segmented style), selects, menus and toasts (bottom right; bottom centre on phones). The password field has a built-in show/hide button. The sign-in password is now obscured. The capture-type tabs drop their icons on phones so the labels fit. Fixed: the "Not recorded" chip in the calendar stretched to full width.
- Fixed: hot reload didn't pick up edits to the Forui theme mapping or the sample meetings and acronyms (they were cached in statics / top-level finals). The theme is now cached in `DaForuiScope` and rebuilt on reload; the sample lists are getters.
- Tests: finders use Forui widgets. Tests now load the real Inter font (`test/flutter_test_config.dart`), so overflow checks measure real text widths.

## 2.4 · 14 Dec 2026: Ask K about a meeting
- **Ask K** in the top-right corner of a selected meeting's recap (transcribed meetings only; icon on phones). It opens Chat about that meeting: an "About Weekly sync · Today, 09:30–10:15" bar with ×, a meeting greeting, meeting suggestions, and answers only from that meeting (summary, decisions, open action items, open questions, quoted transcript lines).
- × or the sidebar's Chat goes back to the general chat.
- Click dummy: same feature; the answers are read from the recap on the Meetings screen, so they always match it.
- Tests: Ask K flow, button only for transcribed meetings, meeting answers, sidebar returns to the general chat.

## 2.3 · 14 Dec 2026: Acronyms page, Capture meeting in the sidebar
- **Capture meeting in the sidebar** on every screen (icon with tooltip when collapsed, also in the phone drawer). Neutral outlined button with a divider below, so it reads as an action, not a navigation item. Starting a capture from any screen goes to Chat, where the Now tile shows. Flutter: one shared `captureMeeting()` for sidebar, Chat and Meetings.
- **Renamed:** "Chat with K" is now **Chat**, "Customization" is now **Your K**, the last item in the sidebar (sidebar, page headings, tab title). Code names and URLs (`Destination.customization`, `#customization`) stay the same.
- **Acronyms is its own page** in the sidebar (between Meetings and Customization) instead of a tab in Settings. Same features: add many at once, grouped / table view, search, language filter, edit, delete with Undo.
- Fixed: on touch devices (e.g. iPad) the collapse button overflowed the collapsed sidebar by 1 px. Sidebar icon buttons are now 44 px.
- Fixed: the language filter on the Acronyms page showed only "All" in a larger font.
- **Clean-up:** the Capture meeting button was shown twice on Chat and Meetings (header + sidebar). It's now only in the sidebar. The Help text no longer mentions in-person recording or uploads.
- **Code clean-up (no visible change):** shared `DaPage` (page frame, was copied 3×), `DaHeading` (title + caption, was written out 11×), `DaShell.panelButton` (Calendar / Past meetings button, 2×) and `DaLayout.isCompact` (6×). The Acronyms page moved to its own file, `acronyms_screen.dart`.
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
