---
name: model-routing
description: Choose which model and effort level should do a piece of work, by role, when handing work to a subagent or to another provider's model. Covers the planner, implementer, mechanical, debugger, reviewer, designer and browser-checker roles, what to do after a failure, and what to do when a model can't be reached. Use before delegating implementation, review, design or checking work, and when asked which model to use for a task.
---

# Model routing

This is the one place that says which model does which kind of work. Other skills name a role and look the model up here, so changing a choice means editing this file only.

The table comes from the user's own notes and benchmarks of November 2026. Treat it as a starting point. Every finished issue leaves a run line (model, effort, attempts, review rounds, outcome), and those lines are the evidence for changing it.

## When to use

- You are about to hand work to a subagent or to another provider's model.
- The user asks which model should do a task.

## When not to use

- You were delegated a task yourself. The routing was already done; do the work.

## Inputs

- The kind of work, or the issue's `type:` label.

## The roles

| Role | Work | Model | Effort |
|---|---|---|---|
| planner | Shaping ideas, writing specs, splitting work, orchestrating | Claude Fable | high |
| implementer | A feature or change with a clear issue | GPT Sol | medium |
| mechanical | Renames, migrations, boilerplate, docs, dependency bumps | GPT Luna | medium |
| debugger | Hard bugs, root-cause hunts, refactors where behavior could change | Claude Opus | high |
| reviewer | Reviewing a PR or a diff | Claude Opus | high |
| designer | UI, landing pages, 3D, motion | Claude Fable | high |
| browser-checker | Looking at a running app: screenshots, visual and computer-use checks | GPT Terra | medium |

From an issue's labels:

| Label | Role |
|---|---|
| `type:feature`, `type:change` | implementer |
| `type:chore` | mechanical |
| `type:bug` | implementer when the reproduction points straight at the cause, debugger when the cause is unknown |
| `type:refactor` | mechanical for a pure rename or move, debugger when behavior could change |
| `type:spike` | planner |
| `needs-design` | designer |

Tests are written by the implementer. The reviewer then checks that they would fail without the change.

## Rules

1. **Start one level lower than your instinct.** Move up only after a real failure.
2. **After a failure, retry once with the same model** and put the failure evidence in the brief. If that fails too, escalate to GPT Astra or Claude Fable at high effort, and check its work more closely: Astra in particular drifts from the request and can claim to be done when it isn't.
3. **Don't use max effort by default.** In the user's benchmark, Fable at high scored better than at max, for far less.
4. **Use the newest version of the named family that your harness offers**, unless the user pinned a version. Don't hardcode model IDs.
5. **The reviewer is never the model that wrote the code.**
6. **Point, don't paste.** A brief names the issue and the files. Keep a Codex prompt under 272K tokens, because the whole request is billed at a higher rate above that.
7. **Give every delegated task an exact "done means"**, and check the result yourself with tests or a browser. A model's summary of its own work can leave things out.

Claude Sonnet is not in the table. In the user's benchmark it cost more per task than Opus because it ran so long.

## Procedure

1. Find the role in the tables above.
2. Delegate to that model at that effort:
   - **In T3 Code**: call `orchestrator_capabilities` once per thread to see what is available, then `delegate_task` with the provider, model and effort.
   - **Elsewhere**: use the harness's own subagent tool when the model belongs to the same provider.
3. If the model can't be reached from this harness, use the fallback below and say so in your report. If no fallback fits, stop and say so. Don't substitute a model silently.

| Unreachable | Fallback |
|---|---|
| GPT models | implementer: Claude Opus at medium. mechanical: Claude Haiku. browser-checker: your own browser tools. |
| Claude models | planner, debugger and reviewer: GPT Astra at high. designer: none, so say design work is blocked. |

If a fallback would make the author and the reviewer the same model, review with a different one: Fable when Opus wrote the code, Astra when Sol did.

## Done when

- The work went to the model this file names for its role, or to the stated fallback.

## Report back

- The role, the model and the effort used, and whether it was a fallback.
