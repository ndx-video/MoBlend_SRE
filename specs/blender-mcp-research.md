# Blender MCP Research — Mo.Blend Stance

**Status:** M5c deliverable  
**Parent:** [ndx.moblend.kit.md](ndx.moblend.kit.md) § M5c  
**Audience:** Agents parked in `MoBlend_SRE` and authors extending broker or Template Inspector tooling.

## Executive summary

Generic Blender MCP servers assume a **live desktop Blender session** with a socket addon that exposes arbitrary `bpy.ops`, mesh edits, and scene-graph mutations. Mo.Blend's end-user compute plane is **headless manifest-only**: the broker validates parameters against `manifest.schema.json`, applies deltas through a queued engine worker, and streams viewport frames over a binary WebSocket. That architectural split changes which external MCP patterns are worth adopting versus rejecting.

**Adopt:** tool schema discipline, post-mutation verification, concise SKILL.md playbooks, and REST/MCP dual exposure.  
**Reject:** socket addons, Poly Haven asset pulls, and arbitrary bpy scene authoring for template consumers.  
**Owner for author-time bpy:** `MoBlend_TemplateInspector` (PRD 8), not this SRE or the broker.

---

## Per-repo review

### Blender Lab MCP (official)

| | |
|---|---|
| **URL** | https://www.blender.org/lab/mcp-server/ |
| **What it does** | Official Blender Foundation MCP experiment; documents tool shapes for scene inspection and operator invocation against a running Blender UI session. |
| **Security** | Localhost socket between addon and MCP bridge; full bpy access in the Blender process. |
| **Mo.Blend fit** | **Reference** — use as a style guide for MCP tool naming, JSON schemas, and error surfaces. Do **not** ship the addon or socket bridge in Mo.Blend consumer flows. |

### blender-mcp (ahujasid)

| | |
|---|---|
| **URL** | https://github.com/ahujasid/blender-mcp |
| **What it does** | Popular Claude ↔ Blender bridge via addon; includes Poly Haven asset import, object creation, material edits, and arbitrary operator calls. |
| **Security** | Desktop Blender + addon; network exposure depends on operator setup. |
| **Mo.Blend fit** | **Reject for runtime** — conflicts with PRD 1–2 headless base compute. Poly Haven and mesh tools are out of M5 scope. Useful only as a negative example of scope creep. |

### blender-ai-mcp (PatrykIti)

| | |
|---|---|
| **URL** | https://github.com/PatrykIti/blender-ai-mcp |
| **What it does** | Macro-tools wrapping common bpy workflows; emphasizes verification steps after mutations. |
| **Security** | Desktop session + addon. |
| **Mo.Blend fit** | **Reference** — map "verify after apply" to `moblend_apply_parameters` → `GET /api/v1/manifest` or `moblend_render_preview`. Macro-tool grouping informs future broker tool bundles, not SRE Lua. |

### BlenderLM (victordibia)

| | |
|---|---|
| **URL** | https://github.com/victordibia/blenderlm |
| **What it does** | FastAPI bridge between LLM clients and Blender; resembles a thin control plane over scene operations. |
| **Security** | HTTP API to Blender worker; deployment-specific. |
| **Mo.Blend fit** | **Reference** — architectural parallel to our broker (`engine/moblend/server.py`). Do **not** duplicate broker logic inside the SRE; Kit flows call the existing broker via `cn/moblend.lua`. |

### LLM-Blender-Agent (saofund)

| | |
|---|---|
| **URL** | https://github.com/saofund/LLM-Blender-Agent |
| **What it does** | Generative 3D asset pipelines (text-to-mesh, etc.). |
| **Security** | Varies by pipeline; often cloud model APIs. |
| **Mo.Blend fit** | **Out of scope** — not manifest-parameter templating. |

---

## Adapt (bring into Mo.Blend agent skills)

| Pattern | Mo.Blend application |
|---------|---------------------|
| Strict MCP tool schemas | `moblend_*` tools in `MoBlend_Studio/engine/moblend/mcp_tools.py` — typed args, structured errors |
| Tool loop discipline | PRD 6 §3.1: list → inspect → apply → preview |
| Post-apply verification | After `moblend_apply_parameters`, read manifest or render preview before declaring success |
| SKILL.md procedural playbooks | `.claude/skills/moblend-*` in this SRE |
| REST + MCP dual plane | Broker REST for Kit UI/flows; MCP for external agents — same semantics |
| Secrets via vault | `ctx.secret("moblend_broker_*")` / `sentinel sre secret set` — never commit tokens |
| Skill twins on Kit source | Every new `.lua`, `.yaml`, `.gohtml` gets a paired `.md` twin |

---

## Reject (do not port into ndx.moblend or broker consumer paths)

| Anti-pattern | Why |
|--------------|-----|
| Blender socket MCP addons | Requires interactive Blender UI; violates headless broker model |
| Arbitrary `bpy.ops` from Kit flows | Bypasses manifest validation; breaks auditability |
| Scene mesh editing for end users | Belongs in Template Inspector author tooling only |
| Base64/SSE "fake viewport" over MCP | Live canvas uses `WS /api/v1/viewport/stream` (PRD 3 §3.2) |
| GPL/LGPL addon code import | Legal and architectural mismatch — reference READMEs only |
| Duplicate broker in SRE | Single compute owner: `MoBlend_Studio/engine/` |

---

## Mapping table — external concept → Mo.Blend surface

| External MCP / addon concept | Mo.Blend equivalent | Plane |
|------------------------------|---------------------|-------|
| List scenes / projects | `moblend_list_templates` / `GET /api/v1/templates` | Broker MCP / REST |
| Open .blend file | `moblend_inspect_template` / `POST /api/v1/project/load` | Broker MCP / REST |
| Read object parameters | `moblend_inspect_template` → `parameters[]` / `GET /api/v1/manifest` | Broker |
| Set custom property | `moblend_apply_parameters` / `PATCH /api/v1/parameters` | Broker |
| Render still / preview | `moblend_render_preview` / viewport WS stream | Broker MCP / WS |
| Execute arbitrary operator | — | **Rejected** — use manifest parameters |
| Add mesh / import asset | — | **Rejected** for M5 — Template Inspector (PRD 8) |
| Edit Kit Lua / flows | `source_read`, `scaffold_create`, `flow_run` | Harness MCP |
| Reload kit after scaffold | `kit_reload` / `harness_reload_sre` | Harness MCP |

---

## Decision tree — which MCP plane?

```
Need to mutate .mo.blend template state for an end user?
  └─ YES → Mo.Blend broker (moblend_* MCP or REST via cn/moblend.lua)
  └─ NO → Need to edit ndx.moblend Kit source, flows, or pages?
            └─ YES → Sentinel harness MCP (8180/8280)
            └─ NO → Need raw bpy / node graph authoring for template authors?
                      └─ YES → MoBlend_TemplateInspector (PRD 8) — not this SRE
```

---

## Related docs

- [docs/ARCHITECTURE.md](../docs/ARCHITECTURE.md) — dual MCP planes, architecture rules
- [ndx.moblend.kit.md](ndx.moblend.kit.md) — M5 slices
- [PRD 3 — Broker](../../MoBlend_Studio/specs/PRD%203%20-%20Broker%20(MCP%20%26%20API%20Server).md)
- [PRD 6 — Sentinel Kit UI](../../MoBlend_Studio/specs/PRD%206%20-%20Sentinel%20Kit%20UI.md)
- [Sentinel MCP integration](../../sentinel/docs/18-MCP-AGENT-INTEGRATION.md)