# MoBlend_SRE

Sentinel Runtime Environment for the **ndx.moblend** kit — agentic authoring of Mo.Blend templates and the PRD 6 chat-and-canvas workspace.

**Agent guide:** [AGENTS.md](AGENTS.md)  
**M5 spec:** [specs/ndx.moblend.kit.md](specs/ndx.moblend.kit.md)  
**Dev stack:** [docs/OPERATOR-RUNBOOK.md](docs/OPERATOR-RUNBOOK.md)  
**Progress log:** [.progress/README.md](.progress/README.md)

M5 ships a React GUI kit in `ndx.moblend/ui/` (Studio design parity) built to `ndx.moblend/pb/app/` and served at `/kt/ndx/moblend/`. See spec §4. Post-M5 Studio iframe embed: spec §10.

## Quick verify

```powershell
.\scripts\verify-kit.ps1   # exit 0 — broker + harness must already be running
```

Startup order: [docs/OPERATOR-RUNBOOK.md](docs/OPERATOR-RUNBOOK.md). Cursor MCP: [.cursor/mcp.json.example](.cursor/mcp.json.example).