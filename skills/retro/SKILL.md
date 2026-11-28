---
name: retro
description: Look back over finished agent work and turn what went wrong into lasting fixes to the environment agents work in, such as automated checks, reviewer standards, pointers in AGENTS.md, clearer issues, routing changes or skill changes. Use after a project or tracking issue completes, after an issue was parked or needed several attempts, or when asked for a retro, a retrospective or lessons learned.
---

# Retro

A mistake costs tokens every time it recurs. A retro finds the mistakes worth removing for good and proposes the cheapest fix that would have prevented each. It changes the environment agents work in. It doesn't touch the code that was shipped.

## When to use

- A project or tracking issue just finished.
- An issue was parked, or took more than two attempts or two review rounds.
- The user asks for a retro, a retrospective or lessons learned.

## When not to use

- The work is still in progress. Finish it or park it first.

## Inputs

- What to look at: an issue, a PR, a tracking issue or a session. With nothing named, use the work just finished in this session.

## Procedure

1. **Gather the record.** Read the issues and their comments (run lines, parked questions), the PRs (review ledgers, CI failures, number of rounds), and the session transcripts if they are on this machine. Work from these, not from memory.

2. **Find the friction**: more than one attempt, more than one review round, CI failures, parked issues, anything the user had to correct, long searches for something, and PRs that grew during review.

3. **Find the cheapest lasting fix for each.**

   | What happened | Fix |
   |---|---|
   | A mistake a tool could have caught | An automated check: a lint rule, a type setting, a test or a CI job. First see whether a check exists and just isn't wired in. |
   | A judgement call the reviewer missed | A rule in `CODING_STANDARDS.md`, which the reviewer reads |
   | The agent couldn't find something | A short pointer in `AGENTS.md`, or a doc it points to |
   | The agent lacked information | Access to it: logs, a test database, a browser |
   | The issue was unclear or too big | A change to that issue's template or to how issues are sliced |
   | The wrong model for the job | A change to the routing table, quoting the run lines that show it |
   | A skill's instructions misled the agent | A change to that skill |
   | An instruction that changed nothing | Remove it |

   Prefer a check to a rule, and a rule to a reminder. Every session reads `AGENTS.md`, so keep additions to it short.

4. **Rank the findings** by what the problem cost and how likely it is to recur. Drop the one-offs.

5. **Propose the fixes.** A change to what agents are told always gets a person's review, so never merge one yourself, whatever the mode.
   - In the project's repo: one small PR per fix. For anything bigger, file an issue with the `plan-issues` skill.
   - In the skills themselves: an issue or PR on the repo these skills are installed from. Follow this skill folder's symlink to find it.

6. **Summarize the routing evidence.** From the run lines, give per role and model: issues done, attempts, review rounds, and how many were parked. Suggest a routing change only when several issues point the same way. One bad run is not evidence.

## Done when

- Every ranked finding has its evidence and a proposed fix, filed as a PR or an issue or listed for the user.

## Report back

- The findings in rank order: what happened, with a link to the evidence, the proposed fix, and where it was filed.
- The routing summary.
