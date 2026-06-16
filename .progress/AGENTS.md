# Progress log — scoped rules

Loads when editing `.progress/**`. Template and examples: [README.md](README.md).

## When to write

Append a new entry when a session completes M5 work, changes specs/architecture, makes a durable decision, or introduces a regression. Skip trivial typo-only fixes.

## Strict rules

1. **Append only** — never edit, rename, or delete existing progress files.
2. **Filename:** `{milestone}.{index}.{descriptor}.md` — e.g. `M005a.001.sre-kit-scaffold.md`. Milestone: `M` + zero-padded ROADMAP number (sub-slices: letter suffix); index: three-digit; descriptor: kebab-case.
3. Regressions get **new** entries — do not revise prior files.
4. Gaps in numbering are fine; renumbering is forbidden.

## Procedure

1. Read [README.md](README.md) for the entry template.
2. List existing files for the target milestone to pick the next index.
3. Fill YAML frontmatter and body; link specs, prior entries, and commits.