---
name: design-figma
description: Design UI in Figma with a senior designer's judgement - screens, flows, components, variables and design systems - through the Figma MCP tools. Use when the user wants a design, mockup, screen, component library or prototype made or changed in Figma, or a DESIGN.md turned into Figma variables and styles. Pairs with design-brief (before) and design-review (after).
---

# Design in Figma

This skill supplies the **design judgement**; the Figma MCP server's own skills supply the **mechanics**. Always load the Figma skill the step needs before calling its tool, exactly as the Figma server instructs:

| Step | Load first | Main tools |
|---|---|---|
| Any write to a file | `figma-use` (mandatory before `use_figma`) | `create_session`, `use_figma` |
| A page or screen from intent or code | `figma-generate-design` | `use_figma`, `search_design_system` |
| Variables, styles, components from code or DESIGN.md | `figma-generate-library` | `use_figma`, `get_variable_defs` |
| Diagrams and flows in FigJam | `figma-generate-diagram`, `figma-use-figjam` | `generate_diagram` |
| Reading a design back into code | `figma-design-to-code` (then hand off to `design-build`) | `get_design_context` |

Session rule from the Figma server: once the file key is known (or `create_new_file` returns one), call `create_session` before any other file tool and reuse its id. If a Figma tool's output has to be corrected or worked round, send `send_feedback` first.

Read `references/CORE.md` before the first frame: precedence, modes, calibration and the floor apply here exactly as in code.

## 1. Start from a brief

If the ask is vague, run `design-brief` first (or apply its steps inline): mode, reference, thesis, DESIGN SYSTEM block, structure, refuse list. A Figma file built without a direction drifts into the calibration looks faster than code does, because templates and community kits are one click away.

Before drawing, read what exists: `get_metadata` and `get_screenshot` on the file, `get_libraries` and `search_design_system` for an existing library, `get_variable_defs` for tokens. An existing library or style set is the established world (`CORE.md` precedence 2); extend it, do not fork it.

## 2. Foundations before frames

Build the system first, then screens from it. With a DESIGN.md (`references/system/design-md-spec.md`), map tokens one to one:

| DESIGN.md | Figma |
|---|---|
| `colors.*` (and `light` / `dark` groups) | Colour variables in a collection with Light and Dark modes; semantic names (`surface`, `on-surface`, `accent`), primitives hidden from publishing |
| `typography.*` | Text styles named by role (`body-md`, `headline-lg`), never by size |
| `spacing.*`, `rounded.*` | Number variables, bound to auto layout gap/padding and corner radius |
| `motion.*` | Documented on a Motion page; used as prototype durations and easings |
| `components.*` | Components whose fills, text and radius bind to the variables above |

Without a DESIGN.md, write the token set in the brief first, then create it. Keep the scale small: 4-6 named colours plus states, at most two families, a 4px-based spacing scale, one radius scale.

## 3. Components with every state

- Build components with **auto layout** throughout; absolute positioning only for true overlays (badges on avatars, popovers).
- Variants cover default, hover, focus, pressed, disabled, loading, error, plus empty states for lists and tables (`references/craft/craft-floor.md`). Use component properties (boolean, instance swap, text) rather than variant explosions.
- Name layers and components by role (`Button / Primary`, `Field / Text / Error`); no `Frame 431`.
- Touch targets at least 44x44 on mobile frames even when the visible mark is smaller.
- One icon family, one stroke weight; real brand icons for real third-party products, never drawn look-alikes.

## 4. Screens

- Frames at **1440 desktop** and **390x844 mobile** at minimum, both designed (not one squeezed into the other). Add tablet only where the layout genuinely changes.
- **Real content.** Real copy (`references/copy/`), real product UI, real or clearly marked stand-in photographs. No lorem ipsum, no "Feature 1 / Feature 2". Demonstration data is authored at full fidelity and labelled as sample.
- Layout follows the mode: Persuade and Experience may be asymmetric and poster-scaled (`references/direction/landing-hero.md`, `taste-marketing-rules.md`); Operate and Read use predictable grids, fixed type roles and density (`references/direction/mode-operate.md`, `mode-read.md`).
- Type, colour and spacing only through styles and variables. A raw hex or a detached text style is a defect.
- Apply `references/craft/typeset.md`, `colorize.md` and `layout.md` for the details: measure, tracking, contrast on colour, rhythm (more space above a heading than below).

## 5. Prototype and motion

Wire only the flows that need proving. Use durations and easings from the motion tokens (`CORE.md`: 150-250ms, 300ms ceiling, overlays up to 500ms, ease-out for entering). Smart Animate for state changes between variants; no decorative page-load sequences on Operate screens. Name each interaction precisely; `references/motion/animation-vocabulary/GUIDE.md` turns "the bouncy thing" into the right term, and `references/motion/ui-cheatsheet.md` has the small fixes.

## 6. Look, then fix once

After each screen: `get_screenshot` at the frame's real size and read it against the brief and the floor. Batch fixes, then look once more. Check in particular: one primary action per section, no eyebrows or chips, no nested cards, contrast on every surface, alignment to the grid, mobile frame not a scaled desktop. For a formal critique or a11y pass, hand off to `design-review`.

### Slop sweep (each screen)

Generated frames drift into the same tells even when the floor passes. Check each one; fix at the variable, style or component.

1. **Delete first.** The first fix round removes: supporting text that repeats what a chart, label or icon already shows; section-name labels ("Overview", "Features"); decorative separators; pulse dots; glowing text. Shorten what stays.
2. **Symbols are not text.** No "Brand · 3h" middle-dot meta lines; no typed arrows (`→`, `↗`) where an icon instance belongs.
3. **Names say the role.** Variables, styles, components and layers use concrete role names (`button/hover`, `text/muted`), never mood words (`quiet`, `whisper`, `calm`).
4. **Few sizes.** An Operate screen needs about three text styles. Keep the h1 style for the page title, not a short prompt above an input. Make hierarchy with a lighter neutral before adding size or weight. A brand serif stays only where DESIGN.md puts it.
5. **On the scale.** Every auto-layout gap, padding and control height binds to a spacing variable; 18 between 16 and 20 is a defect. Proximity: a label sits closer to its own field than to the one above; gaps inside a group are smaller than gaps between groups.
6. **Nested corners.** Outer radius = inner radius + the padding between them. Equal radii on nested frames is a defect.
7. **Colour means something.** The accent is rare and has one job. A hue outside the colour variables (usually purple or violet) is a defect. Neutrals form a ladder: to quieten or raise an element, move it one step.
8. **One icon source.** Lucide is the generated-UI default: use it only when DESIGN.md chose it. Never mix a library with hand-drawn one-offs. An icon beside text is usually no taller than the text; an icon-only button gets an icon large enough to see in its 44px target.
9. **Real data shape.** Read the schema, validation limits and API contracts before drawing: max lengths, nulls, zero, huge counts. Draw the worst case as a frame state, not only the smooth curve.
10. **Not static either.** Annotate or prototype a short transition for state changes (open, add, remove, save) with the motion tokens.

## 7. Hand off

- Keep DESIGN.md and the Figma variables in sync; if the design changed the system, update DESIGN.md (`references/system/document.md`).
- For developers: component descriptions, Code Connect mappings where the codebase exists (`figma-code-connect`), and annotations for behaviour that a static frame cannot show (states, motion, empty and error).
- To build it: `design-build`, starting from `get_design_context` via `figma-design-to-code`.

Report with the file link, the frames made, the variables and components created, and anything assumed or still to be supplied (logo, photographs, real figures).

## Sources

Design judgement from Impeccable (craft floor, typeset, colorize, layout, modes), Gemini frontend design, tasteskill, Emil Kowalski (motion vocabulary, cheatsheet) and Google `design.md` (token format); mechanics from the Figma MCP server's own skills. Licences and overlap: `LICENSES/`, `references/SOURCES-AND-OVERLAP.md`.

## Note on bundled guides

The Emil Kowalski guides under `references/motion/` were written as standalone skills. Ignore their "Initial Response" sections and their `/skill-name` invocations: read the matching folder in `references/motion/` instead. Mentions of `npx impeccable` are optional accelerators; without the CLI, check by eye on screenshots.
