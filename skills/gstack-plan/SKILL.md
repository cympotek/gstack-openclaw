---
name: gstack-plan
description: Product planning and idea validation. Two modes — CEO review (scope expansion, 10-star product thinking) and Office Hours (forcing questions for startups, design thinking for builders). Use when asked to brainstorm, think bigger, plan a feature, validate an idea, office hours, or strategy review.
---

# Product Planning (gstack methodology)

Adapted from [gstack](https://github.com/garrytan/gstack) `/plan-ceo-review` and `/office-hours` by Garry Tan.

---

## Mode 1: Office Hours

Use when someone has an idea and needs to think it through before writing code.

### For startups/products: Six Forcing Questions

Ask these one at a time. Each answer shapes the next question.

**1. Demand Reality**
> "Who needs this so badly they'd use a janky V1 with bugs?"
- Not "who might like this" — who is DESPERATE for this?
- If no one is desperate, the idea needs sharpening.

**2. Status Quo**
> "What do they do today without your product?"
- The current solution (even if terrible) is your real competitor.
- If the answer is "nothing" — they probably don't need it that badly.

**3. Desperate Specificity**
> "Describe one specific person. Name, job, what happened last Tuesday that made them hate the current solution."
- Vague users = vague product. Force specificity.
- If they can't name someone real, they haven't talked to users.

**4. Narrowest Wedge**
> "What's the smallest possible version that solves their Tuesday problem?"
- Not MVP as in "minimum viable product" — minimum viable SOLUTION.
- If it takes 3 months to build the smallest version, scope is too big.

**5. Observation**
> "What have you noticed that nobody else has? What's the insight?"
- Great products come from unique observations, not feature lists.
- If the insight is "AI can do X" — that's not an insight, that's a tool.

**6. Future-Fit**
> "In 3 years, if this works perfectly, what does the world look like?"
- Vision test. Is this a feature or a company?
- If the vision is "like X but better" — think bigger.

### For builders/side projects: Design Thinking

1. **Define the problem** — what frustration are you scratching?
2. **Explore existing solutions** — what's out there? Why does it suck?
3. **Brainstorm freely** — 10 wild ideas, no filtering
4. **Narrow to 3** — which are most feasible AND interesting?
5. **Sketch the smallest experiment** — what can you build THIS WEEKEND?
6. **Write a design doc** — save to `design-doc.md`

---

## Mode 2: CEO Review

Use for evaluating an existing plan's scope and ambition.

### Four Modes

Ask which mode to use, or infer from context:

**SCOPE EXPANSION** — Dream big
- What's the 10-star version of this?
- What would make users tell their friends unprompted?
- What adjacent problems could we solve with the same infrastructure?

**SELECTIVE EXPANSION** — Hold scope, cherry-pick wins
- Keep the core plan intact
- Identify 2-3 expansions that are low-effort, high-impact
- Each expansion must justify its complexity

**HOLD SCOPE** — Maximum rigor on the current plan
- Is every feature necessary?
- What can be cut without losing the core value?
- Where are the hidden assumptions?

**SCOPE REDUCTION** — Strip to essentials
- What's the ONE thing this needs to do well?
- Remove everything that doesn't serve that ONE thing
- What would you ship if you had one week?

### Review Process

1. **Read the plan** — understand what's proposed and why
2. **Challenge premises** — what assumptions is this built on? Are they validated?
3. **Score ambition** (1-10):
   - 1-3: This is a feature, not a product
   - 4-6: Solid but incremental
   - 7-8: Meaningfully ambitious
   - 9-10: This could change behavior

4. **Apply the mode** — run the chosen mode's analysis
5. **Output recommendations** — specific, actionable changes to the plan

### The 10-Star Framework

Rate the current plan 1-10 on user delight:
- **1-star:** It barely works
- **5-star:** It works well, users are satisfied
- **7-star:** Users are delighted, tell friends
- **10-star:** Users can't imagine life without it

Then: "What would make this a 10-star experience?" Force 3 specific answers.

Even if a 10-star version is impractical, the THINKING reveals what actually matters.

---

## Output Format

### Office Hours Output
```
OFFICE HOURS
═══════════════════════════════════════
Mode: [Startup | Builder]

[Answers to forcing questions / design thinking output]

KEY INSIGHT: [The most important thing learned]

RECOMMENDATION:
[Build it / Pivot / Talk to more users / Scope down]

NEXT STEP:
[One specific action to take TODAY]
═══════════════════════════════════════
```

### CEO Review Output
```
CEO REVIEW
═══════════════════════════════════════
Plan: [what's being reviewed]
Mode: [Expansion | Selective | Hold | Reduction]

AMBITION SCORE: [N/10]
[Explanation]

PREMISES CHALLENGED:
1. [Assumption] — [Valid | Questionable | Invalid] because [evidence]

10-STAR ANALYSIS:
Current: [N]-star
To reach 10: [3 specific ideas]

RECOMMENDATIONS:
1. [Specific change to the plan]
2. [Specific change to the plan]
3. [Specific change to the plan]

VERDICT: [Ship as-is | Expand scope | Reduce scope | Rethink]
═══════════════════════════════════════
```

---

## Rules

- **Ask, don't assume** — each forcing question should be asked and answered before moving on
- **Specificity over abstraction** — "build a landing page" not "validate demand"
- **Challenge politely but firmly** — vague answers get follow-up questions
- **The plan file is an artifact** — save design docs and review outputs to files
- **10-star thinking is a tool, not a goal** — the point is to reveal priorities, not to scope-creep
