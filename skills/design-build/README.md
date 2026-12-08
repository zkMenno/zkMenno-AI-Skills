# design-build

Builds or restyles web UI in code: tokens, then copy, then structure, then motion. Covers landing pages, company sites, app screens, dashboards, forms and interactions, and bundles 188 Chrome web platform guides offline.

Pairs with design-brief (before), design-review (after) and marketing-suite (message and conversion).

## Based on

This skill combines and adapts the following projects. All credit for the underlying work goes to their authors; please star and support the originals.

| Project | Author | Licence | Used for |
|---|---|---|---|
| [Impeccable](https://github.com/pbakaus/impeccable) | Paul Bakaus | Apache-2.0 | Direction, modes, craft floor, typeset, colorize, layout, adapt, onboard, bolder, quieter, distill, delight, overdrive |
| [Emil Kowalski's skills](https://github.com/emilkowalski/skills) | Emil Kowalski | MIT | Motion and interaction: animate, choreograph, gestures, apple-design, performance, mobile-native, prototype, pick-ui-library |
| [tasteskill](https://github.com/Leonxlnx/taste-skill) | Leonxlnx | MIT | Company-site rules, copy layer, palette and type libraries |
| [Gemini frontend design](https://github.com/google-gemini/demolab/tree/main/skills/gemini-frontend-design) | Google | Apache-2.0 | Hero and landing composition |
| [DESIGN.md](https://github.com/google-labs-code/design.md) | Google Labs | Apache-2.0 | DESIGN.md format and token export |
| [Modern Web Guidance](https://github.com/GoogleChrome/modern-web-guidance) | Google Chrome | Apache-2.0 | Platform guides (dialog, popover, anchor positioning, view transitions, forms, fonts, CLS) |

Licence texts for bundled material are in [`LICENSES/`](LICENSES). Changes from the originals are described in [`NOTICE.md`](NOTICE.md) and [`references/SOURCES-AND-OVERLAP.md`](references/SOURCES-AND-OVERLAP.md).

## Install

- **claude.ai or the desktop app:** upload `design-build.skill` from the repo's [`dist/`](../../dist) folder under Plugins.
- **Claude Code:** `/plugin marketplace add zkMenno/zkMenno-AI-Skills`, then install the plugin that contains `design-build`.
- **Other agents:** `npx skills add https://github.com/zkMenno/zkMenno-AI-Skills --skill design-build`

Part of [zkMenno's AI Skills](../../README.md).
