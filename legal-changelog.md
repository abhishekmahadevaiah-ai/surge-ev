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
4. Commit on its own, using `policy: <summary> (YYYY-MM-DD)`. Do not mix policy edits with
   unrelated code, so `git log -- <file>` stays readable.
5. Leave `sitemap.xml` `<lastmod>` alone unless the text actually changed.
6. If the change is **material** — a new purpose, a new category of recipient, a new retention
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

## Known gaps carried in the current version

- The grievance address is city-level only (Tumakuru, Karnataka). A full registered office
  address is normally expected in a DPDP grievance notice.
- The mailbox and telephony providers are described by role, not by company name.
- The Terms of Use and Privacy Policy have not been reviewed by external Indian counsel in this
  workspace. Owner approval was recorded in chat; the documents are published on that basis.
