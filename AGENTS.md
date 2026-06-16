# MoBlend_SRE

Sentinel SRE hosting the **ndx.moblend** kit — agent garage for PRD 6 chat-and-canvas template authoring.

## Build & verify (definition of done)

```powershell
# Stack verification — exit 0 before claiming M5b+ integration done
.\scripts\verify-kit.ps1

# Kit manifest — exit 0 after ndx.moblend/ structural edits
..\sentinel\snprod.exe sre validate -p .

# Kit UI (M5d) — exit 0 after ui/ changes
cd ndx.moblend\ui; npm install; npm run build
```

Harness binary (sibling repo, once): `cd ..\sentinel; .\build.ps1`

## Dev stack

Broker + harness startup: [docs/OPERATOR-RUNBOOK.md](docs/OPERATOR-RUNBOOK.md)

| Service | Default |
|---------|---------|
| Harness API | `http://127.0.0.1:8080` |
| Harness MCP | `http://127.0.0.1:8280` (`--mcp-listen 8280`) |
| Mo.Blend broker | `http://127.0.0.1:8000` |

## Global constraints

1. **Two MCP planes** — harness edits this SRE; broker mutates `.mo.blend`. Never conflate. Details: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
2. **Commits** — only when user asks; never commit `.sentinel/` vault/state or bearer tokens.

## Scoped rules (load by path)

| Trigger | File |
|---------|------|
| `ndx.moblend/**` | [ndx.moblend/AGENTS.md](ndx.moblend/AGENTS.md) — also `.cursor/rules/ndx-moblend.mdc`, `.grok/rules/ndx-moblend.md`, `.claude/rules/ndx-moblend.md` |
| `.progress/**` | [.progress/AGENTS.md](.progress/AGENTS.md) — also `.cursor/rules/progress.mdc`, `.grok/rules/progress.md`, `.claude/rules/progress.md` |
| `sentinel.yaml` | [sentinel.yaml.md](sentinel.yaml.md) |

## Deep docs (on demand)

| Topic | Path |
|-------|------|
| M5 slices | [specs/ndx.moblend.kit.md](specs/ndx.moblend.kit.md) |
| Operator procedures | [docs/OPERATOR-RUNBOOK.md](docs/OPERATOR-RUNBOOK.md) |
| Architecture | [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) |

## Agent harnesses

| Harness | Config | Scoped rules |
|---------|--------|--------------|
| **Cursor / Grok** | `.cursor/mcp.json` ← [`.cursor/mcp.json.example`](.cursor/mcp.json.example) (Grok imports via compat) | `.cursor/rules/*.mdc`, nested `AGENTS.md` |
| **OpenCode** | [`opencode.json`](opencode.json) — copy MCP block from [`opencode.json.example`](opencode.json.example), set tokens, `enabled: true` | `instructions`: `.claude/rules/*.md` |
| **Skills** (all harnesses) | `.claude/skills/` | invoke on match: `moblend-kit-dev`, `moblend-broker-tools`, `sentinel-harness-mcp`, `moblend-blender-skills-research` |

Harness MCP setup: [docs/OPERATOR-RUNBOOK.md § Agent harnesses](docs/OPERATOR-RUNBOOK.md#agent-harnesses-cursor-grok-opencode)