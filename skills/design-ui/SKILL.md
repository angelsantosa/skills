---
name: design-ui
description: Design and build a user interface that looks deliberate, not generated, by writing a design brief first, building to it with the Hallmark and frontend-design skills, and checking the result in a real browser at several widths. Covers web pages, landing pages, app screens, components, 3D and motion. Use when asked to design, redesign, style or polish a UI or page, when an issue is labeled needs-design, or when visual quality is the point of the work.
---

# Design UI

Design work comes out far better from a written brief than from a loose request, and color and contrast are where it most often goes wrong. So this skill writes the brief first, builds to it, and measures the result in a browser instead of judging it from the code.

Left alone, a model designs the same page every time: the defaults it was trained into. Two design skills push against that, and this skill uses both:

- **Hallmark** (`/hallmark`, installed separately): a hard floor of rules that are never waived, a dealt visual direction so builds don't converge, and `sloplint`, a script that fails generated-looking output.
- **Claude's frontend-design skill** (`frontend-design:frontend-design`, from the claude-plugins-official marketplace): guidance on aesthetic direction, type and avoiding templated choices.

The user has asked for both on every design job, which counts as naming Hallmark for its own "only when named" rule. If either one isn't installed in this harness, say so in your report and carry on with the other; don't pretend it ran.

## When to use

- The user asks to design, redesign, style or polish an interface or a page.
- An issue carries the `needs-design` label.
- The look of the result is the point of the work: a landing page, a 3D scene, an animation.

## When not to use

- A small change inside an existing interface that only has to follow the styles already there. Make the change and match what exists.

## Inputs

- What to design, who it is for, and what they need to do with it.
- References the user likes, if they have any.
- The issue, when the work comes from one.

## Procedure

1. **Pick the designer.** Use the `model-routing` skill to find the model for the designer role.
   - If that is you, or the work was delegated to you, do every step.
   - Otherwise write the brief here with the user (steps 2 to 4), then delegate steps 5 to 7 to the designer and tell it where the brief is and that it must load Hallmark and frontend-design itself.

2. **Load the design skills.** Load Claude's frontend-design skill and the Hallmark skill, and read Hallmark's Floor. Then pick how Hallmark runs:
   - **A new page, screen or site**: run Hallmark's own flow. The questions it asks once are answered by the brief in step 4, its dealt direction and Picks block go into the brief, and it builds in step 5.
   - **A redesign the user asked for**: run `/hallmark redesign <path>`, reading its `references/redesign.md` first.
   - **New work inside an existing design system**: the project's system wins. Use frontend-design for direction within it, hold to Hallmark's Floor, and run `/hallmark audit <path>` on the result in step 6.

3. **Look at what exists.** Find the project's design tokens, components and fonts, and look at its current screens. Reuse the system that is there before inventing a new one. Collect the references: sites or apps the user named, and screenshots.

4. **Write the brief.** Keep it concrete enough that two builders would produce nearly the same page.
   - **Purpose and audience**: who uses it, what they must be able to do, and the one thing the page should make obvious.
   - **References**: two or three, with what to take from each.
   - **Layout**: the grid, the maximum width, what goes where at phone (about 390px), tablet (about 768px) and desktop (about 1440px), and how the empty, loading, error and long-content states look.
   - **Type**: the families, the size scale, the weights and line heights, and which level is used where.
   - **Spacing**: one scale, and where each step of it is used.
   - **Color**: tokens named by role (background, surface, text, muted text, border, accent, danger) for light and dark. For every pairing of text on a background, write the contrast ratio you calculated: at least 4.5:1 for body text and 3:1 for large text and interface parts.
   - **Motion**, if there is any: what moves and why, the duration and easing, and what happens under reduced motion.
   - **Components**: the list, each with its hover, focus, active and disabled states.
   - **Access**: a visible focus state, a keyboard path through the page, and touch targets of at least 44px.

   Put the brief where later sessions can find it. For an issue, post it as a comment headed `## Design brief`, using the `github-comments` skill. Otherwise save it in the repo as `docs/design/<name>.md`. When the user is present, get their agreement on the brief before building.

   Nothing in the brief may break Hallmark's Floor. Where frontend-design and Hallmark disagree, the Floor wins and frontend-design decides everything above it.

5. **Build to the brief**, with the project's own stack and components. Define the tokens once as variables and use them everywhere, so no color or size is hardcoded in passing.

6. **Check it in a real browser.**
   - If Node is available, run Hallmark's linter on the output: `node <hallmark-dir>/scripts/sloplint.mjs <output> --render`. Fix every `FAIL`. Fix every `REFLEX` or waive it on the record with a real reason. For work inside an existing system, also run `/hallmark audit <path>` and fix what it finds.
   - Take screenshots at each width, in light and dark, for each state.
   - Look at the screenshots yourself and compare them with the brief line by line.
   - At phone width nothing scrolls sideways, overlaps, is clipped or overflows.
   - Measure the contrast of each text pairing on the rendered page. Use the project's accessibility tooling if it has any, such as axe, Lighthouse or pa11y. Otherwise compute it from the computed styles.
   - Tab through the page: every control is reachable and its focus is visible.
   - Turn on reduced motion and confirm the page respects it.

   If you can't drive a browser, hand this step to the browser-checker role from the `model-routing` skill. If nobody can, say plainly that the design is unverified.

7. **Fix and check again** until every line of the brief holds. Where you deliberately departed from the brief, record what changed and why.

## Done when

- The brief exists where others can find it.
- The built interface matches it at each width in both themes, with screenshots to show it.
- Every text pairing meets its contrast ratio, as measured on the page.
- `sloplint` reports no `FAIL`, and every `REFLEX` is fixed or waived with a reason (or you said why it couldn't run).

## Report back

- Where the brief is.
- The screenshots, and the measured contrast results.
- Which design skills ran (Hallmark, frontend-design), the Hallmark direction used, and the `sloplint` result with any waivers.
- Any departures from the brief, and anything left unverified.
