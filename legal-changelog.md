# SURGE policy revision log

Internal record. This file is not part of the deployed site: the Pages workflow publishes an
explicit allowlist of public files, so this document stays in the repository only.

## Why this file exists

Each policy page displays **“Last updated: <today>”**. That stamp is filled at page load by
`legal-dates.js`, so it shows the day the page was read, not the day the wording changed.
This log is the authoritative answer to “what did the policy say on a given date, and when was
it approved?”.

Each `<time data-legal-date>` element also carries `data-legal-version="YYYY-MM-DD"` — the real
publication date of the current wording. It is not shown to visitors, but it can be read from the
DOM or the source and must be updated in the same commit as any text change.

## How to change policy text

1. Change the wording in the relevant `.html` file(s).
2. Update `data-legal-version` on every page you edited, and the static fallback date inside the
   same `<time>` element, to the publication date.
3. Add a row to the table below: date, pages, clauses, what changed, why, approver, commit.
4. Run `bash scripts/check-policy-copy.sh` before committing. The deploy workflow runs the same
   script against the staged bundle and blocks publication on any failure. If a published fact
   (address, email, phone, legal name) changes, update the expected value at the top of that
   script in the same commit.
5. Commit on its own, using `policy: <summary> (YYYY-MM-DD)`. Do not mix policy edits with
   unrelated code, so `git log -- <file>` stays readable.
6. Leave `sitemap.xml` `<lastmod>` alone unless the text actually changed.
7. If the change is **material** — a new purpose, a new category of recipient, a new retention
   period, a new data type — treat it as a fresh consent event: update the consent banner copy,
   re-prompt visitors, and record the date the new consent flow went live here.

## Recovering a previous version

    git log --oneline -- privacy-policy.html
    git show <commit>:privacy-policy.html > /tmp/privacy-<date>.html

Because the visible date rolls forward, a printed page or PDF only proves when it was printed.
For any dispute, produce the version from this repository at the relevant commit.

## When a real revision date is needed

If a regulator, customer or court asks for the effective date of a version, quote
`data-legal-version` and the matching commit. If the business later decides the public stamp
should stop rolling, the one-line change is to drop the `legal-dates.js` script from the page and
leave the static date in place.

## Revision log

| Published | Pages | Clauses | Change | Approved by | Commit |
| --- | --- | --- | --- | --- | --- |
| 2026-12-17 | Privacy, Terms, Cookies, Refund, Delete account | All | Rebuilt the Privacy Policy and Terms of Use on a DPDP Act 2023 / DPDP Rules 2025 structure with SURGE as the contracting party; added the account-deletion page; added retention table values (enquiries 24 months, analytics 14 months, logs 12 months); published the Grievance Officer as a role; removed draft-review banners and internal review notes | Business owner (Kombai session, 17 Dec 2026) | `b7f582f` and the commit that carries this row |
| 2026-12-17 | Privacy, Terms, Cookies, Refund, Delete account, Contact | Privacy §1, §11.1; Terms §1.1, §17.2; Cookie “Changes and questions”; Refund “Contact”; contact card; shared footer on all six pages | Published the registered office supplied by the owner — “Amulya, 5th B Cross, Maruthi Nagar, Tumkur 572102, Karnataka, India” — including in the DPDP grievance notice, and replaced the contact-page statement that no address was supplied. Not a material change: no new purpose, recipient or retention period, so no fresh consent prompt. Same-day revision, version unchanged at 2026-12-17 | Business owner (Kombai session, 17 Dec 2026) | the commit that carries this row (with `scripts/check-policy-copy.sh`) |
| 2026-12-17 | Delete account, Privacy §10, Terms 17.4 | `/app-account-delete` rebuilt; link text on two pages | Restructured the deletion page on the shape of the reference deletion page the business supplied: request steps first, the in-app route, money left on the account, lost access, what is deleted, what is kept, browser data, timing, escalation and further reading. Adaptations, not omissions: the reference's in-app delete button and its balance-refund clause were rewritten because SURGE publishes no app and holds no customer balance, and the page states that plainly while keeping the email route. The reference's company, address and support channels were not carried over. Heading and link text changed to “Delete your SURGE account”. Same-day revision, version unchanged at 2026-12-17 | Business owner (Kombai session, 17 Dec 2026) | the commit that carries this row |
| 2026-12-17 | Delete account | `/app-account-delete` intro and the app section | Recorded the owner's statement that the SURGE app is listed on Google Play and the App Store as coming soon. The page now says the app cannot be installed yet, that deletion will be available in-app from the profile once it is released, and that the email route needs no app and deletes the same data. This replaces the earlier “SURGE does not publish an app” wording. Not material: no new purpose, recipient or retention period. Same-day revision, version unchanged at 2026-12-17 | Business owner (Kombai session, 17 Dec 2026) | the commit that carries this row |

## Known gaps carried in the current version

- The registered office is published as the owner supplied it on 17 December 2026: “Amulya,
  5th B Cross, Maruthi Nagar, Tumkur 572102, Karnataka, India”. The spelling “Tumkur” follows
  that instruction rather than the “Tumakuru” used elsewhere on the site, so reconcile it with
  the incorporation certificate before quoting it in a dispute.
- The address, email, phone and legal name are also declared in
  `scripts/check-policy-copy.sh`, which fails the deploy if a page drifts from them.
- The mailbox and telephony providers are described by role, not by company name.
- The Terms of Use and Privacy Policy have not been reviewed by external Indian counsel in this
  workspace. Owner approval was recorded in chat; the documents are published on that basis.
