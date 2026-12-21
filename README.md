# TibiaData website-theme

An initial shared Hugo theme for TibiaData websites, with Bootstrap
6.0.0-alpha.2 and site-specific Sass branding. The theme renders home, section
list, and content pages; it does not require Bootstrap's JavaScript.

## Requirements

- Hugo 0.171.0 or newer.
- Node.js 20.19 or newer and npm.
- Go 1.23 or newer and Git for Hugo Modules.

The theme's lockfile pins Bootstrap, Dart Sass Embedded, PostCSS, its Bootstrap
custom-property prefixer, and Autoprefixer. Hugo invokes those local tools
during the site build. Do not commit `node_modules`, generated CSS, or Hugo's
`resources/_gen` cache.

## Use in a Hugo site

From the root of your site repository, initialize the site as a Hugo module
if it is not already one:

```sh
hugo mod init example.org/my-site
```

Replace `example.org/my-site` with your own module path.

The theme repository is private. Configure Git credentials with read access to
it, and tell Go not to send its module path to the public proxy or checksum
database:

```sh
export GOPRIVATE=github.com/tibiadata/tibiadata-website-theme
```

For example, authenticated GitHub CLI users can run `gh auth setup-git` to
configure Git's credential helper. CI needs its own credential with read access
to the theme repository; the default token for a different repository may not
have that access. Set `GOPRIVATE` and configure Git authentication in both
local and CI environments before downloading the module.

In the site's `hugo.yaml`, configure the theme and navigation:

```yaml
baseURL: https://example.org/
locale: en
title: Example site
copyright: Example site
module:
  imports:
    - path: github.com/tibiadata/tibiadata-website-theme
menus:
  main:
    - name: News
      pageRef: /news
      weight: 1
```

Pin a reviewed theme release or commit and generate the site's npm lockfile:

```sh
go get github.com/tibiadata/tibiadata-website-theme@RELEASE_OR_COMMIT
hugo mod npm pack
npm install --include=dev
```

Replace `RELEASE_OR_COMMIT` with the version to pin. Commit `go.mod`, `go.sum`,
`package.json`, `package-lock.json`, and the generated `packages/hugoautogen`
directory in the **site** repository. The Go files pin the theme, while the
site's npm lockfile pins its complete Node dependency tree. If the site also
declares Node dependencies, keep their versions compatible with the theme's
declared versions; Hugo gives the site's dependencies precedence.

For a fresh checkout, including CI, configure `GOPRIVATE` and Git authentication
as above, then install from those lockfiles and build:

```sh
go mod download
npm ci --include=dev
chmod +x node_modules/sass-embedded/dist/bin/sass.js
ln -sf ../sass-embedded/dist/bin/sass.js node_modules/.bin/sass
export PATH="$PWD/node_modules/.bin:$PATH"
hugo
```

The `chmod` and `ln` commands select the pinned embedded Dart Sass executable:
some npm versions otherwise install an incompatible pure-JavaScript `sass`
executable. Repeat them after `npm ci`; they change only `node_modules`. Use the same `PATH`
when running `hugo server`. These commands use a POSIX shell.

To update the theme, repeat `go get` with the new version, `hugo mod npm pack`,
and `npm install`, then commit the updated lockfiles and generated npm
workspace. The theme runs its own PostCSS configuration from its module assets,
even when the site has a separate PostCSS configuration.

### Develop the theme locally

Temporarily replace the pinned module with a local checkout:

```sh
go mod edit -replace=github.com/tibiadata/tibiadata-website-theme=../tibiadata-website-theme
hugo mod npm pack
npm install --include=dev
chmod +x node_modules/sass-embedded/dist/bin/sass.js
ln -sf ../sass-embedded/dist/bin/sass.js node_modules/.bin/sass
export PATH="$PWD/node_modules/.bin:$PATH"
hugo server
```

Adjust the path for your checkout. Do not commit the local `replace` directive;
remove it with `go mod edit -dropreplace=github.com/tibiadata/tibiadata-website-theme`
and rerun `hugo mod npm pack` when finished.

## Branding

To override the theme's defaults, add `assets/scss/_variables.scss` to the
**site**, not the module cache. Define all three values:

```scss
$primary: #123456;
$body-bg: #f0eedd;
$body-color: #222222;
```

These variables configure Bootstrap's primary theme tokens and the page
colors at build time. Choose colors with sufficient contrast, especially for
white text on the primary header. The initial theme uses a light color scheme.
For more extensive changes, a site can override the theme's
`assets/scss/main.scss` or Hugo templates.

## Languages

Single-language sites need no additional configuration. The theme includes
English and German translations for its interface. Other languages can add
their own `i18n/<language>.yaml` files in the site, and site translations can
override theme translations. For example:

```yaml
tibiadataSkipToContent: Zum Inhalt springen
tibiadataMainNavigation: Hauptnavigation
tibiadataLanguageNavigation: Sprachen
```

For missing strings Hugo first falls back to the site's default language;
the theme then falls back to English. Page content, site titles, and menu
labels are provided by the site and must be translated there.

To enable multiple languages, define them and their menus in `hugo.yaml`:

```yaml
defaultContentLanguage: en
languages:
  en:
    label: English
    locale: en-US
    weight: 1
    menus:
      main:
        - name: News
          pageRef: /news
  de:
    label: Deutsch
    locale: de-DE
    weight: 2
    menus:
      main:
        - name: Nachrichten
          pageRef: /news
```

For example, `content/news/first-post.md` and
`content/news/first-post.de.md` are translations of the same page. Hugo
resolves menu page references and the theme's language links to each language's
URL. The switcher appears only when the current page has translations; it
does not link to a different page when a translation is missing. Set a
language's `direction` to `rtl` or `ltr` when needed. Dates follow the
configured locale.

## Theme development

Run `bash tests/smoke.sh` (requires `zip`) to package the current theme in a
temporary local Go module proxy and build a separate consuming site from a
fresh module cache and npm install. It also checks local module replacement,
custom and default branding, and single-language and multilingual sites. The
test does not modify a consuming site.

## General information

Tibia is a registered trademark of [CipSoft GmbH](https://www.cipsoft.com/en/). Tibia and all products related to Tibia are copyright by [CipSoft GmbH](https://www.cipsoft.com/en/).

## Credits

- Authors: [Tobias Lindberg](https://github.com/tobiasehlert) – [List of contributors](https://github.com/TibiaData/tibiadata-website-theme/graphs/contributors)
- Distributed under [MIT License](LICENSE)
