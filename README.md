# Digital Assistant

The neutral web UI for the Digital Assistant ("K"). It covers the design system, all screens and their behaviour, and a Flutter starting point.

**Version:** 2.9 · 14 Dec 2026 (Forui clean-up: Lucide icons, no Material leftovers; new screenshots)

---

## Quick start

You need **Flutter 3.50 or newer** (it brings Dart 3.14). Check with `flutter --version`; update with `flutter upgrade`. New to Flutter? Install it from https://docs.flutter.dev/get-started/install, then run `flutter doctor`.

```bash
git clone https://github.com/rolandheinz/assistant-dummy.git
cd assistant-dummy
flutter pub get
flutter run -d chrome        # or: -d macos
```

Sign in with any button: sign-in is simulated, there's no backend. Everything else works offline: fonts are bundled, data is sample data, and settings are saved in the browser (or app) on that device.

- **No Flutter?** Open `reference/digital-assistant-clickdummy.html` in any browser. It's the same app as a click dummy, with no install.
- **Share without installing anything:** `flutter build web` creates `build/web/`. Put that folder on any static web host and send the link. To try it locally: `cd build/web && python3 -m http.server 8080`, then open http://localhost:8080. (Opening `index.html` directly from disk doesn't work.)
- **VS Code:** open the folder, install the *Flutter* extension, pick a device in the status bar and press F5 ("Digital Assistant" launch config).
- **Check everything:** `flutter analyze && flutter test`.

| Problem | Fix |
|---|---|
| `The current Dart SDK version is …` / `material_ui` not found | Your Flutter is older than 3.50: `flutter upgrade` |
| `No supported devices connected` | Use Chrome (`-d chrome`), or run `flutter devices` to see what's available |
| `-d macos` fails | Needs Xcode (`xcode-select --install` + Xcode from the App Store). Chrome works without it |
| Old acronyms or theme after an update | Data is stored per device and browser. Clear the site data, or delete entries on the Acronyms page |
| Strange build errors after pulling | `flutter clean && flutter pub get` |
| A change doesn't show after hot reload (`r`) | Hot reload keeps app state. Changes to `main()`, `AppState`'s start values, `actionItems` or saved settings need a hot restart (`R`, or the green restart button in VS Code). Everything else, including the theme and sample meetings, reloads |

Platforms in this repo: **web** (any OS) and **macOS**. For Windows, Linux, iOS or Android run `flutter create . --platforms=windows` (or `linux`, `ios`, `android`) once; the Dart code works unchanged.

## 1. Start here

| If you want to… | Open |
|---|---|
| See and click the whole app | `reference/digital-assistant-clickdummy.html` (open in a browser) |
| See every component and state | `reference/digital-assistant-components.html` |
| Know what each screen does | `SPEC.md` |
| Know when a screen is "done" | `ACCEPTANCE.md` |
| Use the colours, type and sizes | `lib/theme/da_tokens.dart` or `design-tokens.json` |
| Run the Flutter app | see **Quick start** above |

**The HTML files are the source of truth for the look.** The Flutter code reproduces them with [Forui](https://forui.dev) widgets themed from our tokens. Where they differ, follow the HTML and tell design.

## 2. What's in the package

```
README.md               this file
SPEC.md                 screens, behaviour, states, copy
ACCEPTANCE.md           checklist per screen + UX rules
CHANGELOG.md            changes since v1
design-tokens.json      tokens, tool-neutral
pubspec.yaml            Flutter version, dependencies, fonts
assets/fonts/           Inter (OFL), bundled
web/, macos/            platform folders
test/                   smoke tests (flutter test); flutter_test_config.dart loads Inter so layout checks are realistic
lib/
  main.dart             app, theme mode, simple navigation
  app_state.dart        appearance, sidebar, destination, live capture, acronyms and meeting tags (persisted)
  theme/
    da_tokens.dart      DaColors (light/dark + accent slot), DaType, DaSpace, DaRadius, DaShadow, DaMotion, DaLayout
    da_forui_theme.dart DaForuiTheme: maps the tokens onto Forui (FThemeData). Styles every control
    da_theme.dart       DaTheme.light() / DaTheme.dark(): Material theme for the app frame (scaffold, app bar, drawer, table)
  widgets/
    da_components.dart  card, page header, chips + meeting status, avatars, field, setting/switch rows, notice, empty state,
                        progress, toast, icon button, "…" menu, segmented control (thin wrappers around Forui)
    da_shell.dart       app shell: collapsible sidebar, profile menu, appearance picker, phone drawer, right panel
    da_calendar.dart    clock header, day label, meeting tile, now line, live capture tile
    da_chat.dart        K / user messages, typing, action line, composer, suggestion chip, DaConversation (thread used by Chat and Ask K)
    da_meeting_chat.dart Ask K: floating button + small chat window about one meeting, meetingReply
    da_dialogs.dart     capture meeting, golden rules, help, confirm destructive
  screens/
    chat_screen.dart       Chat + calendar panel
    meetings_screen.dart   recap + past meetings panel
    other_screens.dart     Your K (customization), Data Insights, Settings, Sign in
    search_screen.dart     Search page: advanced meeting search (text + filters), opens results on Meetings
    acronyms_screen.dart   Acronyms page: add many at once, grouped / table view, edit / delete
  data/
    sample_data.dart       meeting model (type, attendees, quality) + sample meetings + example acronyms (replace with your API)
    meeting_search.dart    searchMeetings: text + filters over meetings (pure Dart; replace with a server search)
    acronym.dart           acronym model + cluster key
reference/
  digital-assistant-clickdummy.html
  digital-assistant-components.html
  screenshots/           22 PNGs of the Flutter app (00/00b: HTML component sheet): every screen, dialogs, dark mode, tablet, phone
```

## 3. Setup notes (Flutter)

- **Flutter 3.50+.** Since 3.47 Material lives in the `material_ui` package, so the code imports `package:material_ui/material_ui.dart` instead of `package:flutter/material.dart`. Forui 0.28 needs 3.50 too.
- **Dependencies:** `forui` (UI components and icons), `material_ui` (app frame only), `shared_preferences` (remembers appearance, sidebar, acronyms and meeting tags). `pubspec.lock` is committed, so everyone gets the same versions.
- **UI framework: [Forui](https://forui.dev).** All controls are Forui widgets: buttons, text fields, selects, switches, checkboxes, radios, tabs, dialogs, toasts, tooltips, popovers and menus, sidebar items, badges, avatars, alerts and progress. `main.dart` wraps the app in `FTheme` (+ `FToaster`, `FTooltipGroup`). The theme comes from `DaForuiTheme`, built from the same tokens as the Material theme. **Don't style Forui widgets in place:** change the token in `da_tokens.dart` or the mapping in `da_forui_theme.dart`. Material is still used for the app frame (Scaffold, AppBar, drawers) and the acronym `DataTable`, which Forui doesn't have.
- **Fonts:** Inter 4.1 static TTFs in `assets/fonts/` (OFL licence), no runtime download.
- The code compiles cleanly: `flutter analyze` shows no issues and `flutter test` passes.

## 4. Design system in one minute

- **Neutral UI:** black, white and greys. The only fixed colours are **red** (errors, the "Secret" meeting badge) and **amber** (`warning`, the type badge of other meetings).
- **Accent slot:** all interactive colour comes from three tokens: `primary`, `onPrimary` and `focus`. They're black/white today. When a brand colour is decided, change only those, for example `DaTheme.light(DaColors.light.withAccent(brand, onBrand))`. The Forui theme follows automatically. Never hard-code a hex value in a widget. In the component sheet, "Accent preview" shows what this looks like.
- **One font:** Inter, including the wordmark "Digital Assistant" (Inter Bold, tight letter spacing, always the text colour, never the accent).
- **Shape:** 8 px radius for controls, 12 px for cards, 16 px for dialogs, and pills for chips. Borders are 1 px. Shadows are soft.
- **Sizes:** Forui's desktop sizes with a mouse, its larger **touch** sizes on phones and tablets (`DaTheme.isTouch` picks the Forui touch theme).
- **Appearance:** System (default), Light or Dark. The choice is remembered.
- **Dark mode:** dark grey (#1E1E20), not near-black. Text is soft white (~13:1, not pure white), each layer one step lighter (page → cards → hover), and red is desaturated. Depth comes from surface colour, not shadows.

| HTML class (reference) | Flutter |
|---|---|
| `.btn.btn-primary` / `.btn` / `.btn-quiet` / `.btn-danger` | `FButton` / `FButton(variant: .outline)` / `.ghost` / `.destructive` (pass `mainAxisSize: .min` unless it should fill the width) |
| Icons (`<svg><use href="#i-…">`) | `FLucideIcons.x` from Forui (Lucide, the same set as the HTML). Don't use Material `Icons.*` |
| Icon-only button | `DaIconButton` (`FButton.icon` + `FTooltip`; the tooltip is also the screen-reader label) |
| `…` menu | `DaMoreMenu` (`FPopoverMenu`) |
| `.field`, password, select | `DaField` (`FTextField`, `password: true` for `FTextField.password`), `FSelect` |
| `.switch` + `.setting` | `FSwitch` in `DaSwitchRow` |
| `.check`, `.radio`, `.seg`, tabs | `FCheckbox`, `FRadio`, `DaSegmented` (`FTabs` without content), `FTabs` |
| Tooltip | `FTooltip` |
| `.chip` (+ tones) | `DaChip(tone: …)` |
| Meeting status chips | `DaMeetingStatusChip(MeetingStatus.x)` |
| `.initials`, `.initials.k` | `DaInitials`, `DaKAvatar` |
| `.card`, `.head` | `DaCard`, `DaPageHeader` |
| `.notice`, `.empty`, `.progress` | `DaNotice`, `DaEmptyState`, `DaProgress` |
| `.msg-k`, `.msg-me`, `.msg-act`, `.composer` | `DaKMessage`, `DaUserMessage`, `DaActionLine`, `DaComposer` |
| `.clock`, `.day`, `.ev`, `.now` | `DaClockHeader`, `DaDayLabel`, `DaMeetingTile`, `DaNowLine` |
| Sidebar, profile menu | `DaShell` (private `_Sidebar`, `_ProfileMenu`), `AppearancePicker` |
| Dialogs | `showDaDialog` + `DaDialog` (`FDialog`), `captureMeeting` (dialog + start + go to Chat; used by the sidebar), `showCaptureDialog`, `showGoldenRulesDialog`, `showHelpDialog`, `confirmDestructive` |
| Toast | `showDaToast` (`showFToast`, optional Undo) |
| Page frame, headings | `DaPage` (scrolling, centred, responsive padding), `DaHeading` (title + caption), `DaShell.panelButton`, `DaLayout.isCompact` |

## 5. What's not built yet (backend / product)

Every gap is marked `TODO` in the code.

- **Chat API.** `ChatScreen._scriptedReply` returns canned answers. The **Ask K** window on Meetings (`MeetingAskK` in `da_meeting_chat.dart`) uses `meetingReply`, built from the recap and transcript; the real API needs a meeting-scoped mode that answers only from that meeting. Keep the action line for every action K performs.
- **Capture.** The dialog returns a `CaptureSession` (Google Meet, General or Secret meeting, with title, link and, for Secret, a password). Still needed: actually joining and recording, and stopping a recording.
- **Calendar and meetings data.** `sample_data.dart` holds sample data. Past meetings need paging ("Show older meetings"). Attendees and meeting type come from the calendar; the quality facts (`MeetingFacts`: agenda, late start, overrun, speakers, action item owners) from the calendar plus transcript analysis.
- **Search.** `searchMeetings` runs on the device over the sample meetings. A real backend needs a search API with the same inputs (`MeetingQuery`), ideally full-text over transcripts, and paging.
- **Meeting tags.** Stored on the device only (`AppState.tagsFor`). Needs an API, and probably tag filters on Meetings.
- **Acronyms.** Stored on the device only (`AppState.acronyms`). Needs an API to sync them, and server-side clustering (today: grouped by `Acronym.clusterKey`).
- **Send K / auto-join, vocabulary suggestions, settings saving, sign-in / SSO, support link.**
- **Navigation.** It's state-based for now. Use `go_router` if you need deep links, and keep the seven destinations.
- **Localisation.** All copy is English and lives in the widgets. Move it to ARB files when German is added.

## 6. Questions

Send design questions with a screenshot and the screen name from `SPEC.md`.
