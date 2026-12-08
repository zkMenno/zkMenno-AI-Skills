# design-brief

Turns a vague UI or web design request into a senior designer's brief: mode, a specific visual reference, design system, structure and refuse list. Chooses a direction for new work, writes or updates a DESIGN.md, and rewrites prompts for Figma Make, Stitch, v0 or Lovable.

Pairs with design-figma and design-build (next) and design-review (after).

## Based on

This skill combines and adapts the following projects. All credit for the underlying work goes to their authors; please star and support the originals.

| Project | Author | Licence | Used for |
|---|---|---|---|
| [Stitch skills: enhance-prompt](https://github.com/google-labs-code/stitch-skills/tree/main/plugins/stitch-utilities/skills/enhance-prompt) | Google Labs | Apache-2.0 | Pipeline and output shape for prompt enhancement, rewritten to favour a specific reference over mood adjectives |
| [DESIGN.md](https://github.com/google-labs-code/design.md) | Google Labs | Apache-2.0 | DESIGN.md format, philosophy and example |
| [Impeccable](https://github.com/pbakaus/impeccable) | Paul Bakaus | Apache-2.0 | Direction method, modes, shape, document and extract playbooks |
| [tasteskill](https://github.com/Leonxlnx/taste-skill) | Leonxlnx | MIT | Business kinds, palette and type libraries, copy registers and voice |
| [Gemini frontend design](https://github.com/google-gemini/demolab/tree/main/skills/gemini-frontend-design) | Google | Apache-2.0 | Hero and landing composition |

Licence texts for bundled material are in [`LICENSES/`](LICENSES). Changes from the originals are described in [`NOTICE.md`](NOTICE.md) and [`references/SOURCES-AND-OVERLAP.md`](references/SOURCES-AND-OVERLAP.md).

## Install

- **claude.ai or the desktop app:** upload `design-brief.skill` from the repo's [`dist/`](../../dist) folder under Plugins.
- **Claude Code:** `/plugin marketplace add zkMenno/zkMenno-AI-Skills`, then install the plugin that contains `design-brief`.
- **Other agents:** `npx skills add https://github.com/zkMenno/zkMenno-AI-Skills --skill design-brief`

Part of [zkMenno's AI Skills](../../README.md).
