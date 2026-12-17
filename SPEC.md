# Screen and interaction spec

Screens in the order users meet them. Each section lists purpose, layout, states and behaviour. The screenshots are in `reference/screenshots/` (taken from the Flutter app). The live version is `reference/digital-assistant-clickdummy.html`, where each screen has its own URL hash (for example `#meetings`). It includes K's orb (the same 15 looks, drawn by the prototype's code), Your K and Talk to K; only listening is simulated there. `reference/digital-assistant-components.html` shows every component with its states. `reference/k-orb-prototype.html` is the original orb and voice prototype.

---

## 0. App shell

**Sidebar** (`DaShell`)
- **Top:** the wordmark "Digital Assistant" (clicking it goes to Chat, also in the phone top bar) with a collapse button to its right (tooltip "Collapse sidebar" / "Expand sidebar").
- **Capture meeting** directly below the wordmark, on every screen, so a meeting can always be captured. It's an action, not a destination: a neutral secondary (outlined) button, full width, with a divider between it and the destinations. Collapsed: icon only, with the tooltip "Capture meeting". In the phone drawer, the drawer closes and the dialog opens.
- **Destinations:** Chat · Meetings (count badge) · Dictionary · Data Insights · Your K (always last). The sidebar holds the everyday places; occasional tools (Search meetings, Transcript status, Settings, User management) are in the profile menu. The selected item has a sunken background and 600 weight.
- **Collapsed (72 px):**
  - Icons only, each with a tooltip.
  - The count badge becomes a dot.
  - The profile button becomes just the avatar.
  - The state is **remembered** across sessions.
- **Bottom:** the profile button opens the **profile menu**:
  - Name and email
  - **Search meetings** (page) · **Transcript status** (page)
  - Settings (page) · **User management** (page)
  - Golden meeting rules (dialog) · Help (dialog) · **Legal** (dialog)
  - Groups are separated by dividers.
  - **Appearance:** Light / Dark (Dark is the default). The choice is remembered.
  - Sign out (goes to Sign in)

**Right panel** (Chat: calendar · Meetings: past meetings)
- **≥ 1180 px:** docked, 340 px.
- **760–1179 px:** hidden. A "Calendar" / "Past meetings" button in the page header opens it as a drawer from the right.
- **< 760 px:**
  - The top bar has a menu button (left), the wordmark (centre) and a calendar icon (right).
  - The sidebar becomes a drawer from the left and the panel a drawer from the right.
  - Content is one column.

**Feedback:** every action shows a toast (bottom centre, 4 s, optional Undo / Dismiss) or an inline change.

**Orb unlocked:** when a challenge is completed (see 5. Your K), any screen shows the toast "New orb unlocked: Gyro" with **Use it** (selects the look and opens Your K).

---

## 0a. K's orb

K is shown as an animated orb: a dark sphere with a coloured look inside and a soft glow around it. It replaces the "K" avatar everywhere.

- **Four states, one meaning in every look:**
  - **Idle:** low energy, slow breathing. Present, but quiet.
  - **Listening:** motion flows inward while the user speaks.
  - **Thinking:** faster, looping motion; no reaction to voice.
  - **Speaking:** motion flows outward and follows K's voice.
  States blend over about half a second, never jump. The state is never shown by the orb alone: there's always a status text, also announced to screen readers.
- **15 looks** in 4 families: **Aurora** (Aurora, Nebula), **Liquid** (Liquid, Mercury, Twin, Jelly), **Spectrum** (Spectrum, Halo, Dots, Pills), **Explorations** (Silk, Wave, Ripple, Gyro, Mochi). Default: Aurora.
- **Mochi** (the prototype's "Kurt Mochi"): the Jelly drawing in Lime and teal, lively (energy 0.9). "Soft, friendly and bouncy." Picking it also sets those colours and that motion; both can be changed afterwards. Its tile always shows its own colours.
- **Colours:** one of 6 palettes (Cyan and violet, Violet and pink, Mint and sky, **Amber and rose** (default: the app accent comes out rose), Ice and indigo, Lime and teal) or the look's own colours. Every colour pair is offered once: "Original colours" only appears when the look's colours aren't already one of the palettes (e.g. Aurora's own colours are Violet and pink, so there is no separate Original swatch).
- **Motion:** Calm / Balanced / Lively. **Reduce motion** (Your K, or the device setting) slows everything down; the state stays visible.
- **Fixed footprint:** the orb never changes size, so nothing around it shifts.
- **Where:**
  - Chat header: live (thinking while K answers, then speaking for a moment).
  - K's messages and the Ask K window: still.
  - Your K: live preview and style tiles.
  - Talk to K: large and live.

---

## 1. Sign in · `#login` · `01-sign-in.png`
- No sidebar. On top, centred: **K's orb** (live, 176 px; 132 px on phones) in the user's own look and colours (first start: Aurora in Amber and rose), the wordmark, and "Hi, I'm K. I take notes in your meetings." A soft glow in the orb's colours sits behind the page.
- The orb reacts: **Speaking** for a moment when the page opens (a greeting), **Listening** while the email or password field has focus, **Thinking** after Sign in (0.9 s, buttons disabled, "Signing in…"), then Chat. Reduce motion slows it down.
- Fields: work email and password. Buttons: **Sign in** (primary) and **Sign in with SSO** (secondary).
- After sign-in the user lands on **Chat**. The first time, the tour starts there.

## 1a. Tour · after the first sign-in, and Help → Take the tour · `26-tour-welcome.png` … `26d-tour-phone.png`
K introduces itself and points at the real app; nothing is a mock-up. The page is dimmed, the target stays clear with an accent ring, and K's card sits next to it.

| Step | Points at | Page behind |
|---|---|---|
| Hi Mara, I'm K (centred, big orb): **Show me around** / **Not now** | – | Chat |
| 1 Your day | calendar panel (tablet and phone: the calendar button) | Chat |
| 2 Ask me about your meetings | composer | Chat |
| 3 Capture a meeting right now | Capture meeting | Chat |
| 4 Find every meeting | Meetings | Meetings |
| 5 Teach me your acronyms | Dictionary | Dictionary |
| 6 Make me yours, with K's colour swatches | Your K | Your K |
| 7 Everything else | profile button | Chat |
| You're all set (centred, big orb): **Start** | – | Chat |

- **Card:** K's orb, title, one or two sentences in K's voice, progress bar, **Skip tour** / **Back** / **Next**. It's placed right, left, above or below the target, wherever it fits, and never covers it.
- **Colours:** picking one changes the orb and the app's accent immediately and is kept.
- **Phones:** the sidebar drawer opens for steps 3–7 and the page behind stays on Chat.
- **Keys:** Enter or → next, ← back, Esc skips. Focus stays in the card; the app behind takes no clicks.
- **Finish or skip:** back to Chat, and it doesn't start by itself again (saved on the device). Closing the app midway starts it again at the next sign-in.

## 2. Chat · `#chat` · `02-chat-with-k.png` (start screen)
**Header:** K's orb (live), "Chat", "Knows your meetings and action items". Actions: Calendar (tablet only). Capture meeting is in the sidebar and Talk to K in the composer, not repeated here.

**Chat**
- K's first message is a short status ("You have 3 meetings left today…").
- Four suggestion chips sit under the first message. They disappear after the first question.
- User messages appear right, K left. While K is answering, a typing indicator shows.
- **Every action K performs is confirmed** with an action line, for example "✓ K will join Q1 planning".
- **Composer:** Enter sends and Shift+Enter adds a new line. A **Talk to K** button (audio-wave icon, the only entry to Talk to K) sits next to Send. The disclaimer under it reads: "K only uses your meetings and action items. Answers can be wrong, so check important details."

**Calendar panel**
- Large clock (HH:MM, updates live) and the full date at the top.
- If a capture is running: a **Now · Recording** tile (`27c-live-calendar.png`) with the last words said and **Stop capturing**. Tapping it opens the live transcript. After stopping, the same tile shows Processing, a progress bar and the current step; when the recap is ready, the meeting moves into Today.
- **Today:**
  - All meetings in time order.
  - A **now line** sits between the last started meeting and the next one.
  - Meetings that have ended are greyed and open their recap in Meetings.
- **Tomorrow:** listed below Today.
- **Per meeting:** time, title, place / people, and either a status chip or a **Send K** button.

**Capture meeting dialog** (`03-capture-dialog.png`)
- **Type** (segmented), with a one-line description below:
  - **Google Meet:** "A Google Meet video call." Title + meeting link.
  - **General:** "Any other video meeting, e.g. Teams or Zoom." Title + meeting link.
  - **Secret:** "A meeting that needs a password to join." Title + meeting link + password (hidden, with a show/hide button).
- All fields are required. Primary button: **Start capturing**.
- **Validation** (on submit, then live while typing):
  - Empty title: "Give the meeting a title."
  - Empty link: "Paste the meeting link to continue." Not a link: "This doesn't look like a link. Check it and try again."
  - Google Meet with another host: "Google Meet links start with meet.google.com."
  - Secret without password: "Enter the meeting password."
- **On start:** the dialog closes, the **live transcript** opens on Meetings (from any screen, see 3.1), a toast says "K is joining the meeting", and the Now tile appears in the calendar.
- **One meeting at a time:** while K is in a meeting, Capture meeting shows the toast "K is still in “Client call”. Stop that capture first." with **Open**, instead of the dialog.
- **Opened from:** the sidebar only (every screen), so there is exactly one Capture meeting button on any screen.
- In-person recording and uploading a recording were removed in 2.2.

## 2a. Talk to K · `22-talk-to-k.png`
Full-screen voice conversation. Opened from Chat (the composer's Talk to K button, next to Send).

- **Top bar:** "Talk to K"; a speaker button (read replies aloud on/off, same setting as Your K → Voice); × Close.
- **Orb** (large, centred, a button): tap to talk. Tap again while K listens, thinks or speaks to stop.
- **Status** under the orb: "Tap the orb to talk" · "Listening… tap to stop" · "Thinking…" · "K is speaking · tap to stop". Without speech input: "Type to talk to K".
- **Conversation:** "You · …" (muted; while listening, the words so far) and K's answer (large), which appears word by word while K speaks. An action K took shows as an action line once K finished.
- **Stopping:** while listening, K answers what it heard so far; while speaking, the words shown so far stay, followed by "…".
- **Read aloud:** on by default. K uses the voice settings from Your K → Voice.
- **Problems** (shown as an error notice, the orb goes back to idle):
  - No speech recognition here (e.g. Firefox): "Voice input isn't available here. Type your question instead, K still answers out loud."
  - Microphone blocked: "K can't use the microphone. Allow microphone access, or type your question."
  - Nothing heard: "I didn't catch that. Tap the orb and try again."
- **Bottom:** the Chat suggestions (when idle), a text field "Or type to K…" with Send, and a mic / stop button. Disclaimer: "K is an AI assistant. Answers can be wrong, so check important details."
- **Close** (×, Esc or back): everything asked and answered is added to the Chat thread.
- Screen readers hear each state and then K's whole answer, not word by word.

## 3. Meetings · `#meetings` · `07-meetings.png`, `08-meetings-failed.png`
**Header:** "Meetings", "Live transcripts, recaps and past meetings". Action: Past meetings (tablet only). Capture meeting is in the sidebar, not repeated here.
- **Ask K** (primary button with chat icon, floating in the **bottom-right corner** of the meeting details; 24 px from the edges, 16 px on phones): opens a **small chat window** above it, about this meeting only. You stay on Meetings. Shown only for meetings with a transcript (Transcribed); processing, failed and not-recorded meetings have nothing to ask about yet.
  - Window: 380 × 520 px max (phones: full width minus 16 px margins), radius 16, float shadow, opens with a short fade + scale from the corner. Header: K avatar, "Ask K", "About Weekly sync · Today, 09:30–10:15", × ("Close chat").
  - K's greeting: "Ask me anything about Weekly sync. I answer only from its recap and transcript."
  - Suggestions: Summarise this meeting · What was decided? · What are the action items? · Any open questions?
  - Composer: "Ask about this meeting…", Enter sends. The field is focused when the window opens.
  - Answers come only from that meeting: summary, decisions, open action items, open questions, or quoted transcript lines with time and speaker. Otherwise: "I couldn't find that in Weekly sync. Try asking about the summary, decisions, action items or open questions."
  - While open, the floating button reads **Close**. ×, Close or Esc closes the window and returns focus to the button. Closing and reopening keeps the conversation; selecting another meeting starts a new one.

**Meeting details** (every status, under the date line):
- **Type badge** next to the status chip: **Secret** = red tint + lock; **Google Meet** (video icon) and **General** (link icon) = amber tint. Same badge in the calendar and the past-meetings list. The word always names the type.
- **Participants (n)**: one pill per person: initials, name, role, "External" chip. Declined (struck through), Didn't join and Invited are muted and say so.
- **Tags**: grey pills with a tag icon and × ("Remove tag Pricing"; toast with **Undo**). **Add tag** turns into a small field: Enter adds (stays open for the next one), Esc or leaving it empty closes it. "Used before:" suggests tags from other meetings that match. Adding a tag the meeting already has (any case) shows a toast instead. Tags are saved on the device.
- **Quality** (Transcribed only): chip "Good · 5/6" in the header and a **Quality** tab after Summary: rating, "5 of 6 criteria met", a progress bar, then one row per criterion with ✓/✗, reason and Yes/No (No in red): Agenda shared · Started on time · Ended on time (5 min allowed each) · Decisions made · Clear next steps (every action item has an owner and due date) · Everyone took part (all attendees spoke). Good 5–6, Fair 3–4, Needs work 0–2.

**Past meetings panel**
- Filter: **All** / **Needs attention** (Failed and Processing).
- The list is grouped by day. Each item shows time, title, status chip and type badge.
- The selected item has a sunken background, and clicking an item opens its recap.
- "Show older meetings" at the bottom (paging).

**Recap by status**

| Status | Main area |
|---|---|
| Transcribed | Title + status, type and quality chips, date/time/place/people, participants, tags, "…" menu (Copy recap link · Export transcript · Delete recording). Tabs: **Summary** (text, numbered decisions, open questions), **Quality**, **Action items** (checkbox rows; checking one shows a toast), **Transcript** (search plus timestamp · speaker · text) |
| Recording | **Live transcript**, see 3.1 |
| Processing | Progress of the recap, see 3.1 |
| Failed | Error notice with the reason, and **Upload a recording** + "What can I do?" (opens Help) |
| Not recorded | Empty state: "K wasn't in this meeting" |

**Delete recording** always opens a confirm dialog that says what's lost and that it can't be undone. Action items stay.

## 3.1 Live meeting · `27-live-transcript.png`, `27b-preparing-recap.png`, `27d-live-phone.png`
A captured meeting on the Meetings page, from the first word to the recap. In the list it's on top, under **Now**.

**While K is in the meeting (Recording)**
- Title, Recording chip, type badge; "Today, 14:02 · 03:15 · Video call · 4 people" (start, running time). **Stop capturing** is the primary button: top right, full width on phones.
- **Live transcript:** time, speaker and text. The words appear while they're being said, and that row is highlighted. Below the list: K's orb (listening) with "Priya Nair is speaking" or "K is listening". Before the first word: "What people say appears here."
- The list **follows** the conversation. Scrolling up pauses that and shows **Jump to latest**; that button, or scrolling back down, follows again.
- Participants and tags come after the transcript. No Ask K yet.
- You can leave the page: the capture goes on, and the Now tile in the calendar leads back.
- Screen readers hear each finished line, not every word.

**After Stop capturing (Processing)**
- Nothing more is written down. A sentence cut off by stopping ends with "…".
- Toast "Stopped. K is preparing the recap" with **Resume**, which continues the same transcript (for a tap by mistake).
- "K is preparing the meeting information" with K's orb (thinking), percent, a **progress bar** and four steps: Finishing the transcript · Writing the summary · Finding decisions and action items · Checking the meeting quality.
- Notice: "You can leave this page. You'll get a message when the recap is ready, usually within 5 minutes after the meeting ends."
- "Transcript so far" stays readable.

**When it's ready (Transcribed)**
- On the page, the recap replaces the progress. Anywhere else: toast "The recap of “Client call” is ready" with **Open recap**.
- Summary, decisions, open questions and action items hold only what was said until stopping. Stopped too early for a summary: the recap says so and there is no quality rating.
- Signing out ends a running capture.

**Prototype:** a sample conversation with four speakers (about a minute and a half) and 12 seconds of preparing. K doesn't join a real meeting or use the microphone here.

Flutter: `LiveMeeting` (`lib/data/live_meeting.dart`), `DaLiveTranscript`, `DaPreparing` (`lib/widgets/da_live_meeting.dart`), `DaLiveCaptureTile`.

## 3a. Search meetings · `#search` (profile menu) · `18-search.png`
**Header:** "Search meetings", "Find past meetings by what was said, who was there, tags, type, status and quality". Advanced search over past meetings.
- **Search field** (focused on open, clearable): "Search meetings, e.g. pricing or Priya". Hint: "Looks in titles, recaps, decisions, transcripts, people and tags. Every word has to match." Case is ignored; results update as you type.
- **Filters** (3 columns; 2 on phones), each "Any …" by default: **When** (Any time · Today · Last 7 days · Last 30 days) · **Type** (Google Meet · General · Secret) · **Status** (Transcribed · Processing · Failed · Not recorded) · **Participant** (everyone invited to a past meeting) · **Tag** (tags in use, incl. the user's own) · **Quality** (Good · Fair · Needs work). "Clear search and filters" appears once anything is set.
- **Count** above the results: "All past meetings · 7 meetings" with nothing set, else "3 meetings" (announced to screen readers).
- **Results** (newest first), one card with rows: title, date/time/place/people, status chip, type badge, quality chip, tags. With search words: where it matched ("Summary", "Decision", "Open question", "Transcript · Sofia Berg, 02:30", "Tag", "Participant") and a snippet around the match, matching words in semibold on a grey background. When several fields match, what was said wins over tags and people. Chevron on the right; the whole row is a button ("Open Client kickoff: Lindqvist, Thu 3 Dec 14:00").
- **Click a result** → Meetings with that meeting selected (it stays selected when you come back to Meetings).
- **No results:** empty state "No meetings found", "Try other words or fewer filters." + "Clear search and filters".
- Flutter: `SearchScreen` / `MeetingSearch` (`lib/screens/search_screen.dart`); the search itself is `searchMeetings` in `lib/data/meeting_search.dart` (pure Dart, replace with a server search with the same inputs).

## 4. Dictionary · `#dictionary` (sidebar; was "Acronyms", old `#acronyms` links still work) · `19-dictionary.png`
**Header:** "Dictionary", "Teach K what your acronyms mean, so transcripts and recaps get them right". The user's own acronyms, so K understands them in transcripts.
- Each entry: acronym, meaning (optional), language (English, German, French, Spanish, Italian, Other), context (required), date added. One acronym can have many entries.
- **Add acronyms** dialog (wide): one text field for many at once, **one entry per line: `Acronym / Meaning / Language / Context`**. Fields are separated by " / " (with spaces, so `P/L` stays one acronym), "|" or a tab (paste from a spreadsheet). Only the acronym is needed. Language accepts the name, the code or the native name (`German`, `de`, `Deutsch`); an unknown one is an error ("Unknown language “Klingon”…") and its chip is red. The **Language** and **Context** fields below are the defaults for lines that leave them out ("For lines without a language / context"); the context is only required if a line has none. The short form still works on lines without separators: commas/semicolons between acronyms, meaning after "=" or ":" (`KW = Kalenderwoche, GTM`). Preview: one row per entry with acronym, meaning (or "No meaning given"), context and language chip; ones already saved (same acronym, meaning and language) say "Already saved" and are skipped. Toast: "3 acronyms added · 1 already existed".
- Browse: search (acronym, meaning, context), language filter (languages in use), and **Grouped** / **Table** view. Grouped = one group per acronym (case, spaces and dots ignored), with a count and "Add another meaning". This grouping is the cluster key for later server-side clustering.
- Per entry: Edit (dialog for one entry) and Delete (immediate, toast with **Undo**).
- 12 example entries on first visit; "Load examples" adds them back. Empty state when the list is empty.

## 5. Your K · `#customization` (customization) · `09-customization.png`, `21-your-k-styles.png`
Tabs (no swipe):
- **Appearance:**
  - **Preview:** K's orb (live) with the look's name, description and palette. "Preview a state": Auto (cycles every 3 s) / Idle / Listening / Thinking / Speaking, with a line explaining the state.
  - **Style:** family (segmented: Aurora / Liquid / Spectrum / Explorations), then a tile per look (live orb, name, description; the selected one has a 2 px border and a check).
  - **Colours:** round swatches, one per colour pair (6 palettes, plus Original when it differs), with tooltips. Default: Amber and rose. **Motion:** Calm / Balanced / Lively. **Use K's colour in the app** (switch, on): the app accent follows the orb (see App colour). **Reduce motion** (switch).
  - **Orbs to unlock:** the three challenges with orb, title, goal, progress bar and "1 of 10 meetings in a row with an agenda"; "Locked" / "Unlocked" chip; **Use it** once unlocked.
    - **Agenda streak → Nebula:** share an agenda in 10 meetings in a row (newest first, counting until the first meeting without one).
    - **Good meetings → Mercury:** have 3 meetings rated Good (see Meeting quality).
    - **Word collector → Gyro:** teach K 5 acronyms of your own (the examples don't count).
  - Locked looks show a still, grey orb with a lock badge, the goal and progress. Tapping one explains how to unlock it (toast). Once unlocked, a look stays unlocked.
  - Changes apply immediately (no Save) and are remembered.
  - **App colour:** with "Use K's colour in the app" on, the accent (primary buttons, switches, checkboxes, radio, progress, selected sidebar item and segments, "K joins" chip, chart bars, focus ring) takes the orb's colour, so the app feels like the user's own. Rules: the hue comes from the orb's first colour, or the second if the first is close to red/amber (error, warning) or a yellow that would turn olive; the tone is adjusted per theme so the label on it is ≥ 4.5:1 and it is ≥ 3:1 against page, cards and sunken surfaces. Light mode: white label, darker shade. Dark mode: dark label, lighter shade. Text, surfaces, the wordmark and status colours never change. Off: black and white, as before.
- **Voice:**
  - **Hear K:** orb + **Play sample** / Stop (says "Hi, I'm K. This is how I sound…").
  - **Read replies aloud** (switch, on): K says its answers in Talk to K.
  - **Speed:** Slower / Normal / Faster. **Pitch:** Lower / Natural / Higher.
  - **Language:** English (UK) / English (US) / German. K listens and speaks in it.
  - Note: K uses the device's voices; talking needs microphone access; in browsers Chrome, Edge and Safari.
  - Changes apply immediately and are remembered.
- **Assistant:**
  - Tone: Formal / Neutral / Friendly.
  - Summary length: Short / Detailed.
  - Meeting language: Detect automatically / English / German.
  - **Join my meetings automatically** (switch).
  - **Announce recording in the meeting chat** (switch, **locked on**, disabled, with the reason shown).
- **Recaps:**
  - Sections as checkboxes: Summary, Decisions, Action items, Open questions, Full transcript.
  - Send the recap to: All attendees / Only me (radio).
  - **Save** button. These settings use checkboxes, not switches, because they're saved with a button.
- **Vocabulary:**
  - Search, plus "Suggest a term".
  - Each entry shows term, meaning + context, language chip (EN/DE) and status (Approved / Waiting for review).

## 6. Data Insights · `#insights` · `10-data-insights.png`
- Range: Month / Quarter / Year. Export button.
- Four stat cards: Meetings captured, Hours transcribed, Action items done, Time to recap.
- Bar chart: meetings captured per week (accent colour, each bar labelled).
- Two cards with horizontal bars: action items by status, and transcription status.

## 7. Settings · `#preferences` (from the profile menu) · `11-settings.png`
Tabs:
- **Profile:** avatar, display name, role, team, app language, "What you're working on" (helper: only K uses it). Save / Cancel.
- **Notifications:** Recap ready, Action item reminders, Email digest. These are switches and apply immediately.
- **Appearance:** Light / Dark, same as the profile menu. Dark is the default. No System option.

Acronyms used to be a tab here; since 2.3 they have their own page, the Dictionary (section 4).

## 8. Dialogs from the profile menu
- **Golden meeting rules** (`05-golden-rules.png`), five numbered rules:
  1. Come prepared
  2. Start and end on time
  3. One voice at a time
  4. Say decisions out loud
  5. Every task gets an owner and a date

  Button: **Got it**.
- **Help** (`06-help.png`), with four tabs:
  - **How transcription works:** five steps.
  - **Status:** every meeting status chip and its meaning.
  - **Buttons:** what Capture meeting, Send K, Stop capturing, the checkbox, sidebar collapse and "…" do.
  - **Privacy:** anyone can remove K, who can see recordings, and how to delete one.

  Buttons: **Take the tour** (closes Help and starts the tour), Contact support and Close.
- **Legal** (`25-legal.png`), with four tabs: **Imprint**, **Privacy** (what K processes, who can see it, how long it's kept, your rights), **Terms**, **AI notice**. Subtitle: "Placeholder texts: to be replaced with the approved versions." All texts in square brackets are placeholders for the legal team. Buttons: **Open-source licences** (Flutter's licence page, generated from the packages) and Close.

## 9. Transcript status · `#transcripts` (profile menu) · `23-transcript-status.png`
**Header:** "Transcript status", "Every meeting of the last 7 days and where K is with it". Filter (segmented): **All** / **Needs attention** (processing and failed).
- **Counts:** Transcribed ("Transcript and recap ready") · Processing ("Recap in about 5 minutes") · Failed ("Can be tried again") · Not recorded ("K wasn't in the meeting").
- **List** in one card, grouped by day (newest first). Row: time range, title, status chip, a line underneath, and the next step:
  - Transcribed: "Video call · 5 people", **Open recap** (opens the meeting on Meetings).
  - Recording: "K is in this meeting now.", **Read along** (opens the live transcript).
  - Processing: "K is writing the transcript and recap. Ready in about 5 minutes."
  - Failed: the reason in red, **Try again** → the row becomes Processing, toast "K is trying “Hiring sync” again. The recap follows in about 5 minutes."
  - Not recorded: "K wasn't in this meeting."
- Needs attention with nothing to show: empty state "Nothing needs attention".
- Flutter: `TranscriptsScreen` (`lib/screens/transcripts_screen.dart`).

## 10. User management · `#users` (profile menu) · `24-user-management.png`, `24b-invite-people.png`
**Header:** "User management", "Who in your company can use Digital Assistant". Action: **Invite people** (primary).
- **People** card: "6 of 10 seats used · 2 admins", a search field (name or email), one row per person: initials, name (or email for invites), "You" / "Invited" chip, email and "active today" / "hasn't signed in yet", **role** (select: Admin / Member), "…" menu (**Resend invite** for invites, **Remove from company** / **Cancel invite**). Under the list: what Admin and Member may do.
- **Your own row** has no select and no menu: your role is shown as a chip ("You can't change your own role"), so there's always an admin.
- **Changing a role** applies right away; toast "Tom Berger is now an admin".
- **Remove** asks first: "Remove Tom Berger?" / "They lose access to Digital Assistant right away. Meetings they attended keep their transcripts and recaps." Toast "Tom Berger removed".
- **Invite people** dialog: Email addresses (several at once, commas or new lines), Role (Member / Admin, with what it means), **Send invite** / **Send 2 invites**. Errors: "Enter at least one email address.", "“x” isn't an email address.", "x already has access or an invite.", "Only 4 seats left in your plan." Toast "2 invites sent"; invites appear in the list.
- Flutter: `UsersScreen` (`lib/screens/users_screen.dart`), data in `lib/data/company_users.dart`.

---

## Meeting status (one set, everywhere)

| Status | Chip | Meaning |
|---|---|---|
| K joins | accent fill | K is scheduled to join |
| Recording | outline + pulsing red dot | K is in the meeting now; open it to read along |
| Processing | sunken fill + clock icon | Ended; transcript and recap in progress |
| Transcribed | muted outline + check | Recap ready |
| Failed | red outline + alert icon | Something went wrong; open it to see why |
| Not recorded | dashed outline | K wasn't there |

## Copy rules
- Sentence case everywhere, except small uppercase labels.
- Buttons are verbs: "Capture meeting", "Send K", "Stop capturing", "Save changes".
- Errors say what to do: "Paste a meeting link to continue."
- Destructive dialogs name what is lost and say "This can't be undone."
