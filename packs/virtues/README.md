# Virtues

A daily check-in on the virtues someone is working to develop, after Benjamin Franklin's. It's one of Hearth's apps (see
the [main README](../../README.md)), at its own `virtues.*.ts.net` host, reachable only from the tailnet. Each user has
their own virtues, ratings, and notes, which nobody else sees in the app.

## How it works

- **Check-in.** Opening the app shows the first virtue not yet rated today: its name, its question, and a scale of bad,
  poor, good, very good, and excellent, stored as 1 to 5. A rating can have a note. "No opportunity today" records the
  day without a score, so it isn't asked again and doesn't affect any average.
- **The day** ends at 4am (`Virtues.today`), so a check-in just after midnight counts for the day that's ending. Missed
  days can't be filled in later, and don't count for or against anything.
- **Report** (`Virtues::Report`). One average of every rating of the active virtues over the last 60 days, the two
  strongest and two weakest virtues, and a trend: the last 30 days' average against the 30 days' before. The trend waits
  until there are 7 check-ins in the earlier 30 days. There are no streaks, on purpose: the app shouldn't feed
  perfectionism.
- **Notes** lists what was written, newest first, for all virtues or one.
- **Virtues** adds, rewords, reorders, and retires them. A retired virtue leaves the check-in and the report, so the
  overall average changes when one is retired, and its ratings and notes are kept for when it's restored.
- **Reminder.** `Virtues::CheckInReminderJob` runs at 8:20pm (`config/recurring.yml`) and notifies anyone who hasn't
  finished the day's check-in, on each device where they've turned the reminder on.
