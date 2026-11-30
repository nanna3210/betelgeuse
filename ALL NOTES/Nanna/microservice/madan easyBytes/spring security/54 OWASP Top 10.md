---
notion_page_id: 3f5db6aa-17a8-816e-96b6-f1a548e17024
---
Great — here’s a focused, practical explanation of the **OWASP Top 10 (web applications, 2021 edition)**: what each risk means, a short example, the impact, and how to mitigate it. I’ll cite the official OWASP pages for the most important items. ([OWASP Foundation](https://owasp.org/www-project-top-ten/?utm_source=chatgpt.com "OWASP Top Ten"))

---

# OWASP Top 10 — (Web apps, 2021 edition) — quick reference

> Source & scope: the OWASP Top 10 (2021) — the community-ranked list of the most critical web application security risks. ([OWASP Foundation](https://owasp.org/www-project-top-ten/?utm_source=chatgpt.com "OWASP Top Ten"))

---

## A01 — Broken Access Control

**What:** App allows users to act outside their intended permissions (e.g., view/modify other users’ data, force actions reserved for admins). ([OWASP Foundation](https://owasp.org/Top10/A01_2021-Broken_Access_Control/?utm_source=chatgpt.com "A01 Broken Access Control - OWASP Top 10:2021"))  
**Example:** API returns any user’s profile by changing an `id` parameter (no authorization check).  
**Impact:** Data breach, privilege escalation, unauthorized actions.  
**Mitigation:** Enforce server-side authorization on every request, follow “deny by default”, use least privilege, test for IDORs and access-control bypasses, centralize access checks.

---

## A02 — Cryptographic Failures

**What:** Failures in encryption or key management (previously “Sensitive Data Exposure”); includes weak/absent encryption, hard-coded keys, or transmitting secrets in clear text. ([OWASP Foundation](https://owasp.org/Top10/A02_2021-Cryptographic_Failures/?utm_source=chatgpt.com "A02 Cryptographic Failures - OWASP Top 10:2021"))  
**Example:** Storing passwords without hashing or using a broken algorithm (MD5), or sending secrets over HTTP.  
**Impact:** Data disclosure, account takeover, replay attacks.  
**Mitigation:** Use strong, current algorithms (e.g., bcrypt/Argon2 for passwords, TLS 1.2+ for transport), avoid custom crypto, manage keys securely (KMS/HSM), don’t hard-code secrets.

---

## A03 — Injection

**What:** Untrusted input is interpreted as code/commands (SQL, NoSQL, OS, LDAP, Xpath, EL, etc.). SQLi is classic example. ([OWASP Foundation](https://owasp.org/Top10/A03_2021-Injection/?utm_source=chatgpt.com "A03 Injection - OWASP Top 10:2021"))  
**Example:** `SELECT * FROM users WHERE name = '` + userInput + `'` → attacker supplies `' OR '1'='1`.  
**Impact:** Data theft, data modification, authentication bypass, remote code execution.  
**Mitigation:** Parameterized queries / prepared statements, ORM parameter binding, strict input validation, least privilege DB accounts, code reviews and automated tests.

---

## A04 — Insecure Design

**What:** Security problems rooted in design/architecture decisions (lack of threat modeling, missing controls). This is about design-time issues rather than only coding bugs. ([OWASP Foundation](https://owasp.org/www-project-top-ten/?utm_source=chatgpt.com "OWASP Top Ten"))  
**Example:** No rate-limiting or lacking separation of duties designed into the system.  
**Impact:** Systemic exposure that is hard to patch at code level.  
**Mitigation:** Threat modeling, secure design patterns, design reviews, adopt security-by-design and shift-left practices.

---

## A05 — Security Misconfiguration

**What:** Misconfigured servers, frameworks, or default credentials left enabled — anything from debug endpoints to exposed admin consoles. ([OWASP Foundation](https://owasp.org/www-project-top-ten/?utm_source=chatgpt.com "OWASP Top Ten"))  
**Example:** Default passwords, directory listing enabled, unnecessary services exposed.  
**Impact:** Easy compromise, information leakage, increased attack surface.  
**Mitigation:** Harden systems, remove unused features, apply least privilege, automated configuration scans, keep a secure baseline and use IaC with secure defaults.

---

## A06 — Vulnerable and Outdated Components

**What:** Using libraries, frameworks, or components with known vulnerabilities. ([OWASP Foundation](https://owasp.org/www-project-top-ten/?utm_source=chatgpt.com "OWASP Top Ten"))  
**Example:** Old Apache Struts library with a published RCE vulnerability.  
**Impact:** Full application compromise, data loss, lateral movement.  
**Mitigation:** Inventory components, subscribe to vulnerability feeds, automate dependency updates, use SBOMs, apply patches quickly.

---

## A07 — Identification and Authentication Failures

**What:** Weaknesses in auth (broken or missing multi-factor, poor session management, weak password policies). ([OWASP Foundation](https://owasp.org/www-project-top-ten/?utm_source=chatgpt.com "OWASP Top Ten"))  
**Example:** Session fixation, predictable tokens, or allowing password reuse without rate-limiting.  
**Impact:** Account takeover, impersonation, privilege abuse.  
**Mitigation:** Strong password policies, MFA, secure session handling, rotate/expire tokens, protect authentication endpoints (rate-limit, CAPTCHA).

---

## A08 — Software and Data Integrity Failures

**What:** Trusting code or data without verifying integrity (supply chain risks, unsigned updates). ([OWASP Foundation](https://owasp.org/www-project-top-ten/?utm_source=chatgpt.com "OWASP Top Ten"))  
**Example:** Pulling libraries from untrusted sources, running unsigned CI artifacts.  
**Impact:** Supply-chain compromise, malware injection, compromised deployments.  
**Mitigation:** Verify signatures, use reproducible builds, protect CI/CD, lock down package sources, use SBOMs and code signing.

---

## A09 — Security Logging and Monitoring Failures

**What:** Lack of effective logging, monitoring, or alerting so attacks go undetected. ([OWASP Foundation](https://owasp.org/www-project-top-ten/?utm_source=chatgpt.com "OWASP Top Ten"))  
**Example:** Not logging authentication failures or disabling audit logs.  
**Impact:** Delayed detection of breaches, poor forensics, higher impact of incidents.  
**Mitigation:** Centralized logs, alerting on suspicious patterns, retain logs for forensics, test detection coverage.

---

## A10 — Server-Side Request Forgery (SSRF)

**What:** App fetches remote resources using user-supplied URLs without validation, enabling attackers to make the server send requests to internal systems (metadata endpoints, internal APIs). ([OWASP Foundation](https://owasp.org/Top10/A10_2021-Server-Side_Request_Forgery_%28SSRF%29/?utm_source=chatgpt.com "A10:2021 – Server-Side Request Forgery (SSRF) ..."))  
**Example:** Passing a URL parameter that triggers the server to request `http://169.254.169.254/latest/meta-data/` (cloud metadata).  
**Impact:** Access internal-only resources, data exfiltration, potential RCE or cloud compromise.  
**Mitigation:** Whitelist allowed destinations, block internal IP ranges, validate and parse URLs safely, use allow-lists and network-level controls.

---

## Practical testing & detection (short)

- **Static code review** and **SAST** for injection and insecure patterns.
    
- **DAST / pen tests** for broken access control, SSRF, auth issues.
    
- **Dependency scanners** for vulnerable components.
    
- **Runtime monitoring** for anomalous behavior and failed auth spikes.  
    (OWASP pages and cheat sheets provide detailed testing guidance.) ([OWASP Foundation](https://owasp.org/www-project-top-ten/?utm_source=chatgpt.com "OWASP Top Ten"))
    

---

## Quick mitigation checklist (apply in order)

1. Parameterize queries; avoid string SQL.
    
2. Enforce server-side auth and least privilege.
    
3. Use strong crypto & proper key management.
    
4. Keep components up-to-date and maintain SBOM.
    
5. Threat-model early; bake secure design into architecture.
    
6. Harden configs & automate secure defaults.
    
7. Enable logging, monitoring, and alerting.
    
8. Validate/whitelist inputs that build dynamic queries or URLs.
    

---

If you want, I can:

- produce an **Obsidian-ready note** version of this summary, or
    
- generate **concrete code examples** (vulnerable vs safe) for any 2–3 categories you pick (e.g., Injection, Broken Access Control, SSRF), or
    
- give a short **checklist** you can paste into your repo’s README for devs to follow.
    

Which would you like next?