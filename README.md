# TibiaData website-theme

An initial shared Hugo theme for TibiaData websites, with Bootstrap
6.0.0-alpha.2 and site-specific Sass branding. The theme renders home, section
list, and content pages; it does not require Bootstrap's JavaScript.

## Requirements

- Hugo 0.171.0 or newer.
- Node.js 20.19 or newer and npm.
- Git.

The theme's lockfile pins Bootstrap, Dart Sass Embedded, PostCSS, its Bootstrap
custom-property prefixer, and Autoprefixer. Hugo invokes those local tools
during the site build. Do not commit `node_modules`, generated CSS, or Hugo's
`resources/_gen` cache.

## Use in a Hugo site

From the root of your site repository, add the theme as a submodule and pin it
to a reviewed release or commit:

```sh
git submodule add https://github.com/tibiadata/tibiadata-website-theme.git themes/tibiadata
git -C themes/tibiadata checkout --detach RELEASE_OR_COMMIT
git add .gitmodules themes/tibiadata
```

Replace `RELEASE_OR_COMMIT` with the version to pin.

In the site's `hugo.yaml`, configure the theme and navigation:

```yaml
baseURL: https://example.org/
locale: en
title: Example site
theme: tibiadata
copyright: Example site
menus:
  main:
    - name: News
      pageRef: /news
      weight: 1
```

For a fresh checkout, including CI, initialize the pinned submodule and install
its locked build dependencies before building (use the same commands in CI,
after installing the requirements above):

```sh
git submodule update --init --recursive
(cd themes/tibiadata && npm ci --include=dev)
export PATH="$PWD/themes/tibiadata/bin:$PWD/themes/tibiadata/node_modules/.bin:$PATH"
hugo
```

Use the same `PATH` when running `hugo server`. If the theme is installed under
a different site-relative directory, set `params.tibiadata.themeDir` in
`hugo.yaml` to that directory, and update the install and `PATH` commands
accordingly. The theme's PostCSS configuration is used for its stylesheet.
The theme's `bin` directory must come first: its Sass launcher selects the
pinned embedded compiler even when npm installs a conflicting `sass` binary.

## Branding

To override the theme's defaults, add `assets/scss/_variables.scss` to the
**site**, not the submodule. Define all three values:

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

Run `bash tests/smoke.sh` to copy the theme into a separate temporary Hugo site,
perform a fresh `npm ci`, and build in development and production modes. It
checks custom and default branding, a non-default theme directory, and
single-language and multilingual sites. The test does not modify a consuming
site.

## General information

Tibia is a registered trademark of [CipSoft GmbH](https://www.cipsoft.com/en/). Tibia and all products related to Tibia are copyright by [CipSoft GmbH](https://www.cipsoft.com/en/).

## Credits

- Authors: [Tobias Lindberg](https://github.com/tobiasehlert) – [List of contributors](https://github.com/TibiaData/tibiadata-website-theme/graphs/contributors)
- Distributed under [MIT License](LICENSE)
