# New direction: choosing a visual world without a CLI

Use this for a new surface with no visual authority, or a redesign that replaces the old look. It distils Impeccable's `new-work` and `new-work-world` playbooks and Taste's "deal, never choose by taste" rule into steps that need no tooling. If the Impeccable CLI is installed (`npx impeccable`), its `concept-seed` command can deal directions for you; the steps below are the manual equivalent.

## 1. Decide what is already true

Read DESIGN.md, tokens, representative components and assets first.

- **Established world:** inherit it. A missing DESIGN.md never erases a coherent identity in the code; document it (`../system/document.md`) instead of inventing a new one.
- **Section, component or state inside an established surface:** inherits that surface. Never turn a local addition into an identity exercise.
- **Redesign:** keep product truth, content, function and constraints. Treat the old look as evidence of the subject, not as authority. Never split the difference into polish on the discarded look.
- **No visual authority:** create a world, below.

## 2. Ask only what changes the work

Two or three questions, through the structured question tool when available. Product questions only; never ask for CSS values or offer canned aesthetic lanes, because a direction named in a question is the one the answer confirms.

- **Persuade:** who must act, what they must believe, what real proof or assets earn that belief.
- **Operate:** the task, the information, the important states, how often, what constraints.
- **Read:** the reader's question, the source material, the structure and wayfinding.
- **Experience:** what leads, how exploration unfolds, which interaction matters.
- **Always:** what success looks like, what must stay untouched, what would make a polished result feel wrong.

## 3. Generate candidates away from the rut

1. In one sentence each: the product's unique mechanism, the audience's real scene (who, where, under what light), its cultural home, and what this first surface must prove.
2. Name **the page this category always ships** and **its predictable opposite**. Both are the rut and are off the list.
3. List **seven** concrete visual systems, artifacts, places or rituals the audience knows by heart (include their graphic and screen traditions, not only physical objects). For each: why it resonates and can carry the mechanism, plus how it looks (ground and main colours, type voices, the one signature).
4. Turn the strongest three into complete directions: a reusable visual world plus a concrete first viewport.
5. **Pick without taste bias.** Order by resonance, then take the first that survives the truth check (every claim it visualises is true; workable with the assets, tools and performance budget). If you have no strong reason to prefer one, choose at random among the survivors rather than falling back on the one that feels safest; the safe one is usually the category default.
6. Always keep one quiet alternative open for the user: the category standard, played straight. Never recommend it yourself. If the user takes it, ask for two or three products it should sit beside and execute that canon at full fidelity.

## 4. Commit the world

- **Colour strategy before colours.** Restrained (tinted neutrals plus one accent), Committed (one saturated colour carries 30-60% of the surface), Full palette (3-4 named roles) or Drenched (the surface is the colour). Persuade and Experience may take the bolder strategies. Colour commits at page scale: fields that own regions, not accents sprinkled on neutral.
- **Light or dark is never a default.** Write one sentence of physical scene and let it decide.
- **Faces like objects from the subject's world.** Operate and Read are well served by system stacks and workhorse UI faces. For Persuade and Experience, these training-data defaults mean you stopped looking: Fraunces, Playfair Display, Cormorant, Lora, Crimson, Newsreader, Syne, Space Grotesk, Space Mono, IBM Plex, Inter as display, DM Sans, DM Serif, Outfit, Plus Jakarta Sans, Instrument Sans. Use one only with a reason no other face could meet; "books want a serif" or "tech wants mono" is not a reason.
- `../library/palettes.json` and `../library/type.json` (from Taste) hold trade-tagged palettes and pairings to deal from when you need a starting point. Take the first fit, not the prettiest.

**Calibration.** Generated interfaces cluster round a few looks: warm cream ground with high-contrast serif and terracotta accent; near-black with one neon accent and glow; broadsheet hairlines, italic serif and tracked mono labels; flat saturated ink, black boxes, hard offset shadows and condensed display; the SaaS card kit (identical rounded cards, one grey shadow, gradient washes). All are legitimate when the brief asks. Where it leaves the aesthetic free, landing in one means the self-check failed: if someone could guess the look from the category alone, or from category plus avoidance, rework it. Warm, bookish, family or child-facing subjects are where this slips most: cream plus serif is the default wearing the subject's clothes.

## 5. Write the direction contract

Six short blocks in the surface brief or the plan (never in shipped code):

- **THESIS:** the one idea this surface owns, and the category default it refuses.
- **OWN-WORLD:** palette and component language, recognisable with the content removed.
- **STORY:** what the visitor understands, believes and does.
- **FIRST VIEWPORT:** exact composition, scale, primary action placement.
- **SIGNATURE:** the one interaction or motion that only this world would have.
- **FINISH:** "unreviewed and undocumented is unfinished": the build ends with a screenshot review and a DESIGN.md.

If any block reads like a mood, the direction is not decided yet.

## 6. Build with full commitment

- **The first viewport is a thesis, not a header.** Show the mechanism at the scale it has in life. Memory test: what would someone describe an hour after one viewport? If the honest answer is a mood, it has not committed.
- **Prove, don't claim.** Show the product doing its job. Demonstration data is design material: author it at full fidelity and label it synthetic. Claims stay uninventable.
- **Author the assets; never substitute chrome.** Gradients, glass, generic icon tiles and clip-path polygons are not content.
- **Build the technique the world names** (canvas, WebGL, view transitions), not a static imitation.
- **Pace the scroll.** Vary density, scale, image, motion and quiet within one grammar; end on a real close.
- **Commit every atom.** Nav, buttons, inputs and links are rebuilt in the world's vocabulary; a stock component inside a committed form is a lapse.

## 7. Inspect and finish

Screenshot desktop (1440 first viewport and scrolled) and mobile (390x844), plus every reachable state (open, hover, focus, error, empty, overlong). Walk the contract over the captures. Fix in one batch, look again once. Then write or refresh DESIGN.md (`../system/document.md`, linted with `npx @google/design.md lint DESIGN.md`).
