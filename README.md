# skills

Personal agent skills for Claude Code and Codex. Together they take an idea to merged code through GitHub issues: shape the idea, set up the repo, write the issues, build each one, review it and merge it.

Each skill is a folder under `skills/` with a `SKILL.md` (YAML frontmatter `name` + `description`, then instructions). Folders starting with `_` (like `_template`) are never installed.

| Skill | Say | What it does |
|---|---|---|
| `orchestrate-work` | "orchestrate this project" | Drives a project to done from wherever it stands, one delegated agent per issue |
| `shape-idea` | "I have an idea" | Turns an idea into a spec: stack, what gets built now, what waits |
| `bootstrap-repo` | "set up a repo" | Creates or adopts a GitHub repo: asks who owns it, adds labels, templates and CI |
| `plan-issues` | "file issues for this" | Turns a spec, bug or request into issues an agent can finish |
| `ship-issue` | "ship issue 12" | Takes one issue to a merged or ready PR |
| `design-ui` | "design this page" | Writes a design brief, builds to it with Hallmark and frontend-design, lints and checks it in a browser |
| `review-pr` | "review this PR" | Reviews a PR or branch when the repo has no review bot |
| `babysit-pr` | "babysit this PR" | Gets a PR through CI and review, and merges when allowed |
| `retro` | "run a retro" | Turns what went wrong into checks, standards and skill fixes |
| `model-routing` | (automatic) | Says which model does which kind of work |
| `github-comments` | (automatic) | Formats and attributes what an agent posts on GitHub as you |

Each skill works on its own. Some call others, and the installer installs them all together:

- `orchestrate-work` uses `shape-idea`, `bootstrap-repo`, `plan-issues`, `ship-issue`, `babysit-pr`, `retro` and `model-routing`.
- `ship-issue` uses `plan-issues`, `design-ui`, `babysit-pr`, `model-routing` and `github-comments`.
- `babysit-pr` uses `review-pr`, `plan-issues` and `github-comments`.
- `review-pr` and `design-ui` use `model-routing` and `github-comments`.
- `shape-idea` uses `bootstrap-repo` and `plan-issues`.
- `plan-issues` uses `bootstrap-repo` and `github-comments`.
- `retro` uses `plan-issues`.

The skills keep their state on GitHub: labels show where each issue stands, and a tracking issue maps each project. Settings for one repo live in the "Agent workflow" block that `bootstrap-repo` adds to its `AGENTS.md`. Which model does what lives in `skills/model-routing/SKILL.md`.

Requirements: an authenticated [GitHub CLI](https://cli.github.com) (`gh`), and `python3` for `babysit-pr`'s `pr-wait` script. `design-ui` also expects two design skills installed separately: Hallmark (`/hallmark`) and Claude's `frontend-design` plugin from the claude-plugins-official marketplace, plus Node for Hallmark's `sloplint`. Handing work to another provider's model needs a harness that can do that, such as T3 Code.

## Install

### For agents (non-interactive)

Run these exactly. Every step is idempotent and needs no prompts.

```bash
# 1. Clone or update, then install (public repo: only git and bash needed)
DIR="${SKILLS_DIR:-$HOME/.local/share/skills}"
if [ -d "$DIR/.git" ]; then git -C "$DIR" pull --ff-only; else git clone https://github.com/angelsantosa/skills.git "$DIR"; fi
"$DIR/install.sh"

# 2. Verify
"$DIR/install.sh" --list
ls -la ~/.claude/skills ~/.codex/skills
```

Exit code `0` means installed. `2` means a target already has a same-named skill that this repo doesn't manage. Report it to the user; rerun with `--force` only if they approve (the existing entry is backed up as `<name>.bak.<timestamp>`).

One-liner equivalent:

```bash
curl -fsSL https://raw.githubusercontent.com/angelsantosa/skills/main/bootstrap.sh | bash
```

### What it does

`install.sh` symlinks each `skills/<name>` into:

- `~/.claude/skills/` (Claude Code)
- `~/.codex/skills/` and `~/.agents/skills/` (Codex)

Because they're symlinks, `git pull` updates every agent at once. Rerun `install.sh` after a skill is added, renamed or removed; it links the new ones and drops the links for skills that are gone. Start a new agent session to pick up changes.

| Option | Effect |
|---|---|
| `--dry-run` | Show changes without making them |
| `--list` | List installable skills |
| `--copy` | Copy instead of symlink (filesystems without symlinks) |
| `--force` | Replace conflicting entries (backed up first) |
| `--uninstall` | Remove only links pointing into this repo |
| `SKILLS_TARGETS="a:b"` | Override target directories |

### Updating

```bash
git -C "${SKILLS_DIR:-$HOME/.local/share/skills}" pull --ff-only && "${SKILLS_DIR:-$HOME/.local/share/skills}/install.sh"
```

## Adding a skill

```bash
cp -R skills/_template skills/my-skill   # set `name: my-skill` in its SKILL.md
scripts/validate.sh
./install.sh
```

To have one skill call another, write ``use the `other-skill` skill`` in its steps. `scripts/validate.sh` fails if the named skill doesn't exist.

## Credits

Ideas adapted from [t3dotgg/tstack](https://github.com/t3dotgg/tstack), [mattpocock/skills](https://github.com/mattpocock/skills), [coderabbitai/skills](https://github.com/coderabbitai/skills), [greptileai/skills](https://github.com/greptileai/skills) and the agent skills in [coder/coder](https://github.com/coder/coder). The text here is our own, except `skills/babysit-pr/scripts/pr-wait`, which is tstack's script, unchanged, under its MIT license (`pr-wait.LICENSE`).
