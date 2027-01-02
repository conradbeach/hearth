# Commonwealth

A civilization that grows from a few farms in 1607, in the spirit of Swarm Simulator. It's one of Hearth's apps (see the
[main README](../../README.md)), at its own `commonwealth.*.ts.net` host, reachable only from the tailnet. Each user has
one civilization.

## How it plays

- **Eras** run from Colonial to Space and Information. Each has its own material (timber, iron, coal, steel, copper,
  aluminum, silicon), about five buildings, and seven to nine technologies, and the last technology opens the next era.
- **Resources** are settlers, food, knowledge, and the era's material. Settlers arrive at a steady rate that
  meetinghouses and their successors add to, and every building takes some, so they decide what's worth building.
- **Buildings** make a resource or other buildings: towns found villages, villages start farms, and farms grow food. Each
  step up makes everything below it speed up.
- **Technologies** are real ones, in order, each doubling something. Each tells its history when it's discovered.
- **The Chronicle** tells what has been discovered and what really happened in the country by that year.
- **Succession**: once every era is complete, the user can found a new civilization from nothing. Each one finished makes
  resources come in faster in the next.

An era takes about three days at several visits a day, so the whole game takes about three weeks.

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

- `config/catalog/` holds the content, one numbered file for each era (see "The catalog").
- `Commonwealth::Civilization` stores what there was at the last change and when that was. Building or discovering brings
  the amounts up to now, then changes them. Nothing runs in the background.
- `Commonwealth::Growth` works out what there is at any moment. Since producers are produced themselves, each amount is a
  polynomial in time, so it's exact after any absence.
- The `growth` Stimulus controller gets those polynomials and counts up in the browser. It decides nothing: the server
  checks every purchase.

Changing a number in the catalog also changes what existing civilizations have gained since their last change, since
that's worked out from the current numbers.

## The catalog

Each file has the era's `key`, `name`, `material`, and `opening` (shown when it begins), then:

- `buildings`, in the order they're shown. `produces` is a resource or another building, and `per_second` is how many one
  building makes before technologies multiply it. `unlocked_by` is what the civilization needs to have first. With a
  `price_growth` of 1.03, each one costs 3% more than the last.
- `technologies`, in the order they can be discovered. `multiplies` names buildings, or `settlers` for how fast they
  arrive, including the ones that buildings draw.
- `events`, which only the Chronicle uses.

Every building that draws settlers needs a `price_growth`. Everything costs settlers, so at a flat price they'd pay for
ever more of themselves, and later eras would be over in hours. Each era repeats the last one's shape with larger
numbers: about 5 times the settlers and 4 times the material. Its technologies' costs were set by simulating a player who
visits seven times a day.

## Art

The images in `app/assets/images/commonwealth/` were generated with Codex: one place at sixteen stages, and an icon for each
resource, building, and technology, named after its key. They share a vintage travel-poster style with a palette of cream
`#F6E9CF`, ochre `#D99A3D`, brick `#B5502F`, pine `#2F5D50`, and deep teal `#1F3A44`, and show no people, text, or flags.
