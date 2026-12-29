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

**Large redesigns:** draw about three options that differ in structure (navigation, what leads, how the work areas divide), not in colour or styling. Critique each and delete more before showing it. Give each option one line on what it gains and one on what it costs, and say which you recommend. Then wait for the user's choice before finishing every state or handing off to code. Small changes get one proposal.

### Flow before screen (Operate flows: anything with steps)

Polished screens still get sent back when the flow is wrong. Answer five questions in one line each before drawing, and put them in the notes beside the frames:

1. **Who** does this for the first time, and what do they have in their hands? Start there, not at what the system needs. When two people take part, answer for each.
2. **What do they want** at the end, in their own words?
3. **What can the product do for them?** All it can read, work out, sort, fill in or remember, it does.
4. **Which steps can go?** Every question and press left over needs a reason.
5. **What do they decide, and what can they lose:** money, an allowance, work, safety, privacy?

Then walk the flow as five people: a first-timer without the jargon; someone with cheap, old or borrowed gear; someone who answers "I don't know"; someone who has nothing yet; an expert in a hurry. Each one reaches a good end, or the flow is not ready.

Rules that follow:

- **Advice, not a gate.** Work out the best answer, preselect it, say why in one line, let people change it. Warn about a risk, with one tick where they take the responsibility. Block only what harms others, breaks the law, or cannot work.
- **A question about facts has a way out:** "I don't know" with real help, "something else", "nothing yet". A choice that is only theirs gets a good default.
- **Show what is theirs:** where a list's items come from, and how to change them.
- **Nothing limited goes by accident:** how many are left, what happens to the rest, and the amount on the button ("Make my map for 1 batch"). Pressing it is the yes. A tick is only for a risk the person takes on.
- **Automatic changes can be undone** on the same screen.
- **Explain jargon where it stands,** in two to four friendly sentences, opened by click, tap or keyboard. At most three a screen.

When a wrong guess costs a full set of frames, show the user the five answers and the steps in words first.

**Then the delete pass, before the user sees it.** The best process is no process. From big to small, try to delete:

1. **A screen** that only reports or confirms. Fill in the result and show the next useful screen.
2. **A press:** a choice followed by "Use this", a tick followed by a button.
3. **A control** that does nearly the same as another.
4. **A box** that says what the title can say.
5. **A line** that repeats, or that matters only after the choice.

Never delete safety, cost, privacy, the way out ("I don't know", "something else") or the way back. Write in the notes what went, so nobody adds it again.

**Copy is about the person, not the product.** Start with what is theirs ("Your garden's contour lines", not "We combined"). "We" at most once in a text, and only where it matters who does the work. Short enough for an expert; the explanation for a beginner goes behind the word. DESIGN.md or the brand voice wins on a clash.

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

After each screen: `get_screenshot` at the frame's real size and read it against the brief and the floor. Batch fixes, then look once more. For a changed screen, show before and after at the same size with the same data. Check in particular: one primary action per section (one filled primary button per view on Operate screens), no eyebrows or chips, no nested cards, contrast on every surface, alignment to the grid, mobile frame not a scaled desktop. For a formal critique or a11y pass, hand off to `design-review`.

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

### Operate sweep (app screens, dashboards, settings, forms)

Run this after the slop sweep on Operate screens. DESIGN.md wins on a clash. Persuade and Read pages skip it.

1. **One label per field.** Add a hint only when people would fail without it (password rules, a date format). Draw the error state under the field.
2. **Secondary help goes behind an info control**; draw its open state for laptop and phone. Anything needed to finish the task stays visible.
3. **Each fact once per page**, one term per concept on every surface, no codebase names in the UI.
4. **Data earns its place.** Drop counts, timestamps, KPI tiles and share bars the user cannot act on.
5. **Badges mark exceptions**, never the default state or plain metadata.
6. **Fewest borders, never nested.** Separate with space first. No decorative icons, and no sparkles icon as shorthand for AI.
7. **Hide what does not apply.** Draw an empty state with an action only when this user can add the missing data. Upsell is the exception: keep locked features visible and labelled with their plan. Promotional UI may use colour and repeat its call to action.
8. **One dominant element per view**, main content inside the first 780px of the 1440 frame. Each control sits next to what it changes. Use one alignment per section, and put padding on the parent auto-layout frame, not on each child.
9. **Use the container's full width** before wrapping or truncating. Only running prose gets a 65-75ch measure. Cut oversized headers and padding that push the task down the frame. Align numbers in table columns so that digits line up.
10. **Nothing shifts.** Sibling controls share one size. Variants of one component keep the same outer size, and selection never changes font weight.
11. **The whole row is the target** when a row opens something, with a cue visible in the default state.
12. **Summary first.** Cap long lists with "Show more".
13. **One skeleton frame that matches the final layout.**
14. **Never a modal on a modal:** use a step inside it, an inline panel or a page.
15. **Sibling screens get the same change.** Fix it in the component; list the screens it touches.
16. **Known brands and integrations show their real logo.** Keep the word when the mark alone is not recognisable.
17. **Charts join points with straight segments** and always show isolated points.
18. **Annotate what a frame cannot show:** tabs and filters kept in the URL, accessible names for logos and icon-only controls.

### Ship gate (before the user sees it)

A new or redesigned screen is ready only when every line holds. For a small edit, apply lines 1 to 4 to the part that changed.

1. **Five seconds:** a new user can say what the screen is for. This is your judgement from the shot, so do not report it as a user test.
2. **Next action:** it is obvious without reading everything.
3. **One more cut:** you tried to remove something else, and any further cut would cost usefulness.
4. **Proof:** you opened every screenshot and can name what it shows. Report anything else as not checked.
5. **The bar:** you opened one best-in-class product that does the same job (use `ui-research`) and named one thing it does better. Close that gap or say why it does not apply here. Never compare from memory: if you could not open one, report "not compared".

## 7. Hand off

- Keep DESIGN.md and the Figma variables in sync; if the design changed the system, update DESIGN.md (`references/system/document.md`).
- For developers: component descriptions, Code Connect mappings where the codebase exists (`figma-code-connect`), and annotations for behaviour that a static frame cannot show (states, motion, empty and error).
- To build it: `design-build`, starting from `get_design_context` via `figma-design-to-code`.

Show desktop and mobile together in one picture, desktop first when that is the main use. Check sample numbers against the real limits.

Report with the file link, the frames made, the variables and components created, and anything assumed or still to be supplied (logo, photographs, real figures).

## Sources

Design judgement from Impeccable (craft floor, typeset, colorize, layout, modes), Gemini frontend design, tasteskill, Emil Kowalski (motion vocabulary, cheatsheet) and Google `design.md` (token format); mechanics from the Figma MCP server's own skills. Licences and overlap: `LICENSES/`, `references/SOURCES-AND-OVERLAP.md`.

## Note on bundled guides

The Emil Kowalski guides under `references/motion/` name each other as `/skill-name`: read the matching folder in `references/motion/`. `npx impeccable` is optional; without the CLI, check by eye on screenshots.
