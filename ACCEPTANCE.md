# Acceptance checklist

A screen is done when every box is ticked, in **light and dark**, at **1440, 1024 and 390 px** width.

## Every screen (UX rules)
- [ ] Looks like the screenshot and the click dummy (spacing, type, colours from tokens only).
- [ ] No hex colours or ad-hoc sizes in widgets. Only `DaColors`, `DaSpace`, `DaRadius`, `DaType`, `DaLayout`.
- [ ] At most **one primary (filled) button** visible per view.
- [ ] Status is shown with a **word** (plus an icon for done and error), never colour alone.
- [ ] Every action gives feedback: a toast, an inline confirmation, or a visible state change.
- [ ] Anything that can't be undone asks for confirmation and names what is lost.
- [ ] Keyboard: everything can be reached with Tab and has a **visible 2 px focus ring**. Escape closes menus, drawers and dialogs.
- [ ] Screen readers: icon-only buttons have a label or tooltip, the switch label describes the "on" state, and statuses are read as text.
- [ ] Dark mode uses the token surfaces (no #000 or near-black, no pure white text). Cards and panels are visibly lighter than the page.
- [ ] Contrast: text ≥ 4.5:1, control outlines ≥ 3:1 (already true for the tokens, so keep it when the accent changes).
- [ ] Touch: controls are 44 px on phones and tablets (40 px for small ones).
- [ ] Reduced motion: the recording dot, typing dots and sidebar animation stop.
- [ ] No horizontal scrolling at 390 px except inside tables.

## Sign in
- [ ] K's orb sits above the wordmark in the user's look and colours; it greets (Speaking), listens while a field has focus and thinks while signing in ("Signing in…", buttons disabled), then Chat opens.

## Tour
- [ ] Starts on Chat after the first sign-in only; finishing or skipping is remembered. Help → **Take the tour** starts it again.
- [ ] Every stop points at the right element at 1440, 820 and 390 px (phones: the drawer opens for sidebar stops and closes afterwards), and the card never covers it.
- [ ] Picking a colour on "Make me yours" changes the orb and the accent immediately and survives a reload.
- [ ] Enter, → and ← move, Esc skips, Tab stays in the card, and nothing behind the tour can be clicked.

## Shell
- [ ] Clicking the "Digital Assistant" wordmark (sidebar, phone top bar, drawer) goes to Chat.
- [ ] The sidebar collapses to 72 px with tooltips, and the state survives a reload.
- [ ] **Capture meeting** is in the sidebar on every screen (icon + tooltip when collapsed, also in the phone drawer); starting a capture from any screen opens its live transcript on Meetings. No screen shows a second Capture meeting button.
- [ ] The profile menu contains, in groups: Search meetings, Transcript status | Settings, User management | Golden meeting rules, Help, Legal | Appearance (Light / Dark only) | Sign out.
- [ ] The sidebar shows Chat, Meetings, Dictionary, Data Insights, Your K (no Search).
- [ ] Appearance defaults to **Dark** (whatever the OS setting); Settings and the profile menu offer only Light and Dark; the choice survives a reload.
- [ ] K's colours default to **Amber and rose**, so the app accent is rose; no colour pair appears twice in the swatches.
- [ ] 760–1179 px: the right panel opens as a drawer from a header button. Below 760 px: top bar with left and right drawers.
- [ ] Completing a challenge (e.g. the 5th own acronym) shows "New orb unlocked: …" with **Use it**, on any screen.

## K's orb
- [ ] K appears as its orb everywhere the K avatar was: live in the Chat header, still in messages and Ask K.
- [ ] The look, colours and motion picked in Your K show everywhere, immediately, and survive a reload.
- [ ] All 15 looks show the four states; the state is also given as text (never by the orb alone).
- [ ] The orb never changes size; nothing around it shifts while K answers.
- [ ] Reduce motion (device setting or Your K) visibly slows every orb.
- [ ] Performance: 60 fps on Chat, Your K and Talk to K (Chrome, mid-range laptop); orbs on hidden screens don't run; message avatars are still.

## Chat
- [ ] It's the start screen after sign-in.
- [ ] The clock updates and shows the full date. The now line sits in the right place. Meetings that have ended are greyed.
- [ ] Suggestion chips send their text and disappear after the first message.
- [ ] Enter sends, Shift+Enter adds a new line. A typing indicator shows while K answers.
- [ ] Every action K takes shows an action line.
- [ ] The header orb shows Thinking while K answers, then Speaking briefly, then Idle.
- [ ] The composer's **Talk to K** button (next to Send) opens Talk to K. It is the only Talk to K button in the app (no second one in the Chat header or in Your K).
- [ ] Capture meeting: Google Meet, General and Secret each show the right fields; missing title, link or (Secret) password show their errors; a Google Meet type rejects other links; starting opens the live transcript, and the calendar shows the Now · Recording tile with Stop capturing.

## Talk to K
- [ ] Tapping the orb listens (status "Listening… tap to stop") and shows the words live; when you stop talking, K thinks and answers word by word, out loud if Read aloud is on.
- [ ] Tapping while listening sends what was heard; tapping while speaking stops and keeps the words so far with "…".
- [ ] Suggestions and the text field work without a microphone.
- [ ] No speech recognition, a blocked microphone and silence each show their message; the orb goes back to idle.
- [ ] The speaker button turns reading aloud on and off (same setting as Your K → Voice).
- [ ] ×, Esc and back close it; everything asked and answered is now in the Chat thread.
- [ ] Screen readers hear the state changes and K's whole answer once.
- [ ] Phone: orb, conversation, suggestions and field fit without overflow.

## Meetings
- [ ] A transcribed meeting shows a floating **Ask K** button in the bottom-right corner of the meeting details; other statuses don't. It never covers the end of the recap.
- [ ] Ask K opens a small chat window above the button (the page stays on Meetings) with the meeting greeting and suggestions; the field has focus; answers use only that meeting.
- [ ] ×, Close or Esc closes the window, focus returns to the button; reopening keeps the conversation; another meeting starts a new one. On phones the window fits the screen width.
- [ ] Every meeting (calendar, past-meetings list, recap) shows its type: **Secret** as a red badge with a lock, Google Meet and General as amber badges.
- [ ] Every recap lists the participants with role; external, declined, no-show and invited people are marked.
- [ ] Tags: Add tag (Enter adds, Esc cancels, suggestions from other meetings), × removes with Undo, no duplicates (any case), and tags survive a reload.
- [ ] Transcribed meetings show a quality chip ("Good · 5/6") and a Quality tab listing the six criteria with Yes/No and a reason.
- [ ] The past-meetings list is grouped by day with the right status chip, and the "Needs attention" filter works.
- [ ] Selecting an item marks it and shows the matching recap state (Transcribed / Processing / Failed / Not recorded).
- [ ] Action items: checking one shows a toast, the row is struck through, and the chip changes to Done.
- [ ] Delete recording asks for confirmation first.

## Live meeting
- [ ] The live transcript shows time, speaker and text while people speak; the row being said is highlighted and the running time counts.
- [ ] The list follows the conversation; scrolling up stops that and shows Jump to latest, which follows again.
- [ ] Leaving the page doesn't stop the capture; the Now tile shows the last words and opens the transcript.
- [ ] While K is in a meeting, Capture meeting says so and offers Open.
- [ ] Stop capturing (on Meetings or in the calendar) stops the transcript at once and shows the progress bar with percent and the four steps; Resume continues the same transcript.
- [ ] When it's done, the recap replaces the progress bar; on any other page a toast offers Open recap. The recap holds only what was said.
- [ ] The captured meeting is in the past-meetings list, Today, Transcript status and (once stopped) Search.
- [ ] Everything fits at 390 px, and reduce motion is respected.

## Search
- [ ] **Search meetings** opens from the profile menu (also in the phone drawer's profile menu).
- [ ] Typing searches titles, recaps, decisions, open questions, transcripts, people and tags; every word has to match; case is ignored.
- [ ] Filters When, Type, Status, Participant, Tag and Quality narrow the results and combine with the text; "Clear search and filters" resets everything.
- [ ] Each result shows status, type badge, quality and tags, and where the words were found with the words highlighted.
- [ ] Clicking a result opens that meeting on Meetings. No results shows an empty state with "Clear search and filters".

## Transcript status
- [ ] Opens from the profile menu; shows counts per status and the meetings of the last 7 days grouped by day.
- [ ] Needs attention shows only processing and failed meetings; Open recap opens the meeting on Meetings; Try again turns a failed meeting into Processing with a toast.

## User management
- [ ] Opens from the profile menu; shows seats used and admins, a search, and one row per person with role and actions.
- [ ] Invite people takes several emails at once, validates them (format, already invited, seats) and adds them as Invited; the role is chosen in the dialog.
- [ ] Changing a role applies right away (toast); Remove asks first; your own row can't be changed or removed.

## Legal
- [ ] Opens from the profile menu with Imprint, Privacy, Terms and AI notice; placeholder texts are marked as such; Open-source licences opens the licence page.

## Dictionary
- [ ] **Dictionary** (was Acronyms) is its own page in the sidebar, between Meetings and Data Insights; Settings has no Acronyms tab; old `#acronyms` links open it.
- [ ] Several acronyms can be added in one field, one per line as `Acronym / Meaning / Language / Context` (" / ", "|" or tabs); missing language and context come from the dialog's fields (context required only then); unknown languages are flagged; the short form (commas, "= meaning") still works; duplicates are skipped and counted in the toast.
- [ ] Grouped view shows one group per acronym with all its meanings; Table view lists every entry; search and language filter work in both.
- [ ] Edit and delete (with Undo) work, and the list survives a reload.

## Your K (customization)
- [ ] Appearance is the first tab. Picking a family shows its looks; picking a look, colour, motion or Reduce motion applies right away everywhere and is remembered.
- [ ] Preview a state: Auto cycles through the four states; each state has its explanation.
- [ ] **Mochi** is the 5th style under Explorations and looks like the prototype's "Kurt Mochi" (Jelly in Lime and teal, lively). Picking it sets Lime and teal and Lively; changing colours or motion afterwards works.
- [ ] With "Use K's colour in the app" on (default), primary buttons, switches, progress, selection and the focus ring take K's colour right away, in light and dark mode; text, surfaces and error/warning colours don't change. Turned off, the app is black and white again. The choice is remembered.
- [ ] Every look and palette gives a readable accent: label on it ≥ 4.5:1, accent vs. page, cards and sunken surfaces ≥ 3:1 (checked by a test); no accent looks like an error or warning colour.
- [ ] Nebula, Mercury and Gyro start locked with goal and progress (sample data: 1 of 10, 2 of 3, 0 of 5); tapping a locked look explains how to unlock it and doesn't select it.
- [ ] Adding a 5th own acronym unlocks Gyro (toast, Use it); deleting acronyms later doesn't lock it again.
- [ ] Voice: Read replies aloud, Speed, Pitch and Language are remembered; Play sample speaks with them and the orb shows Speaking while it plays.
- [ ] "Announce recording" is on, disabled, and explains why.
- [ ] Recap sections are checkboxes with a Save button. Switches are used only where changes apply immediately.

## Data Insights
- [ ] The chart has a text alternative. Numbers use tabular figures. Bars use the accent token.

## Settings
- [ ] Notification switches apply immediately. Profile changes save with the button and confirm with a toast.
