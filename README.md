# README

![Build Status](https://github.com/cyfronet-fid/marketplace/actions/workflows/ci.yml/badge.svg?branch=master)
![Build Status](https://github.com/cyfronet-fid/marketplace/actions/workflows/e2e.yml/badge.svg?branch=master)

Marketplace is a place where you can find resources you need for your research:

- free of charge resources for researchers
- unified order management
- compatible resources linking to ready to use environments

## Deployment variants

One codebase serves three deployment variants: `marketplace`, `pl` and
`whitelabel`. The env variable `MARKETPLACE_VARIANT` selects the variant at
boot; the default is `marketplace`. The file `config/variants.yml` lists the
variants, and `Mp::Variant` (`lib/mp/variant.rb`) gives the predicates that
key variant behavior in the code.

The directories `customization/pl` and `customization/whitelabel` hold the
views, javascript, images and locales of the pl and whitelabel frontends. The
variant selects its frontend. The marketplace variant uses the repository
frontend. A node can put its own files over the frontend of the variant with
the env variable `CUSTOMIZATION_PATH` (see
[Views, locales and scss customization](#views-locales-and-scss-customization)).

Each variant deploys from its own compose file,
`docker-compose-<variant>.yml`. The pl and marketplace variants also have a
discovery hub, `docker-compose-hub-<variant>.yml`. See
[Local deployment](#local-deployment) and
[lib/versions/deploy.md](lib/versions/deploy.md).

To develop as the pl or whitelabel variant, run the application through
`lib/versions/run_variant_env.sh <variant>`. The script sets
`MARKETPLACE_VARIANT` and `CUSTOMIZATION_PATH` and gives the variant its own
database, Elasticsearch container and Redis database, isolated from the
default development environment. The header of the script documents the
restore and prime modes.

## Development environment

### Requirements

You need:

- ruby, nodejs and yarn. The file [.tool-versions](.tool-versions) holds the
  versions. Use a version manager that reads `.tool-versions`, for example
  [asdf](https://github.com/asdf-vm/asdf) (`asdf install` in the repository
  root installs all three), or [rbenv](https://github.com/rbenv/rbenv) and
  [nvm](https://github.com/nvm-sh/nvm) with the same versions.
- [vips](https://github.com/libvips/libvips), the image processor of rails 7
  and of the ImageProcessing gem
- [docker compose v2](https://docs.docker.com/compose/) for the background
  services and for the [local deployment](#local-deployment)

### Fast Setup Guide

Before running `./bin/setup` you need to:

- create file `config/master.key` with appropriate content
  in order to make `config/credentials.yml.enc` decryptable.
- run docker services (i.e. postgresql, redis and elasticsearch) (see [docker compose](#docker-compose)).

To set up the rest of the environment run `./bin/setup`. It will install bundler, foreman,
dependencies and setup databases (development and test).

### Manual Setup Guide
* create file `config/master.key` with appropriate content in order to make `config/credentials.yml.enc` decryptable.
* run docker services (i.e. postgresql, redis and elasticsearch) (see [docker compose](#docker-compose)).
* run `bundle install`
* create and seed databases (mp_development and mp_test):
  * `rake db:create`
  * `rake db:seed`
* run reindexation `rake searchkick:reindex:all`
* run the application `./bin/server`
* build styles
  * `yarn build`
  * `yarn build:css`
* if `./bin/server` starts but fails and due to missing assets
  `RAILS_ENV=development bin/rails assets:precompile`

### Generating DB entries for development

Filling the database is done by parsing yaml: `db/data.yml`.
Data comes from the actual official version of the marketplace.
If you want to update the data or add new resources/categories,
you can add new records by editing `db/data.yml`.
It is important to remember that if some record
is a parent for another, it must be written above its child.

`dev:prime` saves records that are synced to Elasticsearch via Searchkick
(`Service`, `Offer`, `Bundle`, `Provider`), so their indices must already
exist beforehand, otherwise the task aborts partway through with
`Searchkick::ImportError: index_not_found_exception`. Make sure Elasticsearch
is running (see [docker compose](#docker-compose)), then run:

```shell
./bin/rails searchkick:reindex:all
./bin/rails dev:prime
```

If you need actual production data run:

```shell
./bin/rake import:vocabularies
./bin/rake import:catalogues
./bin/rake import:providers
./bin/rake import:resources
./bin/rake import:datasources
./bin/rake import:guidelines
```

to seed the database with it.
You can download only specific providers/resources
by setting an `IDS` environment variable.
You can omit images downloading by set variable `MP_IMPORT_RESCUE_MODE` to `true`

Under the `whitelabel` variant, the full import (`./bin/rake import:all`) can
also run on a schedule. Set `AUTO_IMPORT_ALL_ENABLED=true` (and optionally
`AUTO_IMPORT_ALL_CRON`, every 3 minutes by default) and the
`Tasks::ImportAllJob` sidekiq-cron job runs the same `import:all`. On the other
variants the scheduled import stays off: with `AUTO_IMPORT_ALL_ENABLED=true`
each process logs a warning at boot and reports it to Sentry. Only
`AutoImport::Configuration` (`lib/auto_import/configuration.rb`) reads these
variables. While the scheduled import is off there is no cron entry. The runs
use the `imports` queue, one at a time, so runs never overlap; while a run
still waits in the queue, the schedule skips new ones, so a run longer than
the interval does not pile up a backlog. Each run fetches a fresh client
credentials token. The Sidekiq process must be running; the schedule shows
under the Cron tab of `/admin/sidekiq`. The job needs import credentials
(`MP_IMPORT_TOKEN`, or `IMPORT_CLIENT_ID` and `IMPORT_CLIENT_SECRET`),
otherwise every run fails.

## Run

To start web application in development mode (with auto refresh capability when
css/js files change) use following command:

```shell
./bin/server
```

It uses foreman and start processes defined in `Procfile.dev`.
Script also checks if [overmind](https://github.com/DarthSim/overmind)
is present in the classpath and uses it instead of `foreman`.
`overmind` is more advanced than `foreman` and plays nicely with e.g. `byebug`.

> Currently there is a problem with stopping overmind process when sidekiq is
> used in versions
> [2.1.1 and 2.1.0](https://github.com/DarthSim/overmind/issues/76) -
> use `2.0.3` instead.

By default application should start on [http://localhost:5000](). You can change
port by setting [env variable](#environmental-variables) `PORT`.
You also need to run postgresql,
Elasticsearch and Redis in the [background](#docker-compose) before starting the
application server.

## Docker compose

Docker compose manages the background services of development: postgresql,
Elasticsearch, Redis and ActiveMQ Artemis. The service containers are named
`db`, `el`, `redis` and `active_mq`. Inspect the `docker-compose.yml` file
for their configuration.

- postgresql stores the data,
- Elasticsearch serves the full text resource search,
- Redis passes state to sidekiq (background jobs),
- ActiveMQ Artemis is the STOMP broker of the JMS integration.

`docker-compose.yml` uses arm64 images (Apple silicon). On an x64 host, use
`docker-compose-x64.yml`: add `-f docker-compose-x64.yml` to each command
below.

To run all the services at once `$ docker compose up -d` (remove `-d` to run in foreground).
You can later inspect logs `$ docker compose logs`.
Lastly, to remove the containers (with data)
`$ docker compose down -v` (remove `-v` not to remove DB data).

To run specific service `<serv>` in foreground `$ docker compose up <serv>`.
To stop it `$ docker compose stop <serv>`,
and to remove its state: `$ docker compose rm <serv>`

## Local deployment

`lib/versions/deploy-local.sh` deploys one variant with docker compose: the
instance and, for pl and marketplace, its discovery hub, with localhost URLs
and the compose files of the staging deploy.

By default the instance runs the development environment on the working
tree: Rails reloads a code change on the next request, and the watchers
build the js and the css on change. `restart` applies a change of Gemfile,
package.json or an initializer. With `--production` the instance runs the
production images of the staging deploy, built from the working tree. The
hub always runs its production images, built from the hub checkouts next to
this repository (pl-discovery-hub, eosc-search-service, transform-service
and the commons repositories); `--clone` clones a missing checkout there.

The first start builds the dependency image and installs the development
gems and node modules into the volumes, which takes several minutes; the
next starts are fast. Watch the containers with
`./lib/versions/deploy-local.sh logs <variant>`, or the hub containers with
`logs --no-instance <variant>`. The mode supplies the compose files and
their variables, thus the services always resolve; a plain
`docker compose -p mp-local-<variant> logs -f` also works while the
containers run.

One run without flags sets up everything of one variant at once: the
instance, its discovery hub (pl and marketplace only) and the seed of the
database and of Solr. Flags deploy the applications separately:

```shell
./lib/versions/deploy-local.sh pl                   # everything of pl at once
./lib/versions/deploy-local.sh restart pl           # apply a Gemfile or initializer change
./lib/versions/deploy-local.sh --production pl      # the staging images, built from the tree
./lib/versions/deploy-local.sh --no-hub pl          # the instance only
./lib/versions/deploy-local.sh --no-instance pl     # the hub only
./lib/versions/deploy-local.sh --no-transform pl    # the hub without the transform services
./lib/versions/deploy-local.sh seed pl              # full load of Solr again
./lib/versions/deploy-local.sh down pl              # remove the containers of pl, keep the data
./lib/versions/deploy-local.sh down --volumes pl    # remove everything of pl
```

The ports follow the slot of the variant (pl 16, whitelabel 17,
marketplace 18): the instance answers on `http://localhost:30<slot>` and the
hub on `http://localhost:32<slot>`. The header of the script documents the
layout under `tmp/local-deploy`: the env files that the script writes on the
first run, and the optional database dump and media seed. An `up` keeps a
database that exists; a `down` keeps it and only `down --volumes` removes it.

In the development environment the instance reads `.env` of this checkout.
With `AUTH_MOCK=true` the route `GET /users/login` signs a user in without
Check-in, for example
`http://localhost:3018/users/login?email=dev@example.org&password=x&first_name=Dev&last_name=User&roles[]=admin&roles[]=coordinator`.
The Check-in settings of an instance come from `marketplace-<variant>.env`,
which has precedence over `.env`; the script writes placeholders there for
marketplace and whitelabel. The coordinator token `MP_API_TOKEN` of
`tmp/local-deploy/hubs/<variant>.env` is necessary for the full load of Solr
only, not for the instance or the login; when it is empty or the instance
rejects it, the script creates the coordinator `local-deploy@localhost` in the
instance and fills it in.

The transform service fills the Solr of a hub from the marketplace API. The
first run with the transform services starts the first full load, which takes
a long time; the hub search stays incomplete until the load completes. Watch
the progress in the transform-worker log. Solr
keeps its data in a named volume, thus after the first full load an up with
`--no-transform` runs the hub without the transform services; `seed` starts
them again. The staging hub deploy script (`deploy-hubs.sh`) supports the
same `--no-transform` flag.
[lib/versions/deploy.md](lib/versions/deploy.md) describes the staging deploy
and the local deploy in detail.

## FriendlyId

Marketplace uses FriendlyId slugs made from a name of resource.
In case of deleted resources, which block friendly-looking slug,
if we want to have a published copy, its slug looks like this:
`some-slug-51daddab-9a34-406e-b1c4-87acea5572cb`
To unlock and assign friendly slugs for published resources run task:
`rake friendly_id:heal`

## JIRA

Marketplace is integrating with jira on a rather tight level.
For tests JIRA is mocked, and for normal
development connection from MP to JIRA is provided.
All fields and JIRA variables are stored
in encrypted credentials. The default project to which
issues are written is `EOSCSODEV`.
If you require backward communication from JIRA to your application
you can use reverse tunnel to connect WH
to your local application instance. To do so execute following command
(first make sure that your local instance of marketplace has been started already):

```shell
ssh -R <port_number - from 9001 to 9015>:
localhost:5000 <your_user>@docker-fid.grid.cyf-kr.edu.pl -N
```

If you can not connect, try different port -
it is possible that other developer connected
to this port and is blocking it.

## XGUS

Marketplace is integrated with xGUS Helpdesk.
All variables needed to establish a connection
to the test instance are stored in encrypted credentials.
To run integration test there is a need to type `rake xgus:check` in the console.
To run on different than test instance, there is a need do set [env variables](#environmental-variables):

- `MP_XGUS_USERNAME`
- `MP_XGUS_PASSWORD`
- `MP_XGUS_WSDL`

## ReCaptcha

ReCaptcha is now used in the ask resource question form.
To work it needs to set 2 [env variables](#environmental-variables):
`RECAPTCHA_SITE_KEY` and `RECAPTCHA_SECRET_KEY`.
For test, development and internal docker instances
values of these variables are stored in encrypted credentials.

## For Admins

If you are an admin, who wants to integrate production instance of JIRA go to
[JIRA integration manual](./docs/jira_integration.md) otherwise read on.

Additionally there is HD / Feedback mechanism implemented using JIRA collectors.
In order to enable it in production following environmental variable should be set:

- `JIRA_COLLECTOR_SCRIPTS`

This variable should be set to the address of script
(or scripts - space separated) which are generated when
configuring JIRA collector in JIRA instance.
Sample declaration of this variable can be as follows (for two scripts)

Note the space separating both scripts sources

```shell
JIRA_COLLECTOR_SCRIPTS="https://jira.example.com/s/xxx-CDN/xx/00/xxx/x.x.x.x/_/download/batch/
com.atlassian.plugins.jquery:jquery/com.atlassian.plugins.jquery:jquery.js?collectorId=00000
https://jira.example.com/s/xxx/xxx/0/xxx/x.x.x/_/download/batch/
com.atlassian.jira.collector.plugin.jira-issue-collector-plugin:issuecollector/
com.atlassian.jira.collector.plugin.jira-issue-collector-plugin:issuecollector.js?locale=en-UK&collectorId=yyyyy"
```

## User Roles and Access Levels

The system uses three user roles:

- **Administrator (`admin`)**
- **Coordinator (`coordinator`)**
- **Executive (`executive`)**

Roles are defined in [`app/models/user.rb`](app/models/user.rb) using the
[role_model](https://github.com/martinrehfeld/role_model) gem and stored in
the `users.roles_mask` column. Each role has a numeric value assigned to it.
These values are used internally by the system to keep track of which roles
a user has.

### How do the numeric values work?

Each role is assigned a different value:

| Role                        | Value |
| --------------------------- | ----: |
| Administrator (`admin`)     |     1 |
| Coordinator (`coordinator`) |     2 |
| Executive (`executive`)     |     4 |

The values are powers of two. This allows multiple roles to be combined into
a single value.

For example:

- `1` → Administrator
- `2` → Coordinator
- `4` → Executive
- `3` → Administrator + Coordinator (`1 + 2`)
- `5` → Administrator + Executive (`1 + 4`)
- `6` → Coordinator + Executive (`2 + 4`)
- `7` → Administrator + Coordinator + Executive (`1 + 2 + 4`)

#### Example

If a user has the value **5**, this means that they have:

**Administrator (1) + Executive (4) = 5**

There is no separate "role 5". The value simply represents a combination of
two roles.

### Important: Do not change the order of the roles

The numeric values are based on the order in which the roles are defined.

The current order is:

`admin → coordinator → executive`

This order should **not be changed** once the system is in use.

If a new role needs to be added in the future, it should be added **after the
existing roles**, rather than inserted between them.

This ensures that the numeric values already stored for existing users
continue to represent the same roles.

### How should roles be understood?

In everyday use, there is no need to work with the numeric values. Users
should simply be described by their roles.

For example:

> The user is an **Administrator and Coordinator**.

Internally, the system stores this combination as the value **3**, but the
important information for users is that they have the **Administrator** and
**Coordinator** roles.

The numeric values are an internal mechanism for storing role combinations,
not additional levels of access.

## Observability

The [Observability manual](./docs/observability.md) describes the log
entries, the traces, the query performance and the error tracking, and the
setup of an instance.

| Signal | Variable |
| --- | --- |
| Log entries, one JSON object for each entry | Always on, in each environment. By default the entries go to the log file `log/<environment>.jsonl`, with rotation. `RAILS_LOG_TO_STDOUT=true` sends the entries to the output of the process, for a log collector. |
| Traces to an OTLP collector | `OTEL_EXPORTER_OTLP_ENDPOINT` |
| Errors to a Sentry server | `SENTRY_DSN` |

Each signal has its own variable, and no signal needs a different signal. An
instance can use Sentry without Grafana, and Grafana without Sentry: see
[Sentry without Grafana, Grafana without Sentry](./docs/observability.md#sentry-without-grafana-grafana-without-sentry).
For each of the three variables, an empty value or `false` is equal to no
variable.

A local run keeps `OTEL_EXPORTER_OTLP_ENDPOINT` and `SENTRY_DSN` unset.

### Sentry integration

The Sentry integration is on in every environment that has the DSN of a
Sentry project in `SENTRY_DSN`. The section
[Error tracking](./docs/observability.md#error-tracking) of the manual gives
the tags, the environment and the release of the events.

## Matomo

Every variant can send statistics to a Matomo site of its own. Matomo is off
by default in every Rails environment, test and e2e included; with it off the
pages contain nothing of Matomo. With `MP_MATOMO_ENABLED=true` the browser
(`app/javascript/app/matomo.js`) sends, without cookies:

- one page view per Turbo navigation, with its URL, title and referrer;
- one View event on each Service (including Datasource), Provider and Bundle
  detail page: `Service/View/<PID>`, `Provider/View/<PID>` and
  `Bundle/View/<service PID>:<bundle iid>`. Sub-pages, such as a service's
  offers list, and deployable service pages send none;
- clicks on links to other sites, as outlinks.

| Variable | Description | Default | Required |
| --- | --- | --- | --- |
| `MP_MATOMO_ENABLED` | Set to `true` to turn the tracking on | `false` | No |
| `MP_MATOMO_URL` | Absolute URL of the Matomo server, without a query or fragment, for example `https://matomo.example.org/`. A protocol-relative URL (`//host/`) is rejected. Use `https`: browsers block an `http` tracker on an `https` page, and with `MP_MATOMO_TOKEN_AUTH` set the application refuses to boot with an `http` URL, except on this host (`localhost`, `127.0.0.1`, `::1`) for local development | - | When enabled |
| `MP_MATOMO_SITE_ID` | ID of the Matomo site of this Node, a positive whole number. There is no default, so the traffic of a Node never lands in another Node's site | - | When enabled |
| `MP_MATOMO_TOKEN_AUTH` | View-only token of the Node's reporting user. Only the view sync uses it: the server sends it to Matomo to read Views back, never to the browser. The tracking works without it | - | No |
| `MP_MATOMO_SYNC_CRON` | Cron schedule of the view sync; set it after the daily archiving of the Matomo server | `15 2 * * *` | No |

When `MP_MATOMO_ENABLED` is `true` and `MP_MATOMO_URL` or
`MP_MATOMO_SITE_ID` is missing or invalid, the application refuses to boot
and names the variable. Only `Matomo::Configuration`
(`lib/matomo/configuration.rb`) reads these variables.

### View sync

The `usage_counts_views` that ESS returns for services, offers, providers
and bundles come from Matomo. Every night, at `MP_MATOMO_SYNC_CRON`, the
`Matomo::SyncViewsJob` cron job reads the View events of the last three
days from Matomo into the `view_statistics` table, with one row per service,
provider or bundle and day. It then sets the `usage_counts_views` of each
service, provider and bundle to the sum of its Views, or `0` without any,
and copies each service's total onto its offers. Last, it recomputes the
`popularity_ratio` that orders the home page's popular services: 1000 × (the
service's share of all service Views + its share of all project items).
Each run upserts the same days again, so retries and re-runs give the same
numbers. Runs, nightly or backfill, wait for each other, so they never
interleave.

- The job runs only with `MP_MATOMO_ENABLED=true`; without it there is no
  cron entry. Without `MP_MATOMO_TOKEN_AUTH` it logs a warning and does
  nothing, and the backfill task below stops with a message; the tracking
  works without the token.
- Create the token for a Matomo user with the *View* role on the Node's site
  only: the sync only reads reports. The server sends the token to Matomo in
  the body of a POST request, never in a URL, and never to the browser.
- The sync reads the standard Events report (`Events.getName`) without a
  segment, so the Matomo site needs no pre-processed segments. Run Matomo's
  archiving (`core:archive`) from cron, and set `MP_MATOMO_SYNC_CRON` to run
  after it.
- Matomo keeps 500 event names a day per report by default, counting the
  names of every event, not only of Views, and groups the others under
  "Others", whose Views the sync can't count. A Node with more event names a
  day should raise `datatable_archiving_maximum_rows_events` in Matomo's
  `config.ini.php`. That doesn't change the reports Matomo has already
  archived. To recover the Views of those days, check that Matomo still has
  their raw data (unless it's set to delete old raw data, it does),
  invalidate and rebuild their reports, then run the backfill below over the
  same days:

  ```shell
  ./console core:invalidate-report-data \
    --dates=2026-01-01,2026-01-31 --sites=<site ID>
  ./console core:archive
  ```

- The sync logs and skips event names that match no record, such as the PID
  of a service removed from this Node.
- When a sync fails, Sidekiq retries it over the same days, also on a later
  day. To fill in older days, for example after a Matomo outage longer than
  Sidekiq's retries, run the same sync over an explicit date range:

  ```shell
  bin/rails "matomo:sync_views[2026-01-01,2026-01-31]"
  ```

  The sync adds and updates rows but never deletes them, so a service,
  provider or bundle that drops out of a day's report, for example after its
  data was deleted in Matomo, keeps its old Views. Before a backfill over
  such days, delete their rows in `bin/rails console`:

  ```ruby
  ViewStatistic.where(date: "2026-01-01".."2026-01-31").delete_all
  ```

### Local Matomo

`docker-compose-matomo.yml` runs a Matomo (5.14.2) with its database on
[http://localhost:8080](http://localhost:8080):

```shell
docker compose -f docker-compose-matomo.yml up -d
```

1. Open [http://localhost:8080](http://localhost:8080) and follow the install
   wizard. The database server is `db`, the login `matomo`, the password
   `password` and the database `matomo`.
1. Add the first website with the URL `http://localhost:5000` (the
   application's `PORT`). Note its site ID (the wizard's first site is `1`).
1. Add to `.env` and restart the application:

   ```shell
   MP_MATOMO_ENABLED=true
   MP_MATOMO_URL=http://localhost:8080/
   MP_MATOMO_SITE_ID=1
   ```

1. For the view sync, create a token with view access only: in
   Administration → System → Users invite a user with the *View* role on the
   site (copy the invite link, the local Matomo sends no mail), accept the
   invitation, and as that user create a token in Administration → Personal →
   Security → Auth tokens. Set it as `MP_MATOMO_TOKEN_AUTH` in `.env`.

Open a service, a provider and a bundle page, then check Visitors → Visits
Log (one visit with its page views and View events) and Behaviour → Events.
The `cron` service archives the reports every 5 minutes. The browser keeps
no Matomo cookies. To read the Views back without waiting for the night, run
`bin/rails runner "Matomo::SyncViewsJob.perform_now"`. Tests never need this Matomo: `.env.test` sets
`MP_MATOMO_ENABLED=false`, also over a `.env` that turns it on.

## Credits

Users can pay for Orders with Credits. Credits are off by default on every
variant. With `CREDITS_ENABLED=true`, a user's first signed-in request
starts their Credit period and gives them the Automatic credits, and "My
credits" (`/credits`) shows the balance and the history of the user's Credits.
pl and whitelabel link to it from their own user menus. On marketplace, the
User tab of the EOSC Commons header is to link to it; the header is maintained
outside this repository. With Credits off, the links and the page are gone and
no balance is created.

Coordinators manage Credits on the "Credits" page of the backoffice
(`/backoffice/credits`): they find a user by email and make a Credit
adjustment with a reason. An addition becomes Added credits, which don't
expire; a deduction takes Added credits first, then Automatic credits, and
can't be larger than the balance. Credits can be added to a user who hasn't
visited yet, without starting their Credit period. The user sees each Credit
adjustment and its reason on "My credits"; coordinators also see who made it.
Admins, executives and data administrators who aren't coordinators can't open
the page. With Credits off, the page and its link are gone.

A provider sets the Credit price of an Offer in the "Credits" section of the
Offer form's "Order Parameters" step, in the backoffice or on the ordering
configuration page; the shorter form of a Service with one Offer has the same
field. The price is optional and, if given, a whole number above zero. Only an
Offer of a Service or Datasource ordered through the Marketplace (order
required and internal) keeps a price: saving any other Offer clears it. The
Service page shows each price, also to signed-out visitors. The public Offer
API and the search export leave the price out. With Credits off, the field and
the prices are hidden and saving the form keeps an existing price.

The order summary of an Offer with a price shows the price and the user's
balance. Placing the Order takes the price at that moment, Automatic credits
first, then Added credits, in the database transaction that creates the Order.
With too few Credits no Order is created and the summary says why. If the price
changed after the summary was shown, the summary is shown again with the new
price. "My credits" lists each charge with its resource and the Offer's
category. A later change of the price leaves earlier charges as they are.
A bundle costs the total of the prices of its main Offer and its bundled
Offers; an Offer that has no price or can't have one adds nothing. The Service
page and the order summary show the total. The balance must cover the total,
and each Order of the bundle is charged its own price, as a charge of its own
on "My credits". If any Order of the bundle can't be placed or paid for, none
is placed and nothing is charged. With Credits off, Orders are free.

When an Order becomes rejected, through JIRA, the OMS API or a failed
deployment, its Credits are refunded in the same database transaction. Each
Order of a bundle is refunded on its own. Added credits go back as Added
credits; Automatic credits go back only if the Order was charged in the
current Credit period, which is renewed first if it has ended. An Order is
refunded at most once, even if it is reopened and rejected again, and a
reopened Order isn't charged again. An Order that was ever closed isn't
refunded, even if it was reopened. Refunds still happen while Credits are off,
without renewing an ended Credit period, so only its Added credits return. "My
credits" lists each refund with its resource, and "Credits used in this
period" subtracts refunds of the period's charges.

No scheduled job renews Credits. When a Credit period has ended, the next use
of the balance (a signed-in request, an Order or a Credit adjustment)
expires the unspent Automatic credits, grants new ones and keeps the Added
credits. Credit periods follow on from each other: a user who comes back after
missing several gets the current one only. A change to `CREDITS_GRANT_AMOUNT`
or `CREDITS_PERIOD_DAYS` takes effect from each user's next Credit period.
Nothing renews while Credits are off.

| Variable | Description | Default | Required |
| --- | --- | --- | --- |
| `CREDITS_ENABLED` | Set to `true` to turn Credits on | `false` | No |
| `CREDITS_GRANT_AMOUNT` | Automatic credits each user receives for a Credit period, a whole number of at least 0 | `1000` | No |
| `CREDITS_PERIOD_DAYS` | Length of a Credit period in days, a whole number of at least 1 | `90` | No |

When `CREDITS_GRANT_AMOUNT` or `CREDITS_PERIOD_DAYS` is not a whole number in
its range, the application refuses to boot and names the variable. Only
`Credits::Configuration` (`lib/credits/configuration.rb`) reads these
variables.

## Environmental variables

This project can be customized via numerous environmental variables.
To make storing them a little easier `dotenv` gem has been employed.
You can read documentation [here](https://github.com/bkeepers/dotenv).

You can store your env variables in `.env` file in the root of the project.
You can then access them in ruby code via:

```ruby
ENV[VAR]
```

We are currently using the following ENV variables:

- `MARKETPLACE_VARIANT` (Optional) - the deployment variant of this process:
  `marketplace` (default), `pl` or `whitelabel`
  (see [Deployment variants](#deployment-variants))
- `CUSTOMIZATION_PATH` (Optional) - absolute path of the directory with the
  views, texts and other frontend files of the node. The files have priority
  over the frontend of the variant (see
  [Views, locales and scss customization](#views-locales-and-scss-customization))
- `MP_VERSION` (Optional) - the application's version
  (default taken from the file `./VERSION`)
- `PORT` (Optional) - http server port (default 5000)
- `PUMA_KILLER_ENABLE` (Optional) - `true` turns on the worker killer of
  Puma (`config/puma.rb`). Without the variable, with an empty value or with
  `false`, the worker killer is off.
- ENV variables connected to the Checkin integration are described in the
  [Checkin section](#checkin)
- ENV variables connected to the ADM integration are described in the
  [ADM deployments section](#adm-deployments)
- ENV variables connected to the Matomo integration are described in the
  [Matomo section](#matomo)
- ENV variables connected to the log entries, the tracing and the error
  tracking are described in the
  [Observability manual](./docs/observability.md#variables)
- `ROOT_URL` (Optional) - root application URL (default
  `http://localhost:#{ENV["PORT"] || 3000}` (when foreman is used to start
  application 5000 ENV variable is set)
- `ELASTICSEARCH_URL` - elasticsearch url
- `RECOMMENDER_HOST` - address of the recommender system. For example: `http://127.0.0.1:5001`
- `RECOMMENDATION_ENGINE` - the name of the engine that
  is requested to serve recommendations when a request
  from MP is sent to the RS `/recommendations` endpoint.
  We currently support RL and NCF.
- `STORAGE_DIR` - active storage local dir (default set to
  `RAILS_ROOT/storage`)
- `S3_STORAGE` - set true to change ActiveStorage to S3
- `S3_BUCKET` - active storage S3 bucket
- `S3_ENDPOINT` - active storage S3 endpoint
- `S3_ACCESS_KEY_ID` - active storage S3 access key
- `S3_SECRET_ACCESS_KEY` - active storage S3 secret access key
- `SMTP_ADDRESS` - smtp mail server address (the misspelled `SMPT_ADDRESS` still works)
- `SMTP_USERNAME` - smtp user name or email address (or `SMPT_USERNAME`)
- `SMTP_PASSWORD` - smtp password (or `SMPT_PASSWORD`)
- `SMTP_PORT` (Optional) - smtp port (default `587`)
- `SMTP_AUTHENTICATION` (Optional) - smtp authentication method (default `plain`)
- `SMTP_STARTTLS` (Optional) - turn on automatic STARTTLS; only the exact value `true` turns it on (default `true`)
- `FROM_EMAIL` (Optional) - full email sender, including the name (default `from@example.com`;
  `EOSC PL <eosc-noreply@eosc.pl>` under `MARKETPLACE_VARIANT=pl`)
- `MP_HELPDESK_EMAIL` (Optional) - helpdesk address used for replies and "Contact helpdesk" links
  in the provider onboarding emails of pl (default `helpdesk@eosc.pl`)
- `MAIL_LOGO_PATH` (Optional) - logo shown in the email header, absolute or relative to the application root
  (for example `customization/pl/images/eoscpl-email-logo.png`); no logo is shown when blank (default)
- `PORTAL_BASE_URL` - portal base URL used to generate footer and other static
  links to EOSC portal
- `PROVIDERS_DASHBOARD_URL` - Provider's Dashboard URL
  used to create links to the provider's dashboard
- `USER_DASHBOARD_URL` User Dashboard URL for links
  in the landing page. Default is `https://my.eosc-portal.eu/`
- `ASSET_HOST` and `ASSET_PROTOCOL` - assets mailer config is mandatory
  (e.g. ASSET_HOST = marketplace.eosc-portal.eu/ and ASSET_PROTOCOL = https )
- `RATE_AFTER_PERIOD` - number of days after which user
  can rate resource (default is set to 90 days)
- `ATTRIBUTES_DOCS_URL` - offer attributes definition documentation (external link)
- `AUTOLOGIN_DOMAIN` - parent domain in which the autologin
  scheme should work (see [autologin](#autologin-across-eosc-portaleu-domains))
- `EOSC_COMMONS_ENV` - EOSC commons environment type enum: 'production'/'development'
- `EOSC_COMMONS_BASE_URL` \- EOSC commons base URL: s3 instance + bucket
- `EOSC_HELPDESK_FORM_URL` - Customizable link to the helpdesk form (default provided)
- ENV Variables connected to JIRA integration
  are described in [JIRA integration manual](./docs/jira_integration.md)
- `MP_STOMP_CLIENT_NAME` (Optional) - stomp client name (default `MPClient`)
- `MP_STOMP_LOGIN` (Optional) - stomp client login (default from `credentials.stomp.login`)
- `MP_STOMP_PASS` (Optional) - stomp client password (default from `credentials.stomp.password`)
- `MP_STOMP_HOST` (Optional) - stomp client host (default from `credentials.stomp.host`)
- `MP_STOMP_DESTINATION` (Optional) - stomp client destination (default from `credentials.stomp.subscriber.destination`)
- `MP_STOMP_SSL` (Optional) - stomp connection SSL (default `false`)
- `MP_STOMP_PUBLISHER_ENABLED` (Optional) -
  turn on publishing with JMS if set to `true` (default `false`)
- `MP_STOMP_PUBLISHER_TOPIC` (Optional) -
  topic of a new message to be published (default `credentials.stomp.publisher.topic`)
- `MP_STOMP_PUBLISHER_MP_DB_EVENTS_TOPIC` (Optional) -
  topic for publishing database create, update and destroy events (default `mp_db_events`)
- `MP_STOMP_PUBLISHER_USER_ACTIONS_TOPIC` (Optional) -
  topic for publishing user actions events(default `user_actions`)
- `MP_ENABLE_EXTERNAL_SEARCH` - should be set to `1`
  if external search is used. If set top bars will be replaced
- `SEARCH_SERVICE_BASE_URL` - default: `https://search.marketplace.eosc-portal.eu`
- `USER_ACTIONS_TARGET` (Optional) - target to which user_actions
  should be published (options: `all, recommender, databus`) (default `all`)
      - For the `databus` target to work you must also
        enable JMS publishing, i.e. set `MP_STOMP_PUBLISHER_ENABLED=true`.
- `ESS_UPDATE_ENABLED` (Optional) - turn on updating ESS
  if set to `true` (default `false`)
- `ESS_UPDATE_URL` (Optional) - URL to which service
  updates will be sent (default `http://localhost:8983/solr/marketplace/update`)
- `ESS_UPDATE_TIMEOUT` (Optional) - ESS update HTTP
  client timeout in seconds (default `1`)
- `ESS_RESOURCE_CACHE_TTL` (Optional) - TTL for caching resources
  for `ess/` API endpoints (default `60` (seconds))
- **Provider importer**
      - `IMPORTER_AAI_BASE_URL` (Optional) - Base URL used to generate
        access token from a refresh token (default `ENV["CHECKIN_HOST"]` or "aai.eosc-portal.eu")
      - `IMPORTER_AAI_REFRESH_TOKEN` - The refresh token
        generated for specific instance of AAI
      - `IMPORTER_AAI_CLIENT_ID` (Optional) - The client id for the generated
        refresh token (default `ENV["CHECKIN_IDENTIFIER"]`
        or `Rails.application.credentials.checkin[:identifier]`)
      - `AUTO_IMPORT_ALL_ENABLED` (Optional, `whitelabel` only) - set to
        `true` to run `import:all` on a schedule with sidekiq-cron (default
        `false`); the other variants ignore `true` and log a warning
      - `AUTO_IMPORT_ALL_CRON` (Optional) - cron schedule of the import
        (default `*/3 * * * *`, every 3 minutes)

### Linting and code formatting

We use a specifically configured Rubocop (with rubocop-rails and
rubocop-rspec), inspect `.rubocop.yml` for specifics.

To run rubocop manually `$ bundle exec rubocop`, add `-a` to autocorrect
offenses that support it.

To run haml-lint manually `$ haml-lint --exclude 'lib/**/*.haml'`.

To run brakeman manually (in interactive mode) `$ brakeman -I`.

## Designing UI without dedicated controller

If there is no view yet implemented than still designing team can play around
and create `haml`, `scss`, `js` for this view. For this purpose `designsystem`
section is created. It is available **ONLY** in development mode. The URL is
`/designsystem/:file`, where `:file` is the name of the view created in
`app/views/designsystem` directory. For example `/designsystem/profile` URL will
render `app/views/designsystem/profile.html.haml` file.

Since this is only for development there is no security and template
existence checks.

## Database

In general, [docker compose](#docker-compose) correctly manages DB permissions.
Nevertheless, if using a direct postgresql install
or you want to use socket communication, than the below info may
be useful.

To setup development and test databases,
you need to have a proper postgres role defined:

```shell
<your_system_username>:~$ sudo -u postgres -i
postgres:~$ psql
postgres=# CREATE ROLE <your_system_username>
  PASSWORD <your_system_password> SUPERUSER CREATEDB LOGIN;
```

You may configure the application to use
pure rails database configuration in development and
test environments (sockets and database login the same as your system login).
You can customize it by using environment variables:

- `MP_DATABASE_HOST` - PostgreSQL database host
- `MP_DATABASE_USERNAME` - PostgreSQL database username
- `MP_DATABASE_PASSWORD` - PostgreSQL database password

## Tag healing

There's created task for healing case of tags.
Fill `HEAL_TAG_LIST` environment variable like below:

`HEAL_TAG_LIST="EOSC::Jupyter Notebook,EOSC::Galaxy Workflow,EOSC::Twitter Data"`

and run `rake viewable:heal_tags` to change case of letters to input.
If you don't fill this variable, the task runs
on the default discovered defective tags.

## SOLR dumps

You can use a rake task `ess:dump[#{collections}]` to get data in
`#{collection}.json` prepared for SOLR-Transformation API/script.
Possible options:

- all
- providers
- services
- datasources
- offers
- bundles

E.g. call `rake ess:dump[all]` to return all collections,
`rake ess:dump[providers]` will generate file providers.json,
and `rake ess:dump[services offers]` creates services.json and offers.json

## SOLR Live connection

Set ENV variable `ESS_UPDATE_ENABLED` to `true`
to enable live update objects to the SOLR transformation service.
To get it working set also `ESS_UPDATE_URL`.

## Data To SOLR REST API

There are endpoints for getting data to SOLR transformation service.
Data is accessible via the path:
`api/v1/ess/{{ collection }}`
where the collection can be:

- services
- datasources
- providers
- offers
- bundles

There is a possibility to get object by id,
and in case of service/datasource/provider by slug or pid
just by add `/{{ id }}` to path,
eg. `/api/v1/ess/services/egi-cloud-compute`

You can test endpoints in the mp swagger

NOTICE!
To get the data you have to login
or authenticate via the user's access_token
with `coordinator` role

## Project item counters repair

To recount `project_items_count` on services, offers and bundles, run

```shell
rake project_items:repair_counts
```

## Service opinion counters repair

`service_opinion_count` and `rating` of a service are counted from its
opinions each time one is saved. To recount them on every service and
datasource, for example once after upgrading from a version that added 1 to
the stored count instead, run

```shell
rake service_opinions:repair_counts
```

It logs each service's old and new values.

## OpenAPI docs

Marketplace is using OpenAPI documentation
standard([swagger](https://swagger.io/)). To do this we are using `rswag` gem.
To check API documentation go to `/api-docs`.

The docs are generated from specs (`/spec/requests/api/{api_version}`).
There is a special DSL <https://github.com/rswag/rswag>
for writing specs in OpenAPI fashion.

When you write/change api specs run:

```shell
./bin/rails rswag
```

...to generate and deploy new swagger docs (no server restart required).

The same command writes `swagger/v1/spec.json`.
This file has all the API documents in one OpenAPI document with no references to other files.
The application serves the file at `/api_docs/swagger/v1/spec.json`.
After a change in a schema file only, run `./bin/rails openapi:bundle` to write the file again.

You can also customize OpenAPI metadata (such as default port,
authentication scheme etc.) in `spec/swagger_helper.rb`

## Statistics API

The Resource Catalogue (RC) reads the statistics of each Service of a Node,
Datasources included, by PID:

```text
GET /api/v1/statistics/services/{pid}?start_date=2027-01-01&interval=week
GET /api/v1/statistics/services?from_id=0&limit=100&pid[]=…&pid[]=…&start_date=…&end_date=…&interval=…
X-User-Token: <token>
```

It returns `offers_count`, `service_opinion_count`, `project_items_count`,
`usage_counts_views`, `usage_counts_unique_views` and
`usage_counts_downloads`. `usage_counts_downloads` counts Orders.
`usage_counts_unique_views`, which ESS doesn't send, counts the visits with
at least one View of the Service: visits, not people, as tracking is
cookieless. `usage_counts_views` and `usage_counts_unique_views` are `null`
while the Node doesn't sync Views from Matomo (`MP_MATOMO_ENABLED` or
`MP_MATOMO_TOKEN_AUTH` not set, see [Matomo](#matomo)).
The OpenAPI document is `/api_docs/swagger/v1/statistics_swagger.json`.

Without dates, the figures are all-time, the same as ESS sends. With
`start_date`, `end_date` or both, as `YYYY-MM-DD`, they count what happened
from the first through the last day, both included, in UTC:

- Project items and Orders by the Project item's creation, Opinions by
  their own, and Views and unique views by the day they were synced for;
- `offers_count` stays the current number;
- Views and unique views are `null` for a range that ends before the first
  day for which the Node has synced Views of any record, and for any range
  while it has synced none.

With `interval`, `day`, `week`, `month` or `year`, each Service also gets a
`series`: one entry per period, oldest first, with `period_start` and the
figures but `offers_count`, counted by the same rules. The top-level figures
stay the totals of the range. Without `interval`, there is no `series`.

- Periods follow the calendar, with weeks from Monday. The first starts on
  `start_date`: by month from 2027-01-15, the periods start on 2027-01-15,
  2027-02-01 and so on.
- The last period ends on `end_date` or today, in UTC, whichever is earlier;
  `end_date` defaults to today. A range entirely in the future has an empty
  `series`.
- Periods without activity are included, with zeros. Views and unique views
  are `null` in a period that ends before the first day for which the Node
  has synced Views; the period that contains that day has numbers.
- On the list endpoint, every Service has the same periods.

A blank value counts as missing. These get a `400` naming the parameter: a
malformed date, an `end_date` before the `start_date`, an unknown
`interval`, an `interval` without `start_date`, and, with `interval`, more
than 366 periods, not counting the days after today, or a `limit` above 100.
Without `interval`, the `limit` maximum stays 1000. Mind these limits of the
data:

- Views are complete up to yesterday, as the view sync runs at night; the
  other figures are live.
- Days that a failed sync missed show `0` Views until they are backfilled.
- A day of Views is a day in the Matomo site's time zone; the other figures
  use UTC.
- Deleting a user or Project deletes its Project items, so past counts can
  fall.

The API works the same on every variant, with nothing to configure. Any
valid user token reads it; no role is needed.

### Give the Resource Catalogue access

1. In `bin/rails console`, create a user for RC. Give it a `uid` that no
   Check-in identity has. On `pl`, leave `uid` out:

   ```ruby
   user = User.create!(
     first_name: "Resource",
     last_name: "Catalogue",
     email: "resource-catalogue@example.org",
     uid: "resource-catalogue-#{SecureRandom.uuid}"
   )
   ```

2. Print its token:

   ```ruby
   puts user.authentication_token
   ```

3. Hand the token to RC.

Until now RC has read ESS, which needs the `coordinator` role. Once RC
confirms it reads the Statistics API, remove the role from its user, so
the token reads statistics and nothing else:

```ruby
user = User.find_by!(email: "resource-catalogue@example.org")
user.roles = user.roles.to_a - [:coordinator]
user.save!
```

## Views, locales and scss customization

A node can replace views, texts and other frontend files without a change of
this repository. The [env variable](#environmental-variables)
`CUSTOMIZATION_PATH` gives the absolute path of the directory with the files of
the node. Each part of the directory is optional:

```shell
/my/customization/dir
  - views               # over app/views
  - config/locales      # added to config/locales
  - config/breadcrumbs  # added to config/breadcrumbs
  - locale              # instead of locale (gettext)
  - javascript          # over app/javascript, at build time
  - stylesheets         # over app/assets/stylesheets, at build time
  - images              # over app/assets/images, at build time
```

For each file, the application looks first in the directory of the node, then
in the frontend of the [deployment variant](#deployment-variants)
(`customization/<variant>`), then in the repository.

The application reads the views, the texts and the breadcrumbs at boot. A node
can thus mount them into a published image. The JavaScript, the stylesheets and
the images are in the assets of the image, and a mount does not change them.

Restart the application after a change in the directory.

[docs/customization.md](docs/customization.md) gives the procedure for a
published image, the rules of each part and the troubleshooting.

## OG meta_tags

There are set default OG tags but you can use
following environmental variables to customize them:

- `MP_META_TITLE` - for custom `og:title`
- `MP_META_DESCRIPTION`- for custom `og:description`

## Recommender app integration

Marketplace is connected to an
[external app](https://github.com/cyfronet-fid/recommender-system)
which recommends services to users.

It needs the MP data to learn. The recommended way
to update recommender is via `/update` task:

```shell
./bin/rails recommender:update
```

It sends DB dump to recommender, starts training and reload agent.

If you want only sent a DB dump, use:

```shell
./bin/rails recommender:serialize_db
```

...to send the database dump to the recommender system.

If you want to save database dump to a json file, use:

```shell
./bin/rails recommender:serialize_db_to_file
```

## Rake tasks

### Adding Provider OMS

Task: `ordering_api:add_provider_oms`.

Arguments (envvars):

- `ARG_OMS_NAME`, for example `organization_x`,
  then the OMS will be called `Organization X OMS`
- `ARG_PROVIDER_PID`, the provider must exist for the task to succeed
- `ARG_AUTHENTICATION_TOKEN`, optional,
  the task will update the OMS admin's token to this value

The task will look create an OMS with `type=:provider_group`
that is associated with passed provider.
It will also create an admin user for the OMS,
setting its token if passed as argument.

If OMS already exists, then the task will append the provider to the OMS.

Example run:

```shell
rake ordering_api:add_provider_oms \
  ARG_OMS_NAME="extra_provider" \
  ARG_PROVIDER_PID="ep" \
  ARG_AUTHENTICATION_TOKEN="a_token"
```

### ESS updating

Task: `ess:reindex:all`.

The task clears the ESS core/collection and reindexes all the eligible services.

The operation runs synchronously, bypassing Sidekiq.

## Active Storage

Default ActiveStorage is set to :local with `STORAGE_DIR`
env variable (default set to `RAILS_ROOT/storage`).
You can change it in `production` and `development`
to S3-compatible resource by setting `S3_STORAGE`
[env variable](#environmental-variables).

To use S3 first, you need:

- `S3_STORAGE`
- `S3_ENDPOINT`
- `S3_BUCKET`
- s3:access_key_id credentials or in `S3_ACCESS_KEY_ID`
- s3:secret_access_key credentials or in `S3_SECRET_ACCESS_KEY`

Store s3 access and secret_access keys in encrypted credentials.
Set env variables and you should be able to run the app.

### Upload Local ActiveStorage to S3

To upload files registered in db from `local` to `S3` you need:

- working db with registered `local` files
- `S3_ENDPOINT`
- `S3_BUCKET`
- s3:access_key_id credentials or in `S3_ACCESS_KEY_ID`
- s3:secret_access_key credentials or in `S3_SECRET_ACCESS_KEY`

Task: `rake storage:upload_to_s3`

### Upload S3 ActiveStorage to S3

To upload files registered in db from `S3` to `local` you need:

- working db with registered `local` files
- `S3_ENDPOINT`
- `S3_BUCKET`
- s3:access_key_id credentials or in `S3_ACCESS_KEY_ID`
- s3:secret_access_key credentials or in `S3_SECRET_ACCESS_KEY`

Task: `rake storage:upload_to_local`

### Autologin across `.eosc-portal.eu` domains

We are using a simple scheme to implemented autologin across `.eosc-portal.eu` domains.
It's done via cookies - the user is redirected to `/user/auth/checkin`
through JS function call if certain conditions are met (see below)
(this should eventually be done
in [EOSC Commons](https://github.com/cyfronet-fid/eosc-portal-common) component).

2 cookies are being set or deleted respectively
to the Portal component or the Portal AAI session state:

- `eosc_logged_in` (value: `true`, domain: `.eosc.portal.eu`,
  expires: `<SAME AS AAI SESSION>`)
- `internal_session` (value: `true`, expires: `<SAME AS INTERNAL SESSION>`)

Basically the user is redirected `if eosc_logged_in && !internal_session`.

After the logout, both of the cookies are set to `false`.

For more info, click [here](https://docs.cyfronet.pl/pages/viewpage.action?spaceKey=FID&title=.eosc-portal.eu+domain+level+auto-login+%28SSO%29+research)

## ESS update, local integration

Start a local Solr instance by executing:

```shell
cd solr; docker compose up
```

It will set up a local instance with a single core `marketplace`.
The web interface should be accessible under <http://localhost:8983/solr/>
with the core available under "Core selector".
The core should be empty at this point.

Run a local instance of MP with `ESS_UPDATE_ENABLED=true` and seed it with data.
During the seeding the core should be populated,
to verify it's the case go to the "Query" section and execute
a query, or just run it directly with `GET <http://localhost:8983/solr/marketplace/select?q=*%3A*>`.

In case you didn't seed the DB and still want to propagate data
then run `rails ess:reindex:all` to reindex the service collection.
The effect should be analogous.

To verify updating the ESS entries, run the following
in the rails console and observe `q=id:16` Solr queries:

```ruby
Service.find(16).update!(status: :draft) # the entry should be removed
Service.find(16).update!(status: :published) # the entry should reappear
Service.find(16).update!(tagline: "foo bar") # the entry's tagline should update
```

## AMS subscriptions

Marketplace subscribes to topics on an external
[ARGO Messaging Service](https://argoeu.github.io/argo-messaging/) (a pub/sub
message broker) to receive create/update/delete events for resources managed
upstream (catalogues, datasources, deployable applications, interoperability
records, organisations/providers, services). A scheduled `Ams::SubscribeAllJob`
(sidekiq-cron) pulls pending messages for each subscription and dispatches
them to the matching import job, keeping Marketplace data in sync.

To configure this integration, set the following [env variables](#environmental-variables):

| Variable | Description | Default | Required |
| --- | --- | --- | --- |
| `AMS_BASE_URL` | Base URL of the ARGO Messaging Service host | - | Yes |
| `AMS_SUBSCRIPTION_PREFIX` | Prefix prepended to subscription names, used to distinguish this instance's subscriptions from others sharing the same AMS project | `mp` | No |
| `AMS_SUBSCRIPTIONS_PATH` | API path for subscriptions, e.g. `/v1/projects/<project>/subscriptions` | - | Yes |
| `AMS_TOPICS_PATH` | API path for topics, e.g. `/v1/projects/<project>/topics` | - | Yes |
| `AMS_TOKEN` | AMS API token, sent as the `x-api-key` header | - | Yes |
| `AMS_SUBSCRIBE_ALL_CRON` | Cron schedule for the subscribe-all job | `*/3 * * * *` | No |
| `AMS_SUBSCRIBE_ALL_ENABLED` | Set to `true` to enable the subscribe-all sidekiq-cron job. Unlike most optional variables here, this defaults to `false`, so the job does **not** run unless explicitly enabled | `false` | No |

## ADM deployments

Deployable services are deployed through the Application Deployment Manager
(ADM). When a user orders a deployable service, `DeployableService::DeploymentJob`
calls `Infrastructure::Deploy`, which registers an allocation on the default
cloud site and creates an ADM deployment of the service (its PID) with inputs
built from the TOSCA template defaults and the order parameters. ADM deploys
asynchronously: a scheduled `Infrastructure::StatePollingJob` (sidekiq-cron)
refreshes the deployment status, and once ADM reports it `configured` the
project item becomes ready with the deployment URL from the template outputs.
Destroying the infrastructure from the project page enqueues
`Infrastructure::DestroyJob`, which deletes the ADM deployment and closes the
project item.

ADM calls authenticate with an access token of an EGI AAI service account (not
EOSC Check-in). `Adm::AccessToken` uses a cached token, then `EGI_ACCESS_TOKEN`,
then a token refreshed with `EGI_REFRESH_ACCESS_TOKEN`, which it caches. The
settings are read from `config/adm.yml`.

To configure this integration, set the following [env variables](#environmental-variables):

| Variable | Description | Default | Required |
| --- | --- | --- | --- |
| `ADM_BASE_URL` | ADM API base URL, keep the trailing slash | `https://deploy.sandbox.eosc-beyond.eu/adim/` | No |
| `ADM_TIMEOUT` | Timeout of an ADM request, in seconds | `60` | No |
| `ADM_OPEN_TIMEOUT` | Timeout of opening a connection to ADM, in seconds | `10` | No |
| `ADM_DEFAULT_CLOUD` | Cloud site of new deployments, a key of `cloud_sites` in `config/adm.yml` | `IISAS-FedCloud` | No |
| `ADM_CLOUD_HOST` | OpenStack Keystone endpoint of the IISAS-FedCloud site | `https://cloud.ui.savba.sk:5000` | No |
| `ADM_CLOUD_DOMAIN` | OpenStack project ID of the IISAS-FedCloud site | see `config/adm.yml` | Yes |
| `EGI_REFRESH_ACCESS_TOKEN` | EGI AAI service account refresh token, exchanged for ADM access tokens | - | Yes, unless `EGI_ACCESS_TOKEN` is set |
| `EGI_ACCESS_TOKEN` | EGI AAI access token used as is instead of a refreshed one | - | No |
| `EGI_REFRESH_TOKEN_URL` | EGI AAI endpoint that exchanges the refresh token for an access token | `https://aai.egi.eu/auth/realms/egi/protocol/openid-connect/token` | No |
| `EGI_CLIENT_ID` | OAuth client ID the refresh token was issued for | `token-portal` | No |
| `EGI_TOKEN_CACHE_EXPIRY` | Minutes a refreshed access token stays cached | `50` | No |
| `INFRASTRUCTURE_POLLING_ENABLED` | Set to `true` to enable the deployment state polling sidekiq-cron job. It defaults to `false`, so deployments never become ready unless it is enabled | `false` | No |
| `INFRASTRUCTURE_POLLING_CRON` | Cron schedule of the deployment state polling job | `* * * * *` | No |

## Checkin

Marketplace authenticates users through an external EGI/EOSC Check-in
(Keycloak-based OpenID Connect) identity provider via Devise/OmniAuth.

When a signed-in user starts the order of a deployable service,
`Services::ChooseOffersController#check_vo_membership!` calls
`Checkin::CheckVoMembership`. `Checkin::CheckVoMembership` uses
`Checkin::Client` to refresh the access token of the user and to introspect
the token against Check-in. Only a member of the configured virtual
organisation (VO) can deploy a deployable service. The controller keeps the
refreshed tokens in the session. The controller redirects a user who is not a
VO member to a "become a member" URL. The order of a service has no VO
membership check.

To configure this integration, set the following [env variables](#environmental-variables):

| Variable | Description | Default | Required |
| --- | --- | --- | --- |
| `CHECKIN_HOST` | Check-in (Keycloak) host | - | Yes |
| `CHECKIN_ISSUER_URI` | OpenID Connect issuer URI used for endpoint discovery | - | Yes |
| `CHECKIN_IDENTIFIER` | OAuth client identifier registered with Check-in | - | Yes |
| `CHECKIN_SECRET` | OAuth client secret registered with Check-in | - | Yes |
| `REDIRECT_URI` | OAuth callback URL, e.g. `https://your-domain/users/auth/checkin/callback` | - | Yes |
| `VO_GROUP_NAME` | VO entitlement group a user must belong to (checked as `group:<VO_GROUP_NAME>`) to deploy a deployable service. If unset, every deployable service order is treated as misconfigured | - | Yes |
| `BECOME_VO_MEMBER_URL` | URL a user who isn't a VO member is redirected to so they can join. If unset, every deployable service order is treated as misconfigured | - | Yes |
| `CHECKIN_SCOPE` | Comma-separated OAuth scopes requested from Check-in | `openid,basic,profile,email,offline_access,aarc,entitlements` | No |
| `CHECKIN_DISCOVERY` | Set to `true` to discover endpoints from the issuer's `.well-known/openid-configuration` document instead of the `CHECKIN_*_ENDPOINT` variables below | `true` | No |
| `CHECKIN_PKCE` | Set to `true` to use PKCE for the authorization code flow | `true` | No |
| `CHECKIN_SCHEME` | Scheme used to build endpoint URLs when `CHECKIN_DISCOVERY` is `false` | `https` | No |
| `CHECKIN_PORT` | Port used to build endpoint URLs when `CHECKIN_DISCOVERY` is `false` | - | No |
| `CHECKIN_AUTHORIZATION_ENDPOINT` | Authorization endpoint path, used when `CHECKIN_DISCOVERY` is `false` | `/authorize` | No |
| `CHECKIN_INTROSPECTION_ENDPOINT` | Token introspection endpoint path, used when `CHECKIN_DISCOVERY` is `false` | `/token/introspect` | No |
| `CHECKIN_TOKEN_ENDPOINT` | Token endpoint path, used when `CHECKIN_DISCOVERY` is `false` | `/token` | No |
| `CHECKIN_USERINFO_ENDPOINT` | Userinfo endpoint path, used when `CHECKIN_DISCOVERY` is `false` | `/userinfo` | No |
| `CHECKIN_JWKS_URI` | JWKS endpoint path, used when `CHECKIN_DISCOVERY` is `false` | `/jwk` | No |

## FEDERATION_API_BASE_URL

Marketplaces can connect with the federation aggregator and receive data from other marketplace instances.
To use this feature, you need to choose an aggregator instance.
Federated search is available under `https://your_marketplace.url/federation/services`

Environment variable that specifies the base address of the federated search aggregator instance (marketplace_search_aggregator). The application uses it to call federated service endpoints.

Example value:
- `FEDERATION_API_BASE_URL=https://your-aggregator.example.org/api/v1/services`

Default value (if the variable is not set):
- `http://localhost:3015/api/v1/services`

### Federation Search

#### AGGREGATOR TYPE

Marketplace can display results from two kinds of instances. It is specified by the optional environment variable that can be one of the values:
- `AGGREGATOR_TYPE=mp` means results are coming from aggregator like https://github.com/cyfronet-fid/marketplace-search-aggregator
- `AGGREGATOR_TYPE=pc` means results are coming from Provider Component API. This is default value. 