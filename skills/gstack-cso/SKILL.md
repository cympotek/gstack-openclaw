---
name: gstack-cso
description: Chief Security Officer audit. Infrastructure-first — secrets archaeology, dependency supply chain, CI/CD pipeline, LLM/AI security, plus OWASP Top 10 and STRIDE threat modeling. Two modes — daily (high confidence, zero noise) and comprehensive (monthly deep scan). Use when asked for security audit, threat model, OWASP review, CSO review, or pentest preparation.
---

# Security Audit (gstack methodology)

Adapted from [gstack](https://github.com/garrytan/gstack) `/cso` by Garry Tan.

## Modes

- **Daily** (default): Zero-noise, 8/10 confidence gate. Only report findings you're highly confident about.
- **Comprehensive**: Monthly deep scan, 2/10 confidence bar. Report anything suspicious.

---

## Phase 0: Architecture Mental Model

Before hunting for bugs, understand the system.

**Stack detection:**
```bash
[ -f package.json ] && echo "STACK: Node/TypeScript"
[ -f Gemfile ] && echo "STACK: Ruby"
[ -f requirements.txt ] || [ -f pyproject.toml ] && echo "STACK: Python"
[ -f go.mod ] && echo "STACK: Go"
[ -f Cargo.toml ] && echo "STACK: Rust"
[ -f composer.json ] && echo "STACK: PHP"
```

**Framework detection:**
```bash
grep -q "next" package.json 2>/dev/null && echo "FRAMEWORK: Next.js"
grep -q "express" package.json 2>/dev/null && echo "FRAMEWORK: Express"
grep -q "django" requirements.txt pyproject.toml 2>/dev/null && echo "FRAMEWORK: Django"
grep -q "rails" Gemfile 2>/dev/null && echo "FRAMEWORK: Rails"
grep -q "laravel" composer.json 2>/dev/null && echo "FRAMEWORK: Laravel"
grep -q "spring-boot" pom.xml build.gradle 2>/dev/null && echo "FRAMEWORK: Spring Boot"
```

**Build a mental model:**
- Read README, key config files
- Map components: what exists, how they connect, where trust boundaries are
- Trace data flow: where does user input enter → transform → exit?
- Document assumptions the code relies on

---

## Phase 1: Attack Surface Census

Map what an attacker sees.

```bash
# Infrastructure surface
ls .github/workflows/*.yml .github/workflows/*.yaml 2>/dev/null | wc -l
find . -maxdepth 4 -name "Dockerfile*" -o -name "docker-compose*.yml" 2>/dev/null
ls .env .env.* 2>/dev/null
```

Use grep to find: endpoints, auth boundaries, external integrations, file upload paths, admin routes, webhook handlers, background jobs.

Output:
```
ATTACK SURFACE MAP
══════════════════
  Public endpoints:      N
  Authenticated:         N
  Admin-only:            N
  File upload points:    N
  External integrations: N
  Webhook receivers:     N
  Container configs:     N
  Secret management:     [env vars | KMS | vault | unknown]
```

---

## Phase 2: Secrets Archaeology

```bash
# Git history — known secret prefixes
git log -p --all -S "AKIA" --diff-filter=A -- "*.env" "*.yml" "*.yaml" "*.json" 2>/dev/null
git log -p --all -S "sk-" --diff-filter=A -- "*.env" "*.yml" "*.json" "*.ts" "*.js" "*.py" 2>/dev/null
git log -p --all -G "ghp_|gho_|github_pat_" 2>/dev/null
git log -p --all -G "xoxb-|xoxp-|xapp-" 2>/dev/null
git log -p --all -G "password|secret|token|api_key" -- "*.env" "*.yml" "*.json" "*.conf" 2>/dev/null

# .env tracked by git?
git ls-files '*.env' '.env.*' 2>/dev/null | grep -v '.example\|.sample\|.template'
grep -q "^\.env$" .gitignore 2>/dev/null && echo ".env IS gitignored" || echo "WARNING: .env NOT in .gitignore"

# CI configs with inline secrets
for f in .github/workflows/*.yml .github/workflows/*.yaml; do
  [ -f "$f" ] && grep -n "password:\|token:\|secret:\|api_key:" "$f" | grep -v '\${{' | grep -v 'secrets\.'
done 2>/dev/null
```

**Severity:**
- CRITICAL: Active secret patterns in git history (AKIA, sk_live_, ghp_, xoxb-)
- HIGH: .env tracked by git, CI configs with inline credentials
- MEDIUM: Suspicious .env.example values

**FP rules:** Placeholders ("your_", "changeme") excluded. Test fixtures excluded. `.env.local` in `.gitignore` is expected.

---

## Phase 3: Dependency Supply Chain

```bash
# Standard vulnerability scan (run what's available)
[ -f package.json ] && npm audit --json 2>/dev/null | head -100
[ -f Gemfile.lock ] && bundle audit check 2>/dev/null
[ -f requirements.txt ] && pip audit 2>/dev/null
[ -f composer.lock ] && composer audit 2>/dev/null

# Lockfile integrity
git ls-files package-lock.json yarn.lock bun.lock Gemfile.lock composer.lock 2>/dev/null

# Install scripts in production deps (Node.js)
[ -d node_modules ] && find node_modules -maxdepth 2 -name "package.json" -exec grep -l '"preinstall\|"postinstall\|"install"' {} \; 2>/dev/null | head -20
```

**Severity:**
- CRITICAL: Known CVEs (high/critical) in direct deps
- HIGH: Install scripts in prod deps, missing lockfile
- MEDIUM: Abandoned packages, medium CVEs

---

## Phase 4: CI/CD Pipeline Security

For each workflow file, check:

- **Unpinned third-party actions** (not SHA-pinned)
- **`pull_request_target`** — fork PRs get write access (CRITICAL)
- **Script injection** via `${{ github.event.* }}` in `run:` steps (CRITICAL)
- **Secrets as env vars** that could leak in logs

```bash
# Find unpinned actions
grep -rn "uses:" .github/workflows/ 2>/dev/null | grep -v "@[a-f0-9]\{40\}" | grep -v "actions/"

# Dangerous triggers
grep -rn "pull_request_target" .github/workflows/ 2>/dev/null

# Script injection vectors
grep -rn 'github\.event\.' .github/workflows/ 2>/dev/null | grep 'run:'
```

---

## Phase 5: LLM & AI Security

```bash
# Prompt injection — user input in system prompts
grep -rn "system.*\$\|system.*{" --include="*.ts" --include="*.js" --include="*.py" 2>/dev/null | head -20

# Unsanitized LLM output
grep -rn "dangerouslySetInnerHTML\|v-html\|innerHTML\|\.html()" --include="*.tsx" --include="*.jsx" --include="*.vue" 2>/dev/null | head -20

# Eval of LLM output
grep -rn "eval(\|exec(\|Function(" --include="*.ts" --include="*.js" --include="*.py" 2>/dev/null | head -20

# AI API keys in code
grep -rn "sk-[a-zA-Z0-9]" --include="*.ts" --include="*.js" --include="*.py" --include="*.env" 2>/dev/null | head -10
```

**Key checks:**
- Does user content enter system prompts?
- Is LLM output treated as trusted (rendered as HTML, executed)?
- Are tool calls validated before execution?
- Can a user trigger unbounded LLM calls?

**Severity:**
- CRITICAL: User input in system prompts, unsanitized LLM output as HTML, eval of LLM output
- HIGH: Missing tool call validation, exposed AI API keys
- MEDIUM: Unbounded LLM calls, RAG without input validation

---

## Phase 6: Webhook & Integration Audit

```bash
# Webhook routes without signature verification
for f in $(grep -rln "webhook\|hook\|callback" --include="*.ts" --include="*.js" --include="*.py" --include="*.rb" --include="*.php" 2>/dev/null); do
  HAS_VERIFY=$(grep -c "signature\|hmac\|verify\|digest\|x-hub-signature\|stripe-signature" "$f" 2>/dev/null)
  [ "$HAS_VERIFY" -eq 0 ] && echo "NO_VERIFY: $f"
done

# TLS verification disabled
grep -rn "verify.*false\|VERIFY_NONE\|InsecureSkipVerify\|NODE_TLS_REJECT_UNAUTHORIZED.*0" 2>/dev/null | head -10
```

---

## Phase 7: OWASP Top 10 Check

For each applicable category, scan the codebase:

1. **Injection** (SQL, NoSQL, OS command, LDAP)
2. **Broken Authentication** (weak session management, missing MFA, credential stuffing)
3. **Sensitive Data Exposure** (unencrypted PII, missing HTTPS, verbose error messages)
4. **XML External Entities** (XXE in XML parsers)
5. **Broken Access Control** (IDOR, missing authorization checks, privilege escalation)
6. **Security Misconfiguration** (default credentials, unnecessary features, stack traces)
7. **XSS** (reflected, stored, DOM-based)
8. **Insecure Deserialization** (untrusted data in deserialize calls)
9. **Known Vulnerable Components** (from Phase 3)
10. **Insufficient Logging** (missing audit trails, no alerting)

---

## Phase 8: STRIDE Threat Model

For each component identified in Phase 0:

| Threat | Check |
|--------|-------|
| **S**poofing | Can an attacker impersonate a user/service? |
| **T**ampering | Can data be modified in transit or at rest? |
| **R**epudiation | Can actions be denied without audit trail? |
| **I**nformation Disclosure | Can secrets/PII leak? |
| **D**enial of Service | Can the service be overwhelmed? |
| **E**levation of Privilege | Can a user gain admin access? |

---

## Output Format

```
SECURITY AUDIT REPORT
═══════════════════════════════════════
Mode: [Daily | Comprehensive]
Repo: [name]
Stack: [detected stack]
Date: [timestamp]

ATTACK SURFACE: [summary from Phase 1]

FINDINGS BY SEVERITY:
  CRITICAL: N
  HIGH:     N
  MEDIUM:   N

## Finding 1: [Title] — [File:Line]
Severity: CRITICAL
Phase: [which phase found it]
Evidence: [specific code/config reference]
Impact: [what an attacker could do]
Remediation: [specific fix]
Confidence: [N/10]

## Finding 2: ...

THREAT MODEL:
[STRIDE matrix for key components]

VERDICT: [SECURE | NEEDS ATTENTION | AT RISK]
═══════════════════════════════════════
```

---

## Rules

- **Code-tracing only — NO live requests** to any endpoint
- **Sanitize all examples** — never include actual secrets, even in findings
- **Daily mode: 8/10 confidence minimum** — don't waste time on maybes
- **False positive rules are strict** — respect every FP exception listed above
- **CRITICAL findings first** — present in severity order
- **Always provide remediation** — a finding without a fix is just noise
