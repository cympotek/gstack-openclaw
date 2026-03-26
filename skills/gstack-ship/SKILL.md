---
name: gstack-ship
description: Automated ship workflow — merge base, run tests, review diff, version bump, changelog, commit, push, create PR. Use when asked to ship, deploy, push, create a PR, or when code is ready.
---

# Ship Workflow (gstack methodology)

Adapted from [gstack](https://github.com/garrytan/gstack) `/ship` by Garry Tan.

This is a **non-interactive, automated** workflow. Run straight through. Only stop for merge conflicts, test failures, review findings requiring judgment, or being on the base branch.

## Step 0: Detect base branch

```bash
gh pr view --json baseRefName -q .baseRefName 2>/dev/null || \
gh repo view --json defaultBranchRef -q .defaultBranchRef.name 2>/dev/null || \
echo "main"
```

---

## Step 1: Pre-flight

1. Check current branch — if on base branch, **abort**: "Ship from a feature branch."
2. `git status` — uncommitted changes are always included.
3. `git diff <base>...HEAD --stat` and `git log <base>..HEAD --oneline` — understand what's being shipped.

---

## Step 2: Merge base branch

```bash
git fetch origin <base> --quiet
git merge origin/<base> --no-edit
```

If merge conflicts → **STOP**, show conflicts. Do not auto-resolve.

---

## Step 3: Run tests

Detect the test framework:
```bash
[ -f Gemfile ] && echo "RUNTIME: ruby"
[ -f package.json ] && echo "RUNTIME: node"
[ -f requirements.txt ] || [ -f pyproject.toml ] && echo "RUNTIME: python"
[ -f go.mod ] && echo "RUNTIME: go"
[ -f composer.json ] && echo "RUNTIME: php"
```

Check for test infrastructure:
```bash
ls jest.config.* vitest.config.* playwright.config.* .rspec pytest.ini phpunit.xml 2>/dev/null
ls -d test/ tests/ spec/ __tests__/ 2>/dev/null
```

Run the project's test command. If tests fail:

### Test Failure Triage

Determine if failures are **pre-existing** (existed before this branch) or **introduced** (caused by this branch's changes):

```bash
git stash
git checkout origin/<base>
# Run tests on base branch
# If same tests fail → pre-existing
git checkout -
git stash pop
```

- **Pre-existing failures:** Note them in PR body but don't block shipping.
- **Introduced failures:** **STOP** — fix before shipping.

---

## Step 4: Pre-Landing Review

Run the full review methodology (see `gstack-review` skill). Key points:

1. Scope drift detection against commit messages and TODOS.md
2. Two-pass review (critical + informational)
3. Test coverage diagram
4. Fix-First flow: auto-fix mechanical issues, ask about judgment calls

**AUTO-FIX items** — apply directly, commit as `fix: [description]`
**ASK items** — present to user, apply approved fixes

---

## Step 5: Version bump

Auto-decide version bump level:

- **PATCH** (default): bug fixes, small features, refactors
- **MINOR**: new user-facing features, API additions → **ask user**
- **MAJOR**: breaking changes, API removals → **ask user**

If a `VERSION` file exists, bump it. Otherwise skip.

---

## Step 6: Changelog

Auto-generate from diff. Categorize changes:

- **Added** — new features, endpoints, components
- **Changed** — modified behavior, refactors
- **Fixed** — bug fixes
- **Removed** — deleted features, deprecated code

Write to `CHANGELOG.md` (prepend to existing, or create).

---

## Step 7: Commit (bisectable chunks)

Split changes into atomic, bisectable commits:

1. **Test files** committed separately: `test: [description]`
2. **Config/migration** changes: `chore: [description]`
3. **Feature/fix** changes: `feat: [description]` or `fix: [description]`
4. **Version + changelog**: `chore: bump version to X.Y.Z`

Each commit should pass tests independently if possible.

---

## Step 8: Push

```bash
git push origin HEAD
```

If rejected (force push needed), **STOP** — never force push automatically.

---

## Step 9: Create PR

```bash
gh pr create --fill
```

PR body should include:

```markdown
## Summary
[Auto-generated from diff analysis]

## Test Coverage
[Coverage diagram from review]

## Pre-Landing Review
[Review findings summary]

## TODOS
[Items completed by this PR, if TODOS.md exists]
```

Output the PR URL.

---

## TODOS.md Auto-Update

If `TODOS.md` exists, scan for items completed by this branch:
- Match diff against TODO items
- Mark completed items with `[x]` and date
- Do NOT delete completed items (move to a `## Completed` section if it exists)

---

## Rules

- **Never stop for:** uncommitted changes, version bump choice (auto PATCH), changelog content, commit message approval
- **Always stop for:** merge conflicts, introduced test failures, ASK review items, MINOR/MAJOR version bumps
- **Never force push** — if push is rejected, stop and report
- **Never merge PRs** — only create them. Human review required.
