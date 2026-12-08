# design-figma

Design judgement for working in Figma through the Figma MCP server: DESIGN.md tokens as variables and styles, components with every state, real content at desktop and mobile sizes, and a screenshot check before handoff.

Run design-brief first for vague asks; hand off to design-build or design-review.

## Based on

This skill combines and adapts the following projects. All credit for the underlying work goes to their authors; please star and support the originals.

| Project | Author | Licence | Used for |
|---|---|---|---|
| [Impeccable](https://github.com/pbakaus/impeccable) | Paul Bakaus | Apache-2.0 | Craft floor, typeset, colorize, layout, modes |
| [Gemini frontend design](https://github.com/google-gemini/demolab/tree/main/skills/gemini-frontend-design) | Google | Apache-2.0 | Hero and landing composition |
| [tasteskill](https://github.com/Leonxlnx/taste-skill) | Leonxlnx | MIT | Company-site rules and copy layer |
| [Emil Kowalski's skills](https://github.com/emilkowalski/skills) | Emil Kowalski | MIT | Motion vocabulary and UI cheatsheet |
| [DESIGN.md](https://github.com/google-labs-code/design.md) | Google Labs | Apache-2.0 | Token format for the DESIGN.md to Figma mapping |
| [Figma MCP server skills](https://github.com/figma/mcp-server-guide) | Figma | called at runtime, not bundled | Mechanics: figma-use, figma-generate-design, figma-generate-library |

Licence texts for bundled material are in [`LICENSES/`](LICENSES). Changes from the originals are described in [`NOTICE.md`](NOTICE.md) and [`references/SOURCES-AND-OVERLAP.md`](references/SOURCES-AND-OVERLAP.md).

## Install

- **claude.ai or the desktop app:** upload `design-figma.skill` from the repo's [`dist/`](../../dist) folder under Plugins.
- **Claude Code:** `/plugin marketplace add zkMenno/zkMenno-AI-Skills`, then install the plugin that contains `design-figma`.
- **Other agents:** `npx skills add https://github.com/zkMenno/zkMenno-AI-Skills --skill design-figma`

Part of [zkMenno's AI Skills](../../README.md).
