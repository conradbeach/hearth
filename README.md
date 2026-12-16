# Hearth

Our family's small apps, in one Rails app. Each app lives in a pack and has a
hostname of its own, so on a phone each one installs as its own home-screen app:

| App | Pack | Host | Reachable from |
| --- | --- | --- | --- |
| [Reminders](packs/reminders/README.md) | `packs/reminders` | `reminders.*.ts.net` | the internet, through Tailscale Funnel |
| [Food Storage](packs/food_storage/README.md) | `packs/food_storage` | `food-storage.*.ts.net` | the tailnet only |

One app means one set of dependencies to keep up to date and one deploy.

## How it's put together

- **Packs.** [packs-rails](https://github.com/rubyatscale/packs-rails) adds each
  pack's `app/`, `config/routes/`, `config/initializers/`, `config/locales/` and
  `lib/tasks/` to the app's paths, and `config/initializers/packs.rb` adds its
  JavaScript, images, and stylesheets to the assets. A pack's specs and factories
  sit in its `spec/`. [Packwerk](https://github.com/Shopify/packwerk) (in
  `bin/ci`) checks that packs don't use each other: each depends only on the
  root.
- **The root** (`app/`) holds what every app shares: users, sessions and
  sign-in, push subscriptions, the PWA files, and the `App` registry.
- **Hosts.** `App` (`app/models/app.rb`) lists the apps and their hostnames
  (`config.x.app_hosts`). `config/routes.rb` draws each app's routes
  (`packs/<app>/config/routes/<app>.rb`) only for its host. Sign-in,
  `/push_subscription`, `/manifest.json`, `/service-worker`, and Mission Control
  (`/jobs`) answer on every host; the manifest, service worker, and layout are
  the host's app's (`packs/<app>/app/views/<app>/pwa/`, `layouts/<app>`).
  Cookies follow the host, so each app is signed in to separately.
- **Separate origins** are why each app has its own host rather than a path: a
  browser shares a service worker, cookies, and notification permission across
  everything on one origin.
- **Notifications.** A push subscription records its app, since a browser
  subscribes on one app's host and accepts only notifications signed with that
  app's VAPID key pair. `PushSubscription#push` signs with the right one.
- **Tailnet-only apps.** Funnel puts Reminders on the internet, and Tailscale
  passes on whatever Host a client sends, so a request through Funnel can name
  any app's host. In production, apps in `config.x.tailnet_only_apps` answer
  only requests carrying Tailscale's identity headers, which tailnet devices'
  requests have and Funnel's don't. Serve strips any a client sends. A device
  signed in to the tailnet as a user has them, as does one whose user was
  shared the app's node; a tagged device doesn't.

### Adding an app

1. Create `packs/<app>/` with a `package.yml` that depends only on the root
   (copy one of the others), and its code under `packs/<app>/app/`. Put its
   controllers and views under a module named after the app
   (`Reminders::SettingsController`, `views/reminders/settings/`), since a
   view with the same path as another app's would be found silently instead.
   Namespace its models too (see `packs/food_storage/app/models/food_storage.rb`)
   unless their names are already specific to it.
2. Draw its routes in `packs/<app>/config/routes/<app>.rb`, in
   `scope module: :<app>`. Route names are shared across apps, so a clash stops
   the app from booting; Reminders has `root`, so give another app's root a name
   of its own (`as: :<app>_root`).
3. Give it a layout (`layouts/<app>.html.erb`) and its PWA files
   (`<app>/pwa/manifest.json.erb`, `service-worker.js`, `_head.html.erb`), with
   its icons in `packs/<app>/app/assets/images/<app>/`.
4. Add its host to `config.x.app_hosts` (`config/application.rb`), to
   `proxy.hosts` and `env` in `config/deploy.yml`, and to the `hosts`
   credentials. Add a `tailscale_<app>` accessory with a serve config in
   `config/tailscale/<app>.json`: only Reminders' allows Funnel. If it
   shouldn't be public, add it to `config.x.tailnet_only_apps` in
   `config/environments/production.rb`.
5. If it sends notifications, generate it a VAPID key pair
   (`WebPush.generate_key`) for the `vapid` credentials.

## Development

```sh
bin/setup                 # installs gems, prepares the database, starts the server
npm install               # Playwright, for system specs
npx playwright install chromium
```

Each app is at its host on port 3000: http://reminders.localhost:3000 and
http://food-storage.localhost:3000. Create a user in `bin/rails console`:

```ruby
User.create!(email_address: "me@example.com", password: "a long password")
```

Each pack's README covers its own development setup.

### Checks

`bin/ci` runs RuboCop, Packwerk, bundler-audit, importmap audit, Brakeman, and
RSpec (model, request, job, and Playwright system specs, in `spec/` and every
pack's `spec/`). GitHub Actions runs the same checks. Request and system specs
in a pack reach its app's host (`spec/support/app_hosts.rb`).

### Keeping dependencies up to date

Nothing updates dependencies automatically, and CI's security audit only runs
on push. Every month or so, update everything, check, and deploy:

```sh
bundle update
bin/importmap outdated   # pin any updates with bin/importmap pin <package>
bin/ci
bin/kamal deploy
```

Also bump the accessory versions now and then, reading their release notes
first: the Litestream, Tailscale, and Node images in `config/deploy.yml` and
`obsidian-headless` in `config/obsidian/start.sh`. Then run
`bin/kamal accessory reboot <name>`.

## Credentials

Settings that shouldn't be in the repository live in Rails credentials
(`bin/rails credentials:edit`):

```yaml
vapid:            # push notification keys, a pair per app; changing them breaks every phone's subscription
  reminders:
    subject: https://reminders.example.ts.net
    public_key: ...
    private_key: ...
  food_storage:
    subject: https://food-storage.example.ts.net
    public_key: ...
    private_key: ...
deploy:
  server: home-server                      # SSH host for Kamal
  ssh_user: conrad
hosts:            # each app's Tailscale HTTPS name; its first part names the app's Tailscale node
  reminders: reminders.example.ts.net
  food_storage: food-storage.example.ts.net
obsidian:
  vault_name: My Vault                     # the vault's name in Obsidian, for links that open a note
tailscale:
  auth_key: tskey-auth-...                 # only needed the first time an app's tailscale accessory boots; reusable, for several
litestream:       # Cloudflare R2 backups; optional until set up (see Backups)
  endpoint: https://<account id>.r2.cloudflarestorage.com
  bucket: hearth
  access_key_id: ...
  secret_access_key: ...
```

Kamal reads them through `.kamal/credentials.rb` when it renders
`config/deploy.yml`, `.kamal/secrets`, and the Litestream config, without
booting Rails.

## Deployment

Hearth deploys with [Kamal](https://kamal-deploy.org) to the home server, which
is only reachable over Tailscale:

- Each app's `tailscale_<app>` accessory is a Tailscale node of its own, named
  after the first part of the app's host. It provides HTTPS with a `*.ts.net`
  certificate and forwards to kamal-proxy, which routes every app's host to
  Hearth. HTTPS is required for installing a PWA and for push notifications.
- Reminders' serve config (`config/tailscale/reminders.json`) also serves it to
  the internet through Tailscale Funnel, so Claude's connectors can reach its
  MCP server. Funnel can't be limited to `/mcp`: Claude connects only on port
  443, and the tailnet and Funnel share a port's handlers. Everything but
  sign-in, the PWA files, and `/up` needs a session or a token, so keep it that
  way. Funnel needs the `funnel` node attribute for the `reminders` machine in
  the tailnet policy file. Tailscale reads a serve config when the accessory
  boots, so after changing one run `bin/kamal accessory reboot tailscale_<app>`.
- The tailscale accessories' state volumes, and the Obsidian vault's, are the
  ones Reminders and Food Storage had as separate apps, so the nodes kept their
  names and the vault its sync setup.
- kamal-proxy listens on `127.0.0.1:8380` and routes by host name. It's shared
  by every Kamal app on the server; keep their proxy settings in sync.
- Kamal runs a local registry and tunnels it over SSH, so no Docker Hub account
  is needed.

After the first deploy, `bin/kamal deploy` deploys new versions.

### Moving in the old apps

Reminders and Food Storage were separate apps
([obsidian_reminders](https://github.com/conradbeach/obsidian_reminders),
[food_storage_inventory](https://github.com/conradbeach/food_storage_inventory))
on the same server. To move them into Hearth:

1. Fill in Hearth's credentials. Copy each app's `vapid` keys into
   `vapid.reminders` and `vapid.food_storage`, and each app's `deploy.host` into
   `hosts`, so phones' subscriptions and installed apps keep working. Then check
   that the deploy config renders with them, before anything is stopped:
   `bin/kamal config`.
2. Stop the old apps and their accessories, in each old app's repository. This
   frees their hosts in kamal-proxy and their Tailscale and vault volumes, which
   must never be used by two containers at once. Nothing is deleted.
   ```sh
   # obsidian_reminders
   bin/kamal app stop
   bin/kamal accessory stop obsidian
   bin/kamal accessory stop tailscale
   bin/kamal accessory stop litestream
   # food_storage_inventory
   bin/kamal app stop
   bin/kamal accessory stop tailscale
   bin/kamal accessory stop litestream
   ```
3. Deploy Hearth with the old databases mounted, and copy them in. While
   `IMPORT_OLD_APPS` is set, background jobs don't run, so reminders aren't read
   from the vault before the import. The import only runs on an empty database.
   A person in both apps becomes one user with their Reminders password;
   everyone signs in again once per app.
   ```sh
   IMPORT_OLD_APPS=1 bin/kamal setup
   bin/kamal app exec --reuse "bin/rails 'old_apps:import[/imports/reminders/production.sqlite3,/imports/food_storage/production.sqlite3]'"
   ```
4. Check both apps on each phone: sign in, and send Reminders' test
   notification from its Settings. If Food Storage answers "not found" after
   signing in, the phone isn't on the tailnet as a user (see Tailnet-only apps
   above). From a device off the tailnet, Food Storage must not answer through
   Reminders' Funnel:
   ```sh
   curl -s -o /dev/null -w "%{http_code}\n" -H "Host: <food storage host>" \
     -H "Tailscale-User-Login: someone@example.com" https://<reminders host>/madmin   # 404
   ```
5. Deploy again without the old databases, which also starts the background
   jobs: `bin/kamal deploy`.

If something's wrong before step 5, go back to the old apps: stop Hearth
(`bin/kamal app stop`, then `bin/kamal accessory stop` for `obsidian`,
`tailscale_reminders`, `tailscale_food_storage`, and `litestream`), and in each
old app's repository run `bin/kamal app boot` and `bin/kamal accessory start`
for each accessory stopped in step 2.

The old apps' stopped containers, their storage volumes, and their R2 backups
stay as they were until deleted by hand.

### First deploy on a new server

1. In the Tailscale admin console, make sure HTTPS certificates are enabled
   (DNS → HTTPS Certificates), then create a reusable auth key (Settings → Keys
   → Generate auth key) and put it in the `tailscale` credentials.
2. Deploy and create a user:
   ```sh
   bin/kamal setup
   bin/kamal console   # User.create!(email_address: ..., password: ...)
   ```
3. In the admin console's Machines list, open each app's new machine and
   **Disable key expiry**, so it doesn't drop off the tailnet in six months.
4. Connect Reminders' vault ([Connecting the vault](packs/reminders/README.md#connecting-the-vault)).

## Backups

[Litestream](https://litestream.io) runs as a Kamal accessory next to the app
and continuously copies changes to `storage/production.sqlite3` to R2, under
`hearth/` in the `litestream` credentials' bucket. It takes a full snapshot
daily and keeps 30 days of history (`config/litestream/litestream.yml.erb`).
The cache, queue, and cable databases aren't backed up because their data is
disposable. Reminders' vault itself is backed up by Obsidian Sync.

### Setup

1. In the Cloudflare dashboard, open R2 Object Storage and create a bucket
   (Standard storage class; the free tier doesn't cover Infrequent Access).
2. Under R2 → **Manage API tokens**, create an Account API token with **Object
   Read & Write** permission for that bucket only and no expiration.
3. Add the bucket and the token's access key ID and secret access key to the
   `litestream` credentials.
4. `bin/kamal accessory boot litestream` (or `bin/kamal setup` on a new
   server), then check `bin/kamal accessory logs litestream` for errors.

### Checking the backup

`bin/check-backup` restores the latest backup from R2 beside the live database,
checks its integrity, compares its row counts and latest reminder change with
the live database's, and deletes the copy. It fails if the backup is damaged or
more than five minutes behind. Run it about once a month, and after changing
Litestream's version or settings; agents do so when `tmp/backup-checked` (which
it touches on success) is missing or over 30 days old.

### Restoring onto a new server

The Litestream accessory restores the latest backup whenever the server has no
database (`config/litestream/start.sh`). On the replacement server:

1. Put the new server on the tailnet with SSH access (Kamal installs Docker).
2. Point `deploy.server` in the credentials at it, and put a new auth key in the
   `tailscale` credentials, since the old nodes' state stays on the dead server.
   Delete the old app machines in the Tailscale admin console first, so the new
   ones get the same names.
3. Boot Litestream before the app, so the app doesn't create an empty database
   first, then connect the vault again (step 4 of
   [First deploy on a new server](#first-deploy-on-a-new-server)):
   ```sh
   bin/kamal server bootstrap
   bin/kamal accessory boot litestream
   bin/kamal accessory logs litestream   # look for the restore, then "replicating to"
   bin/kamal deploy
   bin/kamal accessory boot tailscale_reminders
   bin/kamal accessory boot tailscale_food_storage
   bin/kamal accessory boot obsidian
   ```

### Restoring an earlier point in time

To roll the existing server back, restore into a new file, swap it in, and clear
Litestream's local state so it snapshots the rolled-back database:

```sh
bin/kamal app stop
bin/kamal accessory stop litestream
bin/kamal accessory exec litestream "-c 'cd /rails/storage && litestream restore -timestamp 2026-10-01T00:00:00Z -o restored.sqlite3 /rails/storage/production.sqlite3 && rm -rf production.sqlite3-wal production.sqlite3-shm .production.sqlite3-litestream && mv restored.sqlite3 production.sqlite3 && chown 1000:1000 production.sqlite3'"
bin/kamal accessory start litestream
bin/kamal app boot
```

The accessory's entrypoint is `/bin/sh`, hence the `-c`. Leave out `-timestamp`
to restore the latest backup.
