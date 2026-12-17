# SURGE — Your Electric Pit Stop

Static responsive site for **SURGE Energy Pvt. Ltd.** The public homepage is `index.html`; brand and support data is centralized in `site-config.js`.

## Public routes

- `/` — homepage
- `/contact` — contact/support enquiry handoff
- `/privacy-policy` — privacy policy
- `/terms-and-conditions` — terms of use
- `/cookie-policy` — cookie and consent information
- `/refund-cancellation-policy` — refund/cancellation policy
- `/app-account-delete` — account and data deletion requests

All policy pages remain visible in the shared site footer. The wording is published: it was approved by the business owner in chat and has not been reviewed by external Indian counsel.

## Brand facts supplied for the current release

- Legal/business name: **SURGE Energy Pvt. Ltd.** (operator should confirm against corporate records)
- Brand/tagline: **SURGE / YOUR ELECTRIC PIT STOP**
- Official support: **support@surgecharging.com / +91 9110605621**
- Site: **https://www.surgecharging.com/**
- Current product facts supplied for the public site: **120 kW DC fast charging / dual CCS2 / Tumakuru, Karnataka**
- Registered office: **Amulya, 5th B Cross, Maruthi Nagar, Tumkur 572102, Karnataka, India** (supplied by the owner; reconcile the spelling with the incorporation certificate). Do not present the Tumakuru charging destination as the registered office.
- App status (owner statement, 17 December 2026): the SURGE app is listed on Google Play and the App Store as **coming soon**. It cannot be installed yet, so account deletion is handled by support. No store link is published.
- Link previews use `og-image.png`, a 1200 × 630 PNG rendered from `tools/og-card.html`. Neither `tools/` nor `scripts/` is published.

## Policy copy gate

`scripts/check-policy-copy.sh` blocks the Cloudflare Pages deploy when placeholder text, a wrong
entity or an unverified claim reaches the bundle, and when a required legal fact is missing, stale
or inconsistent across the policy pages. The workflow runs it after assembly and before deploy, so
it inspects exactly the bytes Cloudflare receives.

```bash
bash scripts/check-policy-copy.sh                 # repository sources
bash scripts/check-policy-copy.sh <publish-dir>   # sources + staged bundle, as CI does
```

The expected address, email, phone and legal name are declared at the top of the script, so
changing one of those facts means changing it there too. The five policy pages must share one
`data-legal-version`, that version must match each page's visible date, and it must appear in
`legal-changelog.md`. The gate also requires the CSP reporting endpoint and its headers, and it
fails on any inline `style=` attribute, because `style-src` without `'unsafe-inline'` blocks them.

## Security reporting

`/api/csp-report` is a Cloudflare Pages Function ([functions/api/csp-report.js](./functions/api/csp-report.js))
that receives Content-Security-Policy violation reports. It accepts `POST` with
`application/csp-report` or `application/reports+json` only, refuses bodies over 8 KB, strips query
strings, and writes one line to the Pages log — no storage, no cookie, no third party.
`_routes.json` keeps Functions off every other path, so the rest of the site stays static.

```bash
npx wrangler pages deployment tail --project-name=surge-ev
```

Each line ends with a `kind`: `cloudflare-beacon` and `inline-script` are injected by the Cloudflare
zone after our HTML leaves origin and can only be removed in the dashboard, while `other` is
anything that came from this repository. Values are in [PRE-PUBLISH-AUDIT.md](./PRE-PUBLISH-AUDIT.md).

Measured statuses: `204` accepted for both `application/csp-report` and `application/reports+json`,
`415` wrong content type, `413` body over 8 KB, `400` unparseable JSON, `405` for a non-POST method
that reaches the runtime (`PUT`), and `404` for `GET`, which Pages serves as a static miss because
only a POST handler is exported.

Browsers dispatch reports from the network stack, not the page, and batch them, so an automated
session cannot observe the delivery request even though the report is generated. Confirm arrival in
the Pages log rather than in the browser network panel.

Two Cloudflare dashboard features inject into the deployed HTML and should stay off: Web Analytics
RUM (`static.cloudflareinsights.com`, blocked by our CSP and therefore only generating violations)
and Email Address Obfuscation (`/cdn-cgi/l/email-protection`, which breaks `mailto:` links when
JavaScript is unavailable and makes production diverge from this repository).

## Local preview

Run a static file server from the repository root, for example:

```powershell
py -m http.server 8080
```

Then visit <http://localhost:8080/>. This only previews the static files; it does not configure the production form backend.

## Consent, form and third parties

- Google Analytics 4 is injected by `site-enhancements.js` only after the visitor chooses “Allow analytics”. The consent selection is held in browser local storage; it is not a cookie.
- Google Fonts remain loaded from Google’s stylesheet; Tabler Icons Webfont 3.35.0 and its MIT license are vendored at `assets/vendor/tabler-icons/`, so icon glyphs do not depend on a third-party CDN at runtime. The homepage hero uses a Pexels-hosted stock charging-station photo by Reinhard Bruckner; its visible attribution and alt text state that it is illustrative, not a verified SURGE site. The homepage also requests Anime.js from esm.sh for decorative SVG motion; these image/font/motion requests are separate from analytics consent. The confirmed Tumakuru Google Maps destination opens only after the visitor chooses its outbound link or “Load interactive Google Map”; the iframe is created on click and makes no map request on initial page view.
- The contact form performs browser-side validation and opens a prefilled email draft to the official support inbox. It cannot confirm delivery. It is not backed by a server endpoint and does not provide server-side validation, rate limiting, abuse monitoring or duplicate-submission protection.
- Google Forms configuration remains unused. Do not say that the static form is connected to Google Forms.
- The full data-flow register, field-level form map, unresolved decisions and pre-launch checks are in [PRE-PUBLISH-AUDIT.md](./PRE-PUBLISH-AUDIT.md). Public pages version the support config URL so returning browsers fetch the current contact address after deployment.

## Deployment safeguard

The GitHub Actions workflow at `.github/workflows/deploy.yml` deploys on pushes to `main` and stages an explicit allowlist of public assets instead of uploading repository root documentation and archived previews. A SURGE-authorized user attested that counsel/owner approval and release gates are complete; that attestation is not independently verified by this repository. Future pushes to `main` trigger production deployment.

Before any release, test the production response headers, clean URLs, form experience, consent accept/reject/withdraw behavior and third-party network requests. Confirm HTTPS and the CSP against the final live deployment. Perform desktop, tablet, mobile, keyboard and screen-reader QA. No legal review or external security penetration test is claimed in this repository.
