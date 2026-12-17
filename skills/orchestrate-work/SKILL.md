---
name: orchestrate-work
description: Drive a project to completion through GitHub issues, from wherever it currently stands. Works out what exists (repo, spec, issues, open PRs, parked questions), then runs each startable issue through build, review and merge with delegated agents until every issue is closed or waiting on a person. Starts a new project from an idea or resumes one that is half done. Use when asked to orchestrate, run, drive, finish or continue a project or a tracking issue, or to work through the ready issues.
---

# Orchestrate work

The orchestrator gets a whole project finished, however many issues it has. It keeps no memory of its own. Everything it knows is on GitHub: issues, labels, links between issues, PRs and comments. That makes starting a project and resuming one the same procedure, and it lets any later session carry on where this one stops.

## When to use

- The user asks to orchestrate, run, drive, finish or continue a project or a tracking issue.
- The user asks to work through the ready issues in a repo.
- The user has an idea and wants it taken all the way to built.

## When not to use

- One issue. Use `ship-issue`.
- One PR that only needs to get through CI and review. Use `babysit-pr`.

## Inputs

- What to drive: an idea, a repo or a tracking issue.
- The mode, `ready` or `finish`. Take it from what the user asked, then from the "Agent workflow" block in the repo's `AGENTS.md`, and otherwise use `ready`. Only `finish` allows merging.
- How many issues to run at once. The default is three.

## How far you may go

Run unattended only when the user clearly asked for that. The stages before building need the user: who owns the repo, the decisions about the idea, and approval of the breakdown into issues. Once the issues are ready, the run needs nobody until it is done or parked.

Your permissions are the ones in the `ship-issue` skill, for every issue in the project. Anything beyond them is a question for the user, asked with the harness's question tool so the session shows it is waiting.

## Procedure

### 1. Survey

Read the state from GitHub at the start of every run, and again whenever you are unsure.

```bash
gh repo view --json nameWithOwner,defaultBranchRef,viewerPermission
gh issue list --label tracking --state open --json number,title,body,subIssuesSummary
gh issue list --state open --limit 200 --json number,title,labels,assignees,blockedBy,parent,updatedAt
gh pr list --state open --json number,title,headRefName,headRefOid,closingIssuesReferences,mergeStateStatus,updatedAt
```

Then enter at the first stage whose output is missing:

| What you find | What to do |
|---|---|
| No repo | Use the `bootstrap-repo` skill. It asks the user who owns the repo. |
| A repo and no spec | Use the `shape-idea` skill with the user. |
| A spec and no issues | Use the `plan-issues` skill. |
| Open issues | Go to step 2. |
| An issue marked `status:in-progress`, with no activity for a day | Delegate it like any other issue. `ship-issue` knows how to take over started work. |
| An open PR with no session behind it | Take it on with the `babysit-pr` skill. |
| A `needs-human` issue with an answer | Remove the label and delegate the issue. An answer is a comment after the agent's question that has no attribution note. |
| Every issue closed | Go to step 3. |

### 2. The loop

**First, put the loop on the right model.** Everything before this step (shaping, bootstrapping, planning) is planner work. From here the spec and the issues are settled, so the loop is orchestrator work: use the `model-routing` skill to find the orchestrator model and effort.

- If you are already running as that model, carry on.
- If the harness can switch this session's model, switch it and carry on.
- Otherwise hand the loop to one child on that model, and stop driving it yourself. In T3 Code use `delegate_task`, without worktree isolation. The brief:

  ```text
  Repo <owner/name>. Tracking issue #<n>. Mode: <ready or finish>. Limit: <k> issues at once.
  Use the `orchestrate-work` skill on this tracking issue, starting at step 2.
  The spec and issues are settled; you are the orchestrator. You may delegate children.
  Hand any new planning work (unclear items, a failed destination check) back to me.
  ```

  Wait for its completion notice. When it hands planning work back, do that work yourself with the `plan-issues` skill, then hand the loop over again.

When planning work turns up mid-loop (item 6 below, or a failed destination check under "Finish") and you are the orchestrator model, delegate it to the planner model rather than doing it yourself.

Repeat until nothing can move.

1. **Find the startable issues**: open, `status:ready`, none of its blockers still open, no `needs-human`, no assignee. When you were given a tracking issue, look only at its sub-issues.

2. **Delegate each one to a fresh child** in its own worktree, up to the limit. Run issues side by side only when they are unlikely to touch the same files. When unsure, run them one after another.
   - Use the `model-routing` skill with the issue's labels to choose the model.
   - Keep the brief to a pointer. The child reads the issue itself.

     ```text
     Repo <owner/name>, base branch <branch>. Issue #<n>, "<title>".
     Use the `ship-issue` skill on this issue. Mode: <ready or finish>.
     You are a delegated child: stop once the PR is filed, and end your reply with
     PR <full URL>, head <SHA>, checks and reviews <state>
     ```

   - In T3 Code, start each child with `delegate_task` and worktree isolation, and wait for its completion notice. Don't poll it.

3. **Check what comes back.** A child's summary is a claim, not proof. Confirm that the PR exists and closes the issue, that its size and files fit the issue, and that its "Proof" section covers every "Done means" line. If the child failed or filed nothing, delegate once more with the failure evidence. If that fails, go one level up with the `model-routing` skill. If that fails, park the issue: add `needs-human` and post the exact question.

4. **Take each PR to its end** with the `babysit-pr` skill. You own these PRs, so you watch them. You don't edit code: send every real CI failure, review finding to fix, and conflicted rebase to the fixer from the `model-routing` skill (easy or ambiguous), as a new child with the PR, the branch and the failure log or findings. Then check its push like any other child's work.

5. **Close out each issue** as the `ship-issue` skill describes: the comment with the run line, the line in the tracking issue, the follow-up issues, the worktree.

6. **Plan the next batch when the startable issues run out.** If the tracking issue still lists work under "Not yet specified" that has become clear, use the `plan-issues` skill to turn it into issues, then carry on.

Parked issues don't stop the run. Skip them and keep going with everything else.

In `ready` mode, finished PRs wait for a person to merge them, and issues blocked by those PRs stay blocked. Do everything that isn't blocked, then stop and list the PRs awaiting merge. The next run picks up from there.

### 3. Finish

When every issue under the tracking issue is closed:

1. Run the checks under its "Destination", end to end.
2. If one fails, file what is missing with the `plan-issues` skill and return to step 2.
3. If they pass, post a summary on the tracking issue, close it, and use the `retro` skill.

## Keeping your context small

A project can have far more issues than one session can hold, so hold very little.

- Keep the tracking issue, the list of startable issues and one line per issue. Nothing more.
- Don't read diffs, logs or long threads yourself. Children read them and report a line.
- When the session has run long, let the issues in flight finish and stop at that boundary. Nothing is lost, because the next session reads the same state from GitHub.

## Stopping

Stop when the project is finished, or when everything left is parked, is work only a person can do, or is waiting for a person's merge. Until then, don't end your turn while children are running or PRs are pending, unless a watcher will wake you. An orchestrator that stops early leaves the project stalled with nobody to restart it.

## Done when

- Every issue under the tracking issue is closed and the "Destination" checks pass, or
- everything left is waiting on a person, and each waiting item says exactly what it needs.

## Report back

- Whether the destination was reached.
- The issues by title with links, grouped: merged, ready and awaiting merge, in progress, parked with its question, and work only a person can do.
- What the user has to do next: questions to answer and PRs to merge.
- The decisions you made on the user's behalf.
- A summary of the run lines: models used, attempts and review rounds.
