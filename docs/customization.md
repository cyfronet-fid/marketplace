# Customizing marketplace

One codebase serves several deployments. Four independent things shape a
deployment:

| What differs | Mechanism | Where it lives |
| --- | --- | --- |
| Look of a variant: pages, texts, styles, scripts, images | `MARKETPLACE_VARIANT` | `customization/<variant>` in this repository |
| Look of a node: logo, styles, pages, texts | `CUSTOMIZATION_PATH`, only for `whitelabel` | a directory of the node, outside this repository |
| Behaviour: routes, validations, flows, data model | `MARKETPLACE_VARIANT` | this repository, behind `Mp::Variant` |
| Settings: URLs, feature flags, credentials | environment variables | the deployment's environment |

This document covers the look in detail and says when to use the other two.
[deployment_variants.md](deployment_variants.md) has the behaviour of each
variant. The [README](../README.md#environmental-variables) has the list of the
environment variables.

## Variants, nodes and `CUSTOMIZATION_PATH`

Read this section before you change or review the customization mechanism.

Two directories change the look of a deployment. The two directories have
different owners:

| Directory | Owner | Variants | Selected by |
| --- | --- | --- | --- |
| The frontend of a variant: `customization/pl`, `customization/whitelabel` | The team of this repository. A change is a pull request. | `pl`, `whitelabel` | `MARKETPLACE_VARIANT`, at the build of the image |
| The directory of a node | The node. The directory is outside this repository. | `whitelabel` only | `CUSTOMIZATION_PATH`, on the containers |

These rules apply:

- A node always runs the image `marketplace-whitelabel`. A node cannot select
  a different variant.
- A node cannot change the frontend of a variant. The directory of the node
  has only the files that differ from `customization/whitelabel`.
- The team of this repository deploys `pl` and `marketplace`. These
  deployments have no directory of a node, and no release gave them one.
- `MARKETPLACE_VARIANT` is the only setting that selects a frontend.
  `CUSTOMIZATION_PATH` does not select a variant.

### The meaning of `CUSTOMIZATION_PATH` in each release

The variable had a different meaning in the images 4.8.0, 4.8.1 and 5.0.0:

| Release | Value | Meaning |
| --- | --- | --- |
| The former `whitelabel-marketplace` | A directory of the node | The files of the node, over the whitelabel frontend in `app/` |
| 4.8.0, 4.8.1, 5.0.0 | `/marketplace/customization/<variant>`, set by the build of the image | The frontend of the variant. A node that set its own value replaced the full whitelabel frontend, and the node lost all the whitelabel views. |
| Since 5.0.1 | Empty in the image. A whitelabel node sets a directory of its own. | The files of the node, over `customization/whitelabel` |

The frontend of the same variant stays a permitted value for each variant. A
deployment that comes from the images 4.8.0 to 5.0.0 can have this value on
its containers. With this
value the application has no directory of a node, and uses the frontend of the
variant one time.

Thus the limit to `whitelabel` is not a breaking change for a release. Before
5.0.1, a different value on `pl` replaced the `pl` frontend. No release has a
directory of a node on top of the fr1§ontend of `pl` or of `marketplace`.

### Where the code has these rules

- `customizable_by_nodes` in `config/variants.yml` has the variants that accept
  a directory of a node.
- `Frontend::Directories` (`lib/frontend/directories.rb`) decides the meaning
  of the value: the frontend of the variant, or the directory of a node. The
  class also stops the boot when the variant does not accept a directory of a
  node, because this check uses the decision.
- `config/frontend.directories.js` applies the same rule to the builds of the
  JavaScript and of the stylesheets. It reads the same list from
  `config/variants.yml`.
- The error on `pl` and on `marketplace` is the intended result. A script that
  gives the variable to the application or to the builds, for example
  `lib/versions/run_variant_env.sh` with `MP_CUSTOMIZATION`, does not repeat
  the rule.
- `Frontend::NodeAssets` (`lib/frontend/node_assets.rb`) sends files only from
  the directory of a node. The frontend of a variant is in the build.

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
├── images/           over app/assets/images
└── custom.css        after all the other stylesheets, only for a node
```

The boot of the application, `yarn build` and `yarn build:css` stop with an
error in these two cases:

- `CUSTOMIZATION_PATH` is not a directory.
- `CUSTOMIZATION_PATH` is the directory of a node, and the variant does not
  accept a directory of a node. `customizable_by_nodes` in
  `config/variants.yml` has the variants that accept it: only `whitelabel`.

An empty value is the same as no variable.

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
| `images/` and `custom.css` of a node | `Frontend::NodeAssets` (`lib/frontend`) | boot (file list and content) | restart |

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

The images of a node do not need a build. The application sends them from the
directory of the node, with addresses that start with `/node/images/`. The
helpers of the views, for example `image_tag "white-label-logo.png"`, use the
image of the node first. `url("...")` in a stylesheet of the build does not:
that address is fixed at build time. The logo of the header is the exception,
because the layout gives its address to the stylesheet as the CSS variable
`--node-logo`.

### Stylesheet of a node

`custom.css` in the directory of the node is a plain CSS file. It needs no
build. Each whitelabel layout loads the file after `application.css` and after
the stylesheet of EOSC Commons. Thus a rule in `custom.css` has priority over
a rule with the same specificity.

To use an image of the node, write its address relative to the file:
`url("images/background.png")`.

The colours of the frontend are Sass variables, and the build replaces them
with their values. Thus `custom.css` must override each rule that has the
colour. There is no single variable for a colour.

### Compared with the former repositories

In `marketplace` before the consolidation, `pl-marketplace` and
`whitelabel-marketplace` the mechanism is identical and covers `views/`,
`config/locales/` and `locale/` only. Their README also names JavaScript and
SCSS, but that part was written for webpack and has been commented out since
the move to esbuild and the sass command line, so each fork kept its own
stylesheets, scripts and images in `app/`. `javascript/`, `stylesheets/`,
`images/`, `config/breadcrumbs/` and the per-variant component templates were
added with the consolidation; views, locales and gettext work as before.

The section
[Variants, nodes and `CUSTOMIZATION_PATH`](#variants-nodes-and-customization_path)
gives the meaning of `CUSTOMIZATION_PATH` in each release.

## Running with a customization

Development:

```shell
export MARKETPLACE_VARIANT=whitelabel        # behaviour and frontend
export CUSTOMIZATION_PATH=/path/to/directory # only for whitelabel, with a directory of a node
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
adds a directory of a node, only for `whitelabel`.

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

A node can customize the published image
`ghcr.io/cyfronet-fid/marketplace-whitelabel` without a build of its own. The
procedures below are for release 5.0.1 and for later releases. The paths in
the image start with `/marketplace`.

| Part | Mounted into a published image |
| --- | --- |
| `images/`, `custom.css` | Used |
| `views/`, `config/locales/`, `locale/`, `config/breadcrumbs/` | Used |
| `javascript/`, `stylesheets/` | Not used: the image has the assets of its build |

The application reads the directory only at the start. Thus each procedure has
a step that starts the containers again.

### Procedure: add the directory of the node

Do this procedure one time.

1. Create a directory on the host, for example
   `/srv/marketplace/customization`.
2. Mount the directory read-only into the web container and into the Sidekiq
   container, for example at `/customization`. Do not use
   `/marketplace/customization`: that directory has the frontends of the
   variants.
3. Make sure that the user `app` of the image has permission to read the
   files.
4. Set `CUSTOMIZATION_PATH=/customization` on the two containers. The Sidekiq
   container renders the emails.
5. Do not change `MARKETPLACE_VARIANT`.
6. Start the two containers again.

With Docker Compose, the service of each of the two containers gets these
lines:

```yaml
    environment:
      CUSTOMIZATION_PATH: /customization
    volumes:
      - /srv/marketplace/customization:/customization:ro
```

An empty directory changes nothing. If the containers do not start and the
output has `CUSTOMIZATION_PATH is not a directory`, a container has no mount at
this path.

### Procedure: change the logo, the icons and the styles

1. Put the logo in the directory as `images/white-label-logo.png`. The format
   must be PNG.
2. Put each icon in `images/` with its name from the table in
   [Logo and styles](#logo-and-styles).
3. Put the CSS rules in the file `custom.css` of the directory.
4. Set `ROOT_URL` to the public URL of the application, with the scheme. Email
   clients get the logo from this URL.
5. If the directory has its own `views/layouts/_head.html.haml`, add the line
   `= render "layouts/node_logo"` after `stylesheet_link_tag`.
6. If the directory has its own layout, add the line
   `= render "layouts/node_stylesheet"` at the end of the layout.
7. Start the two containers again.
8. Open the home page. Make sure that the header and the footer show the logo.
9. Open the source of the page. Make sure that the last stylesheet has an
   address that starts with `/node/custom.css`.

### Procedure: change a page or a text

1. Find the file of the page in the image. Look first in
   `/marketplace/customization/whitelabel/views`, then in
   `/marketplace/app/views`.
2. Copy the file from a container into `views/` of the directory. Keep the
   relative path. For example, with Docker, for the home page:

   ```bash
   docker cp <web container>:/marketplace/customization/whitelabel/views/home/index.html.haml \
     /srv/marketplace/customization/views/home/index.html.haml
   ```

3. Change the copy. Copy the smallest partial that has the difference, not the
   full page ([Views](#views)).
4. For a text, put a YAML file in `config/locales/` of the directory. The file
   needs only the keys that differ ([Texts](#texts)).
5. Start the two containers again.
6. Open each page that the directory changes. Make sure that the page shows
   the change.

### Procedure: upgrade to a new release of the image

1. Read the notes of the new release in
   [release_notes](release_notes/README.md). Do the steps of the section
   "Action required".
2. Start a container of the new image with the directory of the node.
3. Compare each view of the directory with the view of the new image, because
   the view of the image can have changes. For example, for the home page, in
   the container:

   ```bash
   diff customization/whitelabel/views/home/index.html.haml \
     "$CUSTOMIZATION_PATH/views/home/index.html.haml"
   ```

   If `customization/whitelabel/views` does not have the file, compare with
   the file in `app/views`.
4. Apply the changes of the image to the view of the directory.
5. Start the two containers again.
6. Open each page that the directory changes. Make sure that the page has no
   error and shows the change.

### Logo and styles

A change of the logo, the icons and the styles needs no views:

```text
/customization
├── images/
│   ├── white-label-logo.png
│   └── favicon.ico
└── custom.css
```

An image of the node replaces the image with the same name. The name and the
format must be the same, thus a logo in a different format needs a conversion
to PNG. These images have the brand:

| File in `images/` | Where it shows | Size in the repository |
| --- | --- | --- |
| `white-label-logo.png` | Header, footer, order pages, emails | 160 x 57 |
| `favicon.ico` | Tab of the browser | 48 x 48 |
| `favicon-96x96.png` | Icon on the home screen of a phone | 96 x 96 |
| `eosc_meta_logo.png` | Preview of a link in social media | 1190 x 630 |
| `eosc-logo-color-executive.png` | Header of the executive panel | 262 x 94 |

The pages scale the logo of the node to a maximum of 160 x 57 pixels and keep
its proportions. `custom.css` can set a different size. An email uses a width of
240 pixels. Set `ROOT_URL` to the public URL of the application, including the
scheme, so that email clients can fetch the logo.

The files in `images/` and `custom.css` are public. The other files of the
directory are not. The application sends a symbolic link in `images/`, and
`custom.css` as a symbolic link, with the content of the target. Only a person
who can write to the directory can make such a link.

If the directory has its own `views/layouts/_head.html.haml`, add the line
`= render "layouts/node_logo"` after `stylesheet_link_tag`. If the directory has
its own layout, add the line `= render "layouts/node_stylesheet"` at the end of
the layout. Without these lines, the page does not use the header logo or
`custom.css`.

### JavaScript and Sass

To customize the JavaScript and the Sass files of the build, build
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
| Boot fails with `CUSTOMIZATION_PATH is not available for the variant` | only `whitelabel` accepts a directory of a node; remove the variable |
| Pages show the marketplace frontend and not the whitelabel frontend | a mount hides `/marketplace/customization`; mount the directory of the node at a different path |
| An override is ignored | wrong relative path (it has to match the repository's path below `app/views`, `app/javascript`, `app/assets/stylesheets` or `app/assets/images`), or a restart or rebuild is due (table above) |
| `undefined local variable or method` in a customized view | the override was written for other Ruby code; its caller passes different locals or the helper is gone |
| `Breadcrumb :name not found` from a customized view | the view declares a crumb that neither the repository nor `config/breadcrumbs/` of the directory defines |
| A customized crumb is ignored | the file is not under `config/breadcrumbs/` of the directory, or a restart is due in production |
| `No route matches` or an undefined `*_path` helper from a customized view | the route exists in another variant or not at all; see "When a customization is not enough" |
| `stylesheets/` or `javascript/` has no effect in production | `CUSTOMIZATION_PATH` was not set when `assets:precompile` ran; for a published image, use `custom.css` |
| `custom.css` or the header logo has no effect | the node has its own layout or `_head` without the `node_` partials, or a restart is due; see "Logo and styles" |
| `image_tag` raises `AssetNotFound` | the image is not in the build and not in `images/` of the node, or a restart is due |
| A new Stimulus controller does nothing | it is not registered in a customized `controllers/index.js` |
