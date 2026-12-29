---
name: design-review
description: Audit and review UI design - UX critique with heuristic scores, accessibility, performance and Core Web Vitals, responsive behaviour, layout shift, worst-case data, animation quality, copy, and final polish - for live sites, local builds, code or Figma frames. Use when asked to review, critique, audit, check, stress-test, polish or "find what's wrong" with an interface, web page, app screen or component, or before shipping one. For UI and interfaces use this rather than general content-review skills; for conversion-focused marketing audits use marketing-suite.
---

# Design review: audits, critiques and finishing passes

Read `references/CORE.md` first: the floor and calibration list are the baseline every review checks against, and precedence decides what counts as a defect (a pinned brief choice is not one).

**Default posture: flag; approval is earned.** Review what renders and what a real user does, not what the code intends. Evidence for every finding: a screenshot, a computed value, a selector, a measurement, or a quote of the copy.

## 1. Pick the review

| The user wants | Playbook | Edits code? |
|---|---|---|
| "Is this good? What's wrong?" (UX, hierarchy, clarity) | `references/review/critique.md` + `critique-rubric.md` (Nielsen 0-4 scores, cognitive load, personas) | No |
| Accessibility, performance, responsive, theming checks | `references/review/audit.md` | No (report) |
| Accessibility in depth, in a live browser | `references/devtools/a11y-debugging/GUIDE.md` and its snippets file | No |
| Slow load, LCP, Core Web Vitals | `references/devtools/debug-optimize-lcp/GUIDE.md`, `references/review/optimize.md` | Optional |
| Content jumps while loading or after a click | `references/motion/fix-layout-shift/GUIDE.md` + `scripts/shifts.cjs` | Yes, fixes causes |
| Breaks with long names, empty lists, huge counts, emoji, RTL | `references/motion/break-ui/GUIDE.md`, `references/review/harden.md` | Yes |
| Motion in a diff or component | `references/motion/review-animations/GUIDE.md` + `STANDARDS.md` | No |
| Motion across the whole app | `references/motion/improve-animations/` (audit + plans), `find-animation-opportunities/` (missing motion), `remove-animations/` (too much motion) | Plans only / subtract only |
| Copy reads generic or AI-made | `references/copy/copy-tells.md`, `references/copy/clarify.md` | Optional |
| Final pass before shipping | `references/review/polish.md` | Yes, refinement only |
| Turn this session's corrections into lasting rules | `references/motion/learn-taste/GUIDE.md` | Writes rules only |

Ask once if two playbooks fit equally. For "review my site" with no more detail, run critique plus audit and offer the rest.

## 2. Get evidence

Pick the tools present in this session, in this order:

1. **Chrome DevTools MCP** (`take_snapshot`, `lighthouse_audit`, `evaluate_script`, `press_key`, `performance_start_trace`): the a11y and LCP guides are written for it.
2. **Claude in Chrome** or the built-in browser: run the same JavaScript snippets from `references/devtools/a11y-debugging/references/a11y-snippets.md` and `debug-optimize-lcp/references/lcp-snippets.md` through the page-script tool; read the accessibility tree via the page-reading tool; Tab through with key presses; screenshot at 1440 and 390.
3. **Workspace shell:** Playwright headless (`npm i -D playwright-core`) for screenshots, the layout-shift script (`scripts/shifts.cjs`), and Lighthouse via `npx lighthouse <url> --only-categories=accessibility,performance --output=json`.
4. **Figma frames:** `get_screenshot` and `get_metadata` (load the Figma server's skills first); check variables and styles with `get_variable_defs`. Live-browser checks then wait for a build.
5. **Code only:** reason from source and say plainly which findings were measured and which were inferred.

Always capture desktop 1440 (first viewport and scrolled) and 390x844 mobile, and every reachable state: hover, focus, open, error, empty, loading, overlong content. On live or local builds, also check 1280, 1024 and 768 for overflow, clipping and wrapping. Open every screenshot you take and note what it shows; a shot nobody looked at is not evidence.

Optional accelerators when Node and network allow: `npx impeccable detect --json <path>` (Impeccable's anti-pattern detector), `npx -y modern-web-guidance@latest legacy-scan <path> --json` (outdated platform patterns; verify each finding against its keep/drop rubric), `npx @google/design.md lint DESIGN.md`.

## 3. Check against the standard

Every review covers what applies of:

- **Floor:** `references/craft/craft-floor.md` (verify list and refuse list) and `CORE.md`.
- **Mode fit:** Persuade judged on clarity of what, why and the action within seconds; Operate on task speed, states and consistency; Read on structure and measure.
- **Calibration:** does it land in one of the generated-UI looks the brief did not ask for? Say which.
- **Accessibility:** names, labels, alt text, heading order, landmarks, focus order and visibility, keyboard traps, tap targets (44-48px), contrast (4.5:1 text, 3:1 large text and UI), reduced motion, zoom to 200%, OS text scale. Platform patterns: `references/platform/INDEX.md` (accessibility, forms, performance and UX guides).
- **Performance:** LCP under 2.5s, CLS under 0.1, INP under 200ms; image weight and dimensions; font loading; long tasks.
- **Copy:** the tells in `copy-tells.md`, button labels, error messages that name problem and fix, terminology consistency.
- **Motion:** purpose, duration, easing, interruptibility, reduced motion (`review-animations/STANDARDS.md`).

### Flow check (first, for anything with steps)

A flow that fails here goes back before anyone polishes a screen. Walk it as five people: a first-timer without the jargon; someone with cheap, old or borrowed gear; someone who answers "I don't know"; someone who has nothing yet; an expert in a hurry. Flag, with the person or the step named:

1. **A needless step:** it asks what the product can read, work out, sort or remember, or it could go and nothing would be lost. Check each screen, press, control, box and line. Typical: a screen or button that only confirms a choice just made, a tick where the amount on the button is enough, a box that repeats the title. Never flag safety, cost, privacy, the way out or the way back as needless.
2. **A gate where advice is enough,** or several confirmations where one does. Plan and role limits are not a defect.
3. **No way out** of a question about facts for someone who doesn't know or has nothing yet.
4. **Hidden origin:** a list or result that doesn't say where it comes from or how to change it.
5. **A silent cost:** money, credits, an allowance or someone's work used up without saying so first.
6. **Cold or unexplained words:** it reads like a system, jargon has no explanation where it stands, or the text is about the product ("we" twice) and not about the person and what is theirs. Over-explaining on the screen itself is a defect too: the explanation goes behind the word.

### Slop sweep

Generated UI drifts into the same tells even when the floor passes. Flag each one with evidence (computed value, selector, frame):

1. **Delete first.** Supporting text that repeats what a chart, label or icon already shows; section-name labels ("Overview", "Features"); decorative separators; pulse dots; glowing text; scroll reveals. In critiques, the first recommended fix round is the delete round.
2. **Symbols as text.** "Brand · 3h" middle-dot meta lines; typed arrows (`→`, `↗`) where an icon belongs.
3. **Mood names.** Tokens, classes or layers named by mood (`quiet`, `whisper`, `calm`) instead of role (`button-hover`, `text-muted`).
4. **Too many sizes.** More than about three text sizes on an Operate screen; h1 used for a short prompt above an input; hierarchy made only with size and weight where a lighter neutral would do; a brand serif outside the places DESIGN.md allows.
5. **Off-scale values.** Any gap, padding, margin or control height not on the scale (18px between 16 and 20). Proximity: a label closer to the field above than to its own; gaps inside a group not smaller than gaps between groups.
6. **Nested corners.** Outer radius should equal inner radius + the padding between them; equal radii on nested boxes is a defect.
7. **Colour without meaning.** Accent used often or for several jobs; a hue outside the palette (usually purple or violet); emphasis changed by new colours instead of one step on the neutral ladder.
8. **Icon sources.** Lucide where DESIGN.md did not choose it (the generated-UI default); a library mixed with hand-drawn one-offs; icons beside text taller than the text; icon-only buttons with icons too small to see.
9. **Best-case data.** Smooth curves and neat numbers. Check against the schema, validation limits and API contracts: max lengths, nulls, zero, huge counts.
10. **Fully static.** State changes (open, add, remove, save) that snap with no transition.

### Operate sweep (app screens, dashboards, settings, forms)

Run this after the slop sweep on Operate screens. DESIGN.md wins on a clash. Flag each one with evidence:

1. **Field text.** A sublabel that people do not need to fill the field correctly. Hints that prevent an error (password rules, a date format) are fine.
2. **Help in the wrong place.** Secondary explanation standing on the page as text; or the reverse, task-critical information hidden in a tooltip, or a tooltip that does not open on focus and tap.
3. **Repeats and leaks.** The same fact twice on a page; two terms for one concept; codebase names in the UI.
4. **Data nobody acts on.** Counts, timestamps, KPI tiles, share bars.
5. **Badges on the default state** or on plain metadata.
6. **Borders.** Nested borders, or borders where space would separate; decorative icons; a sparkles icon as shorthand for AI.
7. **Sections that do not apply.** Shown anyway, or an empty state asking for data this user cannot add. Upsell is the exception: a locked feature that is visible and labelled with its plan is not a defect, and promotional UI may use colour and repeat its call to action. Flag a locked feature that is hidden or has no plan label.
8. **No dominant element**, main content below the fold on a 14-inch laptop (check at 1440x780), or a control far from what it changes.
9. **Wasted width.** Text wrapped or truncated while its container has room. Running prose at 65-75ch is correct. Also flag wasted height: oversized headers or padding that push the task down the page. In tables, flag number columns whose digits do not line up, and a table that scrolls sideways on a phone with nothing to show it.
10. **Shift.** Sibling controls of different sizes; layout moving on load, hover or selection; font weight changing on selection. Also flag mixed alignments inside one section.
11. **Rows.** Only part of a row that opens something is clickable, no cue before hover, or row controls that the keyboard cannot reach separately.
12. **Long lists** with no summary and no "Show more".
13. **Loading.** Chained skeletons, a skeleton unlike the final layout, or an empty state that flashes first. Also flag an action with no confirmed result, a submit that can fire twice, or a "Sent" or "Saved" message with no successful request behind it.
14. **More than one filled primary button in a view; a modal opened from a modal; a destructive action styled like the primary one.**
15. **Lost state.** Tabs, filters, sort order or page number that reset on refresh because they are not in the URL.
16. **Siblings out of step.** The same pattern looks or behaves differently on a sibling page.
17. **Brand names as plain text** where a recognisable logo exists, or a logo with no accessible name.
18. **Charts.** Smoothed lines between real points; isolated points not drawn.
19. **Leftovers** (code reviews): handlers, strings, styles or queries that served removed UI.

## 4. Report

Open with a one-line verdict and the scope reviewed. Then findings, most severe first:

```markdown
**[P0-P3] Title** - where (URL/route, selector or frame, viewport)
Evidence: screenshot / value / quote.
Why it matters: the user impact in one sentence.
Fix: the specific change, at its token or shared component when possible.
```

Severity: **P0** blocks a task or excludes users (keyboard trap, unlabelled control, content unreadable); **P1** major friction or a WCAG AA failure; **P2** noticeable quality issue; **P3** polish. For critiques, add the Nielsen scores table and the top three things to keep.

For a new or redesigned screen, add the **ship gate**, one line each with pass, fail or not checked:

1. **Five seconds:** a new user can say what the screen is for. This is the reviewer's judgement, not a user test.
2. **Next action:** it is obvious without reading everything.
3. **One more cut:** nothing else can go without a loss of usefulness.
4. **Proof:** every claim has a shot, a value or a test result behind it.
5. **The bar:** name one thing that a best-in-class product for the same job does better. Open that product (use `ui-research`), never compare from memory; if you could not open one, write "not compared".

Any fail means the screen is not ready to ship. List open design choices under **Needs your decision**, each with the options and your recommendation.

Then: what was measured versus inferred, what could not be checked, and the one playbook to run next. Do not soften open findings; do not call a partial pass a whole-surface approval.

## 5. When fixing

Fix functional defects before cosmetic ones (polish triage order). Fix causes, not symptoms: reserved space rather than fades for layout shift, tokens rather than one-off values, shared components rather than local patches. Re-capture the same views after fixing, at the same size and with the same data, and show before and after. Never edit a third-party kit or suppress a checker to make a finding disappear.

## Sources

Impeccable (critique, rubric, audit, polish, harden, optimize, craft floor), Chrome DevTools MCP (a11y-debugging, debug-optimize-lcp), Emil Kowalski (review-animations, improve/find/remove animations, break-ui, fix-layout-shift, learn-taste), Chrome Modern Web Guidance (platform guides), tasteskill (copy tells). Licences and overlap: `LICENSES/`, `references/SOURCES-AND-OVERLAP.md`.

## Note on bundled guides

The Emil Kowalski guides under `references/motion/` name each other as `/skill-name`: read the matching folder in `references/motion/`. `npx impeccable` is optional; without the CLI, check by eye on screenshots. This file wins over `references/review/critique.md` where that playbook says a critique fails without the detector: do the visual check, and say in the report that the detector did not run.
