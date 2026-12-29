---
name: "design-build"
description: "Build or restyle web UI directly in code with a senior designer's craft - landing pages, company sites, app screens, dashboards, components, forms, motion and interactions - in HTML/CSS/JS or the project's framework. Use when creating, redesigning, polishing, making bolder or quieter, animating, or adding gestures to a web interface. Use instead of frontend-design for build work."
---

# Design build: from brief to shipped UI in code

Read `references/CORE.md` first. Then work through the steps below; open a reference only when its step needs it (the router table at the bottom lists them all).

## 0. Know what you are building

- **Vague ask:** run `design-brief` first, or do its steps inline: mode, reference, thesis, DESIGN SYSTEM, structure, refuse list. State assumptions in one line if the user is away.
- **Existing project:** read DESIGN.md, tokens, theme config, a few representative components, and the framework. Build in its stack and conventions. A coherent existing look is the world; a local addition inherits it.
- **Scope:** refinement (keep identity, copy and behaviour), new surface in an existing world (keep the system, choose structure), or new or replacement world (`references/direction/new-direction.md`).
- **Marked-up screenshot:** when the user draws on a screenshot or frame, the marks are the whole job. Whatever is not marked stays as it was. List the marks as you read them, and name any mark that is unclear or contradicts the spec, before you build.
- **Redesign of an existing screen:** first list every link, field, button, form action, heading and state it has now. After the build, check the list again. Something missing is a defect, unless it was removed on purpose; report each removal with its reason.
- **Mode** decides ambition: Persuade and Experience commit boldly; Operate and Read show ambition as precision (`references/direction/mode-*.md`, `operate.md`).

## 1. Tokens first

Write or reuse the tokens before any component: CSS custom properties on `:root` (or Tailwind `@theme`) for ground, secondary surface, ink, muted ink (4.5:1), one accent, semantic states; type roles; a 4px-based spacing scale; one radius scale; motion tokens (`--ease-out`, durations). If a DESIGN.md exists and Node is available, `npx @google/design.md export --format css-tailwind DESIGN.md` produces them.

For a new world with no deck to choose from, `references/library/palettes.json` and `type.json` hold trade-tagged palettes and pairings; take the first fit.

## 2. Copy before layout

Write the real words first: h1, section headings (each with a noun), button labels (verb plus object), errors, empty states. Follow `references/copy/copy.md` and `copy-voice.md`; check against `copy-tells.md` (the second-generation tells: invented specifics, stat strips, "X. Y." headings, contrast frames, virtue words). Interface microcopy: `references/copy/clarify.md`. If an `unslop` skill is available, run marketing copy through it. For conversion strategy, offers and full marketing copy work, hand off to `marketing-suite`. Never invent figures, reviews, customers or quotes.

## 3. Structure

- **Persuade pages:** the first viewport is a thesis, not a header (`references/direction/landing-hero.md`). No 50/50 hero template, no stat strip, at most 25 words of supporting copy, one primary action. For company sites, the business kind decides what leads (`references/direction/taste-marketing-rules.md`): product UI for software, photographs for places and products, people for services; shader effects only for tech kinds.
- **Operate screens:** open straight into the task. Familiar patterns, fixed rem type scale (ratio 1.125-1.2), density where users need it, skeletons not spinners, every component state, overlays that escape `overflow: hidden` (`<dialog>`, popover API).
- **Read pages:** structure for comprehension, measure 65-75ch, wayfinding.
- Layout craft: `references/craft/layout.md`; type: `typeset.md`; colour: `colorize.md`; responsive: `adapt.md`; first-run and empty states: `onboard.md`.

## 4. Use the platform, correctly

Before hand-rolling a dialog, popover, tooltip, menu, tabs, carousel, toast, form validation, view transition, scroll-driven effect, sticky header, dark mode or font loading, look it up in `references/platform/INDEX.md` (grep for a 2-5 word capability: `light dismiss dialog`, `anchor positioning tooltip`, `scroll entry effects`, `stable font fallback`). Follow the guide, including its fallback for anything not Baseline Widely available. With network access, `npx -y modern-web-guidance@latest search "<query>"` returns the freshest version.

Need a library rather than a primitive (command menu, toast, drawer, drag and drop, charts)? `references/motion/pick-ui-library/GUIDE.md` picks one; do not hand-roll a toast.

## 5. Motion and interaction

Decide whether something should move before how (`references/motion/animate/GUIDE.md`): purpose, frequency, then property, curve, duration, interruption, exit. The philosophy and the invisible details are in `references/motion/emil-design-eng/GUIDE.md`.

| Situation | Reference |
|---|---|
| One animation | `motion/animate/` (with `RECIPES.md`) |
| Several elements together: staggers, entrances, view swaps | `motion/choreograph/` |
| Drag, swipe, sheets, snap points | `motion/gestures/` |
| Apple-like physical motion, springs, materials | `motion/apple-design/` |
| Jank or dropped frames | `motion/animation-performance/`, `motion/performance-cheatsheet.md` |
| Web app on a phone: 100vh, tap highlight, zooming inputs, safe areas | `motion/mobile-native/` |
| React Native / Expo | `motion/animate-expo/` |
| Toasts with Sonner | `motion/ask-sonner/` |
| Not sure which of several looks is right | `motion/prototype/` (variants behind a live picker) |
| Small fixes (tabular nums, scale on press, origin-aware popovers) | `motion/ui-cheatsheet.md` |
| Purpose-first motion for a whole surface | `craft/motion-purpose.md` |

Defaults: 150-250ms, ease-out for entering and responding, `transform`, `opacity`, `clip-path`, `filter` only; press feedback `scale(0.97)`; popovers grow from their trigger; no motion on keyboard-driven or high-frequency actions; `prefers-reduced-motion` honoured with content visible at rest.

## 6. Adjust the volume when asked

- Too safe or bland: `references/direction/bolder.md`; pushing past convention: `overdrive.md`.
- Too loud: `quieter.md`; too complex: `distill.md`.
- Needs personality in moments, not everywhere: `delight.md`.

## Slop sweep (before the look)

Generated UI drifts into the same tells even when the floor passes. Check each one; fix at the token or shared component.

1. **Delete first.** The first fix round removes: supporting text that repeats what a chart, label or icon already shows; section-name labels ("Overview", "Features"); decorative separators; pulse dots; glowing text; scroll reveals. Shorten what stays.
2. **Symbols are not text.** No "Brand · 3h" middle-dot meta lines; no typed arrows (`→`, `↗`) where an icon belongs.
3. **Names say the role.** Tokens, classes and components use concrete role names (`button-hover`, `text-muted`), never mood words (`quiet`, `whisper`, `calm`).
4. **Few sizes.** An Operate screen needs about three text sizes. Keep h1 for the page title, not a short prompt above an input. Make hierarchy with a lighter neutral before adding size or weight. A brand serif stays only where DESIGN.md puts it; generated UI keeps sneaking it into product screens.
5. **On the scale.** Every gap, padding, margin and control height is a scale value; 18px between 16 and 20 is a defect. Proximity: a label sits closer to its own field than to the one above; gaps inside a group are smaller than gaps between groups.
6. **Nested corners.** Outer radius = inner radius + the padding between them. Equal radii on nested boxes is a defect.
7. **Colour means something.** The accent is rare and has one job. A hue outside the palette (usually purple or violet) is a defect. Neutrals form a ladder: to quieten or raise an element, move it one step.
8. **One icon source.** Lucide is the generated-UI default: use it only when DESIGN.md chose it. Never mix a library with hand-drawn one-offs. An icon beside text is usually no taller than the text; an icon-only button gets an icon large enough to see in its 44px target.
9. **Real data shape.** Read the schema, validation limits and API contracts before building: max lengths, nulls, zero, huge counts. Build for the worst case, not the smooth curve.
10. **Not static either.** A screen with no motion at all also reads generated: give state changes (open, add, remove, save) a short transition from the motion tokens.

## Operate sweep (app screens, dashboards, settings, forms)

Run this after the slop sweep on Operate screens. DESIGN.md wins on a clash. Persuade and Read pages skip it.

**Text**
1. **One label per field.** Add a hint only when people would fail without it (password rules, a date format). Errors appear under the field.
2. **Secondary help goes behind an info control** that opens on hover, focus and tap. Anything needed to finish the task stays visible.
3. **Each fact once per page**, one term per concept on every surface, no codebase names in the UI.

**Less UI**
4. **Data earns its place.** Drop counts, timestamps, KPI tiles and share bars the user cannot act on.
5. **Badges mark exceptions**, never the default state or plain metadata.
6. **Fewest borders, never nested.** Separate with space first. No decorative icons, and no sparkles icon as shorthand for AI.
7. **Hide what does not apply.** Show an empty state with an action only when this user can add the missing data. Upsell is the exception: keep locked features visible and labelled with their plan. Promotional UI may use colour and repeat its call to action.

**Layout**
8. **One dominant element per view**, main content visible without scrolling on a 14-inch laptop (check at 1440x780). Each control sits next to what it changes. Use one alignment per section, and put padding on the parent, not on each child.
9. **Use the shared page container** and its full width before wrapping or truncating. Only running prose gets a 65-75ch measure. Cut oversized headers and padding that push the task down the page. Align numbers in table columns so that digits line up. A table that scrolls sideways on a phone shows it: a cut-off column or a fade at the edge.
10. **Nothing shifts.** Sibling controls share one size. Reserve space for loading, hover and selected states; never change font weight on selection.

**Behaviour**
11. **The whole row is the target** when a row opens something, with a cue visible before hover. Use one real link or button per row; other controls in the row stay separately reachable by keyboard.
12. **Summary first.** Cap long lists with "Show more".
13. **One skeleton that matches the final layout.** Never chain skeletons or flash an empty state while loading. Confirm the result of each action, and block a second submit while the first one runs. Never show "Sent" or "Saved" before the request succeeded; a form that is not connected yet says so.
14. **One filled primary button per view. Never a modal on a modal:** use a step inside it, an inline panel or a page. A destructive action never looks like the primary one.
15. **Tabs, filters, sort order and page number live in the URL**, so a view survives refresh and can be shared. Keep personal or sensitive values out of it.

**Consistency**
16. **Reuse the component, then check its sibling pages** for the same change. If they are out of scope, list them in the report.
17. **Known brands and integrations show their real logo**, with an accessible name. Keep the word when the mark alone is not recognisable.
18. **Charts join points with straight segments** (smoothing invents values) and always show isolated points.
19. **Removed UI takes its code with it:** the handlers, strings, styles, queries and tests that only served it. Check first that nothing else uses them. Never drop a useful feature, a permission check or an API contract to make a screen simpler.

## 7. Look before calling it done

1. Serve it locally (so fonts and assets load) and screenshot 1440 (first viewport and scrolled) and 390x844. Use the browser available: Claude in Chrome, the built-in browser, or Playwright headless in the workspace. For a changed screen, take the before shot first, and use the same size and the same data for both. Also check 1280, 1024 and 768 for overflow, clipping and wrapping.
2. Read the shots against the brief, the slop sweep above and `references/craft/craft-floor.md`: contrast, spacing rhythm, type measure, states, browser surfaces (selection, caret, scrollbars, focus ring), copy, every brief requirement findable within seconds.
3. Fix in one batch; look once more. Then run the project's own type check, lint, build and tests that cover the change.
4. Hand off to `design-review` for a formal critique, accessibility, layout-shift or worst-case-data pass when the work is going to ship.

### Ship gate

A new or redesigned screen is done only when every line holds. For a small edit, apply lines 1 to 4 to the part that changed.

1. **Five seconds:** a new user can say what the screen is for. This is your judgement from the shot, so do not report it as a user test.
2. **Next action:** it is obvious without reading everything.
3. **One more cut:** you tried to remove something else, and any further cut would cost usefulness.
4. **Proof:** you opened every screenshot and can name what it shows. A check without a shot, a value or a test result is reported as not checked.
5. **The bar:** you opened one best-in-class product that does the same job (use `ui-research`) and named one thing it does better. Close that gap or say why it does not apply here. Never compare from memory: if you could not open one, report "not compared".

Finish by reporting how to open it, what was assumed, what the client must supply, and whether DESIGN.md was written or needs updating (`references/system/document.md`).

## Router

| Need | Open |
|---|---|
| Precedence, modes, calibration, floor | `references/CORE.md` |
| New visual world | `references/direction/new-direction.md` |
| Hero and landing composition | `references/direction/landing-hero.md` |
| Company site by business kind | `references/direction/taste-marketing-rules.md` |
| Mode rules | `references/direction/mode-persuade.md`, `mode-operate.md`, `mode-read.md`, `operate.md` |
| Craft floor (verify list, refuse list) | `references/craft/craft-floor.md` |
| Type, colour, layout, responsive, onboarding | `references/craft/typeset.md`, `colorize.md`, `layout.md`, `adapt.md`, `onboard.md` |
| Copy | `references/copy/` |
| Platform primitives and fallbacks | `references/platform/INDEX.md` |
| Motion and interaction | `references/motion/` (table in step 5) |
| DESIGN.md format, writing, extracting | `references/system/` |
| Palettes and type deck | `references/library/` |
| Which source said what, and conflicts | `references/SOURCES-AND-OVERLAP.md` |

Some bundled Impeccable files mention `npx impeccable <command>`: that CLI is optional. If it is not installed, do the check by eye on screenshots.

## Note on bundled guides

The Emil Kowalski guides under `references/motion/` name each other as `/skill-name`: read the matching folder in `references/motion/`. `npx impeccable` is optional; without the CLI, check by eye on screenshots.
