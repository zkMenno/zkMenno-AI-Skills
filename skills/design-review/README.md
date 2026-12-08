# design-review

UX critique with heuristic scores, accessibility, Core Web Vitals, layout shift, worst-case data, animation review, copy tells and a final polish pass, for live sites, local builds, code or Figma frames.

For conversion-focused marketing audits use marketing-suite.

## Based on

This skill combines and adapts the following projects. All credit for the underlying work goes to their authors; please star and support the originals.

| Project | Author | Licence | Used for |
|---|---|---|---|
| [Impeccable](https://github.com/pbakaus/impeccable) | Paul Bakaus | Apache-2.0 | Critique and rubric, audit, polish, harden, optimize, craft floor |
| [Chrome DevTools MCP skills (a11y-debugging, debug-optimize-lcp)](https://github.com/ChromeDevTools/chrome-devtools-mcp/tree/main/skills) | Google Chrome | Apache-2.0 | Live-browser accessibility debugging and LCP diagnosis with JS snippets |
| [Emil Kowalski's skills](https://github.com/emilkowalski/skills) | Emil Kowalski | MIT | review-animations, improve, find and remove animations, break-ui, fix-layout-shift, learn-taste |
| [Modern Web Guidance](https://github.com/GoogleChrome/modern-web-guidance) | Google Chrome | Apache-2.0 | Accessibility, forms, performance and UX guides |
| [tasteskill](https://github.com/Leonxlnx/taste-skill) | Leonxlnx | MIT | Copy tells |

Licence texts for bundled material are in [`LICENSES/`](LICENSES). Changes from the originals are described in [`NOTICE.md`](NOTICE.md) and [`references/SOURCES-AND-OVERLAP.md`](references/SOURCES-AND-OVERLAP.md).

## Install

- **claude.ai or the desktop app:** upload `design-review.skill` from the repo's [`dist/`](../../dist) folder under Plugins.
- **Claude Code:** `/plugin marketplace add zkMenno/zkMenno-AI-Skills`, then install the plugin that contains `design-review`.
- **Other agents:** `npx skills add https://github.com/zkMenno/zkMenno-AI-Skills --skill design-review`

Part of [zkMenno's AI Skills](../../README.md).
