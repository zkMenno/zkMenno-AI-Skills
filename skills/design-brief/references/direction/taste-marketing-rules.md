# Company-site rules (distilled from tasteskill 2.5)

Source: Leonxlnx/taste-skill (MIT). The original is a full kit: palette and hero "dealers", a copy linter, a layout checker and a browser finish gate (Node 22+ and Chrome). This file keeps the rules that work without the kit. For heavy marketing builds where you can run Node and Chrome, install the original (`npx skills add Leonxlnx/taste-skill` or clone the repo) and follow its gate.

Bar: a professional company site at the level of figma.com or x.ai. It says plainly what is sold, shows the real thing on every screen, and looks made for this client, not from a template and not like an art piece.

## The kind of business decides the page

| Brief | Kind | What leads |
|---|---|---|
| App, SaaS, AI, developer tool, fintech | software | The product's own UI as live HTML, showing real work (a code-review tool shows a red/green diff with its Accept action), in one app frame |
| A game | gaming | Its name in the h1, its world as full-bleed key art |
| Hardware, a tech device | tech | Its photographs; a render only when the brief asks for 3D |
| Any other physical product | product | Photographs of the product, big and whole, a different view per section |
| People are hired (clinic, agency, studio, trade) | service | The people, rooms and work, photographed |
| People come to it (cafe, bakery, guesthouse, shop, gym) | place | Photographs: 12-20 on a full page; the visit block (address, hours) on screen two |

A maker that also opens its door (a ceramics studio, a bakery with a web shop) is a **place**.

**Effects, shader grounds, scenes, loops, dark heroes are for tech kinds only** (software, gaming, hardware, fintech). A local cafe, bakery or shop gets photographs, flat colour, type, real icons and a hero entrance, never a shader.

## Page rules

1. **No caption or description under any image.** Licence credits go in one footer line.
2. **Every visual renders** at 1440, 1024, 768 and 390. No empty frames.
3. **One section per screen** on marketing pages: the hero alone on the first screen; each section one or two screens tall at 1440x900; no neighbour's heading peeking in.
4. **Equal left and right content edges.** Every block sits on the wrap lines or grid columns.
5. **Hover answers the pointer, quietly:** a linked card lifts about 2px, a photo zooms 1.02-1.03 inside its frame, buttons step on hover and press on click, underlines draw. No tilt, no carousels, no timed tabs. The hero enters once on load; one dealt "moment" per page (two on a long page), inside its own section.
6. **Real photographs where they fit.** A physical product with no photos is shown with stand-in photos of the same kind of thing, listed in the report as stand-ins; never a drawing, mood stock or a set of props.
7. **Real full-colour icons** for known products and tools (never a drawn look-alike of a real logo).
8. **One object never carries the page.** The product or hero object leads the hero and two more sections at most; other visuals (use, parts, people, world, a still diagram, a type moment) carry the rest.
9. **Contacts:** street and district only, no house number or postcode; no register or VAT numbers; no phone in a real format; example contacts on `.example`.

## Copy rules (full detail in `../copy/`)

- Write all copy before layout. The h1 names the category and the buyer or place; one hard fact on the first screen; a noun in every heading; buttons are a verb plus an object ("Book a room", "Start a free trial").
- 60-80 words a screen on tech pages, outside UI mocks.
- Nothing invented except a coined brand name; on a place, plausible hours and prices marked as assumed. No invented reviews, quotes, customers or figures.
- At most two hero actions; one action twice a screen at most.

## One system

One button pair, one card style, one radius scale, one link look, one heading scale. Two boxes deep at most. Radius: sharp for fintech and developer tools, soft by default, round for consumer apps, square on a place.

## Never

- A card, row or tile that fades in on scroll; a fade on every section; parallax on text; scroll-jacking; random blinking.
- Stock photographs passed off as the client's own product, people or place.
- Violet or lavender as the page's own accent, ground or gradient.
- Copying a reference site's code, copy, pictures or signature effect.

## Checklist (by eye, when the kit is not available)

- First screen says what is sold, for whom or where, with one hard fact; the main button sits inside the hero at every width.
- Sections fill their screens; nothing sparse or half empty; no sideways scroll at 320.
- Every link and control outside running text is at least 44px tall; the first Tab reaches a skip link.
- Under reduced motion everything rests and nothing stays hidden.
- Beside figma.com and x.ai, it reads as a professional company site; nothing tilted, staggered, cut or overlapping.
