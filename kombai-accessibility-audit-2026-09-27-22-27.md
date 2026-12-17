# SURGE accessibility audit and remaining manual checks

**Date:** 27 September 2026 (UTC)
**Target:** local candidate and deployed `https://www.surgecharging.com/` release `e49af87`
**Automated engine:** axe-core 4.11.1 via Kombai browser
**Scope:** homepage, contact and current policy routes; keyboard, responsive, consent, gallery, map and theme interactions. This is not a certification or a substitute for assistive-technology and real browser-zoom testing.

## Latest manual follow-up — 27 September 2026, 18:46 UTC

- At a 390 × 844 mobile emulation, the hero media/image share the same 375px frame. Gallery cards and images share aligned left/top edges and a consistent 16:9 image ratio; the partial next-card preview is the intended swipe-carousel treatment. No top-image misalignment was reproduced.
- At a 320 CSS-pixel viewport, the homepage reflowed without horizontal overflow. Contact and Refund/Cancellation pages initially exposed a forced minimum width from `legal.css`; this was removed so these pages can fit narrower layout viewports. Follow-up measurement after the CSS change is recorded below.
- An additional 280px edge-width check exposed a small homepage overflow caused by the compact header still showing the full brand tagline. A <=300px rule now hides only that tagline and tightens header gaps; final 280px check is recorded below.
- Browser-zoom shortcut attempts (`Ctrl+=` and `Ctrl+Shift+=`, eight presses each, followed by `Ctrl+0`) did **not** change inner width, device-pixel ratio or visual viewport scale. They are not counted as 200%/400% zoom. Widths 280/320/390/768 below are responsive viewport tests only.
- Screen-reader process availability on the Windows host: Narrator is installed but was not running; NVDA and JAWS were not found. I did not start speech software because the browser session does not expose audible speech to this review. No real spoken SR test is claimed complete.
- Browser keyboard and accessibility-semantics checks (not an SR pass): the skip link focused and points to `#main-content`; mobile menu opened with expanded state/name, Escape closed it and returned focus; the theme toggle announced its accessible name/state through attributes and persisted dark across reload before returning to light; gallery arrow/button navigation updated the polite status and disabled Next at slide 3; the named complementary consent banner exposed both choice buttons, Necessary only left analytics unloaded, and reopening settings focused Necessary only; an empty contact submit focused Name and exposed the polite validation status; activating the map created a titled iframe and focused it. No form was sent.
- **Remaining assistive-technology work:** actual spoken announcement/navigation tests with Narrator/NVDA/JAWS/VoiceOver/TalkBack remain open; the accessibility tree and DOM attributes are not substitutes for listening.
- **Remaining zoom work:** actual browser UI zoom at 200% and 400% remains open for home/contact/a long policy, in both themes. The browser-control shortcuts did not take effect, so rerun on a browser session where real zoom controls are available; do not mark the responsive-width checks as zoom passes.

### Final responsive and automation recheck — 27 September 2026, 19:00 UTC

| Route | 280 CSS px | 320 CSS px | 390 CSS px | 768 CSS px |
| --- | --- | --- | --- | --- |
| Homepage | No horizontal overflow after compact-header fix | No overflow | No overflow | No overflow |
| Contact | No horizontal overflow after removing the 320px min-width | No overflow | No overflow | No overflow |
| Privacy Policy | No horizontal overflow | No overflow | No overflow | No overflow |
| Refund / Cancellation Policy | No horizontal overflow | No overflow | No overflow | No overflow |

At 390px, the local hero image bounds match its media frame (x=0, width≈375px); each gallery card/image pair aligns within the same card and its image remains 16:9. The second card’s visible edge is the deliberate swipe-carousel preview. At 280px, the first gallery image similarly aligns within its card; page-level overflow is zero. No top-image misalignment reproduced in the local mobile build or live visual review.

Axe-core 4.11.1 reported **zero violations** on the changed local homepage at 280 × 844 and contact page at 320 × 844. These are automated results, not manual AT or zoom passes.

The detailed keyboard interactions were repeated on the deployed homepage/contact: skip link focus; menu expand/name and Escape/focus return; theme accessible state and persistence across reload; gallery ArrowRight and previous/next announcements/state; Necessary-only consent and reopened focus; invalid contact form focus/status; and a titled, user-triggered map iframe receiving focus. No contact email was sent. The map iframe had no frame before activation and one afterward. These checks inspected keyboard behavior, DOM states and accessibility snapshots, not spoken announcements.

The local responsive fixes are present in `legal.css` and `v7.css` in this workspace. They are **not included in deployed release `e49af87`**; production was not changed or redeployed as part of this check.

## Summary

- User-attached homepage result at 390 × 844 reported zero axe violations.
- Fresh local snapshots reported **zero axe violations** on the homepage in light and dark themes at 390 × 844, contact at 390 × 844, and Privacy, Terms, Cookie and Refund/Cancellation routes at 659 × 714.
- Latest narrow-layout checks removed the legal pages' fixed 320px minimum width and corrected the compact homepage header at <=300px. The homepage, contact, privacy and refund-policy routes were checked at local CSS viewport widths of 280, 320, 390 and 768px; 200%/400% browser zoom was not achieved.
- Actual speech output with a screen reader and true 200%/400% browser zoom remain untested. An accessibility-tree inspection or a narrow viewport alone does not count as either test.

## Verified local findings

### Theme and visual state

- `site-theme.js` now uses `surge-theme-v2` and defaults to `light`, regardless of an older `surge-theme=dark` value or the operating system’s dark preference.
- On a no-v2-preference reload the root theme was `light`, body background `rgb(255, 255, 255)`, and theme-color meta content `#FFFFFF`.
- The visible toggle still switches to dark, updates its accessible state/name, persists `dark` across reload, and likewise persists a return to light. Light mode renders across the homepage, contact and policy pages.
- The local homepage was reviewed at desktop and mobile sizes. The 280/320 px CSS viewport fixes keep the document from horizontal overflow; the gallery retains its own horizontal scrolling area.

### Interaction and form states

- Mobile menu activation set `aria-expanded=true`; Escape closed it, set the value false and returned focus to the menu toggle.
- Gallery ArrowRight moved the settled status from illustration 1 through 2 to 3, next became disabled on slide 3, and previous returned to slide 2. All three image resources loaded in one review pass.
- The map frame count was zero before activation and one after choosing “Load interactive Google Map”.
- With consent cleared, the consent banner appeared and no analytics script/`gtag` was present before choice. “Necessary only” stored the necessary choice and left analytics unloaded; privacy settings could be reopened.
- Empty contact-form submission remained invalid, focused `#contact-name`, and presented the existing live validation message. No email draft was opened or sent.
- Reduced-motion emulation reported the preference and prevented the homepage reveal-animation class from being enabled.

### Automated snapshot matrix

| Page/state | Viewport | axe-core 4.11.1 result |
| --- | ---: | --- |
| Home, light (fresh preference; prior dark key present) | 390 × 844 | 0 violations |
| Home, dark | 390 × 844 | 0 violations |
| Contact, light; empty-form validation then scan | 390 × 844 | 0 violations |
| Privacy Policy | 659 × 714 | 0 violations |
| Terms & Conditions | 659 × 714 | 0 violations |
| Cookie Policy | 659 × 714 | 0 violations |
| Refund / Cancellation Policy | 659 × 714 | 0 violations |

Axe scans cover detectable rule failures in a snapshot; they do not confirm announcement quality, end-to-end keyboard usability, zoom reflow, or third-party iframe usability.

## Environment notes and limitations

- Google Fonts, the Pexels hero photo and generated gallery image host returned intermittent network failures (`status 0`) during uncached isolated-browser page loads. They rendered/loaded in other local passes. Check production cold-cache behavior; keep fallback text/layout usable if those hosts are unavailable.
- The local preview is a custom static server. It cannot validate Cloudflare Pages response headers and redirect semantics; those were checked separately on the deployed origin below.
- Google Fonts and remote image requests failed intermittently in uncached Kombai-browser local runs, though all three generated gallery images and the Pexels hero loaded on the final production run. Continue to monitor cold-cache third-party asset availability.
- Narrator is installed on the Windows host but was not running; NVDA and JAWS were not found. Actual speech was not listened to. Browser zoom shortcut attempts did not change browser scale; these are not valid 200%/400% zoom tests.

## Required human screen-reader follow-up — not yet completed

Record assistive technology, browser, operating system, date and outcome for each test. Test the actual live deployment using a keyboard and listening to announcements, not only the accessibility tree.

- [ ] **Windows + NVDA + Firefox or Chrome:** navigate by landmarks and headings; verify skip link; inspect focus order; announce the menu toggle state/name, open it, close with Escape and confirm focus return.
- [ ] **Gallery:** enter the labelled carousel region; confirm slide/position context; use Left/Right arrows and previous/next buttons; listen for the polite settled-slide status after each change and after touch/trackpad swipe; verify disabled controls are announced and usable.
- [ ] **Theme and consent:** verify the theme button’s name/state after each toggle; on a cleared consent profile listen to the banner and choices, select Necessary only, reopen settings, and verify focus and updated analytics preference announcements.
- [ ] **Contact:** keyboard-submit empty form, confirm the first invalid field and error/status are announced; correct fields and acknowledgement. Do not send a real enquiry without authorization.
- [ ] **Map:** verify the load button has a useful name and the newly inserted, titled Google Maps frame is introduced coherently; note cross-origin limitations.
- [ ] **JAWS + supported Windows browser (if available):** repeat menu, carousel/status and contact validation paths; log any differences.
- [ ] **macOS/iOS VoiceOver + Safari (if available):** repeat landmark/heading navigation, menu, gallery, consent, form and map checks.
- [ ] **Android TalkBack + Chrome (if available):** repeat swipe-navigation order, gallery controls/status, consent banner and form/error tests.
- [ ] Separate a platform combination that was unavailable from a completed test; do not mark unavailable combinations as passing.

## Required real browser zoom/reflow follow-up — not yet completed

- [ ] In current desktop Chrome or Firefox, record browser/OS and test actual 200% and 400% browser zoom on home, contact and at least one long policy route. Reset to 100% after each run.
- [ ] For WCAG 1.4.10-style reflow, test 400% at a 1280 CSS-pixel-wide browser window (approximately a 320 CSS-pixel layout width). Verify text and controls reflow without page-level horizontal scroll, clipped content, overlaps or lost functionality. The charging carousel may scroll horizontally within its own labelled region; ensure those cards and their controls remain reachable.
- [ ] Verify navigation, primary actions, theme toggle, privacy-settings control, consent choices, contact fields/errors, footer links and long policy paragraphs at increased zoom.
- [ ] Repeat key checks in light and dark themes; capture screenshots at each zoom level and attach them to the completed audit record.
- [ ] If any overflow or clipping appears, record the selector/element and viewport/zoom, fix it, and rerun axe plus the same manual steps.

## Post-deployment verification — 27 September 2026, 18:26 UTC

- **Production release:** `e49af87` (`Bust cached theme and gallery scripts`) is at `origin/main`. GitHub Actions deployment run [36340455523](https://github.com/abhishekmahadevaiah-ai/surge-ev/actions/runs/36340455523) completed successfully. The release that introduced the content/theme change was `0fd95e9`; this follow-up added cache-busted URLs for `site-theme.js`, `v7.css` and `v7.js` on the homepage, plus the versioned theme script on contact, policy and 404 routes after production checks exposed stale asset cache behavior.
- **Light-first verified on production:** with legacy `surge-theme=dark` seeded and v2 preference absent, `https://www.surgecharging.com/` loaded `data-theme=light`, white body `rgb(255, 255, 255)`, and `#FFFFFF` theme color using `/site-theme.js?v=20260927-6`. The visible control continued to toggle dark/light and preserve the selected v2 preference on reload. The v7 stylesheet/script loaded with `?v=20260927-2`.
- **Live responsive/interaction checks:** at 320, 390, 768 and 1440 CSS px, document scroll width did not exceed client width. Gallery ArrowRight advanced the settled status to illustrations 2 and 3, disabled the next control at slide 3, and all three 1024px natural-width illustration images loaded. Mobile navigation Escape closed the menu and returned focus to its toggle. No map iframe was present initially; activating the map control inserted one.
- **Production automated scans:** axe-core 4.11.1 reported **zero violations** on the homepage at 390 × 844 and the contact page at 390 × 844 (including its empty-form validation state). Automated results do not certify screen-reader or zoom behavior.
- **Route/security smoke check:** homepage, contact, Privacy, Terms, Cookie and Refund/Cancellation routes, and versioned CSS/JS asset URLs returned 200. Production responses included CSP, HSTS (`max-age=31536000; includeSubDomains`), `X-Frame-Options: SAMEORIGIN`, and `X-Content-Type-Options: nosniff`. Internal audit and README paths returned 404. `/index-legacy-20260927.html` and the other legacy preview paths redirected to `/`; the final path rendered the current homepage without legacy claims.
- **Still outstanding:** true 200%/400% browser zoom/reflow and spoken screen-reader QA (NVDA, JAWS, VoiceOver and TalkBack combinations where available). Keep the checklist above open; no actual assistive-technology speech test or browser zoom test is claimed complete. Policy wording remains marked draft pending counsel-approved final text.

## Real browser zoom — completed 17 December 2026

Browser-control shortcuts (`Ctrl+=`, `Ctrl+Shift+=`) still did not change the page scale in the automated Chrome for Testing session, so the zoom was applied through Chrome’s own **Settings → Appearance → Page zoom** control instead, and confirmed by reading the selected value back from the settings page.

| Zoom | Layout width (CSS px) | Device pixel ratio | Routes checked | Page-level horizontal scroll |
| --- | ---: | ---: | --- | --- |
| 100% | 1265 | 1 | Home, Contact, Refund / Cancellation | None |
| 200% | 632 | 2 | Home, Contact, Refund / Cancellation | None |
| 400% | 316 | 4 | Home, Contact, Refund / Cancellation | None |

At 200% and 400% the homepage collapsed to its single-column layout, the header held its brand, menu and theme controls without clipping, the hero image stayed inside its media frame (0 → 632 px at 200%, 0 → 316 px at 400%), and each gallery image stayed within its card with the 16:9 ratio intact. The contact form fields, labels and hints fit the layout width, and the long policy paragraphs wrapped without breakout. The only element extending past the viewport at 400% was the decorative `.energy-wave` SVG, which sits inside an `overflow: hidden` section; document scroll width equalled client width (316 px), so no page-level scroll was created.

Zoom was reset to 100% after the checks.

## Privacy Policy rewrite — 17 December 2026

The Privacy Policy was rebuilt on a DPDP Act 2023 / DPDP Rules 2025 section structure with an in-page contents list and two data tables.

- Layout: no page-level horizontal overflow at 1440, 1024, 768, 390, 320 or 316 CSS pixels, in light and dark themes.
- Tables: real `<table>` markup with captions and row headers above the tablet breakpoint; below 42rem each row becomes a labelled block (`data-label`) so the Basis and Retention columns stay readable on a phone instead of clipping. Both table wrappers are labelled, focusable regions.
- Contents list collapses from two columns to one on narrow screens; its anchor links land on the correct section headings.
- Axe-core 4.11.1: **zero violations** at 390 × 844, including `color-contrast`, `th-has-data-cells`, `scope-attr-valid` and `scrollable-region-focusable`.
- Dark theme: table head, cells and contents box use the dark surface and border tokens.
- Not covered: spoken screen-reader output, which remains open as described above. Google Fonts failed intermittently (status 0) in isolated local loads; the page falls back to Arial, Impact and monospace.

### Policy set review — 17 December 2026, final

Five policy pages were reviewed at 1440 and 390 CSS pixels, in light and dark themes: Privacy Policy, Terms of Use, Cookie Policy, Refund / Cancellation Policy and Delete your account or data.

| Page | Date line | Contents links resolve | Footer links | Horizontal overflow | axe at 390 × 844 |
| --- | --- | --- | --- | --- | --- |
| Privacy Policy | Last updated: 17 December 2026 | 15 of 15 | 7 | None | 0 violations |
| Terms of Use | Last updated: 17 December 2026 | 18 of 18 | 7 | None | 0 violations |
| Cookie Policy | Last updated: 17 December 2026 | n/a (no contents list) | 7 | None | 0 violations (earlier pass) |
| Refund / Cancellation | Last updated: 17 December 2026 | n/a (no contents list) | 7 | None | 0 violations (earlier pass) |
| Delete your account or data | Last updated: 17 December 2026 | n/a (no contents list) | 7 | None | 0 violations |

The date is injected by `legal-dates.js` into `[data-legal-date]` with an ISO `datetime` attribute; with JavaScript disabled the static “17 December 2026” remains. No policy page mentions a wallet. Dark theme renders the meta line, review banner, contents box and tables on the dark surface tokens.

Anomaly noted for the deployment check: the in-app browser profile carried an analytics consent from earlier testing, so Google Analytics requests appear in these runs. That is the consent banner working as intended, not an unconsented load; a cleared profile shows the banner and no analytics script.
