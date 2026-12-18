#!/usr/bin/env python3
"""Python runner and input validator for sec-csrf-cors-cookie-flags."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "164",
  "slug": "sec-csrf-cors-cookie-flags",
  "title": "Hardening CORS Allowlists, CSRF Tokens, and SameSite Cookie Flags",
  "description": "Configures strict Cross-Origin Resource Sharing (CORS) allowlists, anti-CSRF token validation, and HttpOnly/Secure/SameSite cookie attributes to prevent cross-origin data theft and state-changing attacks.",
  "category": "Cybersecurity & AppSec",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Frontend & API Origins",
      "detail": "Exact production, staging, and preview origins allowed to call the API."
    },
    {
      "field": "Auth Transport Mechanism",
      "detail": "Cookie-based sessions, Bearer tokens in headers, or hybrid flows."
    },
    {
      "field": "Middleware Stack",
      "detail": "Reverse proxy (Nginx/Cloudflare) and application framework CORS/cookie configuration."
    },
    {
      "field": "State-Changing Endpoints",
      "detail": "All POST, PUT, PATCH, DELETE routes and any GET route with side effects."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Enforce Exact CORS Origin Allowlisting",
      "actions": [
        "Replace dynamic `origin: true` or regex wildcards with an explicit `Set` of exact HTTPS origins.",
        "Include `Vary: Origin` whenever the response varies by `Origin`, and explicitly reject `Origin: null`."
      ]
    },
    {
      "stepTitle": "Lock Down Cookie Security Attributes",
      "actions": [
        "Set `HttpOnly: true`, `Secure: true`, `SameSite: 'lax'` (or `'strict'`) on all session and refresh cookies.",
        "Use `__Host-` cookie prefix (`Secure`, `Path=/`, no `Domain` attribute) where cross-subdomain sharing is not required."
      ]
    },
    {
      "stepTitle": "Implement CSRF Protection for Cookie Auth",
      "actions": [
        "Require a cryptographically random, session-bound CSRF token in a custom header (e.g., `X-CSRF-Token`) on all unsafe HTTP methods.",
        "Verify `Origin` / `Referer` and `Sec-Fetch-Site` headers (`same-origin` or `same-site`) as defense-in-depth."
      ]
    },
    {
      "stepTitle": "Eliminate Side Effects on GET Requests",
      "actions": [
        "Audit all GET endpoints (including OAuth callbacks, logout, and unsubscribe links) to ensure none perform unintended mutations without confirmation.",
        "Ensure `Content-Type` is strictly validated (`application/json`) so simple HTML form submissions cannot bypass preflight checks."
      ]
    },
    {
      "stepTitle": "Test Cross-Origin and CSRF Rejections",
      "actions": [
        "Verify `evil.com` and `app.com.evil.com` receive no `Access-Control-Allow-Origin` header.",
        "Verify POST requests with a valid session cookie but missing/invalid CSRF token return 403 Forbidden."
      ]
    }
  ],
  "rules": [
    "CORS Credential Rule: If `Access-Control-Allow-Credentials: true`, `Access-Control-Allow-Origin` MUST be an exact match from a static allowlist.",
    "Cookie Prefix Rule: `__Host-session=...; Secure; HttpOnly; SameSite=Lax; Path=/` prevents subdomain cookie tossing.",
    "CSRF Coverage: Required on 100% of state-changing requests authenticated via ambient cookies."
  ],
  "pitfalls": [
    "Using `origin.endsWith('example.com')` which matches `evil-example.com`.",
    "Setting `SameSite=None` without understanding it disables browser-level CSRF protection across sites.",
    "Assuming `Content-Type: application/json` alone prevents CSRF when the server also parses `text/plain` or `application/x-www-form-urlencoded`."
  ],
  "checklist": [
    "Exact-match CORS middleware with `Vary: Origin` and `null` origin rejection.",
    "Hardened session cookie configuration (`__Host-`, `HttpOnly`, `Secure`, `SameSite`).",
    "Anti-CSRF token validation middleware covering all state-changing endpoints.",
    "Integration tests for evil origin, subdomain suffix bypass, and missing CSRF token."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
