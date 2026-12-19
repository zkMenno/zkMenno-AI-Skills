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

Always capture desktop 1440 (first viewport and scrolled) and 390x844 mobile, and every reachable state: hover, focus, open, error, empty, loading, overlong content.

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

## 4. Report

Open with a one-line verdict and the scope reviewed. Then findings, most severe first:

```markdown
**[P0-P3] Title** - where (URL/route, selector or frame, viewport)
Evidence: screenshot / value / quote.
Why it matters: the user impact in one sentence.
Fix: the specific change, at its token or shared component when possible.
```

Severity: **P0** blocks a task or excludes users (keyboard trap, unlabelled control, content unreadable); **P1** major friction or a WCAG AA failure; **P2** noticeable quality issue; **P3** polish. For critiques, add the Nielsen scores table and the top three things to keep.

Then: what was measured versus inferred, what could not be checked, and the one playbook to run next. Do not soften open findings; do not call a partial pass a whole-surface approval.

## 5. When fixing

Fix functional defects before cosmetic ones (polish triage order). Fix causes, not symptoms: reserved space rather than fades for layout shift, tokens rather than one-off values, shared components rather than local patches. Re-capture the same views after fixing and show before and after. Never edit a third-party kit or suppress a checker to make a finding disappear.

## Sources

Impeccable (critique, rubric, audit, polish, harden, optimize, craft floor), Chrome DevTools MCP (a11y-debugging, debug-optimize-lcp), Emil Kowalski (review-animations, improve/find/remove animations, break-ui, fix-layout-shift, learn-taste), Chrome Modern Web Guidance (platform guides), tasteskill (copy tells). Licences and overlap: `LICENSES/`, `references/SOURCES-AND-OVERLAP.md`.

## Note on bundled guides

The Emil Kowalski guides under `references/motion/` were written as standalone skills. Ignore their "Initial Response" sections and their `/skill-name` invocations: read the matching folder in `references/motion/` instead. Mentions of `npx impeccable` are optional accelerators; without the CLI, check by eye on screenshots.
