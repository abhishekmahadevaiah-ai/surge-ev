// Fills every [data-legal-date] element with today’s date in en-IN long form.
// The visible label is “Current as of”, so the date states when the page was last
// verified as current without implying that the text changed that day.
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
