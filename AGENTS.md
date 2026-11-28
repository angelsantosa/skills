# Working in this repo

This repo holds agent skills. Read `README.md` for layout and install steps.

- One skill per folder in `skills/`. The folder name must equal the `name:` in its `SKILL.md`.
- The `description:` decides when an agent loads the skill, so name concrete triggers.
- Start new skills from `skills/_template/`.
- Run `scripts/validate.sh` before committing. CI runs it too.
- Don't edit installed copies under `~/.claude/skills` or `~/.codex/skills`. They're symlinks back here.
- After adding or removing a skill, run `./install.sh`.
- Each skill must work when called alone. To call another skill, write ``use the `name` skill`` in the steps; `scripts/validate.sh` checks the name exists.
- References point one way: a skill never calls a skill that calls it. Shared material has one owning skill.
