// Receives Content-Security-Policy violation reports.
//
// Cloudflare Pages Function, routed by _routes.json so it only runs for /api/*.
// Design constraints:
//   - POST only. Pages answers every other method with 405 automatically.
//   - Bounded: a report larger than 8 KB is refused, so the endpoint cannot be
//     used to push bulk data into the log.
//   - No storage, no cookie, no third party. One compact line per report goes to
//     the Pages real-time log, which is what makes a violation visible at all.
//   - Query strings are stripped from the reported URLs before logging, so a
//     visitor's search terms or a token in a URL never reach the log.
//
// Read the reports with:  npx wrangler pages deployment tail --project-name=surge-ev
// or Cloudflare dashboard -> Workers & Pages -> surge-ev -> Logs.

const MAX_BODY = 8192;

const stripQuery = (value) => {
  if (typeof value !== 'string' || value === '') return '';
  try {
    const url = new URL(value);
    return url.origin + url.pathname;
  } catch {
    // Not a URL (for example "inline" or "eval"): keep it short and literal.
    return value.slice(0, 300);
  }
};

const summarise = (payload) => {
  const report = Array.isArray(payload)
    ? payload[0]?.body
    : payload['csp-report'] || payload.body || payload;
  if (!report || typeof report !== 'object') return null;
  return {
    source: stripQuery(report['document-uri'] || report.documentURL),
    blocked: stripQuery(report['blocked-uri'] || report.blockedURL),
    directive: report['violated-directive'] || report.effectiveDirective || '',
    disposition: report.disposition || 'enforce',
  };
};

export async function onRequestPost({ request }) {
  const contentType = request.headers.get('content-type') || '';
  if (!/^application\/(csp-report|reports\+json)/i.test(contentType)) {
    return new Response(null, { status: 415 });
  }

  const declaredLength = Number(request.headers.get('content-length') || 0);
  if (declaredLength > MAX_BODY) {
    return new Response(null, { status: 413 });
  }

  const body = await request.text();
  if (body.length > MAX_BODY) {
    return new Response(null, { status: 413 });
  }

  let payload;
  try {
    payload = JSON.parse(body);
  } catch {
    return new Response(null, { status: 400 });
  }

  const summary = summarise(payload);
  if (!summary) {
    return new Response(null, { status: 400 });
  }

  console.log('csp-report', JSON.stringify(summary));
  return new Response(null, { status: 204 });
}
