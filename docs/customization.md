# Customizing marketplace

One codebase serves several deployments. A deployment is shaped by three
independent things:

| What differs | Mechanism | Where it lives |
| --- | --- | --- |
| Look: pages, texts, styles, scripts, images | `CUSTOMIZATION_PATH` | a directory of its own, outside `app/` |
| Behaviour: routes, validations, flows, data model | `MARKETPLACE_VARIANT` | this repository, behind `Mp::Variant` |
| Settings: URLs, feature flags, credentials | environment variables | the deployment's environment |

This document covers the first in detail and says when to reach for the other
two. Behaviour per variant is tracked in
[deployment_variants.md](deployment_variants.md); the environment variables are
listed in the [README](../README.md#environmental-variables).

## The customization directory

The frontend has three layers. For each file, the application uses the first
layer that has the file:

| Priority | Layer | Selected by |
| --- | --- | --- |
| 1 | The customization directory of the node | `CUSTOMIZATION_PATH`, optional |
| 2 | The frontend of the variant, `customization/<variant>` | `MARKETPLACE_VARIANT` |
| 3 | The repository: `app/`, `config/` and `locale/` | always present |

A node thus overrides only the files that differ from the frontend of its
variant. The frontends of the former `pl-marketplace` and
`whitelabel-marketplace` repositories are `customization/pl` and
`customization/whitelabel`. The `marketplace` variant has no second layer.
`Frontend::Directories` (`lib/frontend/directories.rb`) gives the order to
Rails, and `config/frontend.directories.js` gives the same order to the builds
of the JavaScript and of the stylesheets.

`CUSTOMIZATION_PATH` is the absolute path of a directory with this layout. The
frontend of a variant has the same layout. Each part is optional.

```text
$CUSTOMIZATION_PATH
├── views/            over app/views
├── config/locales/   added to config/locales
├── config/breadcrumbs/  added to config/breadcrumbs, crumb by crumb
├── locale/           instead of locale/ (gettext)
├── javascript/       over app/javascript
├── stylesheets/      over app/assets/stylesheets
└── images/           over app/assets/images
```

The boot stops with an error if `CUSTOMIZATION_PATH` is not a directory. An
empty value is the same as no variable.

In the sections below, "the customization directory" is the directory of the
node or the frontend of the variant.

| Part | Wired in | Read when | After adding a file |
| --- | --- | --- | --- |
| `views/` | `config/application.rb` | every request in development, boot in production | nothing in development |
| `config/locales/` | `config/application.rb` | boot (file list), change of a listed file in development | restart |
| `config/breadcrumbs/` | `config/initializers/breadcrumbs.rb` | boot (file list), change of a listed file in development | restart |
| `locale/` | `config/initializers/fast_gettext.rb` | boot | restart |
| `javascript/` | `config/esbuild.config.js` | build (`yarn build`) | rebuild, or restart `bin/dev` |
| `stylesheets/` | `config/sass.config.js` | build (`yarn build:css`); the watcher follows both directories | nothing under `bin/dev` |
| `images/` | `config/initializers/assets.rb` | boot (file list) | restart |

### Views

`views/` of each customization directory is put in front of `app/views`, so
lookup is per file: `views/layouts/_navbar.html.haml` replaces only the navbar partial,
`views/services/show.html.haml` only that page. Layouts and mailer views are
under `app/views` as well and are overridden the same way. A view that exists
only in the customization directory is found too, which matters when the
repository renders a partial by a computed name (for example a provider tab).

Limits:

- ViewComponent templates next to their class (`app/components/**/*.haml`) are
  not looked up through the view path and cannot be overridden from the
  customization directory. Partials that a component renders from
  `app/views/components/` can. A component template that has to differ per
  variant lives in the repository as `<name>.html+pl.haml` or
  `<name>.html+whitelabel.haml`: `ApplicationController#set_variant` sets
  `request.variant` from `Mp::Variant` outside `marketplace`, and both Action
  View and ViewComponent prefer the matching template.
- An overriding view runs against this repository's helpers, routes, policies
  and the locals its caller passes. When the repository changes any of those,
  the override keeps its old calls and raises (`undefined local variable or
  method`, `undefined method ... for nil`, a missing route helper). Override
  the smallest partial that holds the difference, not the page around it, and
  rediff the overrides against the repository on every upgrade.

### Texts

- `config/locales/**/*.{rb,yml}` is loaded after the repository's locale files:
  first the files of the variant, then the files of the node. The last
  definition of a key wins. A file needs only the keys that differ.
- `locale/` holds the gettext catalogue (`locale/en/marketplace.po`) for
  strings written as `_("...")`. The catalogues do not merge: the first layer
  with a `locale/` directory supplies all the gettext texts. An empty
  `locale/` directory thus removes the gettext texts of the lower layers.
  `rake gettext:find` also scans the customization directories.

### Breadcrumbs

Breadcrumbs come from the `gretel` gem: `config/breadcrumbs/*.rb` defines
each crumb with its link and its parent, a view declares its crumb with
`- breadcrumb :service, @service`, and the layout renders the chain.
`config/breadcrumbs/**/*.rb` of the variant and then of the node is loaded after
the repository's files. Gretel keeps one block per crumb name, so:

- A crumb defined in the customization directory replaces the repository's
  crumb with the same name, including its parent.
- A crumb the customization does not define keeps coming from the
  repository. A file needs only the crumbs that differ.
- A crumb the deployment does not use cannot be removed from the directory;
  the repository's definition stays, unused.

The pl frontend keeps its trail "All collections › Services › service" this
way: its `config/breadcrumbs/marketplace.rb` redefines the top-level crumbs,
and its views declare the crumbs it adds (`:all_collections`, `:datasources`,
`:favourites`). A crumb a customized view declares has to exist in one of the
two places, if not the page raises.

### JavaScript

`yarn build` bundles `app/javascript/application.js`. Every relative import is
resolved against `javascript/` of the customization directories first and
`app/javascript` last, for customized and not customized importing files:

- `javascript/controllers/form_controller.js` replaces that Stimulus
  controller everywhere.
- `javascript/application.js` replaces the entry point.
- A new Stimulus controller has to be registered: copy
  `app/javascript/controllers/index.js` into the customization directory and
  add the `import` and `application.register` lines there.
- Packages come from the repository's `node_modules`; a customization cannot
  add a dependency of its own.

### Stylesheets

`yarn build:css` compiles `app/assets/stylesheets/application.scss` with the
same rule: an `@import` or `@use` of a relative path is looked up in
`stylesheets/` of the customization directories first. Overriding `_variables.scss` and
`_bootstrap-customizations.scss` is enough for colours and typography;
`application.scss` itself can be replaced too. Bare imports resolve from
`node_modules`.

### Images

`images/` of each customization directory is put in front of the asset paths and
all its files are precompiled. `image_tag "logo.svg"` and `url("logo.svg")` in a
stylesheet then serve the customized file. New file names work as well, for
views in the customization directory that reference them.

### Compared with the former repositories

In `marketplace` before the consolidation, `pl-marketplace` and
`whitelabel-marketplace` the mechanism is identical and covers `views/`,
`config/locales/` and `locale/` only. Their README also names JavaScript and
SCSS, but that part was written for webpack and has been commented out since
the move to esbuild and the sass command line, so each fork kept its own
stylesheets, scripts and images in `app/`. `javascript/`, `stylesheets/`,
`images/`, `config/breadcrumbs/` and the per-variant component templates were
added with the consolidation; views, locales and gettext work as before.

In the former `whitelabel-marketplace`, the whitelabel frontend was in `app/`,
and `CUSTOMIZATION_PATH` was free for the node. The images 4.8.0, 4.8.1 and
5.0.0 used the variable for `customization/whitelabel`. With these images, a
directory of the node replaced the full whitelabel frontend. Since 5.0.1 the
variant selects its frontend, and `CUSTOMIZATION_PATH` is free for the node
again.

## Running with a customization

Development:

```shell
export MARKETPLACE_VARIANT=whitelabel        # behaviour and frontend
export CUSTOMIZATION_PATH=/path/to/directory # only with a directory of a node
bin/dev                                      # web, sidekiq, css and js watchers
```

A value of `CUSTOMIZATION_PATH` that points to the frontend of the variant has
no effect: the application uses the directory one time.

Do not set `CUSTOMIZATION_PATH` to the frontend of another variant, for example
`customization/pl` with `MARKETPLACE_VARIANT=whitelabel`. The two frontends mix.
In a published image, a view of the other variant can also use an image that is
not in the build. Such a page shows an error.

`lib/versions/run_variant_env.sh <variant>` sets the variant, with a database,
search index and redis database per variant. `MP_CUSTOMIZATION=<directory>`
adds a directory of a node, for each variant.

`bin/dev` starts foreman, and foreman lets a key in `.env` win over an exported
variable. Keep `CUSTOMIZATION_PATH` and `MARKETPLACE_VARIANT` out of `.env`
when switching between deployments, or start with another env file
(`bin/dev -e path/to/file`).

Production: `rake assets:precompile` runs `yarn build` and `yarn build:css` and
fingerprints the images, so JavaScript, stylesheets and images are fixed at
build time; views, texts and breadcrumbs are read at boot. There is one image
for each variant. The `Dockerfile` takes `MARKETPLACE_VARIANT` as a build
argument, and the image has the assets of the frontend of this variant.
`CUSTOMIZATION_PATH` is empty in the published images.

## Customizing a published image

A node can customize a published image, for example
`ghcr.io/cyfronet-fid/marketplace-whitelabel`, without a build of its own:

1. Create a directory with the layout above. Put in the directory only the
   files that differ.
2. Mount the directory read-only into the web container and into the Sidekiq
   container, for example at `/customization`. The user `app` of the image
   must have permission to read the files. Do not use
   `/marketplace/customization`: that directory has the frontends of the
   variants.
3. Set `CUSTOMIZATION_PATH=/customization` on the two containers. The Sidekiq
   container renders the emails.
4. Start the two containers again. Do this step also after each change of a
   file.

| Part | Mounted into a published image |
| --- | --- |
| `views/`, `config/locales/`, `locale/`, `config/breadcrumbs/` | Used |
| `javascript/`, `stylesheets/`, `images/` | Not used: the image has the assets of its build |

For a logo or a stylesheet of the node, mount the files into a subdirectory of
`/marketplace/public`, for example `/marketplace/public/node`. The web server
sends them as `/node/logo.png`. In a view of the customization directory, use
the plain address: `%img{ src: "/node/logo.png" }`. The helper `image_tag` with
the name of a file that is not in the build raises an error.

To customize the JavaScript, the stylesheets and the images of the build, build
an image of your own from this repository. Copy the directory into the build
context, and give its path in the image as the build argument
`CUSTOMIZATION_PATH`.

## When a customization is not enough

A view can only show what the Ruby code provides. When a deployment needs a
route, an action, a permitted parameter, an association or a validation the
repository does not have, add it to the repository behind the variant:

```ruby
post :exit unless Mp::Variant.marketplace?
```

- `MARKETPLACE_VARIANT` is `marketplace`, `pl` or `whitelabel`
  (`config/variants.yml`); production refuses to boot without it. Predicates:
  `Mp::Variant.marketplace?`, `.pl?`, `.whitelabel?`.
- Keep the condition inline where the behaviour differs. If two deployments
  only look different in code but do the same thing, unify instead of gating.
- CI runs the whole suite as `marketplace` and the request, lib, helper and
  routing specs again as `pl` and as `whitelabel`, each with the frontend of
  the variant. Examples tagged
  `variant: :marketplace` are skipped in those two runs; tag marketplace-only
  behaviour that way and stub the `Mp::Variant` predicates to cover the other
  branch.
- A new deployment that needs behaviour of its own gets a new entry in
  `config/variants.yml` and its predicate in `lib/mp/variant.rb`. A deployment
  that differs only in look and settings reuses an existing variant.

Prefer an environment variable over a variant condition for a value or a
switch (`ENABLE_COMMONS`, `SHOW_RECOMMENDATION_PANEL`,
`HOME_PAGE_EXTERNAL_LINKS_ENABLED`, `MP_ENABLE_EXTERNAL_SEARCH`,
`MP_META_TITLE`, `PORTAL_BASE_URL`, ...): it needs no code change for the next
deployment.

## Preparing a frontend for a deployment

1. Pick the variant whose behaviour the deployment has.
2. Create the directory.
3. Start with branding that needs no views: `stylesheets/_variables.scss`,
   `images/` (logo, favicon), `config/locales/` for texts.
4. Override views only where markup has to differ, smallest partial first.
5. Run it and go through the pages as every role. In development the login
   can be mocked: set `AUTH_MOCK=true` and open
   `/users/login?email=me@example.org&roles[]=admin&roles[]=coordinator&roles[]=executive`.
   Public pages, the order flow, `/backoffice`, `/admin` and the provider and
   service tabs (they load as turbo streams) all render customized views.
6. For every page that fails, the trace names the file. If it is inside the
   customization directory:
   - the view differs from the repository's only in the failing call: delete
     the override, the repository's view is used;
   - the view shows something the deployment really has: port the missing
     piece into the repository behind `Mp::Variant` (previous section) and keep
     the override.
7. Build the production assets with the directory in place and check that the
   stylesheet, the scripts and the images are the customized ones.

## Troubleshooting

| Symptom | Cause |
| --- | --- |
| Boot fails with `CUSTOMIZATION_PATH is not a directory` | the path is wrong, or the container has no mount at this path |
| Pages show the marketplace frontend and not the whitelabel frontend | a mount hides `/marketplace/customization`; mount the directory of the node at a different path |
| An override is ignored | wrong relative path (it has to match the repository's path below `app/views`, `app/javascript`, `app/assets/stylesheets` or `app/assets/images`), or a restart or rebuild is due (table above) |
| `undefined local variable or method` in a customized view | the override was written for other Ruby code; its caller passes different locals or the helper is gone |
| `Breadcrumb :name not found` from a customized view | the view declares a crumb that neither the repository nor `config/breadcrumbs/` of the directory defines |
| A customized crumb is ignored | the file is not under `config/breadcrumbs/` of the directory, or a restart is due in production |
| `No route matches` or an undefined `*_path` helper from a customized view | the route exists in another variant or not at all; see "When a customization is not enough" |
| Styles or scripts unchanged in production | `CUSTOMIZATION_PATH` was not set when `assets:precompile` ran; a mount into a published image does not change them |
| A customized image is missing in production, or `image_tag` raises `AssetNotFound` | the file was added after the assets were built; see "Customizing a published image" |
| A new Stimulus controller does nothing | it is not registered in a customized `controllers/index.js` |
