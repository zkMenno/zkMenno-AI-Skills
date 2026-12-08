# Design core: precedence, modes, calibration, floor

Shared by the four design skills (`design-brief`, `design-figma`, `design-build`, `design-review`). Read this once per task before the skill's own steps.

## Precedence (highest first)

1. **The user's words in this request.** A pinned aesthetic, era, material, font or palette wins even when it is one of the "default looks" below. Redirecting a clear brief toward your own taste is failure.
2. **The project's DESIGN.md and tokens** (or a coherent identity already in the code or Figma file). A missing DESIGN.md never erases an identity that is already there.
3. **The surface's mode** (below).
4. **The craft floor** (below and `craft/craft-floor.md` where bundled).
5. Style defaults in the references.

**Refinement preserves; redesign replaces.** A refinement keeps identity, behaviour, copy and everything out of scope. A redesign keeps product truth, content and function, and treats the old look as evidence, not authority. Never split the difference into polish on a look being discarded. Ask before replacing factual copy or adding claims.

## Modes: pick per surface, not per product

| Mode | The visitor... | Examples | Ambition shows as |
|---|---|---|---|
| **Persuade** | decides and acts | landing, marketing, pricing, product pages | a bold world with a point of view; real imagery |
| **Operate** | completes a task | apps, dashboards, tools, settings, forms | precision, density, familiar patterns, every state |
| **Read** | understands something | docs, articles, help | structure, measure, wayfinding |
| **Experience** | is inside the work | portfolios, galleries, showcases | the artefact leads; chrome recedes |

A tool's landing page is Persuade; its dashboard is Operate.

## Calibration: the looks generated UI falls into

Where the brief leaves the aesthetic free, landing in one of these means the self-check failed:

1. Warm cream ground (near #F4F1EA), high-contrast serif display, terracotta or clay accent (near #D97757).
2. Near-black ground with one neon, acid-green or violet accent and glows.
3. Broadsheet: hairline rules, zero radius, italic display serif, small tracked mono labels.
4. Flat saturated ink, black boxes, hard offset shadows, heavy condensed display.
5. The SaaS card kit: identical rounded cards, one grey shadow on everything, gradient washes.
6. Template chrome on any subject: tracked ALL-CAPS eyebrows, "A · B · C" meta lines, "WORD — fragment" labels, #0B0B0B standing in for black, mono for small labels, "→" on every link.

Test: if someone could guess the look from the category alone, or from category plus "avoid the cliché", rework it. Warm, bookish, family or child-facing subjects slip into look 1 most often.

## Consensus floor (four or more sources agree)

- No eyebrow or kicker labels above headings; no decorative chips or tags; no `01 / 02` numbering unless it is a real sequence; no fake LIVE dots or SCROLL cues.
- No hero metric strip (big number, small label, three stats under the hero).
- No nested cards; no identical icon-heading-text card grids as page structure.
- No gradient text, decorative glass, glow halos, one-sided stripe borders on rounded boxes, hard offset shadows outside a neo-brutalist world.
- No emoji or Unicode glyphs as icons; one real icon family at one stroke weight.
- One primary action per section; buttons say what happens ("Save changes", not "Submit"); the same word follows the action through the flow.
- Two font families at most; `font-variant-numeric: tabular-nums` instead of a third mono face for numbers.
- Body measure about 65ch (45-75); display tracking -0.02 to -0.04em; nothing under 13px above the fold.
- Contrast: body 4.5:1; large text, controls, icons and focus rings 3:1; secondary text on colour is tinted from that colour, never plain grey.
- Light or dark comes from the physical scene (who, where, what light), never from the category.
- Every interactive element: default, hover, focus-visible, active, disabled, loading, error; plus empty states that teach.
- Motion: 150-250ms default, 300ms ceiling for UI, overlays and drawers up to 500ms; ease-out for anything entering or responding; never `transition: all`; no reveal-on-scroll on every section; `prefers-reduced-motion` honoured with content visible at rest.
- Copy: plain, specific, no slop words (seamless, elevate, unlock, robust, powerful...), no em dashes in generated copy, no invented figures, reviews or customers.
- Look at the rendered result at desktop (1440) and phone (390) before calling anything done.

## Spend boldness in one place

Let one element be the memorable thing (a signature interaction, a type moment, one image, one colour field) and keep the rest disciplined. Before leaving the house, remove one accessory.
