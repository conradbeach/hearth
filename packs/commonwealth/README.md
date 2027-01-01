# Commonwealth

A civilization that grows from a few farms in 1607, in the spirit of Swarm Simulator. It's one of Hearth's apps (see the
[main README](../../README.md)), at its own `commonwealth.*.ts.net` host, reachable only from the tailnet. Each user has
one civilization.

## How it plays

- **Resources** are settlers, who arrive at a steady rate that meetinghouses add to, and food, timber, and knowledge.
  Every building takes settlers, so they decide what's worth building.
- **Buildings** make a resource or other buildings: towns found villages, villages start farms, and farms grow food. Each
  step up makes everything below it speed up.
- **Technologies** are real ones, in order, each doubling something. Each tells its history when it's discovered, and the
  last completes the era. Only the Colonial era exists so far. It takes about two to four days of a few visits a day,
  and the plan is for seven eras to take three to four weeks.
- **The Chronicle** tells what has been discovered and what really happened in the colonies by that year.

## The Chronicle's tone

The Chronicle is a broad history of the era: government, learning, faith, invention, daily life, and conflict. Slavery and
what happened to Native people are part of it, and aren't its focus. A few of the most significant events tell them, and
other entries don't work them in.

- State what happened as plain fact and leave the reader to interpret it: no commentary, no moral at the end, and no
  comparing the player's commonwealth with the real colonies.
- The player never does or gains from mistreating people, so nothing that depended on it is a building, resource, or
  technology (no tobacco or sugar, for example), and events never change the game.
- Check every claim against a source before adding it.

## How it works

- `config/catalog/*.yml` holds the content: buildings, technologies, and events, with all their numbers.
- `Commonwealth::Civilization` stores what there was at the last change and when that was. Building or discovering brings
  the amounts up to now, then changes them. Nothing runs in the background.
- `Commonwealth::Growth` works out what there is at any moment. Since producers are produced themselves, each amount is a
  polynomial in time, so it's exact after any absence.
- The `growth` Stimulus controller gets those polynomials and counts up in the browser. It decides nothing: the server
  checks every purchase.

Changing a number in the catalog also changes what existing civilizations have gained since their last change, since
that's worked out from the current numbers.

## Art

The images in `app/assets/images/commonwealth/` were generated with Codex: one place at four stages, and an icon for each
resource, building, and technology, named after its key. They share a vintage travel-poster style with a palette of cream
`#F6E9CF`, ochre `#D99A3D`, brick `#B5502F`, pine `#2F5D50`, and deep teal `#1F3A44`, and show no people, text, or flags.
