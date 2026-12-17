---
name: bootstrap-repo
description: Create a new GitHub repository or adopt an existing one so agents can run work through it. Asks who will own a new repo (the user's account or one of their organizations), then adds the workflow labels, issue and PR templates, an "Agent workflow" block in AGENTS.md, and CI with branch protection where possible. Use when work needs a repo and there is none, when asked to create, start or set up a repo or project on GitHub, or when a repo is missing the `status:` and `type:` labels the other skills rely on.
---

# Bootstrap repo

This skill puts the working conventions into a repo: labels that show what state each issue is in, templates that give issues and PRs the same sections, and a short block in `AGENTS.md` that tells agents how to verify and merge work there. Everything it adds lives in the repo or in its GitHub settings, so a later session can pick the work up from GitHub alone.

## When to use

- Work needs a repo and none exists yet.
- The user asks to create, start or set up a repo or project on GitHub.
- An existing repo is missing the `status:` and `type:` labels or the "Agent workflow" block. That is adopt mode.

## When not to use

- The repo already has the labels and the block. Run again only to fill a gap, such as adding CI once the project has a verify command.
- The repo belongs to someone else, or is a fork of someone else's project. Don't add labels or files there unless the user asks.

## Inputs

- New repo: the owner, a name, the visibility, and the local folder to work in.
- Adopt: the repo, usually the one in the current folder.

## Procedure

Start by working out which case this is. A folder that is already a clone of a GitHub repo means adopt, unless the user asked for a new repo.

### New repo

1. **Ask for the owner, name and visibility** in one round, with the harness's question tool if it has one. Skip any of the three the user already gave.
   - Owner: offer the user's account (`gh api user --jq .login`) and each of their organizations (`gh api user/orgs --jq '.[].login'`). The owner is always the user's choice. Don't pick one for them, even when one option looks obvious.
   - Name: suggest one, and check it is free. `gh repo view <owner>/<name>` should fail.
   - Visibility: recommend private.
   Once you have the answers, the rest is mechanical. Use the `model-routing` skill: if the mechanical model isn't you, delegate steps 2 to 6 to it with the owner, name, visibility and folder, and check the result with `gh repo view` and `gh label list`.
2. **Create it.**
   - No local code yet: `gh repo create <owner>/<name> --private --description "<one line>" --clone`, in the folder where the user keeps projects. Use the current folder unless told otherwise, and say where the clone landed.
   - A local folder with code: run `git init` if needed, then `gh repo create <owner>/<name> --private --source . --remote origin`.
   - If GitHub refuses, for example because an organization doesn't let members create repos, report the error and ask for another owner. Don't fall back to the user's own account on your own.
3. **Add the files** listed under "Files", commit them on a branch named `main` (`git branch -M main`) and push. This is the first commit, so there is nothing to protect yet, and the first branch pushed becomes the repo's default.
4. **Add the labels**: run `scripts/sync-labels.sh <owner>/<name>` from this skill's folder, using its absolute path.
5. **Delete merged branches automatically**: `gh repo edit <owner>/<name> --delete-branch-on-merge`.
6. **Set up CI and branch protection** if the project already has a verify command. See below.

### Adopt an existing repo

1. **Confirm the target**: `gh repo view --json nameWithOwner,isFork,viewerPermission,defaultBranchRef`. In a fork, `gh` can resolve to the upstream parent, so stop and confirm the repo with the user. You need write access or higher.
2. **Add the labels** with `scripts/sync-labels.sh <owner>/<name>`. It adds or updates only the labels in `assets/labels.tsv` and leaves every other label alone.
3. **Add the files on a branch and open a PR.** Don't push to the default branch. Skip anything the repo already has, and never overwrite its own templates.
4. **Leave settings and branch protection alone** unless the user asks for them. They change how everyone on the repo works.

### Files

| From this skill's `assets/` | Goes to | Notes |
|---|---|---|
| `ISSUE_TEMPLATE/` | `.github/ISSUE_TEMPLATE/` | Skip if the repo has issue templates |
| `pull_request_template.md` | `.github/pull_request_template.md` | Skip if the repo has one |
| `agent-workflow.md` | a section of `AGENTS.md` | Fill in the values as described next |
| `workflows/check.yml` | `.github/workflows/check.yml` | Only with a verify command and no existing CI |

Fill in the "Agent workflow" block from what is true for the repo:

- **Base branch**: the repo's default branch.
- **Verify**: the command the project already uses to check itself. Look for it in the CI workflow, `package.json` scripts, a `Makefile` or a `justfile`. This is a fact to look up, not a question for the user. A new, empty repo has none, so write `none yet`.
- **Mode**: `ready`, unless the user said agents may merge in this repo. Then `finish`.
- **Reviewer**: the name of the review bot if one is installed, otherwise `agent`. Signs of a bot are a config file such as `.coderabbit.yaml` or `greptile.json`, or bot reviews on recent PRs.

Claude Code reads `CLAUDE.md` and Codex reads `AGENTS.md`, and both need to see the block. In a new repo, write `AGENTS.md` plus a `CLAUDE.md` whose only line is `@AGENTS.md`. In an existing repo, follow however it already keeps the two files in step.

No `REPLACE_WITH_` text should remain in anything you copied.

### CI and branch protection

Do this only when the project has a verify command. Without one there is nothing for CI to run.

1. Copy `workflows/check.yml`, then set the default branch, the toolchain setup and the verify command. Keep the job named `check`, because the protection rule requires a check with that name.
2. Get the workflow onto the default branch and wait for its first run to pass: `gh run list --workflow check.yml --limit 1`, then `gh run watch <run id> --exit-status`.
3. Protect the default branch:

   ```bash
   gh api -X PUT repos/<owner>/<name>/branches/<default branch>/protection \
     --input <this skill's folder>/assets/branch-protection.json
   ```

   The rule requires `check` to pass on an up-to-date branch and blocks force pushes and deletion. It applies to admins too. Agents act through the owner's account, so a rule that admins could bypass would not hold them.

Two refusals are expected, and neither is a failure of this skill:

- GitHub doesn't offer branch protection on private repos on the free plan. Say so in the report and carry on. The other skills check a PR before merging it whether or not the branch is protected.
- A push that adds a workflow file is rejected when the token lacks the `workflow` scope, which happens with HTTPS remotes. Ask the user to run `gh auth refresh -s workflow`.

## What the labels mean

Every open issue carries one `type:` label and one `status:` label.

- **Status** moves in one direction: `status:triage`, then `status:ready`, then `status:in-progress`, then `status:in-review`, then the issue closes when its PR merges.
- **Dependencies between issues** are GitHub's native "blocked by" links, not labels. A `status:ready` issue with an open blocker can't be started yet.
- **`needs-human`** sits beside the status label. It means a person must act before the issue can move, and the latest comment says what is needed. Agents skip these issues.
- **`needs-design`** marks UI work that needs a design brief before it is built.
- **`tracking`** marks the parent issue of a larger effort. Its sub-issues are the work.

## Done when

- New repo: it exists on GitHub under the owner the user chose, with the first commit pushed.
- `gh label list` shows every label in `assets/labels.tsv`.
- `AGENTS.md` has the "Agent workflow" block with real values, and `CLAUDE.md` leads to it.
- Templates are in place, or were skipped because the repo has its own.
- Adopt: a PR with the file changes is open.

## Report back

- The repo URL, its owner and its visibility.
- What was added, and what was skipped and why: existing templates, no verify command yet, protection refused.
- Adopt: the PR link.
- Anything only the user can do, such as granting a token scope.
