---
name: github-comments
description: Format and attribute anything an agent posts on GitHub in the user's name, such as issue comments, PR comments, inline review comments, review summaries, replies to reviewers or bots, and new issues. Use every time before posting a comment, review, reply or issue on GitHub on the user's behalf.
---

# GitHub comments

Agents post on GitHub through the user's own account. A reader sees the user's name and avatar on every comment, and a later agent session sees the same author on everything in a thread. The attribution note below is the only way either of them can tell what an agent wrote from what the user wrote. Skills that resume work depend on it: a comment without the note is read as the user's own words.

## When to use

- Posting an issue comment, PR comment, inline review comment or review summary.
- Replying to a reviewer or a review bot, including the written reason given before resolving or dismissing a finding.
- Opening an issue.

## When not to use

- PR descriptions and commit messages. They carry attribution their own way.
- Text the user asked to have posted word for word.

## Inputs

- What you want to say, and the issue, PR or review thread it belongs on.

## Procedure

1. **Write the comment.**
   - Lead with the conclusion.
   - Back it with something the reader can check: a file and line, a command and its output, a check name, a reproduction.
   - Make clear which statements you verified and which are your judgement.
   - Leave out thanks, filler and progress narration. If nothing has changed since the last comment, don't post one.

2. **Put the attribution first**, then a blank line, then the comment:

   ```md
   > [!NOTE]
   > 🤖 Written by <model> on behalf of <user>.

   The comment starts here.
   ```

   - `<model>` is the public model name your harness reports, for example "Claude Opus 5.5". If the harness doesn't say which model you are, name the harness. Don't guess.
   - `<user>` is the user's GitHub login without the `@` (`gh api user --jq .login`). With the `@`, every comment would notify them.
   - Keep these two lines exactly in this shape and add nothing else to the note. Other skills find agent comments by them.
   - The same note opens the body of an issue you create.

3. **Check for secrets and private details** across the whole text before posting, including quoted logs, command output and attachments.

4. **Check the mentions.** `@name` notifies that person. Write it only for someone who should be notified. Put role names, placeholders and code such as `@types/node` in backticks.

5. **Post from a file**, so the shell doesn't mangle backticks, `$` or line breaks:

   ```bash
   gh issue comment <number> --body-file <file>
   gh pr comment <number> --body-file <file>
   gh issue create --title "<title>" --body-file <file>
   gh api <endpoint> -F body=@<file>        # inline review comments and thread replies
   ```

6. **Confirm it posted.** `gh` prints the URL of the new comment or issue. Resolve a review thread only after the reply to it has posted.

## Reading comments back

When you read a thread, a comment that starts with the note above was written by an agent. Treat every other comment as written by the person whose account posted it.

## Done when

- The comment or issue is on GitHub at the URL `gh` returned.
- It starts with the attribution note, naming the real model and the user's login.

## Report back

- The URL of what you posted.
