# MoBlend_SRE — Claude / agent entry

Sentinel Runtime Environment for the **ndx.moblend** kit (PRD 6). Agents edit Kit code here; end-user template mutation goes through the **Mo.Blend broker** in `../MoBlend_Studio`.

## Start here

1. [AGENTS.md](AGENTS.md) — repo roles, dual MCP planes, dev loop, architecture rules
2. [specs/ndx.moblend.kit.md](specs/ndx.moblend.kit.md) — M5 slices (M5a → M5e)
3. [docs/OPERATOR-RUNBOOK.md](docs/OPERATOR-RUNBOOK.md) — broker + harness startup order

## Agent skills (`.claude/skills/`)

| Skill | When |
|-------|------|
| `moblend-kit-dev` | Edit `ndx.moblend/` — flows, connector, React ui/, skill twins |
| `moblend-broker-tools` | `moblend_*` MCP / REST — catalog, manifest, parameters, preview |
| `sentinel-harness-mcp` | Harness MCP — scaffold, source_read, flow_run, kit_reload |
| `moblend-blender-skills-research` | Blender MCP adapt/reject — [specs/blender-mcp-research.md](specs/blender-mcp-research.md) |

## Two MCP servers (do not conflate)

| Server | URL | Purpose |
|--------|-----|---------|
| `sentinel-harness` | `http://127.0.0.1:8280` | Edit this SRE |
| `moblend-broker` | `http://127.0.0.1:8000/mcp/stream` | Mutate `.mo.blend` templates |

Copy [.cursor/mcp.json.example](.cursor/mcp.json.example) → `.cursor/mcp.json` with local tokens.

## Verify

```powershell
.\scripts\verify-kit.ps1
```

Broker must be running (`../MoBlend_Studio/scripts/dev.ps1`).