# Changelog

## 3.5 · 17 Dec 2026: Read along live, and see the recap being prepared
- **Live transcript:** capturing a meeting opens it on Meetings, where you read what people say while they say it, with speaker and time. The list follows the conversation; scroll up to pause, **Jump to latest** to follow again.
- **Stop capturing** next to the title (and, as before, in the calendar). The toast offers **Resume**, for a tap by mistake.
- **Progress bar** after stopping: "K is preparing the meeting information", percent and four steps. What was said so far stays readable. Then the recap appears, or a toast with **Open recap** if you're elsewhere.
- **The recap is built from what was said** until you stopped: summary, decisions, open questions, action items, quality. The meeting also shows up in Today, the past-meetings list, Transcript status and Search.
- **Calendar tile:** shows the last words said and opens the transcript; after stopping it shows the progress.
- **Changed:** starting a capture opens the live transcript instead of Chat. K is in one meeting at a time: Capture meeting says so and offers Open. The 1:1 with Jonas (Processing) shows the same progress view. A past meeting in Today opens that meeting, not the last one viewed. Help and the tour mention reading along.
- Prototype: a sample conversation, no real meeting or microphone.
- Code: `lib/data/live_meeting.dart`, `lib/widgets/da_live_meeting.dart`, `AppState.captures / meetings / liveCapture / startCapture / stopCapture / resumeCapture`, `Meeting.actions`.
- Click dummy and component sheet (new section "Live meeting") updated; tests in `test/live_meeting_test.dart`; screenshots `27`, `27b`, `27c`, `27d` new, `00`, `00b`, `06`, `07`, `08`, `13`, `20` retaken.

## 3.4.1 · 16 Dec 2026: HTML references match the app again
No change to the app.
- **Click dummy:** K is its **real orb** everywhere (sign-in, chat header with states, messages, Ask K, tour), drawn by the prototype's own code instead of a CSS approximation or a "K" circle. New: **Your K → Appearance** (preview, 15 looks, colours, motion, K's colour in the app, reduce motion, orbs to unlock) and **Voice**, and **Talk to K** from the composer. Listening is simulated; K's answers are really read aloud. Unlocking works (5 own acronyms → Gyro). Choices are remembered.
- **Component sheet:** same CSS, icons and orb code as the click dummy. New: K's orb (states, looks, colours, tiles, unlocks, sizes), Talk to K, tour, meeting types, tag and person, transcript status row, user row. Corrected: sidebar, profile menu, chat header, capture dialog, Appearance (Light / Dark, dark by default). The accent preview offers K's six colour pairs and Neutral.
- Screenshots `00` and `00b` (component sheet) retaken.

## 3.4 · 16 Dec 2026: K shows new users around
- **Tour** after the first sign-in: K says hello, points at seven places in the real app (calendar, composer, Capture meeting, Meetings, Dictionary, Your K, profile menu) and finishes on Chat. Next / Back / Skip tour, with progress. It starts by itself once; **Help → Take the tour** starts it again.
- **Pick K's colour during the tour:** the "Make me yours" stop has the colour swatches in the card. The orb and the app's accent change immediately.
- **Every screen size:** the card sits next to its target and never covers it. Phones open the sidebar drawer for the stops in it.
- **Accessible:** Enter / → next, ← back, Esc skips. Focus stays in the card, the app behind takes no clicks, and each step is announced with its number. Reduce motion turns the spotlight animation off.
- Code: `lib/tour/tour_steps.dart` (steps and `TourTarget`), `lib/tour/tour_overlay.dart` (`TourHost`), `AppState.tourStep / startTour / showTourStep / endTour` (saved as `da.tourSeen`). `KPaletteSwatch` (was private) is shared with Your K.
- Click dummy: the same tour, including the colours (remembered).
- Tests: `test/tour_test.dart` walks every stop on four screen sizes; skip, restart, keyboard, blocked background.
- Screenshots: new `26-tour-welcome.png`, `26b-tour-calendar.png`, `26c-tour-your-k.png`, `26d-tour-phone.png`; `06-help.png` retaken.

## 3.3 · 15 Dec 2026: Rose by default, K on the sign-in page
- **Amber and rose** is K's default colour pair, so the app accent is **rose** (#E11973; dark #F584B7). The amber is skipped for the accent, as it would read as a warning.
- **Sign in** gets K's orb: live, in the user's own look and colours, with a soft glow behind the page and "Hi, I'm K. I take notes in your meetings." It greets (Speaking), listens while you type, and thinks while you're signed in ("Signing in…").
- **Reference updated:** the click dummy and the component sheet use the rose accent (same values as the app). The component sheet's accent preview shows accents K's palettes produce (Rose, Violet, Indigo, Teal) and the neutral fallback. The click dummy's sign-in page has a CSS version of the orb that reacts the same way. All screenshots retaken.
- Tests: the sign-in orb's states.

## 3.2 · 15 Dec 2026: Dictionary, and a fuller profile menu
- **Acronyms is now Dictionary** (sidebar, page title; route `Destination.dictionary`, `#dictionary` in the click dummy; old `#acronyms` links still work). The entries are still acronyms.
- **The sidebar holds the everyday places** (Chat, Meetings, Dictionary, Data Insights, Your K). Occasional tools moved to the **profile menu**, in groups: **Search meetings** · **Transcript status** | Settings · **User management** | Golden meeting rules · Help · **Legal** | Appearance | Sign out.
- **Transcript status** (new page): counts per status, All / Needs attention, the last 7 days by day, **Open recap**, **Try again** for failed meetings.
- **User management** (new page): seats and admins, search, role per person (Admin / Member), **Invite people** (several emails at once, validated), resend or cancel invites, remove with confirmation. Your own row is fixed, so there's always an admin.
- **Legal** (new dialog): Imprint, Privacy, Terms, AI notice, with placeholder texts for the legal team, and the open-source licences.
- Search's page title is now "Search meetings", like its menu entry.
- Click dummy: the same changes, plus Dark by default and no System appearance (as in the app since 3.1).
- Code: `lib/screens/dictionary_screen.dart` (was `acronyms_screen.dart`), `transcripts_screen.dart`, `users_screen.dart`, `lib/data/company_users.dart`, `showLegalDialog` in `da_dialogs.dart`.
- Tests: menu order, Transcript status, User management, Legal; existing tests use the profile menu for Search.
- Screenshots: `19-acronyms.png` → `19-dictionary.png`; new `23-transcript-status.png`, `24-user-management.png`, `24b-invite-people.png`, `25-legal.png`.

## 3.1 · 15 Dec 2026: Mochi, the app takes K's colour, one Talk to K button, dark by default
- **Mochi** (the prototype's "Kurt Mochi") is the 5th style under **Explorations**: the Jelly drawing in Lime and teal, lively (energy 0.9), "Soft, friendly and bouncy." Picking it also sets its colours and motion (changeable afterwards). Free from the start.
- **The app takes K's colour.** The accent slot (primary buttons, switches, checkboxes, progress, selection, the selected sidebar item, "K joins", chart bars, focus ring) now follows the orb's look and palette, so picking K also picks the app's colour. Switch **Use K's colour in the app** (Appearance → Colours, on by default) to go back to black and white.
- Accessible by construction (`lib/theme/da_accent.dart`): the orb's hue is kept and the tone is adjusted per theme until the label on it is ≥ 4.5:1 and it is ≥ 3:1 against page, cards and sunken surfaces. Light mode uses a deeper shade with white labels, dark mode a lighter one with dark labels. Hues near error red or warning amber, and yellows that would turn olive, use the orb's second colour instead (Spectrum → rose, Mochi → teal). Only interactive things change; text, surfaces, the wordmark and status colours stay neutral.
- **One Talk to K button.** Removed the duplicates: the "Talk to K" button in the Chat header and in Your K → Appearance. Talk to K now opens from the composer, next to Send, with an audio-wave icon (a voice conversation, not dictation).
- **Dark by default.** The app starts in Dark mode. Settings → Appearance offers Light and Dark only (System removed, like the profile menu); a saved "System" becomes Dark.
- **Ice and indigo** is K's default colour pair (so the default accent is indigo blue).
- **No colour twice.** The swatches offer each colour pair once: "Original colours" only shows when the look's own colours aren't already a palette (Aurora = Violet and pink, Mochi = Lime and teal, Mercury = Ice and indigo …).
- `DaColors` has value equality, so the Forui theme is rebuilt only when the colours really change.
- Docs: look count corrected.
- Tests: accent contrast for all looks × 7 palettes × light/dark; status and yellow hues avoided; Mochi under Explorations and the accent switch; Talk to K only from the composer.
- Screenshots: retaken (the accent follows the default Aurora orb: violet).

## 3.0 · 14 Dec 2026: K gets an orb, a voice and orbs to unlock
- **K's orb.** K is shown as an animated orb in four states, the same in every look: **Idle** (slow breathing), **Listening** (motion flows inward), **Thinking** (faster, looping), **Speaking** (flows outward). 12 looks from the orb prototype (`reference/k-orb-prototype.html`): Aurora and Aurora Nebula; Liquid, Mercury, Twin and Jelly; Spectrum, Halo, Dots and Pills; Silk, Wave, Ripple and Gyro. The orb replaces the "K" avatar: live in the Chat header (thinking while K answers, then speaking), still in messages and the Ask K window.
- **Talk to K.** A full-screen voice conversation, opened from Chat ("Talk to K" in the header, mic in the composer) and from Your K. Tap the orb to talk, tap again to stop. What you say appears live, K's answer appears word by word and is read aloud. Stopping while K listens sends what it heard; stopping while it speaks keeps what was said. Suggestions and a text field work without a microphone. What was said is added to the chat. Esc or × closes it.
- Real speech on the device. Listening: `speech_to_text` (Chrome, Edge, Safari, macOS). Speaking, without a package: the browser's `speechSynthesis`, and `AVSpeechSynthesizer` on macOS through a small method channel, so the macOS build still needs no CocoaPods. Where speech input isn't available or the microphone is blocked, K says so and you can type. macOS: microphone and speech-recognition permissions added (`Info.plist`, entitlements).
- **Your K → Appearance:** live preview with the four states (Auto cycles through them) and Talk to K; style by family; 7 colour palettes; motion Calm / Balanced / Lively; Reduce motion (the device setting applies too). **Your K → Voice:** read replies aloud, speed, pitch, language (English UK/US, German), Play sample. All saved on the device.
- **Orbs to unlock (gamification).** Three looks start locked; the rest are free. **Nebula**: share an agenda in 10 meetings in a row. **Mercury**: have 3 meetings rated Good. **Gyro**: teach K 5 acronyms of your own. Locked styles show their goal and progress; a toast celebrates an unlock ("Use it"). Once unlocked, always unlocked.
- **Performance.** One ticker per animated orb; a frame repaints the orb only (no widget rebuilds), behind a RepaintBoundary. Frame rate capped (60 for the big orb, 30 for tiles and the header). Message avatars and locked previews are still images. Hidden screens and tabs stop their orbs. Measured in Chrome: steady 60 fps on Chat, Your K and Talk, no long tasks; drawing one frame takes 6–60 µs.
- Code: `lib/orb/` (looks and palettes, motion, painter, `KOrb` widget, challenges), `lib/voice/` (`KVoice` with `DeviceVoice`, `KTalkController`, speech output for web and macOS), `lib/widgets/k_talk_view.dart`, `lib/screens/your_k_tabs.dart`. `DaConversation` gets `talk` and `kMode`; `DaKAvatar` is the orb. `kChatReply` / `kChatSuggestions` (was `_scriptedReply`) are shared by Chat and Talk to K.
- Screenshots: all retaken (the K avatar is now the orb); new `21-your-k-styles.png`, `22-talk-to-k.png`.
- `reference/k-orb-prototype.html`: the orb and voice prototype, kept as the HTML reference.
- Tests: 15 new (`test/orb_test.dart`): every look draws every state and palette at every size, motion per state, locked looks and progress, unlocking Gyro with a toast, Appearance and Voice settings saved, the talk flow (listen, stop, errors, no microphone, read aloud off), Talk to K from Chat on desktop and phone. Tests use still orbs and a fake voice (`test/fake_voice.dart`).
- Not in the HTML click dummy: the orb prototype is the HTML reference for this part.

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
