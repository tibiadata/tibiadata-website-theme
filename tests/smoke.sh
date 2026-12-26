#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(cd "$(mktemp -d)" && pwd -P)"
cleanup() {
  if [ -d "$tmp/go-mod-cache" ]; then
    chmod -R u+w "$tmp/go-mod-cache"
  fi
  rm -rf "$tmp"
}
trap cleanup EXIT

module=github.com/tibiadata/tibiadata-website-theme
version=v0.0.0-20260101000000-000000000001
proxy="$tmp/proxy/$module/@v"
module_tree="$tmp/staging/$module@$version"
mkdir -p "$proxy" "$module_tree" "$tmp/site"
cp -R "$root/assets" "$root/i18n" "$root/layouts" "$root/static" "$root/hugo.yaml" \
  "$root/go.mod" "$root/package.json" "$module_tree/"
cp "$root/go.mod" "$proxy/$version.mod"
printf '{"Version":"%s","Time":"2026-01-01T00:00:00Z"}\n' "$version" > "$proxy/$version.info"
(cd "$tmp/staging" && zip -qr "$proxy/$version.zip" "$module@$version")
export GOPROXY="file://$tmp/proxy" GOSUMDB=off GOMODCACHE="$tmp/go-mod-cache"

cp -R "$root/tests/site/." "$tmp/site/"
cd "$tmp/site"
go mod init example.test/site
go mod edit -require="$module@$version"
go mod download "$module"
test -s go.sum
case "$(go list -m -f '{{.Dir}}' "$module")" in
  "$GOMODCACHE"/*) ;;
  *) echo "Theme was not loaded from the module cache" >&2; exit 1 ;;
esac
hugo mod npm pack
npm install --include=dev --no-audit --no-fund
test -s package-lock.json
npm ci --include=dev --no-audit --no-fund
node -e '
  const assert = require("node:assert/strict");
  const theme = require(process.argv[1]);
  const installed = require("./node_modules/bootstrap-icons/package.json");
  assert.equal(installed.version, theme.devDependencies["bootstrap-icons"]);
' "$module_tree/package.json"
chmod +x node_modules/sass-embedded/dist/bin/sass.js
ln -sf ../sass-embedded/dist/bin/sass.js node_modules/.bin/sass
export PATH="$PWD/node_modules/.bin:$PATH"
sass --embedded --version
printf 'module.exports = { plugins: [] };\n' > postcss.config.cjs

hugo --environment development
for icon in github twitter-x facebook discord; do
  cmp "node_modules/bootstrap-icons/icons/$icon.svg" "public/icons/social/$icon.svg"
done
cmp node_modules/bootstrap-icons/LICENSE public/licenses/bootstrap-icons.txt
while IFS= read -r -d '' file; do
  cmp "$file" "public/${file#"$root/static/"}"
done < <(find "$root/static" -type f -print0)
grep -Fq 'href="/subsite/favicon.ico"' public/index.html
grep -Fq 'href="/subsite/images/favicon-dark.svg" type="image/svg+xml" media="(prefers-color-scheme: light)"' public/index.html
grep -Fq 'href="/subsite/images/favicon-light.svg" type="image/svg+xml" media="(prefers-color-scheme: dark)"' public/index.html
grep -Fq 'href="/subsite/images/apple-touch-icon.png"' public/index.html
grep -Fq 'href="/subsite/site.webmanifest"' public/index.html
mkdir -p static/images
cp "$root/static/images/favicon-light.svg" static/images/favicon-dark.svg
hugo --environment development
cmp static/images/favicon-dark.svg public/images/favicon-dark.svg
css="$PWD/public/css/main.css"
test -s "$css"
grep -q '\.container' "$css"
grep -q '\.btn' "$css"
grep -Fq -- '--bs-primary-bg: light-dark(#123456, oklch(from #123456 0.54 min(c, 0.1) h))' "$css"
grep -Fq -- '--bs-primary-fg: light-dark(#123456, color-mix(in srgb, #123456 45%, white))' "$css"
grep -Fq -- '--bs-primary-fg-emphasis: light-dark(#123456, color-mix(in srgb, #123456 30%, white))' "$css"
grep -Fq -- '--bs-primary-bg-subtle: light-dark(color-mix(in srgb, #123456 10%, white), color-mix(in srgb, #123456 35%, #20252a))' "$css"
grep -Fq -- '--bs-primary-bg-muted: light-dark(color-mix(in srgb, #123456 20%, white), color-mix(in srgb, #123456 50%, #30353a))' "$css"
grep -Fq -- '--bs-primary-border: light-dark(#123456, color-mix(in srgb, #123456 30%, white))' "$css"
grep -Fq -- '--bs-primary-focus-ring: light-dark(color-mix(in srgb, #123456 50%, transparent), color-mix(in srgb, #123456 30%, white))' "$css"
grep -Fq -- ':is(.theme-primary.btn-subtle, .theme-primary .btn-subtle)' "$css"
grep -Fq -- '--bs-btn-active-bg: oklch(from var(--bs-theme-bg) calc(l * 0.95) c h)' "$css"
grep -Fq -- '--bs-bg-body: light-dark(#f0eedd, color-mix(in srgb, #f0eedd 10%, black))' "$css"
grep -Fq -- '--bs-fg-body: light-dark(#222222, color-mix(in srgb, #222222 10%, white))' "$css"
grep -Fq -- '--bs-link-color: light-dark(#123456, color-mix(in srgb, #123456 45%, white))' "$css"
grep -Fq -- '--bs-link-hover-color: light-dark(color-mix(in oklch, #123456 90%, black), color-mix(in srgb, #123456 30%, white))' "$css"
grep -Fq -- '@media (prefers-color-scheme: dark)' "$css"
grep -Fq -- '--bs-site-social-icon-filter: invert(1)' "$css"
grep -Fq -- 'filter: var(--bs-site-social-icon-filter)' "$css"
grep -Fq -- 'color-scheme: light dark' "$css"
! grep -Fq -- 'color-scheme: light;' "$css"
! grep -Fq 'js/color-mode.js' public/index.html
! grep -Fq 'site-theme-control' public/index.html
grep -Fq -- 'background-color: #212529' "$css"
grep -Fq -- '.fs-xl {' "$css"
grep -Fq -- '.md\:py-5 {' "$css"
! grep -Fq -- '--bs-bs-' "$css"
grep -q 'First post' public/news/index.html
grep -q 'Example article content' public/news/first-post/index.html
grep -q 'href="/subsite/news/"' public/index.html
grep -q 'An example article' public/news/first-post/index.html
grep -q '>Skip to content</a>' public/index.html
grep -q 'aria-label="Main navigation"' public/index.html
grep -q 'aria-controls="site-navigation"' public/index.html
grep -q 'src="/subsite/js/navigation.js"' public/index.html
grep -q 'src="/subsite/images/favicon-light-32x32.png"' public/index.html
grep -q 'About this site' public/index.html
grep -q 'src="/subsite/images/supported-fansite.png" alt="Tibia supported fansite icon" width="100" height="100"' public/index.html
grep -q 'col-8 lg:col-4 xl:col-6' public/index.html
grep -Fq -- '.xl\:col-6 {' "$css"
grep -Fq -- '.lg\:col-4 {' "$css"
grep -Fq -- 'color: var(--bs-secondary-fg)' "$css"
grep -q 'href="/subsite/news/">Footer news</a>' public/index.html
grep -q 'href="https://example.org/docs/">Documentation</a>' public/index.html
grep -q 'src="/subsite/icons/social/github.svg"' public/index.html
grep -q '<span class="visually-hidden">GitHub</span>' public/index.html
grep -q 'href="https://example.org/social/" title="Other"' public/index.html
grep -q '<h2 id="social-follow-title">Follow us on social media</h2>' public/index.html
grep -q 'width="64" height="64" alt=""' public/index.html
! grep -q 'id="social-follow-title"' public/news/first-post/index.html
grep -q 'Example legal notice' public/index.html
grep -q '<p class="site-footer-legal">' public/index.html
grep -q "© 2016–$(date +%Y) Example site · Built by <a href=\"https://example.org/author/\">Example author</a>" public/index.html
grep -q 'href="https://example.org/terms/">Terms of Use</a>' public/index.html
grep -q 'href="https://example.org/privacy/">Privacy Policy</a>' public/index.html
! grep -q 'aria-label="Languages"' public/index.html
grep -q 'January 2, 2026' public/news/first-post/index.html

hugo --environment production
grep -q 'integrity="sha256-' public/index.html
grep -Eq 'href="/subsite/css/main\.min\.[[:xdigit:]]+\.css"' public/index.html
find public/css -name 'main.min.*.css' -type f | grep -q .

sed '/  socialSection:/d; /    enabled: true/d' hugo.yaml > hugo.yaml.new
mv hugo.yaml.new hugo.yaml
hugo --environment development
! grep -q 'id="social-follow-title"' public/index.html
grep -q '<span class="visually-hidden">GitHub</span>' public/index.html

cp -R "$root/tests/multilingual/." "$PWD/"
hugo --environment development
grep -q '<html lang="de-DE" dir="ltr">' public/de/news/erster-beitrag/index.html
grep -q '>Zum Inhalt springen</a>' public/de/news/erster-beitrag/index.html
grep -q 'aria-label="Seitennavigation"' public/de/news/erster-beitrag/index.html
grep -q 'aria-label="Sprachen"' public/de/news/erster-beitrag/index.html
grep -q '>Navigation umschalten</span>' public/de/news/erster-beitrag/index.html
grep -q "© 2016–$(date +%Y) Beispiel · Erstellt von <a href=\"https://example.org/author/\">Autor</a>" public/de/news/erster-beitrag/index.html
grep -q 'Rechtliche Hinweise von <a href="https://example.org/">Beispiel</a>.' public/de/news/erster-beitrag/index.html
grep -q 'href="https://example.org/de/privacy/">Datenschutz</a>' public/de/news/erster-beitrag/index.html
grep -q 'href="/subsite/de/"' public/de/news/erster-beitrag/index.html
grep -q '<span>Example TibiaData</span>' public/de/news/erster-beitrag/index.html
grep -q 'href="/subsite/de/news/">Nachrichten</a>' public/de/news/erster-beitrag/index.html
grep -q 'href="/subsite/de/news/erster-beitrag/" hreflang="de-DE" lang="de-DE">Deutsch</a>' public/news/first-post/index.html
grep -q 'href="/subsite/news/first-post/" hreflang="en-US" lang="en-US">English</a>' public/de/news/erster-beitrag/index.html
grep -q '2. Januar 2026' public/de/news/erster-beitrag/index.html
! grep -q 'aria-label="Languages"' public/news/english-only/index.html

cp "$root/tests/site/hugo.yaml" hugo.yaml
rm assets/scss/_variables.scss
hugo --environment development
grep -Fq -- '--bs-primary-bg: light-dark(#285d78, oklch(from #285d78 0.54 min(c, 0.1) h))' "$css"

cp -R "$module_tree" "$tmp/local-theme"
sed 's/#285d78/#345678/' "$tmp/local-theme/assets/scss/_variables.scss" > "$tmp/variables"
mv "$tmp/variables" "$tmp/local-theme/assets/scss/_variables.scss"
go mod edit -replace="$module=$tmp/local-theme"
hugo mod npm pack
hugo --environment development
grep -Fq -- '--bs-primary-bg: light-dark(#345678, oklch(from #345678 0.54 min(c, 0.1) h))' "$css"

sed 's/locale: en/locale: fr/' hugo.yaml > hugo.yaml.new
mv hugo.yaml.new hugo.yaml
printf '\ndefaultContentLanguage: fr\n' >> hugo.yaml
hugo --environment development
grep -q '<html lang="fr">' public/index.html
grep -q '>Skip to content</a>' public/index.html
grep -q 'aria-label="Main navigation"' public/index.html
! grep -q 'aria-label="Languages"' public/index.html
printf 'Theme module smoke test passed.\n'
