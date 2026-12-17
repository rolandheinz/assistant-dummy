# Digital Assistant

The neutral web UI for the Digital Assistant ("K"). It covers the design system, all screens and their behaviour, and a Flutter starting point.

**Version:** 3.3 · 15 Dec 2026 (rose by default, K on the sign-in page)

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

**Talk to K** (Chat → the voice button next to Send) uses the microphone: allow it when the browser or macOS asks. Speech input works in Chrome, Edge and Safari and in the macOS app; elsewhere you type and K still answers out loud.

- **No Flutter?** Open `reference/digital-assistant-clickdummy.html` in any browser. It's the same app as a click dummy, with no install.
- **Share without installing anything:** `flutter build web` creates `build/web/`. Put that folder on any static web host and send the link. To try it locally: `cd build/web && python3 -m http.server 8080`, then open http://localhost:8080. (Opening `index.html` directly from disk doesn't work.)
- **VS Code:** open the folder, install the *Flutter* extension, pick a device in the status bar and press F5 ("Digital Assistant" launch config).
- **Check everything:** `flutter analyze && flutter test`.

| Problem | Fix |
|---|---|
| `The current Dart SDK version is …` / `material_ui` not found | Your Flutter is older than 3.50: `flutter upgrade` |
| `No supported devices connected` | Use Chrome (`-d chrome`), or run `flutter devices` to see what's available |
| `-d macos` fails | Needs Xcode (`xcode-select --install` + Xcode from the App Store). Chrome works without it |
| Old acronyms or theme after an update | Data is stored per device and browser. Clear the site data, or delete entries on the Dictionary page |
| Strange build errors after pulling | `flutter clean && flutter pub get` |
| Talk to K: "Voice input isn't available here" | The browser has no speech recognition (e.g. Firefox): use Chrome, Edge or Safari. Typing works everywhere |
| Talk to K: "K can't use the microphone" | Allow the microphone for the site (browser address bar) or in macOS System Settings → Privacy & Security → Microphone / Speech Recognition |
| macOS app crashes when you first tap the orb | Known issue when the app is started from VS Code and asks for the microphone (flutter/flutter#70374). Start it once from Xcode (`open macos/Runner.xcworkspace`, Run) or from Finder, allow access, then VS Code works |
| A change doesn't show after hot reload (`r`) | Hot reload keeps app state. Changes to `main()`, `AppState`'s start values, `actionItems` or saved settings need a hot restart (`R`, or the green restart button in VS Code). Everything else, including the theme and sample meetings, reloads |

Platforms in this repo: **web** (any OS) and **macOS**. For Windows, Linux, iOS or Android run `flutter create . --platforms=windows` (or `linux`, `ios`, `android`) once; the Dart code works unchanged.

## 1. Start here

| If you want to… | Open |
|---|---|
| See and click the whole app | `reference/digital-assistant-clickdummy.html` (open in a browser) |
| See every component and state | `reference/digital-assistant-components.html` |
| See all orb designs and the voice prototype K's orb is based on | `reference/k-orb-prototype.html` |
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
test/                   tests (flutter test): app_test.dart (screens), orb_test.dart (orb, unlocks, Your K, Talk to K), tour_test.dart (tour),
                        live_meeting_test.dart (live transcript, stop, progress, recap);
                        flutter_test_config.dart loads Inter, stills the orbs and swaps in fake_voice.dart
lib/
  main.dart             app, theme mode, simple navigation
  app_state.dart        appearance, sidebar, destination, live capture, acronyms, meeting tags, K's look and voice,
                        unlocked orbs (persisted)
  theme/
    da_tokens.dart      DaColors (light/dark + accent slot), DaType, DaSpace, DaRadius, DaShadow, DaMotion, DaLayout
    da_forui_theme.dart DaForuiTheme: maps the tokens onto Forui (FThemeData). Styles every control
    da_accent.dart      DaAccent: the app accent derived from K's orb colour (contrast-checked)
    da_theme.dart       DaTheme.light() / DaTheme.dark(): Material theme for the app frame (scaffold, app bar, drawer, table)
  widgets/
    da_components.dart  card, page header, chips + meeting status, avatars, field, setting/switch rows, notice, empty state,
                        progress, toast, icon button, "…" menu, segmented control (thin wrappers around Forui)
    da_shell.dart       app shell: collapsible sidebar, profile menu, appearance picker, phone drawer, right panel
    da_calendar.dart    clock header, day label, meeting tile, now line, live capture tile
    da_live_meeting.dart live transcript, "preparing the meeting information" progress, transcript line, stopCapturing
    da_chat.dart        K / user messages, typing, action line, composer, suggestion chip, DaConversation (thread used by Chat and Ask K)
    da_meeting_chat.dart Ask K: floating button + small chat window about one meeting, meetingReply
    da_dialogs.dart     capture meeting, golden rules, help, confirm destructive
    k_talk_view.dart    Talk to K: full-screen voice conversation with the orb (showKTalk)
  orb/                  K's orb (ported from reference/k-orb-prototype.html)
    orb_style.dart      OrbLook (15 looks), OrbFamily, OrbPalette (7), OrbMode (4 states), OrbEnergy
    orb_motion.dart     OrbMotion: the motion model per state (pure Dart)
    orb_painter.dart    OrbRenderer / OrbPainter: draws one frame of each look
    k_orb.dart          KOrb widget: ticker, frame-rate cap, reduce motion, still mode
    orb_challenges.dart OrbChallenge: the three looks to unlock and their progress
  tour/                 the tour for new users (after the first sign-in, and from Help)
    tour_steps.dart     the steps (texts, order, page behind) and TourTarget, which marks what a step points at
    tour_overlay.dart   TourHost: spotlight, card, keyboard; sits above the whole app
  voice/
    k_voice.dart        KVoice: listen (speech_to_text) and speak; settings (speed, pitch, language)
    k_talk_controller.dart  KTalkController: listen → think → speak, stop, errors (no widgets)
    tts_web.dart        speech output in the browser (speechSynthesis, no package)
    tts_channel.dart    speech output on macOS (AVSpeechSynthesizer in macos/Runner/MainFlutterWindow.swift)
  screens/
    chat_screen.dart       Chat + calendar panel
    meetings_screen.dart   recap + past meetings panel
    other_screens.dart     Your K (customization), Data Insights, Settings, Sign in
    your_k_tabs.dart       Your K → Appearance (orb style, colours, app colour, motion, orbs to unlock) and Voice
    search_screen.dart     Search meetings (profile menu): advanced meeting search (text + filters), opens results on Meetings
    dictionary_screen.dart Dictionary page (acronyms): add many at once, grouped / table view, edit / delete
    transcripts_screen.dart Transcript status (profile menu): counts, needs attention, open recap, try again
    users_screen.dart      User management (profile menu): people, roles, invite, remove
  data/
    company_users.dart     people in the company, roles, seats (User management; replace with your API)
    sample_data.dart       meeting model (type, attendees, quality) + sample meetings + example acronyms (replace with your API)
    meeting_search.dart    searchMeetings: text + filters over meetings (pure Dart; replace with a server search)
    acronym.dart           acronym model + cluster key
reference/
  digital-assistant-clickdummy.html    the whole app as one HTML file: every screen, K's orb, Your K, Talk to K (listening simulated), tour
  digital-assistant-components.html    every component with its states, K's 15 looks, accent preview per colour pair
  k-orb-prototype.html   the orb and voice prototype (all 21 orb designs; 14 are in the app, plus Mochi from its presets)
  screenshots/           36 PNGs of the Flutter app (00/00b: HTML component sheet): every screen, dialogs, dark mode, tablet, phone
```

## 3. Setup notes (Flutter)

- **Flutter 3.50+.** Since 3.47 Material lives in the `material_ui` package, so the code imports `package:material_ui/material_ui.dart` instead of `package:flutter/material.dart`. Forui 0.28 needs 3.50 too.
- **Dependencies:** `forui` (UI components and icons), `material_ui` (app frame only), `shared_preferences` (remembers appearance, sidebar, acronyms, meeting tags, K's look and voice), `speech_to_text` (Talk to K: what the user says). `pubspec.lock` is committed, so everyone gets the same versions.
- **K's voice.** Listening uses `speech_to_text` (Web Speech API in browsers, Apple Speech on macOS). Speaking needs no package: `speechSynthesis` in the browser and `AVSpeechSynthesizer` on macOS through a small method channel (`MainFlutterWindow.swift`). That keeps the macOS build free of CocoaPods (plugins come in through Swift Package Manager). macOS asks for the microphone and speech recognition: the reasons are in `macos/Runner/Info.plist`, the microphone entitlement in both `.entitlements` files. Everything goes through `KVoice`, so a server STT/TTS can replace it without touching the UI.
- **K's orb and performance.** `KOrb` is a `CustomPaint` driven by its own `Ticker`. A frame advances the motion and repaints the orb only, never rebuilding widgets; a `RepaintBoundary` keeps it from repainting the page. The frame rate is capped (60 fps for the big orb, 30 for tiles and the Chat header). Avatars in messages and locked previews are still images (`animate: false`). Orbs stop on hidden screens and tabs and when the app is in the background; reduce motion (device or Your K) slows them. Blur uses per-shape mask filters, and many glowing lines share one blurred layer: at most one layer per frame. Measured in Chrome: 60 fps on Chat, Your K and Talk, no long tasks; one frame takes 6–60 µs to draw. Keep these rules when adding looks (see the header of `k_orb.dart`).
- **UI framework: [Forui](https://forui.dev).** All controls are Forui widgets: buttons, text fields, selects, switches, checkboxes, radios, tabs, dialogs, toasts, tooltips, popovers and menus, sidebar items, badges, avatars, alerts and progress. `main.dart` wraps the app in `FTheme` (+ `FToaster`, `FTooltipGroup`). The theme comes from `DaForuiTheme`, built from the same tokens as the Material theme. **Don't style Forui widgets in place:** change the token in `da_tokens.dart` or the mapping in `da_forui_theme.dart`. Material is still used for the app frame (Scaffold, AppBar, drawers) and the acronym `DataTable`, which Forui doesn't have.
- **Fonts:** Inter 4.1 static TTFs in `assets/fonts/` (OFL licence), no runtime download.
- The code compiles cleanly: `flutter analyze` shows no issues and `flutter test` passes.

## 4. Design system in one minute

- **Neutral UI:** black, white and greys. The only fixed colours are **red** (errors, the "Secret" meeting badge) and **amber** (`warning`, the type badge of other meetings).
- **K's orb is the one colourful element.** Its colours come from the look or the palette the user picks (`orb_style.dart`), not from `DaColors`, and it always sits on its own dark sphere, light or dark mode. Around it, only the accent slot picks up its colour (see above); everything else stays neutral.
- **Accent slot:** all interactive colour comes from three tokens: `primary`, `onPrimary` and `focus`. **They follow K's orb**: `main.dart` passes `DaAccent.apply(base, DaAccent.seed(a, b), brightness)` to `DaTheme.light/dark`, so primary buttons, switches, checkboxes, progress, selection, the selected sidebar item and the focus ring take K's colour, and the Forui theme follows automatically. `DaAccent` keeps the hue and adjusts the tone per theme until WCAG AA holds (label on the accent ≥ 4.5:1, accent vs. page, cards and sunken surfaces ≥ 3:1; tested for every look × palette × theme). It avoids hues that would read as error or warning and yellows that turn olive, using the orb's second colour instead. Text, surfaces and the wordmark stay neutral. Your K → "Use K's colour in the app" turns it off (black and white). For a fixed brand colour instead, pass `DaColors.light.withAccent(brand, onBrand)`. Never hard-code a hex value in a widget.
- **One font:** Inter, including the wordmark "Digital Assistant" (Inter Bold, tight letter spacing, always the text colour, never the accent).
- **Shape:** 8 px radius for controls, 12 px for cards, 16 px for dialogs, and pills for chips. Borders are 1 px. Shadows are soft.
- **Sizes:** Forui's desktop sizes with a mouse, its larger **touch** sizes on phones and tablets (`DaTheme.isTouch` picks the Forui touch theme).
- **Appearance:** Dark (default) or Light. The choice is remembered (an older saved "System" becomes Dark).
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
| `.initials`, `.initials.k` | `DaInitials`, `DaKAvatar` (K's orb: still, or `live` with a `mode`) |
| K's orb (`.k-ava`, `.k-box` with `data-k`; prototype `.orb`) | `KOrb(look:, palette:, mode:, energy:, calm:, size:, fps:, animate:)` |
| Talk to K (`dialog.talk`; prototype: Talk tab) | `showKTalk(context, reply: …, suggestions: …)` → `KTalkView` + `KTalkController` |
| `.card`, `.head` | `DaCard`, `DaPageHeader` |
| `.notice`, `.empty`, `.progress` | `DaNotice`, `DaEmptyState`, `DaProgress` |
| `.msg-k`, `.msg-me`, `.msg-act`, `.composer` | `DaKMessage`, `DaUserMessage`, `DaActionLine`, `DaComposer` |
| `.live-box`, `.prep`, `.line`, `.ev.live` | `DaLiveTranscript`, `DaPreparing`, `DaTranscriptLine`, `DaLiveCaptureTile` |
| `.clock`, `.day`, `.ev`, `.now` | `DaClockHeader`, `DaDayLabel`, `DaMeetingTile`, `DaNowLine` |
| Sidebar, profile menu | `DaShell` (private `_Sidebar`, `_ProfileMenu`), `AppearancePicker` |
| Dialogs | `showDaDialog` + `DaDialog` (`FDialog`), `captureMeeting` (dialog + start + open the live transcript; used by the sidebar), `showCaptureDialog`, `showGoldenRulesDialog`, `showHelpDialog`, `showLegalDialog`, `confirmDestructive` |
| Tour (`.tour`, `TOUR` in the script) | `TourHost` + `tourSteps`. New stop: add a `TourSpot`, wrap the widget in `TourTarget`, add a `TourStep` |
| Toast | `showDaToast` (`showFToast`, optional Undo) |
| Page frame, headings | `DaPage` (scrolling, centred, responsive padding), `DaHeading` (title + caption), `DaShell.panelButton`, `DaLayout.isCompact` |

## 5. What's not built yet (backend / product)

Every gap is marked `TODO` in the code.

- **Chat API.** `kChatReply` (chat_screen.dart) returns canned answers; Talk to K uses the same function. The **Ask K** window on Meetings (`MeetingAskK` in `da_meeting_chat.dart`) uses `meetingReply`, built from the recap and transcript; the real API needs a meeting-scoped mode that answers only from that meeting. Keep the action line for every action K performs.
- **Tour.** "Seen" is saved on the device (`da.tourSeen`); store it per user, so it doesn't start again on another device. K greets the sample user by name.
- **Capture and live transcript.** The dialog returns a `CaptureSession` (Google Meet, General or Secret meeting, with title, link and, for Secret, a password). `LiveMeeting` (`lib/data/live_meeting.dart`) then plays a **sample conversation** and fakes the progress. Still needed: a bot that joins and records, streaming speech recognition with speaker names that calls `LiveMeeting.hear(speaker, text, done:)`, real progress into `LiveMeeting.prepared(0…1)`, and stop / resume on the server. Then delete the timers in `LiveMeeting`. Captured meetings are kept in memory only.
- **Calendar and meetings data.** `sample_data.dart` holds sample data. Past meetings need paging ("Show older meetings"). Attendees and meeting type come from the calendar; the quality facts (`MeetingFacts`: agenda, late start, overrun, speakers, action item owners) from the calendar plus transcript analysis.
- **Search.** `searchMeetings` runs on the device over the sample meetings. A real backend needs a search API with the same inputs (`MeetingQuery`), ideally full-text over transcripts, and paging.
- **Meeting tags.** Stored on the device only (`AppState.tagsFor`). Needs an API, and probably tag filters on Meetings.
- **User management.** Sample people in `company_users.dart`, changes last while the app runs. Needs an API (list, invite, change role, remove) and real permissions: only admins should see this page.
- **Transcript status.** Computed from the sample meetings; "Try again" is local. Needs the meetings API and a retry endpoint.
- **Legal.** Texts are placeholders in square brackets (`showLegalDialog`); the legal team provides the approved versions.
- **Dictionary (acronyms).** Stored on the device only (`AppState.acronyms`). Needs an API to sync them, and server-side clustering (today: grouped by `Acronym.clusterKey`).
- **Voice.** Speech runs on the device (`DeviceVoice`). For iOS/Android add the same `digital_assistant/tts` channel (or `flutter_tts`, which needs CocoaPods on Apple platforms) and the microphone permissions. For better quality, a server STT/TTS can implement `KVoice`. The orb's voice level is simulated (`OrbMotion.step`); the real microphone / speech level can drive it.
- **K's look and voice, unlocked orbs.** Saved on the device only. Need an API per user. Challenge progress (`OrbChallenge.progress`) is computed from the sample meetings and local acronyms; the server should compute it from all of the user's meetings.
- **Send K / auto-join, vocabulary suggestions, settings saving, sign-in / SSO, support link.**
- **Navigation.** It's state-based for now. Use `go_router` if you need deep links, and keep the seven destinations.
- **Localisation.** All copy is English and lives in the widgets. Move it to ARB files when German is added.

## 6. Questions

Send design questions with a screenshot and the screen name from `SPEC.md`.
