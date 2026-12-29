# Sources, overlap and resolved conflicts

Snapshot: 2026-12-08, with Emil Kowalski's fixes up to 2026-12-27 merged in by hand. Eight upstream sources, split across four skills: `design-brief` (prompt enhancement, direction, DESIGN.md), `design-figma` (designing in Figma), `design-build` (building in code) and `design-review` (audits and reviews). Each skill carries only the references its job needs; licences in `../LICENSES/`.

## What each source brings

| Source | Licence | Strongest at | Bundled as |
|---|---|---|---|
| **Impeccable** (pbakaus/impeccable) | Apache-2.0 | Modes (Persuade, Operate, Read, Experience), craft floor, critique with Nielsen scoring, audit, polish, harden, typeset, colorize, layout, DESIGN.md documenter | `direction/`, `craft/`, `review/`, `copy/clarify.md`, `system/document.md`, `extract.md`. The CLI-bound new-work playbooks are distilled into `direction/new-direction.md` |
| **Emil Kowalski skills** (emilkowalski/skills, upstream 2026-12) | MIT | Motion and interaction craft: when to animate, curves, durations, choreography, gestures, performance, layout shift, mobile web polish, stress-testing, learning taste | `motion/<skill>/GUIDE.md` plus recipes, standards, catalogues; `scripts/shifts.cjs` |
| **tasteskill 2.5** (Leonxlnx/taste-skill) | MIT | Company and marketing sites by business kind; the best copy layer (second-generation AI copy tells, registers, voice) | `direction/taste-marketing-rules.md` (distilled), `copy/*.md` verbatim, `library/palettes.json`, `library/type.json`. Kit, scripts and 38 MB of assets left upstream |
| **Gemini frontend design** (google-gemini/demolab) | Apache-2.0 | Hero and opening-screen composition, strict typographic limits, anti-clutter checklist | `direction/landing-hero.md` |
| **DESIGN.md** (google-labs-code/design.md) | Apache-2.0 | The persistence format for a design system: YAML tokens plus prose, a linter, exporter to Tailwind / DTCG | `system/design-md-spec.md`, `design-md-philosophy.md`, `example-DESIGN.md` |
| **Modern Web Guidance** (GoogleChrome/modern-web-guidance) | Apache-2.0 | Platform-correct implementation: dialog, popover, anchor positioning, view transitions, scroll-driven effects, forms, CLS, font fallbacks, a11y | `platform/INDEX.md` plus 188 guides (AI, WASM, WebMCP and security sections left out) |
| **Stitch enhance-prompt** (google-labs-code/stitch-skills) | Apache-2.0 | Turning a vague UI idea into a structured brief | The `design-brief` pipeline and output shape (rewritten, see conflicts); `brief/ui-keywords.md` |
| **Chrome DevTools MCP skills** (ChromeDevTools/chrome-devtools-mcp) | Apache-2.0 | Live-browser accessibility debugging and LCP diagnosis, with JS snippets | `devtools/a11y-debugging/`, `devtools/debug-optimize-lcp/` (in `design-review`) |

## Against the skills already installed

| Installed | Relation to this package | Recommendation |
|---|---|---|
| `frontend-design` (built-in) | Same philosophy as Impeccable's direction work and the calibration list here; no modes, motion, review or persistence | Keep (built in). `design-build` and `design-review` descriptions take build, review and redesign work |
| `landing-hero-design` (yours) | An adaptation of the Gemini skill; `direction/landing-hero.md` contains the full original plus the same precedence note | Retire once this is added, to avoid double triggering |
| `ui-craft` plugin (yours) | An older snapshot of Emil's repo. Upstream has since fixed curves (`var(--ease-out)` tokens), moved from `framer-motion` to `motion/react`, clarified duration exceptions (modals and drawers up to 500ms), and added `fix-layout-shift`, `learn-taste`, `animate-expo`, `ask-sonner` | Bundled here at the newer version. Retire `ui-craft` or keep it only if you like invoking `/animate` etc. by name |
| `dataviz` | Not covered by any source here | Keep; charts route there |
| `marketingskills:copywriting`, `cro` | Conversion copy and strategy; `copy/` here is interface and page copy | Keep both; this skill hands off strategy |
| `unslop` | Prose cleanup; overlaps `copy/copy-tells.md` | Keep; run interface marketing copy through it when available |

## Conflicts between sources, and the ruling

| Topic | What the sources say | Ruling in this package |
|---|---|---|
| Hover on cards | Taste: every linked card lifts 2px. Anthropic frontend-design: hover on every card reads as generated. Emil: no motion on high-frequency surfaces | Every interactive element gives feedback (press `scale(0.97)`, colour, underline). A small lift only on linked cards on Persuade pages, never on Operate lists or tables |
| Duration | Gemini 140-240ms; Impeccable Operate 150-250ms; Emil under 300ms, modals and drawers up to 500ms | 150-250ms default; 300ms ceiling for UI; overlays and drawers up to 500ms |
| Easing | Gemini `cubic-bezier(0.22,1,0.36,1)`; DESIGN.md spec: enter decelerates, exit accelerates; Emil: ease-out, never ease-in on things the user waits for | Ease-out for anything entering or responding. An exit may accelerate only if it is also shorter. Never `transition: all` |
| Scroll motion | Taste: no fade-in on scroll, ever. Gemini: content-driven scroll moments where they elevate the story. Impeccable: one authored moment, no identical section fades | No generic reveal-on-scroll. At most one authored scroll moment per page, inside its own section, on Persuade or Experience only |
| Section height | Taste: one section per screen. Impeccable and Gemini: vary pacing and density | Taste's rule is the default for company and marketing sites; elsewhere pace by content |
| Type scale | Gemini: at most 3 body sizes, hero exempt. Impeccable Operate: fixed rem scale at 1.125-1.2 ratio. Anthropic: Bringhurst scale | At most 2 families everywhere. Persuade: at most 3 body sizes plus an exempt display. Operate and Read: fixed rem scale, ratio 1.125-1.2 |
| Typeface defaults | Impeccable lists reflex faces (Fraunces, Space Grotesk, Inter as display, ...). Taste deals faces from `type.json` | The reflex list binds Persuade display choices. Operate surfaces may use workhorse and system faces freely |
| Light or dark | Impeccable: from the physical scene. Taste: dark pages only for tech kinds | Write the scene sentence first; dark only when the scene supports it, and never for a local place by default |
| DESIGN.md tokens vs prose | Spec: tokens are normative values, prose gives intent. Philosophy doc: prose is where the design lives | Tokens decide values; prose decides how and where to apply them. Never contradict a token in prose |
| Prompt enhancement | Stitch: add mood adjectives and default palettes. DESIGN.md philosophy: a specific reference beats adjectives | `design-brief` asks for or proposes a specific reference and leaves values to the build |

## Consensus (four or more sources agree)

- The brief and the repo's DESIGN.md win over every style rule here.
- No eyebrow or kicker labels above headings; no decorative chips; no `01 / 02` section numbers unless it is a real sequence.
- No hero metric strip (big number, small label, three stats).
- No nested cards; no identical icon-heading-text card grids as page structure.
- No gradient text, decorative glass, glow halos or side-stripe borders.
- One primary action per section; buttons name what happens.
- Two font families at most; tabular numerals instead of a third mono face for numbers.
- Body measure about 65ch; display tracking tight (-0.02 to -0.04em).
- Contrast: body 4.5:1, large text and controls 3:1.
- `prefers-reduced-motion` honoured, with content visible at rest.
- Look at the rendered result at desktop and 390px before calling it done.
