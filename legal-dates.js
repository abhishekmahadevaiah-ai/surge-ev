// Fills every [data-legal-date] element with today’s date in en-IN long form.
// The pages label this value “Last updated:”, at the business owner’s request, so the stamp
// reflects the day the page was served rather than the day the wording changed.
//
// The real publication date of the current wording lives in the same element, as
// data-legal-version="YYYY-MM-DD", and as the static text inside the element (which is what
// visitors without JavaScript and crawlers see). Update both, plus legal-changelog.md, in the
// same commit whenever the policy text changes.
(() => {
  const targets = document.querySelectorAll('[data-legal-date]');
  if (!targets.length) return;

  const today = new Date();
  if (Number.isNaN(today.getTime())) return;

  const label = new Intl.DateTimeFormat('en-IN', {
    day: 'numeric',
    month: 'long',
    year: 'numeric',
  }).format(today);

  const iso = [
    today.getFullYear(),
    String(today.getMonth() + 1).padStart(2, '0'),
    String(today.getDate()).padStart(2, '0'),
  ].join('-');

  targets.forEach((element) => {
    element.textContent = label;
    element.setAttribute('datetime', iso);
  });
})();
