#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Policy copy gate for the SURGE site.
#
# Blocks the Cloudflare Pages deploy when published content contains a
# placeholder, a wrong entity or an unverified claim, or when a required legal
# fact is missing, stale or inconsistent between pages.
#
# Usage
#   bash scripts/check-policy-copy.sh                 # repository sources only
#   bash scripts/check-policy-copy.sh <publish-dir>   # sources + staged bundle
#
# The CI deploy step calls the second form with the directory it is about to
# upload, so the gate inspects exactly the bytes Cloudflare receives, including
# any file that was newly added to the publish allowlist.
#
# Exit code 0 = gate passed, 1 = gate failed. A deploy must not run on 1.
#
# To relax the gate, change the expectation below in the same commit as the copy
# and record the change in legal-changelog.md. Do not delete a check to silence
# it.
# ---------------------------------------------------------------------------
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCAN_DIR="${1:-}"

if [ -n "$SCAN_DIR" ] && [ ! -d "$SCAN_DIR" ]; then
  printf 'Policy copy gate: no such directory: %s\n' "$SCAN_DIR" >&2
  exit 1
fi

failures=0
fail() {
  printf 'FAIL  %s\n' "$1"
  failures=$((failures + 1))
}
ok() { printf 'ok    %s\n' "$1"; }

# --------------------------------------------------------------- source of truth
# Deliberately an independent copy of the published facts. If the address, the
# email or the phone number changes in the HTML, it must change here too, so the
# edit is reviewed instead of silently propagated to every page.
LEGAL_NAME='SURGE Energy Pvt. Ltd.'
SUPPORT_EMAIL='support@surgecharging.com'
SUPPORT_PHONE='+919110605621'
REGISTERED_OFFICE='Amulya, 5th B Cross, Maruthi Nagar, Tumkur 572102, Karnataka, India'

POLICY_PAGES=(
  privacy-policy.html
  terms-and-conditions.html
  cookie-policy.html
  refund-cancellation-policy.html
  app-account-delete.html
)
POLICY_ROUTES=(
  privacy-policy
  terms-and-conditions
  cookie-policy
  refund-cancellation-policy
  app-account-delete
)
# What the workflow publishes, used for the source-mode scan.
PUBLISHED_SOURCES=(
  index.html
  contact.html
  404.html
  "${POLICY_PAGES[@]}"
)

# Drafting residue and claims the audit does not support. Never publish these.
COPY_BANNED=(
  'to be confirmed'
  'draft for review'
  'legal review required'
  'review before launch'
  'not been supplied'
  'no registered office'
  'lorem ipsum'
  '\[insert'
  '\{\{'
  '\bxxx\b'
  '\btbc\b'
  '\btodo\b'
  '\bfixme\b'
  '\bwallet\b'
  '24/7'
  '180[[:space:]]*k'
  'og-image\.svg'
)
# Wrong entity or contact details. Also scanned inside shipped JavaScript.
IDENTITY_BANNED=(
  'tecell'
  'surge electric pvt'
  'surge energy systems'
  'abhishek@surgecharging\.com'
)
# Files deleted from the repository on 17 December 2026. They carried the retired
# 180 kW claim, a superseded company identity and an unconfigured form adapter.
# They must not be restored.
LEGACY_REMOVED=(
  index-legacy-20260927.html
  index-route-ledger-v2.html
  index-v3.html
  editorial-voltage.html
  electric-racing.html
  terminal-ops.html
  v7.html
  racing.css
  racing-interactions.js
  v3.css
  v3-interactions.js
  google-form-adapter.js
  google-form-config.js
  og-image.svg
)

# ------------------------------------------------- 1. required facts on each page
version=''
for page in "${POLICY_PAGES[@]}"; do
  file="$ROOT/$page"
  if [ ! -f "$file" ]; then
    fail "$page is missing"
    continue
  fi

  grep -qF -- "$REGISTERED_OFFICE" "$file" || fail "$page: registered office address missing"
  grep -qF -- 'data-surge-registered-office' "$file" || fail "$page: registered office footer line missing"
  grep -qF -- "$SUPPORT_EMAIL" "$file" || fail "$page: support email missing"
  grep -qF -- "$SUPPORT_PHONE" "$file" || fail "$page: support phone missing"
  grep -qF -- "$LEGAL_NAME" "$file" || fail "$page: legal name missing"

  tag="$(grep -oE '<time[^>]*data-legal-date[^>]*>[^<]*</time>' "$file" | head -n1)"
  if [ -z "$tag" ]; then
    fail "$page: no <time data-legal-date> element"
    continue
  fi

  page_version="$(printf '%s' "$tag" | grep -oE 'data-legal-version="[0-9]{4}-[0-9]{2}-[0-9]{2}"' | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}')"
  page_datetime="$(printf '%s' "$tag" | grep -oE 'datetime="[0-9]{4}-[0-9]{2}-[0-9]{2}"' | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}')"
  page_human="$(printf '%s' "$tag" | sed -E 's/.*>([^<]*)<\/time>/\1/')"

  if [ -z "$page_version" ]; then
    fail "$page: data-legal-version missing or malformed"
    continue
  fi
  [ "$page_version" = "$page_datetime" ] ||
    fail "$page: data-legal-version ($page_version) differs from datetime ($page_datetime)"

  expected="$(LC_ALL=C date -d "$page_version" '+%-d %B %Y')"
  [ "$page_human" = "$expected" ] ||
    fail "$page: visible date '$page_human' does not match version $page_version ('$expected')"

  if [ -z "$version" ]; then
    version="$page_version"
  elif [ "$page_version" != "$version" ]; then
    fail "$page: version $page_version differs from the other policy pages ($version)"
  fi
done

# --------------------------------------- 2. version recorded, routes discoverable
if [ -n "$version" ]; then
  grep -qF -- "$version" "$ROOT/legal-changelog.md" ||
    fail "legal-changelog.md has no revision row for $version"
fi

for route in "${POLICY_ROUTES[@]}"; do
  grep -qF -- "/$route<" "$ROOT/sitemap.xml" || fail "sitemap.xml does not list /$route"
  grep -qF -- "$route.html" "$ROOT/.github/workflows/deploy.yml" ||
    fail "deploy.yml publish allowlist does not include $route.html"
done

# ------------------------------------- 2b. share card and removed legacy files
if [ ! -f "$ROOT/og-image.png" ]; then
  fail "og-image.png (1200 x 630 social card) is missing"
else
  magic="$(od -An -tx1 -N4 "$ROOT/og-image.png" | tr -d ' \n')"
  [ "$magic" = "89504e47" ] || fail "og-image.png is not a PNG file (magic bytes: $magic)"
fi
grep -qF 'og:image:width" content="1200"' "$ROOT/index.html" ||
  fail "index.html does not declare og:image:width 1200"
grep -qF 'og:image:height" content="630"' "$ROOT/index.html" ||
  fail "index.html does not declare og:image:height 630"

for legacy in "${LEGACY_REMOVED[@]}"; do
  if [ -e "$ROOT/$legacy" ]; then
    fail "removed legacy file is back: $legacy"
  fi
done

# ------------------------------- 2c. CSP reporting and markup/CSP agreement
[ -f "$ROOT/functions/api/csp-report.js" ] || fail "functions/api/csp-report.js is missing"
[ -f "$ROOT/_routes.json" ] || fail "_routes.json (Pages Functions allowlist) is missing"
grep -qF -- 'report-to csp-endpoint' "$ROOT/_headers" ||
  fail "_headers does not enable 'report-to csp-endpoint'"
grep -qF -- 'Reporting-Endpoints: csp-endpoint=' "$ROOT/_headers" ||
  fail "_headers does not declare Reporting-Endpoints"
grep -qF -- '/api/csp-report' "$ROOT/_headers" ||
  fail "_headers has no csp-report endpoint"
grep -qF -- 'Disallow: /api/' "$ROOT/robots.txt" || fail "robots.txt does not disallow /api/"
grep -qF -- 'cp -R functions "$publish_dir/functions"' "$ROOT/.github/workflows/deploy.yml" ||
  fail "deploy.yml does not copy functions/ into the bundle"
grep -qF -- 'cp _routes.json "$publish_dir/_routes.json"' "$ROOT/.github/workflows/deploy.yml" ||
  fail "deploy.yml does not copy _routes.json into the bundle"
grep -qF -- 'test -f "$publish_dir/functions/api/csp-report.js"' "$ROOT/.github/workflows/deploy.yml" ||
  fail "deploy.yml does not assert the csp-report function is staged"

# style-src has no 'unsafe-inline', so an inline style attribute is ignored by
# the browser. Keep the markup honest instead of shipping dead attributes.
for file in "${PUBLISHED_SOURCES[@]}"; do
  if grep -qF -- 'style="' "$ROOT/$file" 2>/dev/null; then
    fail "$file: inline style attribute, blocked by CSP style-src"
  fi
done

if [ "$failures" -eq 0 ]; then
  ok "required facts, version '${version:-none}', routes, share card and legacy removals"
fi

# ----------------------------------------------- 3. banned phrases in the content
report_hits() {
  local pattern="$1" hits="$2" line
  [ -z "$hits" ] && return 0
  while IFS= read -r line; do
    fail "banned phrase '$pattern' → $line"
  done <<EOF
$hits
EOF
}

if [ -n "$SCAN_DIR" ]; then
  for pattern in "${COPY_BANNED[@]}" "${IDENTITY_BANNED[@]}"; do
    report_hits "$pattern" "$(cd "$SCAN_DIR" && grep -rnEi --include='*.html' -- "$pattern" . 2>/dev/null)"
  done
  for pattern in "${IDENTITY_BANNED[@]}"; do
    report_hits "$pattern" "$(cd "$SCAN_DIR" && grep -rnEi --include='*.js' -- "$pattern" . 2>/dev/null)"
  done
  scope="staged bundle ($SCAN_DIR)"
else
  for pattern in "${COPY_BANNED[@]}" "${IDENTITY_BANNED[@]}"; do
    report_hits "$pattern" "$(cd "$ROOT" && grep -nEi -- "$pattern" "${PUBLISHED_SOURCES[@]}" 2>/dev/null)"
  done
  scope="repository sources"
fi

if [ "$failures" -eq 0 ]; then
  ok "no placeholder, wrong-entity or unverified-claim copy in the $scope"
fi

# ------------------------------------------------------------------- 4. verdict
printf '\n'
if [ "$failures" -gt 0 ]; then
  printf 'Policy copy gate FAILED with %d problem(s). Deploy blocked.\n' "$failures"
  printf 'Fix the copy, or update the expected facts above if the fact genuinely changed,\n'
  printf 'and record the change in legal-changelog.md.\n'
  exit 1
fi
printf 'Policy copy gate passed: %s, %d policy pages.\n' "$scope" "${#POLICY_PAGES[@]}"
