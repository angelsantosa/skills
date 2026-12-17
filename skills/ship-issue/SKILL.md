---
name: ship-issue
description: Take one GitHub issue from ready to a merged or ready-to-merge pull request. Claims the issue, builds the smallest change that meets its Done means list, proves it, files the PR and sees it through CI and review. Also picks up an issue whose work was started and left unfinished. Use when asked to work on, implement, build, fix, ship or finish a specific issue, or to take over an issue's existing branch or PR.
---

# Ship issue

One issue, one branch, one PR. The issue says what must be true at the end, in its "Done means" list. This skill gets the repo there and shows the evidence.

## When to use

- The user asks to work on, implement, fix, ship or finish a specific issue.
- An issue has a branch or PR that someone started and left.
- An orchestrator delegated one issue to you.

## When not to use

- The job is several issues or a whole project. That is what `orchestrate-work` is for.
- The issue isn't ready: it is still in triage, has an open blocker, or carries `needs-human`. Say why and don't start.

## Inputs

- The issue number or URL.
- The mode, `ready` or `finish`. Take it from what the user asked, then from the "Agent workflow" block in the repo's `AGENTS.md`, and otherwise use `ready`. Only `finish` allows merging.
- Whether you are a delegated child. Your brief says so if you are.

## What you may do without asking

- Commit and push to this issue's branch, and force-push it with `--force-with-lease` after a rebase.
- Open the PR, and change the labels, assignee and comments on this issue.
- In `finish` mode, merge once the PR passes the merge gate.

Ask first for anything beyond that: changes to production or shared infrastructure, deleting data, spending money or creating accounts, closing or editing someone else's PR or issue, force-pushing any other branch, changing repo settings. Ask with the harness's question tool, so the session shows it is waiting. If there is no answer, park the issue (see "When it doesn't work").

## Procedure

1. **Read the issue.**

   ```bash
   gh issue view <n> --json number,title,body,labels,assignees,comments,state,parent,blockedBy,closedByPullRequestsReferences
   ```

   Read the body, the `## Brief` comment if there is one, the "Destination" and "Out of scope" sections of the parent tracking issue, and the repo's `AGENTS.md`. The "Agent workflow" block gives the base branch, the verify command, the mode and the reviewer.

   The issue can be started when it is `status:ready`, none of its blockers is still open, and it doesn't carry `needs-human`. If its "Done means" list is missing or can't be checked, don't guess what was meant. Use the `plan-issues` skill to make the issue ready, or report what is missing.

2. **Look for work already started**: `gh issue develop <n> --list`, PRs that close this issue, and a `status:in-progress` label. If you find any, follow "Taking over started work" before going on.

3. **Claim it.** This is your first write, so that another session skips the issue:

   ```bash
   gh issue edit <n> --add-assignee @me --add-label status:in-progress --remove-label status:ready
   ```

4. **Work in your own checkout, on a branch linked to the issue.** One checkout per issue means parallel issues never share a working directory.

   ```bash
   # the harness already gave you an isolated worktree
   gh issue develop <n> --name <n>-<short-slug> --base <base branch> --checkout
   # it didn't
   gh issue develop <n> --name <n>-<short-slug> --base <base branch> --worktree ../<repo>-<n>
   ```

5. **Decide who builds.**
   - If you were delegated this issue, you build it.
   - Otherwise use the `model-routing` skill with the issue's labels. If the model it names isn't you, delegate step 6 to that model. The brief points at the issue, the branch and the verify command. Keep every later step yourself.
   - For an issue labeled `needs-design`, use the `design-ui` skill for the interface.

6. **Build** (rules below).
7. **Prove it** (rules below).
8. **File the PR** (rules below).
9. **See it through, or hand it back.**
   - A delegated child stops here. The parent owns the PR. End your reply with `PR <full URL>, head <SHA>, checks and reviews <state>`.
   - Otherwise use the `babysit-pr` skill until the PR passes its merge gate. Then merge in `finish` mode, or leave it open in `ready` mode.
10. **Close out** (below).

## Build

- Make the smallest change that makes every "Done means" line true, and stay inside "Out of scope".
- Fix causes, not symptoms. A flaky test needs its cause found, not a retry.
- For a bug, first write the test or reproduction that fails, then fix it.
- Follow the repo's `AGENTS.md` and the patterns already in the code.
- Never weaken the definition of done. Don't delete or skip tests, loosen an assertion, or edit "Done means" to reach green.
- When you notice other work that needs doing, note it for a follow-up issue. Don't do it here.
- Write down each assumption you make. They go in the PR.

## Prove it

Proof is evidence you saw yourself in this session: command output, a reproduction that failed and now passes, a screenshot.

- Give each "Done means" line its own check and result.
- Run the repo's verify command.
- For anything a user sees or does, run the app and look at it. Passing tests against mocks don't show that the experience works. If you can't drive a browser, hand the visual check to the browser-checker role from the `model-routing` skill.
- If someone else built it, read the diff yourself, compare it with their summary, and rerun the checks. A summary is not proof.
- A line you can't prove is not done. Go to "When it doesn't work".

## File the PR

- Check for an existing PR on the branch first (`gh pr list --head <branch>`), and update it if there is one.
- Rebase onto the latest base branch.
- Title: follow the repo's convention, visible in recently merged PRs, and say why the change matters.
- Body: use the repo's PR template. Lead with the problem in the user's terms, then the solution. Include `Closes #<n>`, a "Proof" section with a line per "Done means" item, and your assumptions. End with `Built by <model> in <harness>.`, naming any other models that wrote part of it.
- Check the title and body for secrets and private details.
- Open it as a normal PR, not a draft, so CI and review bots run.
- Then mark the issue: `gh issue edit <n> --add-label status:in-review --remove-label status:in-progress`.

If `gh pr create` fails because the GraphQL quota is used up, create the PR through REST: `gh api repos/<owner>/<repo>/pulls -f title=... -f head=... -f base=... -F body=@<file>`.

## Close out

Whoever sees the PR reach its end state does this. Under an orchestrator, that is the orchestrator.

- Post one comment on the issue with the outcome and a run line. Use the `github-comments` skill.

  ```text
  Run: implementer Claude Opus at high, 1 attempt, 2 review rounds, outcome merged.
  ```

- If the PR merged and the issue has a parent tracking issue, add one line under its "Done so far": the issue's title as a link, then what now works. Read the tracking issue again right before you write it, because other sessions edit it too.
- File the follow-up issues you noted, with the `plan-issues` skill.
- Remove the worktree you created.

In `ready` mode the issue stays `status:in-review` until a person merges the PR.

## Taking over started work

- If the issue is `status:in-progress`, isn't yours, and had commits or comments within the last day, another session may still be on it. Leave it and report.
- Read the branch, the PR, its review findings, and anything the user said later.
- Treat what the earlier session claimed as context, not proof. Run the checks and see what really works. If its worktree is still on this machine, account for uncommitted work.
- Decide before you change anything:
  - **continue**: the work is the right shape, so finish it.
  - **rework**: the goal still stands but the implementation doesn't. Say why.
  - **obsolete**: something else replaced it, or it is no longer wanted. Report it, and ask before closing anything.
- For an old branch, rebase first. A rebase without conflicts doesn't show the change still fits, so read what moved in the base around it.
- Keep the existing commits and their authorship, add yours on top, and credit the earlier work in the PR description.

## When it doesn't work

1. Retry once with the failure evidence in hand: what failed and the output.
2. If it fails again, move the build up a level with the `model-routing` skill.
3. If that fails too, park the issue. Add `needs-human`, and post one comment with the exact question, what was tried and where the work stands. Leave the branch and the PR in place.

Park as well when the issue turns out to be ambiguous in a way that changes the result. Look facts up before you call something a question, and for small reversible choices, decide and record the assumption instead.

## Done when

- `finish`: the PR is merged, the issue is closed and the close-out is done.
- `ready`: the PR passes the merge gate and is open, the issue is `status:in-review`, and the run line is posted.
- Delegated child: the PR is filed with its proof, and your reply ends with the handback line.
- Parked: the question is posted and the issue carries `needs-human`.

## Report back

- The issue by title, with its link, and the PR link.
- The outcome: merged, ready, handed back, or parked and why.
- The proof for each "Done means" line.
- The assumptions and decisions you made, and the follow-up issues you filed.
