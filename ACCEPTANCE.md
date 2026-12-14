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
- [ ] The past-meetings list is grouped by day with the right status chip, and the "Needs attention" filter works.
- [ ] Selecting an item marks it and shows the matching recap state (Transcribed / Processing / Failed / Not recorded).
- [ ] Action items: checking one shows a toast, the row is struck through, and the chip changes to Done.
- [ ] Delete recording asks for confirmation first.

## Acronyms
- [ ] Acronyms is its own page in the sidebar (between Meetings and Data Insights); Settings has no Acronyms tab.
- [ ] Several acronyms can be added in one field (lines or commas, optional "= meaning"); language and context are required and apply to all; duplicates are skipped and counted in the toast.
- [ ] Grouped view shows one group per acronym with all its meanings; Table view lists every entry; search and language filter work in both.
- [ ] Edit and delete (with Undo) work, and the list survives a reload.

## Your K (customization)
- [ ] "Announce recording" is on, disabled, and explains why.
- [ ] Recap sections are checkboxes with a Save button. Switches are used only where changes apply immediately.

## Data Insights
- [ ] The chart has a text alternative. Numbers use tabular figures. Bars use the accent token.

## Settings
- [ ] Notification switches apply immediately. Profile changes save with the button and confirm with a toast.
