---
name: gstack-retro
description: Weekly engineering retrospective. Analyzes commit history, work patterns, code quality metrics with team-aware per-person breakdowns. Use when asked for a weekly retro, what was shipped, engineering retrospective, or sprint review.
---

# Engineering Retrospective (gstack methodology)

Adapted from [gstack](https://github.com/garrytan/gstack) `/retro` by Garry Tan.

## Arguments

- Default: last 7 days
- `24h` — last 24 hours
- `14d` — last 14 days
- `30d` — last 30 days
- `compare` — compare current window vs prior same-length window

---

## Step 1: Gather Raw Data

```bash
# Identify who is running the retro
git config user.name
git config user.email

# Detect default branch
DEFAULT_BRANCH=$(gh repo view --json defaultBranchRef -q .defaultBranchRef.name 2>/dev/null || echo "main")

git fetch origin $DEFAULT_BRANCH --quiet
```

Parse the time window argument. Default to 7 days. Use midnight-aligned start dates for day/week units.

Run ALL of these git commands:

```bash
# 1. All commits with timestamps, subject, hash, author, stats
git log origin/$DEFAULT_BRANCH --since="<window>" --format="%H|%aN|%ae|%ai|%s" --shortstat

# 2. Per-commit test vs production LOC
git log origin/$DEFAULT_BRANCH --since="<window>" --format="COMMIT:%H|%aN" --numstat

# 3. Commit timestamps for session detection
git log origin/$DEFAULT_BRANCH --since="<window>" --format="%at|%aN|%ai|%s" | sort -n

# 4. Hotspot analysis (most frequently changed files)
git log origin/$DEFAULT_BRANCH --since="<window>" --format="" --name-only | grep -v '^$' | sort | uniq -c | sort -rn

# 5. PR numbers from commit messages
git log origin/$DEFAULT_BRANCH --since="<window>" --format="%s" | grep -oE '#[0-9]+' | sort -n | uniq

# 6. Per-author commit counts
git shortlog origin/$DEFAULT_BRANCH --since="<window>" -sn --no-merges

# 7. Test file count
find . -name '*.test.*' -o -name '*.spec.*' -o -name '*_test.*' -o -name '*_spec.*' 2>/dev/null | grep -v node_modules | wc -l

# 8. TODOS.md if exists
cat TODOS.md 2>/dev/null || true
```

---

## Step 2: Compute Metrics

| Metric | Value |
|--------|-------|
| Commits to main | N |
| Contributors | N |
| PRs merged | N |
| Total insertions | N |
| Total deletions | N |
| Net LOC added | N |
| Test LOC (insertions) | N |
| Test LOC ratio | N% |
| Active days | N |
| Detected sessions | N |
| Avg LOC/session-hour | N |

**Per-author leaderboard:**

```
Contributor         Commits   +/-          Top area
You (name)               32   +2400/-300   src/services/
alice                    12   +800/-150    app/api/
bob                       3   +120/-40     tests/
```

Current user (from `git config user.name`) always appears first, labeled "You (name)". Sort others by commits descending.

**Backlog Health** (if TODOS.md exists):
- Total open TODOs
- P0/P1 count (critical/urgent)
- Items completed this period

---

## Step 3: Commit Time Distribution

Hourly histogram in local time:

```
Hour  Commits  ████████████████
 00:    4      ████
 07:    5      █████
 09:   12      ████████████
 14:    8      ████████
 22:    6      ██████
```

Call out: peak hours, dead zones, bimodal patterns, late-night clusters.

---

## Step 4: Work Session Detection

Detect sessions using **45-minute gap** threshold between consecutive commits.

For each session:
- Start/end time
- Duration
- Commits count
- LOC added/removed
- Key files touched
- Author

```
SESSION 1: Mon 09:15 → 12:30 (3h15m) — 8 commits, +450/-120
  Files: src/auth/, src/middleware/
  Author: You

SESSION 2: Mon 14:00 → 16:45 (2h45m) — 5 commits, +280/-60
  Files: tests/, src/services/
  Author: alice
```

---

## Step 5: Hotspot Analysis

Top 10 most frequently changed files:

```
Changes  File
  12     src/services/billing.ts
   8     src/auth/middleware.ts
   7     tests/billing.test.ts
   5     src/api/routes.ts
```

Flag any file changed >5 times — these are **architectural hotspots** that may need refactoring.

---

## Step 6: Category Breakdown

Categorize each commit:

| Category | Commits | LOC |
|----------|---------|-----|
| Features | N | +X/-Y |
| Bug fixes | N | +X/-Y |
| Tests | N | +X/-Y |
| Refactoring | N | +X/-Y |
| Config/Infra | N | +X/-Y |
| Docs | N | +X/-Y |

---

## Step 7: Per-Person Retrospective

For each contributor:

### Praise (what went well)
- Specific commits or patterns that show good engineering
- Test coverage improvements
- Clean, focused PRs

### Growth areas (constructive)
- Large commits that should be split
- Areas without test coverage
- Hotspot files that need attention

---

## Step 8: Trends (if compare mode)

When running in compare mode, show side-by-side:

```
                    This period    Last period    Δ
Commits                 45             32        +41%
Net LOC              +2,400         +1,800       +33%
Test ratio              35%            28%        +7%
Active days               5              4         +1
Sessions                 12              9        +33%
Avg LOC/session-hr      180            150        +20%
```

---

## Step 9: Recommendations

Based on the data, provide 3-5 actionable recommendations:

1. **What to keep doing** — patterns that are working
2. **What to improve** — specific, data-backed suggestions
3. **What to watch** — trends that could become problems

---

## Output Format

```
ENGINEERING RETROSPECTIVE
═══════════════════════════════════════
Period: [date range]
Repo: [repo name]

[Metrics table]
[Leaderboard]
[Time distribution]
[Sessions]
[Hotspots]
[Categories]
[Per-person retros]
[Trends if compare mode]
[Recommendations]
═══════════════════════════════════════
```
