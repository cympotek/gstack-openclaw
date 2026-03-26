---
name: gstack-qa
description: Systematic QA testing for web applications. Uses browser automation to test user flows, find bugs, and verify fixes. Three tiers — Quick (critical/high), Standard (+ medium), Exhaustive (+ cosmetic). Produces health scores and ship-readiness summary. Use when asked to QA, test a site, find bugs, or verify a deployment.
---

# QA Testing (gstack methodology)

Adapted from [gstack](https://github.com/garrytan/gstack) `/qa` by Garry Tan.

## Overview

Systematically QA test a web application, then iteratively fix bugs found. Produces before/after health scores, fix evidence, and a ship-readiness summary.

## Setup

This skill uses the OpenClaw `browser` tool for all browser interactions. Ensure the browser is available:

```bash
# Verify browser is accessible
# Use: browser action=status
```

---

## Step 1: Understand the target

Before testing, understand what you're testing:

1. Read `README.md`, `CLAUDE.md`, or project docs for app description
2. Check `package.json` / config for the dev server command
3. Start the dev server if not already running
4. Identify the app's primary URL (localhost port, staging URL, or production URL as specified)

---

## Step 2: Generate test plan

Based on the app's features, generate a test plan covering:

### Critical paths (always test)
- Authentication flow (login, logout, session persistence)
- Primary user journey (the main thing the app does)
- Data creation and persistence (create → read back → verify)
- Navigation (all main routes accessible, no 404s)

### High priority
- Form validation (required fields, error messages, edge inputs)
- Error states (network errors, invalid data, empty states)
- Responsive layout (desktop, tablet, mobile viewports)

### Medium priority
- Secondary features (settings, profile, search)
- Cross-browser edge cases
- Loading states and transitions

### Low priority (exhaustive only)
- Cosmetic issues (alignment, spacing, color consistency)
- Micro-interactions (hover states, focus rings, animations)
- Accessibility (screen reader, keyboard navigation, contrast)

**Tier selection:**
- **Quick** — critical + high only (~5 min)
- **Standard** — + medium (~15 min)
- **Exhaustive** — + low/cosmetic (~30 min)

Default to **Standard** unless specified otherwise.

---

## Step 3: Execute tests

For each test case, use the OpenClaw browser tool:

```
# Navigate to page
browser action=navigate url="http://localhost:3000"

# Take snapshot to see the page
browser action=snapshot

# Interact with elements
browser action=act kind=click ref="<element-ref>"
browser action=act kind=fill ref="<input-ref>" text="test data"

# Take screenshot for evidence
browser action=screenshot
```

### For each test case, record:

```
TEST: [Test name]
STEPS: [What you did]
EXPECTED: [What should happen]
ACTUAL: [What happened]
RESULT: PASS | FAIL | BLOCKED
EVIDENCE: [Screenshot path or description]
SEVERITY: CRITICAL | HIGH | MEDIUM | LOW
```

### Responsive testing

Test at three viewports:
```
# Desktop (1280x720)
browser action=act kind=resize width=1280 height=720

# Tablet (768x1024)
browser action=act kind=resize width=768 height=1024

# Mobile (375x667)
browser action=act kind=resize width=375 height=667
```

---

## Step 4: Health scoring

Score each category 0-100:

| Category | Weight | What it measures |
|----------|--------|------------------|
| Functionality | 40% | Do features work correctly? |
| Reliability | 25% | Error handling, edge cases |
| Usability | 20% | Navigation, feedback, responsiveness |
| Performance | 15% | Load times, transitions, perceived speed |

**Overall health score** = weighted average.

```
HEALTH SCORE: 82/100
  Functionality:  90/100 (40%) — 1 critical bug in checkout
  Reliability:    75/100 (25%) — missing error states
  Usability:      85/100 (20%) — responsive issues on mobile
  Performance:    70/100 (15%) — slow initial load
```

---

## Step 5: Fix-first flow

For each bug found:

### AUTO-FIX (do immediately)
- Missing alt text on images
- Broken links to internal pages
- Console errors from typos
- Missing error boundaries
- Obvious CSS fixes (overflow, z-index)

### ASK (need judgment)
- Feature behavior changes
- Design decisions
- Performance optimizations requiring architecture changes

For each fix:
1. Fix the code
2. Commit: `fix(qa): [description]`
3. Re-verify in browser — take before/after screenshots
4. Update health score

---

## Step 6: Ship-readiness summary

```
QA REPORT
═══════════════════════════════════════
Target: [URL]
Tier: [Quick | Standard | Exhaustive]
Duration: [time spent]

HEALTH: [score]/100 (before) → [score]/100 (after)

Tests: N total
  ✅ PASS:     X
  ❌ FAIL:     Y (Z auto-fixed)
  ⚠️  BLOCKED:  W

Critical bugs: N (M fixed)
High bugs:     N (M fixed)
Medium bugs:   N (M fixed)

AUTO-FIXED: [list each fix]

REMAINING: [list unfixed issues]

SHIP READINESS: ✅ READY | ⚠️ READY WITH CONCERNS | ❌ NOT READY
═══════════════════════════════════════
```

**Ship readiness criteria:**
- ✅ READY: No critical/high bugs remaining, health > 80
- ⚠️ READY WITH CONCERNS: No critical bugs, some high bugs with workarounds, health > 60
- ❌ NOT READY: Critical bugs remaining, or health < 60

---

## Rules

- **Always take screenshots** for evidence of bugs and fixes
- **Test the actual page, not assumptions** — navigate and verify visually
- **Fix-first, not report-first** — fix what you can, then report the rest
- **Re-verify every fix** — a fix without verification is not a fix
- **Score honestly** — inflated health scores help nobody
