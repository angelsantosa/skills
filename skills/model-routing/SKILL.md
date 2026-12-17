---
name: model-routing
description: Choose which model and effort level should do a piece of work, by role, when handing work to a subagent or to another provider's model. Covers the planner, orchestrator, implementer, mechanical, debugger, fixer, reviewer, designer and browser-checker roles, what to do after a failure, and what to do when a model can't be reached. Use before delegating implementation, review, design or checking work, and when asked which model to use for a task.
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
| planner | Shaping ideas, writing specs, splitting work, and orchestrating while any of that is still open | Claude Fable | high |
| orchestrator | Running the build loop once the spec is written and the issues are ready: delegating, checking what comes back, babysitting PRs, closing out | Claude Sonnet | medium |
| implementer | A feature, a change, or a bug whose cause is known, with a clear issue | Claude Opus | high |
| mechanical | Renames, migrations, boilerplate, docs, dependency bumps, setting up a repo | GPT Luna | medium |
| debugger | Hard bugs, root-cause hunts, refactors where behavior could change | Claude Opus | high |
| fixer (easy) | Fixing an open PR where the fix is plain from the log or the finding: a typo, a lint or type error, a missing import, a failing snapshot, a one-line change a reviewer spelled out | GPT Sol | medium |
| fixer (ambiguous) | Fixing an open PR where the cause or the right fix isn't obvious: a test failing for an unclear reason, a finding that needs a design choice, a rebase with real conflicts, anything an easy fix didn't solve | Claude Opus | high |
| reviewer | Reviewing a PR or a diff | GPT Astra, or Claude Opus when Astra wrote the code | high |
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

The orchestrator coordinates and never edits code. On a PR it waits, reads results, reruns infrastructure failures, rebases cleanly, replies to findings it declines, and merges. Anything that changes code goes to the fixer. When unsure whether a fix is easy, treat it as ambiguous. An easy fix that fails once goes to the ambiguous fixer, not back to Sol. Astra doesn't fix its own findings, so the re-review stays independent.

The orchestrator role starts only when nothing is left to decide: the spec exists, the issues under the tracking issue are `status:ready`, and no `needs-human` question blocks the next batch. While an idea still needs shaping or the work still needs splitting, that is planner work. If the orchestrator finds new planning work mid-run (a "Not yet specified" item that became clear, a gap found at the destination check), it hands that piece to the planner and carries on.

## Rules

1. **Start one level lower than your instinct.** Move up only after a real failure.
2. **After a failure, retry once with the same model** and put the failure evidence in the brief. If that fails too, escalate to GPT Astra or Claude Fable at high effort, and check its work more closely: Astra in particular drifts from the request and can claim to be done when it isn't. That habit is why Astra reviews but doesn't build by default: a reviewer's claims are checked against the diff, an author's are not.
3. **Don't use max effort by default.** In the user's benchmark, Fable at high scored better than at max, for far less.
4. **Use the newest version of the named family that your harness offers**, unless the user pinned a version. Don't hardcode model IDs.
5. **The reviewer is never the model that wrote the code.**
6. **Point, don't paste.** A brief names the issue and the files. Keep a Codex prompt under 272K tokens, because the whole request is billed at a higher rate above that.
7. **Give every delegated task an exact "done means"**, and check the result yourself with tests or a browser. A model's summary of its own work can leave things out.

Claude Sonnet is in the table for orchestration only. In the user's benchmark it cost more per task than Opus on build work because it ran so long, but the orchestrator reads little and delegates the rest, so its runs stay short. Don't use it for implementation, debugging or review.

## Procedure

1. Find the role in the tables above.
2. Delegate to that model at that effort:
   - **In T3 Code**: call `orchestrator_capabilities` once per thread to see what is available, then `delegate_task` with the provider, model and effort.
   - **Elsewhere**: use the harness's own subagent tool when the model belongs to the same provider.
3. If the model can't be reached from this harness, use the fallback below and say so in your report. If no fallback fits, stop and say so. Don't substitute a model silently.

| Unreachable | Fallback |
|---|---|
| GPT models | mechanical: Claude Haiku. easy fixer: Claude Opus at medium. reviewer: Claude Fable at high, since Opus wrote the code. browser-checker: your own browser tools. |
| Claude models | implementer: GPT Sol at high. planner, orchestrator, debugger and ambiguous fixer: GPT Astra at high. designer: none, so say design work is blocked. |
| Claude Opus only | implementer: GPT Sol at high. debugger and ambiguous fixer: GPT Astra at high. |
| Claude Sonnet only | orchestrator: Claude Opus at medium. |

The fixer counts as an author of the commits it pushed. Astra reviews unless it wrote commits in the PR (after an escalation, or standing in for Opus); then Opus reviews. If both Astra and Opus wrote commits in it, or the one that should review can't be reached, Claude Fable reviews. If no model is left that didn't write the code, park the PR for a person: add `needs-human` and say why.

## Done when

- The work went to the model this file names for its role, or to the stated fallback.

## Report back

- The role, the model and the effort used, and whether it was a fallback.
