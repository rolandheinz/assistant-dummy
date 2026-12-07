# Screen and interaction spec

Screens in the order users meet them. Each section lists purpose, layout, states and behaviour. The screenshots are in `reference/screenshots/`. The live version is `reference/digital-assistant-clickdummy.html`, where each screen has its own URL hash (for example `#meetings`).

---

## 0. App shell

**Sidebar** (`DaShell`)
- **Top:** the wordmark "Digital Assistant" with a collapse button to its right (tooltip "Collapse sidebar" / "Expand sidebar").
- **Destinations:** Chat with K · Meetings (count badge) · Customization · Data Insights. The selected item has a sunken background and 600 weight.
- **Collapsed (72 px):**
  - Icons only, each with a tooltip.
  - The count badge becomes a dot.
  - The profile button becomes just the avatar.
  - The state is **remembered** across sessions.
- **Bottom:** the profile button opens the **profile menu**:
  - Name and email
  - Settings (opens the Settings screen)
  - Golden meeting rules (dialog)
  - Help (dialog)
  - **Appearance:** System / Light / Dark. System is the default and follows the OS. The choice is remembered.
  - Sign out (goes to Sign in)

**Right panel** (Chat with K: calendar · Meetings: past meetings)
- **≥ 1180 px:** docked, 340 px.
- **760–1179 px:** hidden. A "Calendar" / "Past meetings" button in the page header opens it as a drawer from the right.
- **< 760 px:**
  - The top bar has a menu button (left), the wordmark (centre) and a calendar icon (right).
  - The sidebar becomes a drawer from the left and the panel a drawer from the right.
  - Content is one column.

**Feedback:** every action shows a toast (bottom centre, 4 s, optional Undo / Dismiss) or an inline change.

---

## 1. Sign in · `#login` · `01-sign-in.png`
- No sidebar. The wordmark sits above the card.
- Fields: work email and password. Buttons: **Sign in** (primary) and **Sign in with SSO** (secondary).
- After sign-in the user lands on **Chat with K**.

## 2. Chat with K · `#chat` · `02-chat-with-k.png` (start screen)
**Header:** K avatar, "Chat with K", "Knows your meetings and action items". Actions: (Calendar on tablet) and **Capture meeting** (primary).

**Chat**
- K's first message is a short status ("You have 3 meetings left today…").
- Four suggestion chips sit under the first message. They disappear after the first question.
- User messages appear right, K left. While K is answering, a typing indicator shows.
- **Every action K performs is confirmed** with an action line, for example "✓ K will join Q1 planning".
- **Composer:** Enter sends and Shift+Enter adds a new line. The disclaimer under it reads: "K only uses your meetings and action items. Answers can be wrong, so check important details."

**Calendar panel**
- Large clock (HH:MM, updates live) and the full date at the top.
- If a capture is running: a **Now · Recording** tile with **Stop capturing**.
- **Today:**
  - All meetings in time order.
  - A **now line** sits between the last started meeting and the next one.
  - Meetings that have ended are greyed and open their recap in Meetings.
- **Tomorrow:** listed below Today.
- **Per meeting:** time, title, place / people, and either a status chip or a **Send K** button.

**Capture meeting dialog** (`03-capture-dialog.png`)
- **Type** (segmented): Online · In person · Upload.
  - **Online:** Meeting link (required) and Passcode (optional).
  - **In person:** a notice to tell everyone in the room before starting.
  - **Upload:** drop zone plus "Choose file" (MP3, M4A, MP4, up to 2 h).
- Title (optional).
- Primary button: **Start capturing**.
- **Validation:** an empty link shows "Paste a meeting link to continue." under the field, on submit.
- **On start:**
  - The dialog closes and a toast says "K is joining the meeting" (Online) or "Recording started" (In person).
  - The Now tile appears in the calendar.
  - Upload shows "Uploading… the recap will be ready in a few minutes".

## 3. Meetings · `#meetings` · `07-meetings.png`, `08-meetings-failed.png`
**Header:** "Meetings", "Recaps and transcripts of your past meetings". Actions: (Past meetings on tablet) and Capture meeting (secondary here).

**Past meetings panel**
- Filter: **All** / **Needs attention** (Failed and Processing).
- The list is grouped by day. Each item shows time, title and status chip.
- The selected item has a sunken background, and clicking an item opens its recap.
- "Show older meetings" at the bottom (paging).

**Recap by status**

| Status | Main area |
|---|---|
| Transcribed | Title + chip, date/time/place/people, avatars, "…" menu (Copy recap link · Export transcript · Delete recording). Tabs: **Summary** (text, numbered decisions, open questions), **Action items** (checkbox rows; checking one shows a toast), **Transcript** (search plus timestamp · speaker · text) |
| Processing | Progress bar with time left, and a notice "You'll get a message when the recap is ready" |
| Failed | Error notice with the reason, and **Upload a recording** + "What can I do?" (opens Help) |
| Not recorded | Empty state: "K wasn't in this meeting" |

**Delete recording** always opens a confirm dialog that says what's lost and that it can't be undone. Action items stay.

## 4. Customization · `#customization` · `09-customization.png`
Tabs (no swipe):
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

## 5. Data Insights · `#insights` · `10-data-insights.png`
- Range: Month / Quarter / Year. Export button.
- Four stat cards: Meetings captured, Hours transcribed, Action items done, Time to recap.
- Bar chart: meetings captured per week (accent colour, each bar labelled).
- Two cards with horizontal bars: action items by status, and transcription status.

## 6. Settings · `#preferences` (from the profile menu) · `11-settings.png`
Tabs:
- **Profile:** avatar, display name, role, team, app language, "What you're working on" (helper: only K uses it). Save / Cancel.
- **Notifications:** Recap ready, Action item reminders, Email digest. These are switches and apply immediately.
- **Appearance:** the System / Light / Dark picker, the same as in the profile menu.

## 7. Dialogs from the profile menu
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

  Buttons: Contact support and Close.

---

## Meeting status (one set, everywhere)

| Status | Chip | Meaning |
|---|---|---|
| K joins | accent fill | K is scheduled to join |
| Recording | outline + pulsing red dot | K is in the meeting now |
| Processing | sunken fill + clock icon | Ended; transcript and recap in progress |
| Transcribed | muted outline + check | Recap ready |
| Failed | red outline + alert icon | Something went wrong; open it to see why |
| Not recorded | dashed outline | K wasn't there |

## Copy rules
- Sentence case everywhere, except small uppercase labels.
- Buttons are verbs: "Capture meeting", "Send K", "Stop capturing", "Save changes".
- Errors say what to do: "Paste a meeting link to continue."
- Destructive dialogs name what is lost and say "This can't be undone."
