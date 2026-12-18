# Hardening CORS Allowlists, CSRF Tokens, and SameSite Cookie Flags (Siết chặt CORS Allowlist, CSRF Token và cờ bảo mật Cookie)

> **Category / Danh mục:** Cybersecurity & AppSec | **Repository:** `vbc-official/sec-csrf-cors-cookie-flags` | **License:** MIT

- **EN:** Configures strict Cross-Origin Resource Sharing (CORS) allowlists, anti-CSRF token validation, and HttpOnly/Secure/SameSite cookie attributes to prevent cross-origin data theft and state-changing attacks.
- **VI:** **Siết chặt CORS Allowlist, CSRF Token và cờ bảo mật Cookie** - Cấu hình danh sách cho phép CORS nghiêm ngặt, xác thực anti-CSRF token và thuộc tính HttpOnly/Secure/SameSite cho cookie để ngăn đánh cắp dữ liệu và thao tác giả mạo.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Hardening CORS Allowlists, CSRF Tokens, and SameSite Cookie Flags** (**Siết chặt CORS Allowlist, CSRF Token và cờ bảo mật Cookie**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Configuring API gateways, Express/FastAPI/Django/Next.js CORS middleware, or cookie-based authentication.
- Fixing security scan alerts for reflected `Access-Control-Allow-Origin`, `null` origin acceptance, or missing `SameSite` flags.
- Supporting cross-subdomain SPAs while protecting state-changing endpoints against Cross-Site Request Forgery (CSRF).

**Sample Prompts (EN / VI):**
- *"Use `sec-csrf-cors-cookie-flags` to execute Hardening CORS Allowlists, CSRF Tokens, and SameSite Cookie Flags for my current project."*
- *"Áp dụng skill `sec-csrf-cors-cookie-flags` (Siết chặt CORS Allowlist, CSRF Token và cờ bảo mật Cookie) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Hardening CORS Allowlists, CSRF Tokens, and SameSite Cookie Flags."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Never combine `Access-Control-Allow-Credentials: true` with wildcard `*`, `null`, or unvalidated reflected `Origin` headers.
- Always set `HttpOnly`, `Secure`, and `SameSite=Lax` (or `Strict`) on authentication/session cookies.
- Protect all cookie-authenticated state-changing endpoints with anti-CSRF tokens (synchronizer token or signed double-submit) and `Sec-Fetch-Site` checks.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Frontend & API Origins** | Exact production, staging, and preview origins allowed to call the API. |
| **Auth Transport Mechanism** | Cookie-based sessions, Bearer tokens in headers, or hybrid flows. |
| **Middleware Stack** | Reverse proxy (Nginx/Cloudflare) and application framework CORS/cookie configuration. |
| **State-Changing Endpoints** | All POST, PUT, PATCH, DELETE routes and any GET route with side effects. |

**Sample JSON Payload (`input.json`):**
```json
{
  "Frontend & API Origins": "<Exact production, staging, and preview origins a>",
  "Auth Transport Mechanism": "<Cookie-based sessions, Bearer tokens in headers,>",
  "Middleware Stack": "<Reverse proxy (Nginx/Cloudflare) and application>",
  "State-Changing Endpoints": "<All POST, PUT, PATCH, DELETE routes and any GET >"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

### Step 1: Enforce Exact CORS Origin Allowlisting
  - Replace dynamic `origin: true` or regex wildcards with an explicit `Set` of exact HTTPS origins.
  - Include `Vary: Origin` whenever the response varies by `Origin`, and explicitly reject `Origin: null`.

### Step 2: Lock Down Cookie Security Attributes
  - Set `HttpOnly: true`, `Secure: true`, `SameSite: 'lax'` (or `'strict'`) on all session and refresh cookies.
  - Use `__Host-` cookie prefix (`Secure`, `Path=/`, no `Domain` attribute) where cross-subdomain sharing is not required.

### Step 3: Implement CSRF Protection for Cookie Auth
  - Require a cryptographically random, session-bound CSRF token in a custom header (e.g., `X-CSRF-Token`) on all unsafe HTTP methods.
  - Verify `Origin` / `Referer` and `Sec-Fetch-Site` headers (`same-origin` or `same-site`) as defense-in-depth.

### Step 4: Eliminate Side Effects on GET Requests
  - Audit all GET endpoints (including OAuth callbacks, logout, and unsubscribe links) to ensure none perform unintended mutations without confirmation.
  - Ensure `Content-Type` is strictly validated (`application/json`) so simple HTML form submissions cannot bypass preflight checks.

### Step 5: Test Cross-Origin and CSRF Rejections
  - Verify `evil.com` and `app.com.evil.com` receive no `Access-Control-Allow-Origin` header.
  - Verify POST requests with a valid session cookie but missing/invalid CSRF token return 403 Forbidden.

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- CORS Credential Rule: If `Access-Control-Allow-Credentials: true`, `Access-Control-Allow-Origin` MUST be an exact match from a static allowlist.
- Cookie Prefix Rule: `__Host-session=...; Secure; HttpOnly; SameSite=Lax; Path=/` prevents subdomain cookie tossing.
- CSRF Coverage: Required on 100% of state-changing requests authenticated via ambient cookies.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Using `origin.endsWith('example.com')` which matches `evil-example.com`.
- [!] Setting `SameSite=None` without understanding it disables browser-level CSRF protection across sites.
- [!] Assuming `Content-Type: application/json` alone prevents CSRF when the server also parses `text/plain` or `application/x-www-form-urlencoded`.

### Verification Checklist
- [ ] Exact-match CORS middleware with `Vary: Origin` and `null` origin rejection.
- [ ] Hardened session cookie configuration (`__Host-`, `HttpOnly`, `Secure`, `SameSite`).
- [ ] Anti-CSRF token validation middleware covering all state-changing endpoints.
- [ ] Integration tests for evil origin, subdomain suffix bypass, and missing CSRF token.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/sec-csrf-cors-cookie-flags.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\sec-csrf-cors-cookie-flags` (Windows) or `~/.gemini/config/plugins/sec-csrf-cors-cookie-flags` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/sec-csrf-cors-cookie-flags/` into `.agents/skills/sec-csrf-cors-cookie-flags` or `.claude/skills/sec-csrf-cors-cookie-flags`.

### Repository Layout / Cấu trúc tệp
```text
sec-csrf-cors-cookie-flags/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/sec-csrf-cors-cookie-flags/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
