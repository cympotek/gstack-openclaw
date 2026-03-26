# gstack-openclaw

**gstack methodologies, adapted for OpenClaw.**

The original [gstack](https://github.com/garrytan/gstack) by [Garry Tan](https://x.com/garrytan) is a skill suite for Claude Code CLI — opinionated workflows for code review, QA, shipping, debugging, security audits, and retrospectives.

This project extracts the **core methodologies** from gstack and repackages them as [OpenClaw](https://github.com/openclaw/openclaw) skills, so any OpenClaw agent can use them natively.

## What's included

| Skill | Description | Original gstack skill |
|-------|-------------|----------------------|
| `gstack-review` | Pre-landing PR review with two-pass analysis, scope drift detection, test coverage audit | `/review` |
| `gstack-ship` | Automated ship workflow: merge, test, review, version bump, changelog, PR creation | `/ship` |
| `gstack-qa` | Systematic QA testing with headless browser, three severity tiers, fix-first flow | `/qa` |
| `gstack-investigate` | Root cause debugging with 4-phase methodology: investigate → analyze → hypothesize → implement | `/investigate` |
| `gstack-retro` | Weekly engineering retrospective with commit analysis, work patterns, team metrics | `/retro` |
| `gstack-cso` | Chief Security Officer audit: secrets, supply chain, CI/CD, LLM security, OWASP + STRIDE | `/cso` |
| `gstack-plan` | CEO-mode plan review: scope expansion, 10-star product thinking, forcing questions | `/plan-ceo-review` + `/office-hours` |

## Install

```bash
# Clone into OpenClaw skills directory
git clone https://github.com/cympotek/gstack-openclaw.git /tmp/gstack-openclaw

# Install all skills
for skill in /tmp/gstack-openclaw/skills/*/; do
  name=$(basename "$skill")
  cp -r "$skill" ~/.openclaw/skills/"$name"
  echo "Installed: $name"
done

# Or install individual skills
cp -r /tmp/gstack-openclaw/skills/gstack-review ~/.openclaw/skills/

# Cleanup
rm -rf /tmp/gstack-openclaw
```

## Usage

These skills are triggered by description matching in OpenClaw. When you ask your agent to:

- "Review this PR" → `gstack-review`
- "Ship this branch" → `gstack-ship`
- "QA test the site" → `gstack-qa`
- "Debug this bug" → `gstack-investigate`
- "Weekly retro" → `gstack-retro`
- "Security audit" → `gstack-cso`
- "Think bigger about this plan" → `gstack-plan`

The skills work via `exec` (shell commands for git, tests, etc.) and the OpenClaw `browser` tool (for QA testing). No external binaries or daemons required.

## What's different from original gstack

- **No Bun/browse binary** — uses OpenClaw's native `browser` tool instead of gstack's Playwright daemon
- **No telemetry** — stripped all analytics/tracking code
- **No Claude Code specifics** — removed `AskUserQuestion`, `/slash` commands, plan mode, `$B` syntax
- **No Greptile integration** — removed (can be re-added as separate skill)
- **OpenClaw SKILL.md format** — standard frontmatter, `{baseDir}` paths, `exec`-based commands

## Credits

All methodologies are from [gstack](https://github.com/garrytan/gstack) by Garry Tan, released under MIT license. This project adapts the format for OpenClaw compatibility.

## License

MIT — same as the original gstack.
