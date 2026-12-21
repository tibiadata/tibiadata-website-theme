# TibiaData website-theme

An initial shared Hugo theme for TibiaData websites, with Bootstrap
6.0.0-alpha.2 and site-specific Sass branding. The theme renders home, section
list, and content pages. Its responsive navigation uses a small standalone
script, not Bootstrap's JavaScript; navigation remains visible without scripts.

## Requirements

- Hugo 0.171.0 or newer.
- Node.js 20.19 or newer and npm.
- Go 1.27 or newer and Git for Hugo Modules.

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

The theme is public and does not require GitHub credentials or `GOPRIVATE`.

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

For a fresh checkout, including CI, install from those lockfiles and build:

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
colors in both color modes. The navbar's color-theme icon toggles Light and Dark.
The theme follows the visitor's system preference until they use the toggle;
their choice is saved in browser storage. Shared link colors and social icons adapt
to the effective color mode. The navbar uses a dark background with
white text, as on the API documentation site.
Sites overriding the header can include the shared control with
`{{ partial "color-mode-control.html" . }}` after the navigation links inside
their navbar, so keyboard focus follows the visual order.
For more extensive changes, a site can override the theme's
`assets/scss/main.scss` or Hugo templates.

The theme also provides shared static files, including favicons and a web
manifest. A site can replace any file by placing its own at the same path under
its `static/` directory. The supplied manifest references Android icons at the
domain root; a site hosted under a subpath should override `static/site.webmanifest`
with icon URLs appropriate for its deployment.

## Footer

The footer shows the site's `copyright` (or site title) by default. Optional
content is site-specific and can be configured in `hugo.yaml`:

```yaml
params:
  footer:
    about:
      title: About this site
      text: "Information about the site, with [optional links](https://example.org/)."
    image:
      src: images/supported-fansite.png
      alt: Tibia supported fansite icon
    columns:
      - title: Resources
        links:
          - name: Documentation
            url: https://example.org/docs/
          - name: Privacy policy
            url: https://example.org/privacy/
    social:
      - name: GitHub
        url: https://github.com/tibiadata
        icon: github
    copyright:
      startYear: 2016
      holder: Example site
      creator:
        name: Example author
        url: https://example.org/author/
    legal: "A legal notice, with [optional links](https://example.org/)."
menus:
  footer:
    - name: News
      pageRef: /news
```

Omit any section that does not apply. Footer menu items use Hugo's normal menu
resolution, including language-aware `pageRef` links. Configure footer
parameters per language when their content differs; override the footer partial
for more extensive changes. Image paths are relative to the site's base URL;
the shared supported-fansite badge is available as shown above.
Social links support `icon: github`, `twitter-x`, `facebook`, and `discord`
using the pinned `bootstrap-icons` npm package; omit `icon` for a text link.
Hugo publishes the selected icons and their MIT license from the consuming
site's installed package, without a CDN.
When `params.footer.copyright` is configured, it displays the start year,
current year generated at build time, holder, and optional linked creator.
Omit `startYear` for the current year only. Footer columns and legal text can
be localized per language. The copyright year changes on the next site build.

To display these same social links above the footer on the home page, opt in:

```yaml
params:
  socialSection:
    enabled: true
    # Optional: title: Follow us on social media
```

The section is hidden if disabled or if no footer social links are configured.
Its default heading is translated through `tibiadataFollowSocial`.

## Languages

Single-language sites need no additional configuration. The theme includes
English and German translations for its interface. Other languages can add
their own `i18n/<language>.yaml` files in the site, and site translations can
override theme translations. For example:

```yaml
tibiadataSkipToContent: Zum Inhalt springen
tibiadataMainNavigation: Hauptnavigation
tibiadataLanguageNavigation: Sprachen
tibiadataToggleNavigation: Navigation umschalten
tibiadataColorTheme: Farbschema
tibiadataColorThemeAuto: System
tibiadataColorThemeLight: Hell
tibiadataColorThemeDark: Dunkel
tibiadataFooterNavigation: Links
tibiadataFollowSocial: Folge uns in den sozialen Medien
tibiadataBuiltBy: Erstellt von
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
test does not modify a consuming site. Run `node --test tests/navigation.test.cjs`
and `node --test tests/color-mode.test.cjs` to check navigation and color-mode
behavior.

## General information

Tibia is a registered trademark of [CipSoft GmbH](https://www.cipsoft.com/en/). Tibia and all products related to Tibia are copyright by [CipSoft GmbH](https://www.cipsoft.com/en/).

## Credits

- Authors: [Tobias Lindberg](https://github.com/tobiasehlert) – [List of contributors](https://github.com/TibiaData/tibiadata-website-theme/graphs/contributors)
- Distributed under [MIT License](LICENSE)
- Social icons from [Bootstrap Icons](https://icons.getbootstrap.com/), MIT licensed; the build publishes their license at `licenses/bootstrap-icons.txt`.
