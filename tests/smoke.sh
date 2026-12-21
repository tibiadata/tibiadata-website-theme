#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(cd "$(mktemp -d)" && pwd -P)"
trap 'rm -rf "$tmp"' EXIT

cp -R "$root/tests/site/." "$tmp/"
mkdir -p "$tmp/themes/tibiadata"
cp -R "$root/assets" "$root/bin" "$root/layouts" "$root/i18n" "$root/hugo.yaml" "$root/theme.yaml" \
  "$root/package.json" "$root/package-lock.json" "$root/postcss.config.cjs" \
  "$tmp/themes/tibiadata/"

(cd "$tmp/themes/tibiadata" && npm ci --include=dev --ignore-scripts --no-audit --no-fund)
export PATH="$tmp/themes/tibiadata/bin:$tmp/themes/tibiadata/node_modules/.bin:$PATH"
sass --embedded --version

cd "$tmp"
hugo --environment development
css="$tmp/public/css/main.css"
test -s "$css"
grep -q '\.container' "$css"
grep -q '\.btn' "$css"
grep -Fq -- '--bs-primary-bg: #123456' "$css"
grep -Fq -- '--bs-bg-body: #f0eedd' "$css"
grep -Fq -- 'background-color: var(--bs-primary-bg)' "$css"
grep -Fq -- '.fs-xl {' "$css"
grep -Fq -- '.md\:py-5 {' "$css"
! grep -Fq -- '--bs-bs-' "$css"
grep -q 'First post' public/news/index.html
grep -q 'Example article content' public/news/first-post/index.html
grep -q 'href="/subsite/news/"' public/index.html
grep -q 'An example article' public/news/first-post/index.html
grep -q '>Skip to content</a>' public/index.html
grep -q 'aria-label="Main navigation"' public/index.html
! grep -q 'aria-label="Languages"' public/index.html
grep -q 'January 2, 2026' public/news/first-post/index.html

hugo --environment production
grep -q 'integrity="sha256-' public/index.html
grep -Eq 'href="/subsite/css/main\.min\.[[:xdigit:]]+\.css"' public/index.html
find public/css -name 'main.min.*.css' -type f | grep -q .

mkdir -p "$tmp/multilingual/themes"
cp -R "$root/tests/site/." "$tmp/multilingual/"
cp -R "$root/tests/multilingual/." "$tmp/multilingual/"
cp -R "$tmp/themes/tibiadata" "$tmp/multilingual/themes/"
(
  cd "$tmp/multilingual"
  export PATH="$PWD/themes/tibiadata/bin:$PWD/themes/tibiadata/node_modules/.bin:$PATH"
  hugo --environment development
  grep -q '<html lang="de-DE" dir="ltr">' public/de/news/erster-beitrag/index.html
  grep -q '>Zum Inhalt springen</a>' public/de/news/erster-beitrag/index.html
  grep -q 'aria-label="Seitennavigation"' public/de/news/erster-beitrag/index.html
  grep -q 'aria-label="Sprachen"' public/de/news/erster-beitrag/index.html
  grep -q 'href="/subsite/de/">Example TibiaData</a>' public/de/news/erster-beitrag/index.html
  grep -q 'href="/subsite/de/news/">Nachrichten</a>' public/de/news/erster-beitrag/index.html
  grep -q 'href="/subsite/de/news/erster-beitrag/" hreflang="de-DE" lang="de-DE">Deutsch</a>' public/news/first-post/index.html
  grep -q 'href="/subsite/news/first-post/" hreflang="en-US" lang="en-US">English</a>' public/de/news/erster-beitrag/index.html
  grep -q '2. Januar 2026' public/de/news/erster-beitrag/index.html
  ! grep -q 'aria-label="Languages"' public/news/english-only/index.html
)

rm assets/scss/_variables.scss
hugo --environment development
grep -Fq -- '--bs-primary-bg: #285d78' "$css"

mv themes/tibiadata themes/branded
sed 's/theme: tibiadata/theme: branded/' hugo.yaml > hugo.yaml.new
mv hugo.yaml.new hugo.yaml
printf '\nparams:\n  tibiadata:\n    themeDir: themes/branded\n' >> hugo.yaml
export PATH="$tmp/themes/branded/bin:$tmp/themes/branded/node_modules/.bin:$PATH"
hugo --environment development
grep -Fq -- '--bs-primary-bg: #285d78' "$css"

sed 's/locale: en/locale: fr/' hugo.yaml > hugo.yaml.new
mv hugo.yaml.new hugo.yaml
printf '\ndefaultContentLanguage: fr\n' >> hugo.yaml
hugo --environment development
grep -q '<html lang="fr">' public/index.html
grep -q '>Skip to content</a>' public/index.html
grep -q 'aria-label="Main navigation"' public/index.html
! grep -q 'aria-label="Languages"' public/index.html
printf 'Theme smoke test passed.\n'
