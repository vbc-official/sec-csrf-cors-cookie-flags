#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="164"
SKILL_SLUG="sec-csrf-cors-cookie-flags"
REPO_URL="https://github.com/vbc-official/sec-csrf-cors-cookie-flags.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Frontend & API Origins" "Exact production, staging, and preview origins allowed to call the API."
  printf '  - %s: %s\n' "Auth Transport Mechanism" "Cookie-based sessions, Bearer tokens in headers, or hybrid flows."
  printf '  - %s: %s\n' "Middleware Stack" "Reverse proxy (Nginx/Cloudflare) and application framework CORS/cookie configuration."
  printf '  - %s: %s\n' "State-Changing Endpoints" "All POST, PUT, PATCH, DELETE routes and any GET route with side effects."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Exact-match CORS middleware with `Vary: Origin` and `null` origin rejection."
  printf '%s\n' "2. [ ] Hardened session cookie configuration (`__Host-`, `HttpOnly`, `Secure`, `SameSite`)."
  printf '%s\n' "3. [ ] Anti-CSRF token validation middleware covering all state-changing endpoints."
  printf '%s\n' "4. [ ] Integration tests for evil origin, subdomain suffix bypass, and missing CSRF token."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Enforce Exact CORS Origin Allowlisting"
  printf '   - %s\n' "Replace dynamic `origin: true` or regex wildcards with an explicit `Set` of exact HTTPS origins."
  printf '   - %s\n' "Include `Vary: Origin` whenever the response varies by `Origin`, and explicitly reject `Origin: null`."
  printf '%s\n' "2. Lock Down Cookie Security Attributes"
  printf '   - %s\n' "Set `HttpOnly: true`, `Secure: true`, `SameSite: 'lax'` (or `'strict'`) on all session and refresh cookies."
  printf '   - %s\n' "Use `__Host-` cookie prefix (`Secure`, `Path=/`, no `Domain` attribute) where cross-subdomain sharing is not required."
  printf '%s\n' "3. Implement CSRF Protection for Cookie Auth"
  printf '   - %s\n' "Require a cryptographically random, session-bound CSRF token in a custom header (e.g., `X-CSRF-Token`) on all unsafe HTTP methods."
  printf '   - %s\n' "Verify `Origin` / `Referer` and `Sec-Fetch-Site` headers (`same-origin` or `same-site`) as defense-in-depth."
  printf '%s\n' "4. Eliminate Side Effects on GET Requests"
  printf '   - %s\n' "Audit all GET endpoints (including OAuth callbacks, logout, and unsubscribe links) to ensure none perform unintended mutations without confirmation."
  printf '   - %s\n' "Ensure `Content-Type` is strictly validated (`application/json`) so simple HTML form submissions cannot bypass preflight checks."
  printf '%s\n' "5. Test Cross-Origin and CSRF Rejections"
  printf '   - %s\n' "Verify `evil.com` and `app.com.evil.com` receive no `Access-Control-Allow-Origin` header."
  printf '   - %s\n' "Verify POST requests with a valid session cookie but missing/invalid CSRF token return 403 Forbidden."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "CORS Credential Rule: If `Access-Control-Allow-Credentials: true`, `Access-Control-Allow-Origin` MUST be an exact match from a static allowlist."
  printf '  * %s\n' "Cookie Prefix Rule: `__Host-session=...; Secure; HttpOnly; SameSite=Lax; Path=/` prevents subdomain cookie tossing."
  printf '  * %s\n' "CSRF Coverage: Required on 100% of state-changing requests authenticated via ambient cookies."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
