---
name: gstack-review
description: Pre-landing PR code review. Analyzes diff for SQL safety, race conditions, LLM trust boundary violations, scope drift, test coverage gaps, and structural issues. Two-pass review with fix-first methodology. Use when asked to review a PR, code review, or pre-landing check.
---

# Pre-Landing Code Review (gstack methodology)

Adapted from [gstack](https://github.com/garrytan/gstack) `/review` by Garry Tan.

## Step 0: Detect base branch

```bash
# Check if a PR exists
gh pr view --json baseRefName -q .baseRefName 2>/dev/null || \
gh repo view --json defaultBranchRef -q .defaultBranchRef.name 2>/dev/null || \
echo "main"
```

Use the result as `<base>` in all subsequent steps.

---

## Step 1: Check branch

1. `git branch --show-current` — if on base branch, stop: "Nothing to review."
2. `git fetch origin <base> --quiet && git diff origin/<base> --stat` — if no diff, stop.

---

## Step 2: Scope Drift Detection

Before reviewing code quality, check: **did they build what was requested?**

1. Read `TODOS.md`, PR description (`gh pr view --json body -q .body 2>/dev/null`), commit messages (`git log origin/<base>..HEAD --oneline`).
2. Identify the **stated intent**.
3. Run `git diff origin/<base>...HEAD --stat` and compare files changed against stated intent.

**SCOPE CREEP detection:**
- Files changed unrelated to stated intent
- New features or refactors not mentioned
- "While I was in there..." changes expanding blast radius

**MISSING REQUIREMENTS detection:**
- Requirements from TODOS.md/PR description not addressed
- Test coverage gaps for stated requirements
- Partial implementations (started but not finished)

Output:
```
Scope Check: [CLEAN / DRIFT DETECTED / REQUIREMENTS MISSING]
Intent: <1-line summary>
Delivered: <1-line summary>
[If drift: list each out-of-scope change]
[If missing: list each unaddressed requirement]
```

This is **informational** — does not block the review.

---

## Step 3: Get the diff

```bash
git fetch origin <base> --quiet
git diff origin/<base>
```

---

## Step 4: Two-pass review

### Pass 1 (CRITICAL)
- **SQL & Data Safety** — injection, unsafe migrations, missing transactions
- **Race Conditions & Concurrency** — shared mutable state, TOCTOU, missing locks
- **LLM Output Trust Boundary** — user input in prompts, unsanitized AI output rendered as HTML
- **Enum & Value Completeness** — new enum values: grep ALL files referencing sibling values, check if new value is handled

### Pass 2 (INFORMATIONAL)
- **Conditional Side Effects** — mutations inside conditions that could silently skip
- **Magic Numbers & String Coupling** — hardcoded values that should be constants
- **Dead Code & Consistency** — unused imports, stale comments, inconsistent naming
- **LLM Prompt Issues** — prompt injection vectors, missing output validation
- **Test Gaps** — untested code paths, missing edge cases
- **View/Frontend** — accessibility, responsive issues, XSS vectors
- **Performance & Bundle Impact** — N+1 queries, unnecessary re-renders, large imports

**Enum completeness requires reading code OUTSIDE the diff.** When the diff introduces a new enum/status/type, grep for all files referencing siblings, then read those files to verify the new value is handled.

**Search-before-recommending:** When recommending a fix:
- Verify the pattern is current best practice for the framework version in use
- Check if a built-in solution exists before recommending a workaround
- Verify API signatures against current docs

---

## Step 5: Test Coverage Diagram

**Trace every codepath changed** using the diff:

1. Read every changed file (full file, not just diff hunk)
2. Trace data flow from each entry point through every branch
3. Diagram the execution:

```
CODE PATH COVERAGE
===========================
[+] src/services/billing.ts
    │
    ├── processPayment()
    │   ├── [★★★ TESTED] Happy path + card declined — billing.test.ts:42
    │   ├── [GAP] Network timeout — NO TEST
    │   └── [GAP] Invalid currency — NO TEST
    │
    └── refundPayment()
        ├── [★★ TESTED] Full refund — billing.test.ts:89
        └── [★  TESTED] Partial refund (smoke only) — billing.test.ts:101

─────────────────────────
COVERAGE: 3/5 paths (60%)
QUALITY: ★★★: 1  ★★: 1  ★: 1
GAPS: 2 paths need tests
```

Quality scoring:
- ★★★ Tests behavior with edge cases AND error paths
- ★★  Tests correct behavior, happy path only
- ★   Smoke test / existence check / trivial assertion

---

## Step 6: Fix-First Review

**Every finding gets action — not just critical ones.**

### Classify each finding

- **AUTO-FIX:** Mechanical, unambiguous fixes (dead code, missing null check, N+1 query, stale comment)
- **ASK:** Requires judgment (architecture change, behavior change, ambiguous intent)

### Auto-fix all AUTO-FIX items
Apply directly. One-line summary each:
`[AUTO-FIXED] [file:line] Problem → what you did`

### Batch-ask about ASK items
Present in one consolidated question:
```
I auto-fixed N issues. M need your input:

1. [CRITICAL] app/models/post.rb:42 — Race condition in status transition
   Fix: Add WHERE status = 'draft' to the UPDATE
   → A) Fix  B) Skip

2. [INFO] app/services/gen.rb:88 — LLM output not type-checked before DB write
   Fix: Add JSON schema validation
   → A) Fix  B) Skip

RECOMMENDATION: Fix both — #1 is a real race condition, #2 prevents data corruption.
```

### Verification of claims

Before producing final output:
- If you claim "this is safe" → cite the specific line proving safety
- If you claim "handled elsewhere" → read and cite the handling code
- If you claim "tests cover this" → name the test file and method
- Never say "likely handled" or "probably tested" — verify or flag as unknown

---

## Output Format

```
Pre-Landing Review: N issues (X critical, Y informational)

[AUTO-FIXED] file:line — problem → fix
[AUTO-FIXED] file:line — problem → fix

[ASK] Items requiring your input:
1. ...
2. ...

Scope Check: CLEAN | DRIFT | MISSING
Coverage: X/Y paths (Z%)

Status: DONE | DONE_WITH_CONCERNS | BLOCKED
```

---

## Rules

- **Never merge PRs automatically** — all PRs require human review
- **Scope drift is informational** — flag it, don't block on it
- **Enum completeness requires reading outside the diff** — always grep for sibling references
- **Search before recommending** — verify patterns are current for the framework version
- **Verify every claim** — cite evidence or flag as unverified
