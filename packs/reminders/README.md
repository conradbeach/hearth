# Reminders

Sends push notifications for reminders written in Obsidian notes. The notes stay
in Obsidian, organized however she likes; this app only reads them. It's one of
Hearth's apps (see the [main README](../../README.md)), at its own
`reminders.*.ts.net` host.

## Writing reminders

Put `(@` + a time + `)` on any line of a note: `- [ ] Call the dentist (@tomorrow 9am)`.
The app's guide (the **?** in its header, at `/guide`) explains every form a time
can take and how reminders behave. Its source is `packs/reminders/app/views/reminders/guides/show.html.erb`.

## API

Other apps, like the Omarchy bar widget in
[conradbeach/dotfiles](https://github.com/conradbeach/dotfiles), use the same
routes as the web app with `.json` and a user's API token, which they create
or replace in **Settings**:

```bash
curl -H "Authorization: Bearer $TOKEN" https://reminders.example.ts.net/reminders.json
```

A missing or wrong token gets `401 Unauthorized`. The token works only for the
routes below. Times are ISO 8601 in the
app's time zone (Mountain).

### `GET /reminders.json`

The user's reminders that have a time, soonest first, overdue ones included.
A reminder is overdue once it's `overdue_after_hours` past its `remind_at`.

```json
{
  "overdue_after_hours": 24,
  "reminders": [
    {
      "id": 12,
      "text": "Take vitamins",
      "remind_at": "2026-10-22T08:00:00.000-06:00",
      "recurring": true,
      "note_path": "Conrad/Health.md",
      "heading": "Daily",
      "notes": "With breakfast"
    }
  ]
}
```

`heading` (the nearest heading above the reminder's line) and `notes` (the
lines nested under it) may be `null`.

### `POST /reminders.json`

Adds a reminder to the end of the user's note for new reminders, like the add
form does. Takes `reminder_addition[text]` and `reminder_addition[time]` (any
time a directive takes, without `(@` and `)`), as form or JSON parameters:

```bash
curl -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
  -d '{"reminder_addition": {"text": "Call the dentist", "time": "tomorrow 9am"}}' \
  https://reminders.example.ts.net/reminders.json
```

Responds `201 Created` with the reminder, shaped as above, or
`422 Unprocessable Content` with `{"errors": ["Needs a clearer time. Couldn't understand “whenever”."]}`.

### `POST /reminders/:id/completion.json`

Marks the reminder done, like its circle in the app: a repeating reminder moves
to its next occurrence; any other is checked off in its note. Either way it's
listed under the token user's Done. Responds `204 No Content`, or
`404 Not Found` if it isn't one of the user's reminders.

### MCP: `/mcp`

Claude's apps add, list, and complete reminders through a remote MCP server
(stateless Streamable HTTP) with three tools: `create_reminder` (`text`,
`time`), `list_reminders`, and `complete_reminder` (`id`). They behave like the
three routes above, and a time that isn't understood, or a reminder that isn't
the user's, comes back as a tool error. It takes the same API token.

Claude's connectors call it from Anthropic's cloud, which is why the app is
public (see Deployment in the main README); they only connect on port 443. To connect it, in
Claude open Settings → Connectors → Add custom connector, with URL
`https://reminders.example.ts.net/mcp` and the request header
`Authorization: Bearer $TOKEN`.

## How it works

- **Obsidian Headless** ([`ob`](https://obsidian.md/help/sync/headless)) runs as
  a Kamal accessory and keeps a copy of the vault in two-way sync with Obsidian
  Sync in continuous mode, restarted every 30 minutes because its connection
  can silently stop receiving changes. Its sync state lives in the vault volume
  (`/vault/.ob-state`), so the two can't be lost separately: state outliving a
  wiped vault would look like every note being deleted.
- The app changes notes in four ways: it adds reminders made in the app to
  the user's note (`Vault#append`), checks off a reminder's line
  (`CheckOffReminderJob`, `Vault#check_off`), replaces a reminder's directive
  when it's swiped left and given a new time (`Reminder::Rescheduling`,
  `Vault#reschedule`), and ends a new reminder's line with an Obsidian block
  ID (`IdentifyReminderJob`, `Vault#identify`). It edits
  only a line unchanged since the last scan, replaces the note in one step,
  and holds a lock (`/vault/.reminders.lock`) so two of its own edits never
  touch a note at once. If the lock is busy it retries. Sync doesn't take the
  lock, so a note changed on another device in the moment between the app
  reading and replacing it loses that change; that's rare enough to accept.
- A reminder is matched to its line by the line's block ID (`^K3P9`), so its
  words can change, or it can move to another note, and keep its time; a
  changed directive is read again. A line without an ID of its own (a new one,
  one with several directives, or a copy of another reminder's line, which
  gets a new ID) is matched by its note, line, and directive. The ID is added
  two minutes after a reminder is first scheduled, so it doesn't land in a line
  someone's still typing, and only if someone receives it: notes outside
  everyone's folders, or in their ignored folders, are never edited.
- `CheckRemindersJob` runs every minute (Solid Queue recurring task). It scans
  every Markdown file in the vault for directives (`Vault`), stores new ones as
  `Reminder`s and deletes ones that are gone (`Reminder.sync`), then sends push
  notifications for reminders that have come due (`Reminder.notify_due`).
  Reminders aren't assigned to users when stored: `User::Remindable#reminders` matches note
  paths against the user's folders whenever it's asked, so changing folders
  takes effect immediately.
- A reminder that disappears from the vault is hidden at once but only deleted
  after five minutes, so one that briefly vanishes (a scan reading a note while
  Obsidian Headless rewrites it) comes back with its original time and isn't
  sent twice. Obsidian Sync's "(Conflicted copy)" notes are skipped.
- A notification that no device accepts is retried every minute for an hour. A
  reminder whose time is more than an hour past when the app first sees it is
  never sent, so editing an old note or unchecking an old task doesn't notify.
- Each notification sent to a device is a `PushDelivery`, recording when the
  push service accepted it and when the device's service worker received and
  showed it (it posts back to the delivery's receipt URL). A notification that
  never appeared shows where it was lost: accepted but never received points
  at the push service or the device, received but never shown at the device.
- A reminder's notification has a Done button, where the device supports one
  (Android, not iOS). Like a receipt, it's authorized by the delivery's receipt
  token, and it marks the reminder done as the device's user. A repeating
  reminder that already moved on isn't moved again by a second tap.
- Marking a reminder done in the app records a `Reminder::Completion` for the
  user, with the reminder's text and note, since the reminder itself is deleted
  once its line is checked off. The Done list shows the last 30 days of them;
  older ones are deleted daily.
- Background jobs (Solid Queue) are visible in Mission Control at `/jobs`.

## Development

Reminders are read from `tmp/vault` unless `VAULT_PATH` points elsewhere. Put
some notes there and run `CheckRemindersJob.perform_now` in the console to load
them; the recurring job only runs in production. Give a user their folders in
`bin/rails console`:

```ruby
User.find_by!(email_address: "me@example.com").reminder_settings.update!(note_folders: ["Conrad"])
```

## The parser

Reading directives (`packs/reminders/app/models/reminder/directive.rb`, `clock.rb`,
`calendar_date.rb`, and `recurrence/`) is the most intricate part of the app,
and a misread is the worst failure it has: a reminder that goes off on the wrong
day looks fine, and nothing says it's wrong. So the parser's specs are tables of
directives and the dates they mean, worked out by hand from a calendar rather
than copied from the parser's output:

- `packs/reminders/spec/models/reminder/directive_spec.rb`: when each directive first goes off,
  including near misses that must stay unscheduled.
- `packs/reminders/spec/models/reminder/recurrence_spec.rb`: the next occurrence from a given one,
  and each kind of repeat's first six occurrences, done on time and late.

Every change to the parser adds rows for what it reads, its wording variants,
its calendar edges (daylight saving, leap days, short months, year rollover),
and what it must not read. When a row disagrees with the parser, check the
calendar before changing the row.

## Connecting the vault

Only needed on a server whose vault volume is new: the volume holds Obsidian
Headless's sync setup. Obsidian Headless needs an Obsidian Sync subscription and
her Obsidian account; if the vault is end-to-end encrypted, `sync-setup`
also asks for its encryption password.

```sh
bin/kamal ob login
bin/kamal ob sync-list-remote
bin/kamal ob 'sync-setup --vault "My Vault" --path /vault --device-name "Reminders server"'
bin/kamal accessory logs obsidian   # should show the first sync within a minute
```

Sync is two-way, the default, so reminders checked off in the app reach her
notes. Obsidian's settings aren't synced by default. Attachments (images, audio,
PDFs, video) are, and Obsidian Headless has no way to turn them all off: an
empty `--file-types` resets it to that default. Quote everything after `ob`
so Kamal passes the options through.

## Notifications on iPhone

iOS only allows push notifications for web apps added to the Home Screen
(iOS 16.4 or later):

1. Open the app's `https://reminders.<tailnet>.ts.net` URL in Safari and sign in.
2. Share → **Add to Home Screen**.
3. Open Reminders from the Home Screen and tap **Turn on** in the notifications
   banner. The banner only appears while notifications aren't working; they can
   be turned off for a device in **Settings**.

Each phone subscribes separately.
