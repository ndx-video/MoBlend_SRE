# Progress log — Dot Progress

Append-only audit trail tied to [MoBlend_Studio ROADMAP § M5](../MoBlend_Studio/ROADMAP.md#m5--sentinel-sre-and-ndxmoblend-kit) and [specs/ndx.moblend.kit.md](../specs/ndx.moblend.kit.md) slices. Full template and examples: [README.md](README.md).

## When to write

Create a new entry at the end of any session that:

- Completes or partially completes M5 roadmap work (slices M5a → M5e)
- Changes specs, architecture, or conventions
- Makes a decision future agents should understand
- Introduces a regression or reverts direction

Skip only for trivial typo fixes with zero design impact.

## Strict rules

1. **Append only.** Never edit, rename, or delete an existing progress file.
2. **Filename:** `{milestone}.{index}.{descriptor}.md` — e.g. `M005a.001.sre-kit-scaffold.md`. Milestone: `M` + zero-padded ROADMAP number (sub-slices use letter suffix, e.g. `M005a`); index: three-digit per milestone; descriptor: kebab-case.
3. **Regressions** get new entries — do not revise prior files.
4. **Immutability:** gaps in numbering are fine; renumbering is forbidden.

## Procedure

1. Read [README.md](README.md) for the full spec.
2. List existing files for the target milestone to find the next index.
3. Copy the entry template from README.md; fill YAML frontmatter and body sections.
4. Link to relevant specs, prior progress entries, and commits.