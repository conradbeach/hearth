# Food Storage

Tracks our long-term food storage, replacing the Numbers spreadsheet. It's one
of Hearth's apps (see the [main README](../../README.md)), at its own
`food-storage.*.ts.net` host, reachable only from the tailnet, with a
[Madmin](https://github.com/excid3/madmin) admin interface:

- **Dashboard** (`/madmin`): items expiring in the next 4 months (including
  anything already expired) and the spreadsheet's supply summary — years
  supplied per food, how much more is needed for a year, and the shopping cost.
- **Foods** are the Summary sheet's rows (Wheat, Legumes, Vitamin C…), with a
  yearly per-person target and package size/price for the shopping list.
  **Items** are the stored containers or lots counted toward a food.
  **People** set the household size: each person counts as their daily calories
  ÷ 2,000.
- **Reference pages**: BYU's longer-term food storage guide, which most targets
  come from (linked from the dashboard), and the USDA's calorie needs by age
  (linked from People). Both are copied into the app in case the originals go
  offline. The guide's notes are reworded, since this repo is public.
- Adding items: "Save and add another" saves and opens a new form prefilled with
  the same details; "Copy and edit" on any item opens a prefilled new item form.
- **Notes** on a category or food hold what the family has decided about it, such
  as how long it keeps in the freezer. They're formatted text (Action Text),
  without file attachments: Active Storage's routes are off because they'd accept
  uploads from anyone.
- The Foods and Items lists and the tables on a category's and a food's page
  delete rows one at a time or several at once. A food that still has items can't be deleted.
- **Notifications**: installed as a PWA, each phone can opt in to a push
  notification when items enter the 4-month window (checked Saturdays at 8am
  Mountain time).
- Users can add other users and reset passwords under **Users**. They're
  Hearth's users, so a user added here can sign in to every app. There is no
  emailed password reset.

## Importing the spreadsheet

Export the Numbers spreadsheet as CSV (one file per table), unzip it, and run:

```sh
bin/rails "inventory:import[path/to/csv_directory]"
```

The import only runs on a database without items, so it can't double the
inventory. Year-only expiration dates ("2048") import as January 1 and
month/year dates ("8/27") as the first of the month, so they're flagged early;
"Eternity" and blank dates import as no expiration date.
