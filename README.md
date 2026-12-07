# Digital Assistant — Dev handover v2

The neutral web UI for the Digital Assistant ("K"). It covers the design system, all screens and their behaviour, and a Flutter starting point.

**Version:** 2.1 · 7 Dec 2026 (softer dark mode)

---

## 1. Start here

| If you want to… | Open |
|---|---|
| See and click the whole app | `reference/digital-assistant-clickdummy.html` (open in a browser) |
| See every component and state | `reference/digital-assistant-components.html` |
| Know what each screen does | `SPEC.md` |
| Know when a screen is "done" | `ACCEPTANCE.md` |
| Use the colours, type and sizes | `lib/theme/da_tokens.dart` or `design-tokens.json` |
| Start the Flutter app | `lib/main.dart` (see setup below) |

**The HTML files are the source of truth for the look.** The Flutter code reproduces them as closely as Material allows. Where they differ, follow the HTML and tell design.

## 2. What's in the package

```
README.md               this file
SPEC.md                 screens, behaviour, states, copy
ACCEPTANCE.md           checklist per screen + UX rules
CHANGELOG.md            changes since v1
design-tokens.json      tokens, tool-neutral
pubspec_snippet.yaml    Flutter version, dependencies, fonts
lib/
  main.dart             app, theme mode, simple navigation
  app_state.dart        appearance, sidebar, destination, live capture (persisted)
  theme/
    da_tokens.dart      DaColors (light/dark + accent slot), DaType, DaSpace, DaRadius, DaShadow, DaMotion, DaLayout
    da_theme.dart       DaTheme.light() / DaTheme.dark(): Material 3 theme for all standard widgets
  widgets/
    da_components.dart  card, page header, chips + meeting status, avatars, field, setting/switch rows, notice, empty state, progress, toast
    da_shell.dart       app shell: collapsible sidebar, profile menu, appearance picker, phone drawer, right panel
    da_calendar.dart    clock header, day label, meeting tile, now line, live capture tile
    da_chat.dart        K / user messages, typing, action line, composer, suggestion chip
    da_dialogs.dart     capture meeting, golden rules, help, confirm destructive
  screens/
    chat_screen.dart       Chat with K + calendar panel
    meetings_screen.dart   recap + past meetings panel
    other_screens.dart     Customization, Data Insights, Settings, Sign in
  data/sample_data.dart    sample data (replace with your API)
reference/
  digital-assistant-clickdummy.html
  digital-assistant-components.html
  screenshots/           18 PNGs: every screen, dialogs, dark mode, tablet, phone
```

## 3. Setup (Flutter)

1. You need **Flutter 3.35 or newer**. The code uses `RadioGroup`, `DropdownButtonFormField.initialValue` and the `*ThemeData` classes.
2. Merge `pubspec_snippet.yaml` into your `pubspec.yaml`. It adds `shared_preferences` and the Inter font files.
3. Copy `lib/` into the project.
4. Run `flutter pub get`, then `flutter analyze`, then `flutter run -d chrome`.

> **This code was written without a Flutter SDK, so it has not been compiled.** The code has been checked by hand: bracket balance, imports and names across files. Expect a few small fixes from `flutter analyze` (API names or `const` hints). The structure, tokens and behaviour are final.

## 4. Design system in one minute

- **Neutral UI:** black, white and greys. The only fixed colour is **red for errors**.
- **Accent slot:** all interactive colour comes from three tokens: `primary`, `onPrimary` and `focus`. They're black/white today. When a brand colour is decided, change only those, for example `DaTheme.light(DaColors.light.withAccent(brand, onBrand))`. Never hard-code a hex value in a widget. In the component sheet, "Accent preview" shows what this looks like.
- **One font:** Inter, including the wordmark "Digital Assistant" (Inter Bold, tight letter spacing, always the text colour, never the accent).
- **Shape:** 8 px radius for controls, 12 px for cards, 16 px for dialogs, and pills for chips. Borders are 1 px. Shadows are soft.
- **Sizes:** 40 px controls on desktop and **44 px on touch** (handled in `DaTheme`).
- **Appearance:** System (default), Light or Dark. The choice is remembered.
- **Dark mode:** dark grey (#1E1E20), not near-black. Text is soft white (~13:1, not pure white), each layer one step lighter (page → cards → hover), and red is desaturated. Depth comes from surface colour, not shadows.

| HTML class (reference) | Flutter |
|---|---|
| `.btn.btn-primary` / `.btn` / `.btn-quiet` / `.btn-danger` | `FilledButton` / `OutlinedButton` / `TextButton` / `OutlinedButton` with error colour |
| `.field` | `DaField` |
| `.switch` + `.setting` | `Switch` in `DaSwitchRow` |
| `.check`, `.radio`, `.seg` | `Checkbox`, `RadioGroup` + `RadioListTile`, `SegmentedButton` |
| `.chip` (+ tones) | `DaChip(tone: …)` |
| Meeting status chips | `DaMeetingStatusChip(MeetingStatus.x)` |
| `.initials`, `.initials.k` | `DaInitials`, `DaKAvatar` |
| `.card`, `.head` | `DaCard`, `DaPageHeader` |
| `.notice`, `.empty`, `.progress` | `DaNotice`, `DaEmptyState`, `DaProgress` |
| `.msg-k`, `.msg-me`, `.msg-act`, `.composer` | `DaKMessage`, `DaUserMessage`, `DaActionLine`, `DaComposer` |
| `.clock`, `.day`, `.ev`, `.now` | `DaClockHeader`, `DaDayLabel`, `DaMeetingTile`, `DaNowLine` |
| Sidebar, profile menu | `DaShell` (private `_Sidebar`, `_ProfileMenu`), `AppearancePicker` |
| Dialogs | `showCaptureDialog`, `showGoldenRulesDialog`, `showHelpDialog`, `confirmDestructive` |
| Toast | `showDaToast` |

## 5. What's not built yet (backend / product)

Every gap is marked `TODO` in the code.

- **Chat API.** `ChatScreen._scriptedReply` returns canned answers. Keep the action line for every action K performs.
- **Capture.** The dialog returns a `CaptureSession`. Still needed: a real join/record/upload, file picking, and stopping a recording.
- **Calendar and meetings data.** `sample_data.dart` holds sample data. Past meetings need paging ("Show older meetings").
- **Send K / auto-join, vocabulary suggestions, settings saving, sign-in / SSO, support link.**
- **Navigation.** It's state-based for now. Use `go_router` if you need deep links, and keep the five destinations.
- **Localisation.** All copy is English and lives in the widgets. Move it to ARB files when German is added.

## 6. Questions

Send design questions with a screenshot and the screen name from `SPEC.md`.
# assistant-dummy
