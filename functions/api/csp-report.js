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

// Neither of the two injections this site currently triggers can be fixed from
// the repository: the Web Analytics beacon and the JS Detections loader are both
// added by the edge after our HTML leaves origin, and the loader carries a
// per-request token, so no hash or nonce can ever allow it. Labelling them keeps
// the log readable without hiding anything: turn them off in the Cloudflare zone
// and these lines stop appearing on their own.
const kindOf = (blocked, directive) => {
  if (blocked.startsWith('https://static.cloudflareinsights.com/')) return 'cloudflare-beacon';
  if (blocked === 'inline' && directive.startsWith('script-src')) return 'inline-script';
  return 'other';
};

const summarise = (payload) => {
  const report = Array.isArray(payload)
    ? payload[0]?.body
    : payload['csp-report'] || payload.body || payload;
  if (!report || typeof report !== 'object') return null;
  const blocked = stripQuery(report['blocked-uri'] || report.blockedURL);
  const directive = report['violated-directive'] || report.effectiveDirective || '';
  return {
    source: stripQuery(report['document-uri'] || report.documentURL),
    blocked,
    directive,
    disposition: report.disposition || 'enforce',
    kind: kindOf(blocked, directive),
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
