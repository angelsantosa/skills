---
name: shape-idea
description: Turn a rough idea into a spec that can be built to the end. Interviews the user in rounds with a recommended answer for each question, researches the options, chooses the stack, draws the line between what gets built now and what waits, and lists what only a person can do. Use when the user has an idea for a product, project or sizeable feature and wants to think it through, scope it, choose technologies or write a spec before building.
---

# Shape idea

An idea is ready to build when someone who wasn't in the conversation could build it and know when to stop. This skill gets an idea to that point. What it guards against is the project that starts strong and never ends: scope that keeps growing, a stack that needs a person at every step, and prerequisites nobody noticed until halfway through.

## When to use

- The user has an idea for a product, a project or a sizeable feature.
- The user wants to scope something, choose technologies, or write a spec.

## When not to use

- A bug, a chore or a small change. Those go straight to issues with `plan-issues`.
- The idea already exists as a spec with a clear line between now and later.

## Inputs

- The idea, in the user's words.
- The repo, when the idea adds to an existing product.

## Procedure

1. **Size the effort.**
   - A new product gets every step.
   - A feature in an existing product skips the stack choice. Read the codebase instead.
   - A change to existing behavior centers on current versus desired behavior and on who is affected.

2. **Say it back** in two or three sentences: who it is for, the problem they have, and what they can do once it exists. Adjust it until the user agrees.

3. **Ask in rounds.**
   - A round is every question that can be answered now. Number them, and give each your recommended answer, worded so that "yes" accepts it.
   - A question that depends on an answer still open waits for a later round.
   - Facts are yours to find: tools that already do this, API limits, prices, what the codebase does today. Look them up, and send longer research to a background agent that reads primary sources. Only decisions go to the user.
   - Cover the users and their main flow, what data is stored and how sensitive it is, platforms, outside services, sign-in, realistic scale, budget, where it runs, and how we will know it worked.
   - You are finished asking when nothing is left silently assumed.

4. **Choose the stack**, for a new project. Recommend one, and name the alternatives with what each would cost. Weigh:
   - Can an agent check the work without a person? Tests, a type checker and a build that all run from the command line.
   - Can an agent deploy it without a person? A deploy by CLI or API, not through a dashboard.
   - Is it well trodden? Boring, documented and widely used beats new.
   - How few outside accounts and secrets does it need? Each one is a place where work stops for a person.
   - What does the user already run and know? Look at their other repos.

5. **Draw the line.**
   - **Must**: the smallest version worth using from end to end. Each item has a check an agent can run.
   - **Later**: wanted, but the first version works without it. Writing it down stops it being argued again.
   - **Never**: ruled out, with the reason.

   Test each "must" by asking whether the first version would be useless without it. If not, it is "later".

6. **List what only a person can do**: accounts, API keys, domains, payments, and legal, brand or product decisions. These become the first issues, so nothing stalls halfway.

7. **Name the risky unknowns.** If a "must" rests on something unproven (whether an API allows it, whether it will look right, whether it will be fast enough), list it as a spike or a throwaway prototype to do before the build.

8. **Write the spec** with the template below.

9. **Get a go or a no-go.** The spec can't go ahead with a question still open.

10. **Put the spec in the repo** as `docs/specs/<name>.md`. If there is no repo yet, use the `bootstrap-repo` skill to create one. When the user wants the work broken into issues next, use the `plan-issues` skill.

## Spec template

```markdown
# <Name>

## Problem

## Who it is for

## What it does

<The main flow, from the user's side.>

## Must

- <capability>. Check: <how an agent verifies it>

## Later

## Never

## Stack

<The choice and why. The alternatives and why not.>

## Key decisions

<Data model, interfaces and outside services, in prose. No file paths.>

## How it is verified

<The test approach, the verify command, and how a deploy is checked.>

## Only a person can do

- [ ] <account, key, purchase or decision>

## Unknowns to settle first

## Destination

<The checks that mean the whole project is done.>
```

## Done when

- The user said go.
- The spec is in the repo, with no open questions.
- Every "must" has a check an agent can run.

## Report back

- Where the spec is.
- The line in brief: what is in the first version and what waits.
- The stack, and the items only a person can do.
