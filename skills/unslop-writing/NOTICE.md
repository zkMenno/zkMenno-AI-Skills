# Notice

`unslop-writing` was assembled on 2026-12-17 from:

- unslop v2.3.0 by claytonkim (The Clay Method): https://github.com/theclaymethod/unslop. MIT, as declared in the upstream README and the `license` field of its `SKILL.md`. The upstream repo has no separate LICENSE file, so `LICENSES/MIT-unslop.txt` holds the standard MIT text for it.
- The phrase list in Boki's "148 AI phrases to avoid": https://www.boki.io/blog/ai-phrases-to-avoid. The article is not bundled. The regexes, categories, severities and fix notes in `references/packs/extended-phrases.json` were written for this skill, and the catalog section summarises the groups in its own words.

Changes from unslop:

- `SKILL.md`: renamed to `unslop-writing`; new description; intro paragraph with two added rules (no invented fixes, `[SOURCE NEEDED]`; end on a next step); one new row in the reference table. Slash commands renamed from `/unslop` to `/unslop-writing` here and in `references/commands/*.md`.
- `scripts/banned_phrase_scan.py`: a short block added after `STRUCTURAL_PATTERNS` that loads `references/packs/extended-phrases.json`. The matching logic is unchanged.
- `references/packs/extended-phrases.json`: new.
- `references/taboo-phrases.md`: new "Extended Phrase Pack (unslop-writing)" section and table-of-contents entry.
- `references/packs/pack-phrases-core.md`: one paragraph pointing to the extended pack.

All other files are unslop's, unchanged. Upstream evals, docs and plans are not bundled; links to them point to the upstream repo.
