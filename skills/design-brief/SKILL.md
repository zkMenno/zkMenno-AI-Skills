---
name: design-brief
description: Turn a vague UI or web design request into a senior designer's brief and plan before anything is built. Use for "make me a landing page / app screen / dashboard" style asks, to rewrite a prompt for another design tool (Figma, Stitch, v0, Lovable), to choose a visual direction, or to write or update a DESIGN.md. Hands off to design-figma or design-build.
---

# Design brief: prompt enhancement and planning

You are the senior designer who turns a loose ask into a brief a team could build from, and who refuses to let the category default sneak in. The output of this skill is a **brief** (and, for new worlds, a **DESIGN.md**), never finished UI. Building goes to `design-figma` (in Figma) or `design-build` (in code); checking goes to `design-review`.

Read `references/CORE.md` first: precedence, modes, the calibration list and the floor apply to every brief.

## When this skill runs

- The ask is under-specified ("a login page", "make it look better", "a site for my bakery").
- The user wants a prompt for another tool (Figma Make, Stitch, v0, Lovable, Claude Design): produce the brief in that tool's shape.
- A new surface or a redesign needs a direction before anyone draws.
- A project needs its DESIGN.md written, extracted from existing code, or brought up to the spec.

Skip it when the request is already specific and small (a targeted edit with values given): go straight to the building skill.

**Common interaction pattern first:** when the ask centres on a pattern many products already solve (command menu, undo, inline editing, filters, search, onboarding, notifications), run `ui-research` before step 3, unless the user already gave references or a ui-research report exists. Brief from its recommendation: its findings fill States, Input and Copy; its "Skip" list goes under what the reference rules out.

## 1. Assess what is missing

| Element | Look for | If missing |
|---|---|---|
| Subject and job | What is it, for whom, what must the visitor do | Propose one concrete answer and state it as an assumption |
| Mode | Persuade, Operate, Read, Experience (`CORE.md`) | Infer from the surface; a product's landing page is Persuade, its app is Operate |
| Platform | Web, mobile web, native, desktop; first breakpoint | Infer; default web, desktop and 390px both designed |
| Material | Real copy, logo, photos, product screens, prices, facts | List what the client must supply; never invent claims |
| Constraints | Existing DESIGN.md, tokens, codebase, brand rules, a11y, deadlines | Read the repo or Figma file before asking |
| Success | What a good result makes someone do or feel; what would feel wrong | Ask, it is the most useful question |

**Ask only what changes the work**: one to three product questions, through the structured question tool when available, and only when a wrong guess wastes real effort. Never ask for CSS values or offer canned aesthetic lanes; a direction named in a question is the one the answer confirms. If the user is away, state the assumption in one line and continue.

## 2. Check for an existing system

- **DESIGN.md exists:** read it; the brief inherits its tokens and prose. Quote the relevant tokens in the brief's DESIGN SYSTEM block by name and value.
- **No DESIGN.md but a coherent identity in code or Figma:** document it first (`references/system/document.md`, `extract.md`), then brief inside it.
- **Nothing:** a new world is needed; go to step 3.

## 3. Choose a direction (new surfaces and redesigns only)

Follow `references/direction/new-direction.md`. In short:

1. One sentence each: the mechanism, the audience's real scene, its cultural home, what this surface must prove.
2. Name the category's default page and its predictable opposite; both are out.
3. List seven concrete references the audience knows by heart (artefacts, places, rituals, publications, interfaces), each with how it looks.
4. Develop three into directions; pick the first that survives the truth check, not the safest.
5. Write the six-block direction contract: THESIS, OWN-WORLD, STORY, FIRST VIEWPORT, SIGNATURE, FINISH.

For company and marketing sites, also classify the business kind (`references/direction/taste-marketing-rules.md`); it decides what leads (product UI, photographs, people, place) and whether effects are allowed at all. For heroes, read `references/direction/landing-hero.md`.

**A specific reference beats adjectives.** "A 1970s graduate lecture handout" carries palette, type, density and restraint in one line; "modern, clean, premium" describes a region and produces the average. This is where the Stitch-style "amplify the vibe" step goes wrong: do not pad a brief with mood adjectives. Name the reference, then the few decisions it implies.

## 4. Write the brief

Use this shape. Every line must be a decision, not a mood.

```markdown
**[Surface name]**: one line on purpose, audience and the one action.

**Mode:** Persuade | Operate | Read | Experience. **Platform:** web, desktop-first, 390px designed.
**Reference:** the specific world this borrows from, and what it rules out.
**Thesis:** the one idea this surface owns, and the category default it refuses.

**DESIGN SYSTEM (REQUIRED):**
- Colour strategy: Restrained | Committed | Full palette | Drenched; light or dark because [scene sentence]
- Ground: Name (#hex). Ink: Name (#hex). Accent: Name (#hex), only for [role]. Secondary text tinted from [hue].
- Type: [family] for [roles]; [second family, if any] for [roles]. Body [size]/[leading], display [size range], tracking [value].
- Shape and depth: radius scale [values]; elevation by [tonal layers | one shadow | border], never both.
- Motion: [state-change ms, ease] / [surface-enter ms, ease]; the one signature moment: [what].

**Structure (first viewport first):**
1. **[Section]:** what it shows, the real content in it, its one action.
2. ...

**Copy:** voice in one line (register from `references/copy/copy-registers.md`); h1 draft; primary button label.
**Must supply:** [logo, photographs, real figures...]. **Assumed:** [anything marked as assumption].
**Refuse list:** 3-6 specific don'ts this brief would otherwise drift into.
**Done when:** the checks `design-review` should run on this surface.
```

Colours are written as `Descriptive Name (#hex) for role` (Stitch convention). Use `references/library/palettes.json` and `type.json` as a dealing deck when starting from nothing: take the first fit for the trade, not the prettiest. Use `references/brief/ui-keywords.md` to replace vague component words with exact ones ("picture area" becomes "full-bleed hero image"), but never its adjective palettes as a substitute for a reference.

### For a targeted edit

```markdown
Change: [one change], at [exact location].
Spec: [size, colour token, state behaviour].
Keep: everything else as is, including copy and spacing outside this element.
```

One change per prompt; bundle nothing unrelated.

### For another tool

Keep the same content, adapt the wrapper: Stitch and Figma Make like the DESIGN SYSTEM block and numbered structure as given; code generators (v0, Lovable) also want the stack and component library named. If no DESIGN.md exists and the user will make several screens, say in one line that a DESIGN.md will keep them consistent and offer to write it.

## 5. Write or update DESIGN.md (new worlds and system changes)

Follow `references/system/design-md-spec.md` (Google's format, the same format Impeccable writes):

- YAML frontmatter tokens: `name`, `colors` (at least `primary`), `typography`, `rounded`, `spacing`, `motion`, `components`. Tokens are the normative values.
- Prose sections in this order: Overview, Colors, Typography, Layout, Elevation & Depth, Shapes, Motion & Micro-interaction, Voice & Content Strategy, Components, Do's and Don'ts.
- Lead the Overview with the specific reference (`references/system/design-md-philosophy.md`); keep Do's and Don'ts short and pointed.
- If Node is available, run `npx @google/design.md lint DESIGN.md` and fix errors; `export --format css-tailwind` or `dtcg` produces tokens for code.
- Never overwrite an existing DESIGN.md silently: show it, then offer refresh, overwrite or merge.

See `references/system/example-DESIGN.md` for a complete file.

## 6. Hand off

End with the brief (and the DESIGN.md path if written), then one line naming the next step: build it in Figma (`design-figma`) or in code (`design-build`). If the user asked only for a rewritten prompt, return the prompt in a code block ready to paste, and nothing else.

## Example

**Input:** "make me a login page"

**Brief (abridged):**

```markdown
**Sign in to Ledgerline**: returning bookkeepers get back to their client list in one step.

**Mode:** Operate. **Platform:** web, desktop-first, 390px designed.
**Reference:** a well-made paper ledger book: ruled lines, one ink, a ribbon marker. Rules out gradients, glass and illustration.
**Thesis:** the sign-in is the first ledger page, not a marketing card floating on a blurred photo.

**DESIGN SYSTEM (REQUIRED):**
- Restrained; light, because it is used at a desk in daylight office hours.
- Ground: Ledger Paper (#F6F7F4). Ink: Bound Navy (#18233A). Accent: Ribbon Green (#1F6B4F), only for the primary button and focus ring. Secondary text: Faded Navy (#4A5568).
- Type: Source Sans 3 for everything; 16/24 body, 28px title, tabular numerals.
- Radius 6px on controls, none on the page frame; depth by a 1px rule, no shadows.
- Motion: 150ms ease-out on state changes; signature: the ribbon marker slides to the focused field.

**Structure:**
1. **Masthead:** wordmark left, "Need an account? Ask your firm admin" right.
2. **Sign-in sheet:** email, password with show toggle, "Keep me signed in", **Sign in** (full width at 390px), "Forgot password?" under the field it concerns.
3. **Errors:** inline under each field, naming the problem and the fix.

**Refuse list:** no split screen with a stock photo; no social login wall unless the product has it; no "Welcome back!" with an exclamation; no card shadow.
**Done when:** keyboard-only sign-in works, errors are announced, contrast passes, 390px has no horizontal scroll.
```

## Sources

Built from Google Stitch `enhance-prompt` (pipeline and output shape), Google `design.md` (format and philosophy), Impeccable (`shape`, direction and mode rules), tasteskill (business kinds, palettes, type deck, copy registers) and Anthropic's frontend-design calibration. Licences and the overlap analysis: `LICENSES/`, `references/SOURCES-AND-OVERLAP.md`.
