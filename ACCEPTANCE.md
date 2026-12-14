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

## Shell
- [ ] Clicking the "Digital Assistant" wordmark (sidebar, phone top bar, drawer) goes to Chat.
- [ ] The sidebar collapses to 72 px with tooltips, and the state survives a reload.
- [ ] **Capture meeting** is in the sidebar on every screen (icon + tooltip when collapsed, also in the phone drawer); starting a capture from any screen goes to Chat and shows the Now tile. No screen shows a second Capture meeting button.
- [ ] The profile menu contains Settings, Golden meeting rules, Help, Appearance (Light / Dark only) and Sign out.
- [ ] Appearance defaults to **System**, follows OS changes live, and the choice survives a reload.
- [ ] 760–1179 px: the right panel opens as a drawer from a header button. Below 760 px: top bar with left and right drawers.

## Chat
- [ ] It's the start screen after sign-in.
- [ ] The clock updates and shows the full date. The now line sits in the right place. Meetings that have ended are greyed.
- [ ] Suggestion chips send their text and disappear after the first message.
- [ ] Enter sends, Shift+Enter adds a new line. A typing indicator shows while K answers.
- [ ] Every action K takes shows an action line.
- [ ] Capture meeting: Google Meet, General and Secret each show the right fields; missing title, link or (Secret) password show their errors; a Google Meet type rejects other links; starting shows the Now · Recording tile with Stop capturing.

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

## Search
- [ ] **Search** is in the sidebar right after Meetings (icon + tooltip when collapsed, also in the phone drawer).
- [ ] Typing searches titles, recaps, decisions, open questions, transcripts, people and tags; every word has to match; case is ignored.
- [ ] Filters When, Type, Status, Participant, Tag and Quality narrow the results and combine with the text; "Clear search and filters" resets everything.
- [ ] Each result shows status, type badge, quality and tags, and where the words were found with the words highlighted.
- [ ] Clicking a result opens that meeting on Meetings. No results shows an empty state with "Clear search and filters".

## Acronyms
- [ ] Acronyms is its own page in the sidebar (between Search and Data Insights); Settings has no Acronyms tab.
- [ ] Several acronyms can be added in one field, one per line as `Acronym / Meaning / Language / Context` (" / ", "|" or tabs); missing language and context come from the dialog's fields (context required only then); unknown languages are flagged; the short form (commas, "= meaning") still works; duplicates are skipped and counted in the toast.
- [ ] Grouped view shows one group per acronym with all its meanings; Table view lists every entry; search and language filter work in both.
- [ ] Edit and delete (with Undo) work, and the list survives a reload.

## Your K (customization)
- [ ] "Announce recording" is on, disabled, and explains why.
- [ ] Recap sections are checkboxes with a Save button. Switches are used only where changes apply immediately.

## Data Insights
- [ ] The chart has a text alternative. Numbers use tabular figures. Bars use the accent token.

## Settings
- [ ] Notification switches apply immediately. Profile changes save with the button and confirm with a toast.
